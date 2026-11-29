"""Animation frames of the printer for the app, rendered headless on a transparent
background (shadow included), same model as printer.py.
blender -b --factory-startup -P animate.py -- <texture.png> <out_dir> [samples] [percent]
Writes out_dir/turn_XX.png (printer turning, short paper stub) and
out_dir/print_XX.png (paper coming out, receipt texture from the top)."""
import math
import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
TEX, OUT_DIR = argv[0], argv[1]
SAMPLES = int(argv[2]) if len(argv) > 2 else 32
PERCENT = int(argv[3]) if len(argv) > 3 else 100
VARIANT = "hero"
FONT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "app", "assets", "fonts", "UnifrakturMaguntia.ttf")
os.makedirs(OUT_DIR, exist_ok=True)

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

# ── rig: everything that turns hangs from one empty ─────────────────────────────
rig = bpy.data.objects.new("rig", None)
scene.collection.objects.link(rig)
for o in list(scene.objects):
    if o is not rig and o.type in {"MESH", "FONT"}:
        o.parent = rig

# ── paper: rebuilt for every length ────────────────────────────────────────────
PW = 0.56
FULL = PW * float(bpy.data.images[0].size[1]) / float(bpy.data.images[0].size[0])  # texture aspect
z0 = H - 0.06
paper_obj = None


def build_paper(length):
    """Paper of [length] out of the slot: straight, then curling back. The tip shows the
    top of the receipt, so the edition comes out masthead first."""
    global paper_obj
    if paper_obj is not None:
        bpy.data.objects.remove(paper_obj, do_unlink=True)
    length = max(length, 0.004)
    straight = min(length, 0.95)
    radius = 0.6
    pts, n = [], max(8, int(160 * length / FULL))
    for i in range(n + 1):
        s = length * i / n
        if s <= straight:
            lean = 0.04 * (s / 0.95) ** 2
            pts.append((SLOT_Y + lean, z0 + s))
        else:
            phi = (s - straight) / radius
            cy, cz = SLOT_Y + 0.04 + radius, z0 + straight
            pts.append((cy - radius * math.cos(phi), cz + radius * math.sin(phi)))
    verts, faces = [], []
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
            s = length * row / n
            uvl.data[li].uv = (side, 1 - (length - s) / FULL)
    me.materials.append(paper)
    paper_obj = bpy.data.objects.new("paper", me)
    scene.collection.objects.link(paper_obj)
    paper_obj.parent = rig
    for p in me.polygons:
        p.use_smooth = True
    sol = paper_obj.modifiers.new("thickness", "SOLIDIFY")
    sol.thickness, sol.offset = 0.0025, 1


# ── stage: transparent, shadow kept ────────────────────────────────────────────
bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, 0))
floor = bpy.context.object
floor.is_shadow_catcher = True
world = bpy.data.worlds.new("w")
scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.8, 0.79, 0.76, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.4

target = bpy.data.objects.new("target", None)
scene.collection.objects.link(target)
target.location = (0.0, 0.0, 0.84)


def area(name, loc, energy, size, color=(1, 0.97, 0.92)):
    l = bpy.data.lights.new(name, "AREA")
    l.energy, l.size, l.color = energy, size, color
    o = bpy.data.objects.new(name, l)
    scene.collection.objects.link(o)
    o.location = loc
    tc = o.constraints.new("TRACK_TO")
    tc.target = target


area("key", (-2.6, -2.4, 3.6), 520, 2.6)
area("fill", (3.2, -1.8, 1.4), 140, 3.0, (0.92, 0.95, 1.0))
area("rim", (1.2, 3.2, 2.6), 380, 1.4)

cam_data = bpy.data.cameras.new("cam")
cam = bpy.data.objects.new("cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam
cam.location = (0.0, -5.4, 2.3)
cam_data.lens = 92
tc = cam.constraints.new("TRACK_TO")
tc.target = target
scene.render.resolution_x, scene.render.resolution_y = 900, 1000
scene.render.resolution_percentage = PERCENT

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
scene.view_settings.exposure = 0.15
scene.render.film_transparent = True
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"


def shot(path):
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


BASE = math.radians(-24)          # three-quarter view
TURN = math.radians(18)           # ± range scrubbed by tilt or drag
STUB = 0.05                       # torn-off paper left in the slot when idle
TURN_FRAMES = int(os.environ.get("TURN_FRAMES", 25))
PRINT_FRAMES = int(os.environ.get("PRINT_FRAMES", 40))

build_paper(STUB)
for i in range(TURN_FRAMES):
    rig.rotation_euler[2] = BASE - TURN + 2 * TURN * i / (TURN_FRAMES - 1)
    shot(os.path.join(OUT_DIR, f"turn_{i:02d}.png"))

rig.rotation_euler[2] = BASE
for i in range(PRINT_FRAMES):
    t = i / (PRINT_FRAMES - 1)
    build_paper(STUB + (FULL * 0.56 - STUB) * t)
    shot(os.path.join(OUT_DIR, f"print_{i:02d}.png"))
print("done", OUT_DIR)
