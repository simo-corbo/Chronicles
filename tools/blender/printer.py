"""Generic mini thermal printer, rendered headless.
blender -b --factory-startup -P printer.py -- <variant: hero|print> <texture.png> <paper_len> <out.png> [samples]"""
import math
import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
VARIANT, TEX, PAPER_LEN, OUT = argv[0], argv[1], float(argv[2]), argv[3]
SAMPLES = int(argv[4]) if len(argv) > 4 else 128
FONT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "app", "assets", "fonts", "UnifrakturMaguntia.ttf")

scene = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)


# ── materials ────────────────────────────────────────────────────────────────
def mat(name, color, rough=0.5, emission=None, strength=0.0, coat=0.0, sss=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Roughness"].default_value = rough
    if coat:
        b.inputs["Coat Weight"].default_value = coat
        b.inputs["Coat Roughness"].default_value = 0.25
    if sss:
        b.inputs["Subsurface Weight"].default_value = sss
        b.inputs["Subsurface Radius"].default_value = (0.05, 0.04, 0.03)
    if emission:
        b.inputs["Emission Color"].default_value = (*emission, 1)
        b.inputs["Emission Strength"].default_value = strength
    return m


shell = mat("shell", (0.80, 0.775, 0.72), rough=0.38, coat=0.15, sss=0.04)
shell_dark = mat("shell_dark", (0.62, 0.595, 0.55), rough=0.5)
cavity = mat("cavity", (0.015, 0.014, 0.013), rough=0.8)
graphite = mat("graphite", (0.035, 0.033, 0.03), rough=0.32, coat=0.4)
led_col = (0.25, 1.0, 0.45) if VARIANT == "hero" else (1.0, 0.55, 0.12)
led = mat("led", led_col, rough=0.2, emission=led_col, strength=25)

paper = bpy.data.materials.new("paper")
paper.use_nodes = True
nt = paper.node_tree
bsdf = nt.nodes["Principled BSDF"]
bsdf.inputs["Roughness"].default_value = 0.55
bsdf.inputs["Subsurface Weight"].default_value = 0.08
img_node = nt.nodes.new("ShaderNodeTexImage")
img_node.image = bpy.data.images.load(TEX)
img_node.interpolation = "Cubic"
geo = nt.nodes.new("ShaderNodeNewGeometry")
mix = nt.nodes.new("ShaderNodeMix")
mix.data_type = "RGBA"
nt.links.new(geo.outputs["Backfacing"], mix.inputs["Factor"])
nt.links.new(img_node.outputs["Color"], mix.inputs[6])
mix.inputs[7].default_value = (0.96, 0.955, 0.94, 1)
nt.links.new(mix.outputs[2], bsdf.inputs["Base Color"])


def select_only(o):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o


def apply_all(o):
    select_only(o)
    for m in list(o.modifiers):
        bpy.ops.object.modifier_apply(modifier=m.name)


def cutter(name, size, loc, material, rot=(0, 0, 0), shape="cube", bevel=0.0):
    if shape == "cube":
        bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
        c = bpy.context.object
        c.scale = size
    else:
        bpy.ops.mesh.primitive_cylinder_add(vertices=96, radius=size[0], depth=size[1], location=loc, rotation=rot)
        c = bpy.context.object
    c.name = name
    c.data.materials.append(material)
    bpy.ops.object.transform_apply(scale=True)
    if bevel:
        bv = c.modifiers.new("bevel", "BEVEL")
        bv.width, bv.segments = bevel, 4
        apply_all(c)
    return c


def boolean(target, c):
    m = target.modifiers.new(c.name, "BOOLEAN")
    m.operation = "DIFFERENCE"
    m.object = c
    m.solver = "EXACT"
    m.material_mode = "TRANSFER"
    apply_all(target)
    bpy.data.objects.remove(c, do_unlink=True)


# ── body ─────────────────────────────────────────────────────────────────────
W, D, H = 1.0, 0.9, 0.56
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, H / 2))
body = bpy.context.object
body.name = "body"
body.scale = (W, D, H)
bpy.ops.object.transform_apply(scale=True)
body.data.materials.append(shell)
bv = body.modifiers.new("bevel", "BEVEL")
bv.width, bv.segments, bv.profile = 0.17, 14, 0.62
apply_all(body)

SEAM_Z = 0.405
boolean(body, cutter("seam", (1.3, 1.2, 0.007), (0, 0, SEAM_Z), cavity))
SLOT_Y = -0.19
boolean(body, cutter("slot", (0.64, 0.036, 0.3), (0, SLOT_Y, H), cavity, bevel=0.012))
BTN_Z = 0.215
boolean(body, cutter("btn_well", (0.088, 0.06), (0, -D / 2, BTN_Z), cavity, rot=(math.pi / 2, 0, 0), shape="cyl"))
boolean(body, cutter("led_hole", (0.016, 0.03), (0.24, -D / 2, BTN_Z), cavity, rot=(math.pi / 2, 0, 0), shape="cyl"))
select_only(body)
bpy.ops.object.shade_smooth_by_angle(angle=math.radians(35))

# button + led
bpy.ops.mesh.primitive_cylinder_add(vertices=96, radius=0.072, depth=0.05, location=(0, -D / 2 + 0.012, BTN_Z), rotation=(math.pi / 2, 0, 0))
btn = bpy.context.object
btn.data.materials.append(graphite)
b = btn.modifiers.new("bevel", "BEVEL"); b.width, b.segments = 0.014, 6
apply_all(btn)
bpy.ops.object.shade_smooth_by_angle(angle=math.radians(35))
bpy.ops.mesh.primitive_uv_sphere_add(radius=0.013, location=(0.24, -D / 2 + 0.006, BTN_Z))
bpy.context.object.data.materials.append(led)
bpy.ops.object.shade_smooth()

# wordmark debossed on the lid
bpy.ops.object.text_add(location=(-0.235, -D / 2 - 0.0004, BTN_Z), rotation=(math.pi / 2, 0, 0))
txt = bpy.context.object
txt.data.body = "Chronicles"
txt.data.font = bpy.data.fonts.load(FONT)
txt.data.size = 0.046
txt.data.align_x = "CENTER"
txt.data.align_y = "CENTER"
txt.data.extrude = 0.0012
txt.data.materials.append(shell_dark)

# ── paper ────────────────────────────────────────────────────────────────────
PW = 0.56
z0 = H - 0.06
straight = PAPER_LEN * (0.68 if VARIANT == "hero" else 0.78)
radius = 0.55 if VARIANT == "hero" else 0.6
pts, n = [], 160
for i in range(n + 1):
    s = PAPER_LEN * i / n
    if s <= straight:
        lean = 0.04 * (s / straight) ** 2          # leans back a hair before curling
        pts.append((SLOT_Y + lean, z0 + s))
    else:
        phi = (s - straight) / radius
        cy, cz = SLOT_Y + 0.04 + radius, z0 + straight
        pts.append((cy - radius * math.cos(phi), cz + radius * math.sin(phi)))
verts, faces, uvs = [], [], []
for (py, pz) in pts:
    verts += [(-PW / 2, py, pz), (PW / 2, py, pz)]
for i in range(n):
    a = 2 * i
    faces.append((a, a + 1, a + 3, a + 2))
me = bpy.data.meshes.new("paper")
me.from_pydata(verts, [], faces)
uvl = me.uv_layers.new(name="UVMap")
for poly in me.polygons:
    for li in poly.loop_indices:
        vi = me.loops[li].vertex_index
        row, side = divmod(vi, 2)
        uvl.data[li].uv = (side, row / n)       # tip (row n) → top of the image → masthead
me.materials.append(paper)
paper_obj = bpy.data.objects.new("paper", me)
scene.collection.objects.link(paper_obj)
select_only(paper_obj)
bpy.ops.object.shade_smooth()
sol = paper_obj.modifiers.new("thickness", "SOLIDIFY"); sol.thickness = 0.0025; sol.offset = 1

# ── stage ────────────────────────────────────────────────────────────────────
bg = (0.62, 0.60, 0.565) if VARIANT == "hero" else (0.018, 0.017, 0.016)
bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, 0))
floor = bpy.context.object
floor.data.materials.append(mat("floor", bg, rough=0.85))
world = bpy.data.worlds.new("w"); scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (*bg, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.35 if VARIANT == "hero" else 0.08


def area(name, loc, energy, size, color=(1, 0.97, 0.92)):
    l = bpy.data.lights.new(name, "AREA")
    l.energy, l.size, l.color = energy, size, color
    o = bpy.data.objects.new(name, l)
    scene.collection.objects.link(o)
    o.location = loc
    tc = o.constraints.new("TRACK_TO"); tc.target = target
    return o


target = bpy.data.objects.new("target", None)
scene.collection.objects.link(target)
target.location = (0.0, 0.0, 0.6 if VARIANT == "hero" else 0.92)
if VARIANT == "hero":
    area("key", (-2.6, -2.4, 3.6), 520, 2.6)
    area("fill", (3.2, -1.8, 1.4), 120, 3.0, (0.92, 0.95, 1.0))
    area("rim", (1.2, 3.2, 2.6), 380, 1.4)
else:
    area("key", (-2.2, -2.0, 3.8), 420, 1.6)
    area("rim", (1.8, 2.6, 2.4), 520, 1.2)
    area("kick", (2.8, -1.0, 0.6), 60, 1.0, (1.0, 0.85, 0.65))

cam_data = bpy.data.cameras.new("cam")
cam = bpy.data.objects.new("cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam
if VARIANT == "hero":
    cam.location = (2.9, -3.9, 2.25)
    cam_data.lens = 66
    scene.render.resolution_x, scene.render.resolution_y = 1600, 1150
    scene.render.resolution_percentage = int(argv[5]) if len(argv) > 5 else 100
else:
    cam.location = (1.25, -4.6, 1.7)
    cam_data.lens = 60
    scene.render.resolution_x, scene.render.resolution_y = 1170, 1680
    scene.render.resolution_percentage = int(argv[5]) if len(argv) > 5 else 100
tc = cam.constraints.new("TRACK_TO"); tc.target = target
cam_data.dof.use_dof = True
cam_data.dof.focus_object = target
cam_data.dof.aperture_fstop = 5.6

# ── render ───────────────────────────────────────────────────────────────────
scene.render.engine = "CYCLES"
try:
    prefs = bpy.context.preferences.addons["cycles"].preferences
    prefs.compute_device_type = "METAL"
    prefs.get_devices()
    for dev in prefs.devices:
        dev.use = True
    scene.cycles.device = "GPU"
except Exception as ex:
    print("GPU not available:", ex)
scene.cycles.samples = SAMPLES
scene.cycles.use_denoising = True
scene.view_settings.view_transform = "AgX"
scene.view_settings.exposure = 0.15 if VARIANT == "hero" else 0.0
scene.render.film_transparent = VARIANT == "hero"
floor.is_shadow_catcher = VARIANT == "hero"
scene.render.image_settings.file_format = "PNG"
scene.render.filepath = OUT
bpy.ops.render.render(write_still=True)
print("done", OUT)
