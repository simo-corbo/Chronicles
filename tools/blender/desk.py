"""Greyscale desk for onboarding: printer, table calendar, notepad + pencil, press card, cup.
blender -b --factory-startup -P desk.py -- <shot> <out.png> [samples] [percent]
shots: wide, card, calendar, notepad, printer, final"""
import math
import os
import sys

import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
SHOT, OUT = argv[0], argv[1]
SAMPLES = int(argv[2]) if len(argv) > 2 else 128
PCT = int(argv[3]) if len(argv) > 3 else 100
HERE = os.path.dirname(os.path.abspath(__file__))
FONTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "app", "assets", "fonts")

scene = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
F_FRAK = bpy.data.fonts.load(f"{FONTS}/UnifrakturMaguntia.ttf")
F_SERIF = bpy.data.fonts.load(f"{FONTS}/PlayfairDisplay.ttf")
F_LABEL = bpy.data.fonts.load(f"{FONTS}/Oswald.ttf")


def grey(name, v, rough=0.5, coat=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (v, v, v, 1)
    b.inputs["Roughness"].default_value = rough
    if coat:
        b.inputs["Coat Weight"].default_value = coat
    return m


M = {
    "desk": grey("desk", 0.30, 0.75),
    "shell": grey("shell", 0.80, 0.38, 0.15),
    "shell_dark": grey("shell_dark", 0.6, 0.5),
    "cavity": grey("cavity", 0.015, 0.8),
    "graphite": grey("graphite", 0.035, 0.32, 0.4),
    "paper": grey("paperw", 0.88, 0.6),
    "ink": grey("ink", 0.03, 0.6),
    "stand": grey("stand", 0.16, 0.45),
    "wood": grey("wood", 0.62, 0.55),
    "lead": grey("lead", 0.08, 0.3),
    "eraser": grey("eraser", 0.35, 0.7),
    "ceramic": grey("ceramic", 0.86, 0.12, 0.6),
    "coffee": grey("coffee", 0.03, 0.05),
    "photo": grey("photo", 0.5, 0.6),
}
led = bpy.data.materials.new("led"); led.use_nodes = True
lb = led.node_tree.nodes["Principled BSDF"]
lb.inputs["Emission Color"].default_value = (1, 1, 1, 1); lb.inputs["Emission Strength"].default_value = 12


def select_only(o):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o


def apply_all(o):
    select_only(o)
    for m in list(o.modifiers):
        bpy.ops.object.modifier_apply(modifier=m.name)


def box(size, loc, mat, rot=(0, 0, 0), bevel=0.0, parent=None, segs=4):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    o = bpy.context.object
    o.scale = size
    bpy.ops.object.transform_apply(scale=True)
    o.data.materials.append(mat)
    if bevel:
        b = o.modifiers.new("b", "BEVEL"); b.width, b.segments = bevel, segs
        apply_all(o)
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(35))
    if parent:
        o.parent = parent
    return o


def cyl(r, depth, loc, mat, rot=(0, 0, 0), verts=64, parent=None, bevel=0.0):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=depth, location=loc, rotation=rot)
    o = bpy.context.object
    o.data.materials.append(mat)
    if bevel:
        b = o.modifiers.new("b", "BEVEL"); b.width, b.segments = bevel, 4
        apply_all(o)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(35))
    if parent:
        o.parent = parent
    return o


def text(body, font, size, loc, mat, rot=(0, 0, 0), align="CENTER", parent=None, extrude=0.001):
    bpy.ops.object.text_add(location=loc, rotation=rot)
    t = bpy.context.object
    t.data.body, t.data.font, t.data.size = body, font, size
    t.data.align_x, t.data.align_y = align, "CENTER"
    t.data.extrude = extrude
    t.data.materials.append(mat)
    if parent:
        t.parent = parent
    return t


def root(name, loc, rz):
    e = bpy.data.objects.new(name, None)
    scene.collection.objects.link(e)
    e.location = loc
    e.rotation_euler = (0, 0, math.radians(rz))
    return e


def boolean(target, cutter):
    m = target.modifiers.new("x", "BOOLEAN")
    m.operation, m.object, m.solver = "DIFFERENCE", cutter, "EXACT"
    m.material_mode = "TRANSFER"
    apply_all(target)
    bpy.data.objects.remove(cutter, do_unlink=True)


# ── printer (same design as the hero render) ─────────────────────────────────
def printer(origin, rz, paper_len, tex):
    R = root("printer", origin, rz)
    W, D, H = 1.0, 0.9, 0.56
    body = box((W, D, H), (0, 0, H / 2), M["shell"])
    b = body.modifiers.new("b", "BEVEL"); b.width, b.segments, b.profile = 0.17, 14, 0.62
    apply_all(body)
    boolean(body, box((1.3, 1.2, 0.007), (0, 0, 0.405), M["cavity"]))
    boolean(body, box((0.64, 0.036, 0.3), (0, -0.19, H), M["cavity"], bevel=0.012))
    boolean(body, cyl(0.088, 0.06, (0, -D / 2, 0.215), M["cavity"], rot=(math.pi / 2, 0, 0), verts=96))
    select_only(body); bpy.ops.object.shade_smooth_by_angle(angle=math.radians(35))
    body.parent = R
    cyl(0.072, 0.05, (0, -D / 2 + 0.012, 0.215), M["graphite"], rot=(math.pi / 2, 0, 0), verts=96, parent=R, bevel=0.014)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.013, location=(0.24, -D / 2 + 0.004, 0.215))
    bpy.context.object.data.materials.append(led); bpy.context.object.parent = R
    text("Chronicles", F_FRAK, 0.046, (-0.235, -D / 2 - 0.0004, 0.215), M["shell_dark"], rot=(math.pi / 2, 0, 0), parent=R)
    # paper strip with the edition texture
    pm = bpy.data.materials.new("receipt"); pm.use_nodes = True
    nt = pm.node_tree; bs = nt.nodes["Principled BSDF"]; bs.inputs["Roughness"].default_value = 0.55
    im = nt.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(tex)
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"
    nt.links.new(geo.outputs["Backfacing"], mix.inputs["Factor"])
    nt.links.new(im.outputs["Color"], mix.inputs[6]); mix.inputs[7].default_value = (0.95, 0.95, 0.95, 1)
    nt.links.new(mix.outputs[2], bs.inputs["Base Color"])
    PW, z0, sy = 0.56, H - 0.06, -0.19
    straight, radius, n = paper_len * 0.7, 0.55, 120
    verts, faces = [], []
    for i in range(n + 1):
        s = paper_len * i / n
        if s <= straight:
            y, z = sy + 0.04 * (s / straight) ** 2, z0 + s
        else:
            phi = (s - straight) / radius
            y, z = sy + 0.04 + radius - radius * math.cos(phi), z0 + straight + radius * math.sin(phi)
        verts += [(-PW / 2, y, z), (PW / 2, y, z)]
    for i in range(n):
        faces.append((2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2))
    me = bpy.data.meshes.new("paper"); me.from_pydata(verts, [], faces)
    uv = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        for li in poly.loop_indices:
            row, side = divmod(me.loops[li].vertex_index, 2)
            uv.data[li].uv = (side, row / n)
    me.materials.append(pm)
    p = bpy.data.objects.new("paper", me); scene.collection.objects.link(p)
    select_only(p); bpy.ops.object.shade_smooth()
    s = p.modifiers.new("t", "SOLIDIFY"); s.thickness = 0.0025
    p.parent = R
    return R


# ── table calendar ───────────────────────────────────────────────────────────
def calendar(origin, rz):
    R = root("calendar", origin, rz)
    tilt = math.radians(20)
    u = Vector((0, math.sin(tilt), math.cos(tilt)))       # up along the front panel
    n = Vector((0, -math.cos(tilt), math.sin(tilt)))      # front normal
    c = Vector((0, -0.13, 0.355))
    box((0.92, 0.014, 0.76), c, M["stand"], rot=(-tilt, 0, 0), bevel=0.004, parent=R)
    box((0.92, 0.014, 0.76), (0, 0.13, 0.355), M["stand"], rot=(tilt, 0, 0), bevel=0.004, parent=R)
    pc = c + n * 0.012
    for k in range(3):                                    # a few pages stacked
        box((0.86, 0.003, 0.68 - k * 0.004), pc + n * (0.0035 * k) - u * 0.02, M["paper"], rot=(-tilt, 0, 0), parent=R)
    face = pc + n * 0.0105 - u * 0.02
    rot = (math.radians(70), 0, 0)
    text("NOVEMBRE", F_LABEL, 0.075, face + u * 0.22 + n * 0.001, M["ink"], rot=rot, parent=R)
    box((0.7, 0.002, 0.006), face + u * 0.16 + n * 0.001, M["ink"], rot=(-tilt, 0, 0), parent=R)
    text("28", F_SERIF, 0.42, face - u * 0.03 + n * 0.001, M["ink"], rot=rot, parent=R)
    text("SABATO", F_LABEL, 0.06, face - u * 0.24 + n * 0.001, M["ink"], rot=rot, parent=R)
    for i in range(11):                                   # spiral binding
        x = -0.38 + i * 0.076
        bpy.ops.mesh.primitive_torus_add(major_radius=0.028, minor_radius=0.005, location=tuple(pc + u * 0.355 + Vector((x, 0.012, 0)) ),
                                         rotation=(0, math.pi / 2, 0))
        t = bpy.context.object; t.data.materials.append(M["graphite"]); t.parent = R
        bpy.ops.object.shade_smooth()
    return R


# ── notepad + pencil ─────────────────────────────────────────────────────────
def notepad(origin, rz):
    R = root("notepad", origin, rz)
    box((0.9, 1.2, 0.06), (0, 0, 0.03), M["paper"], bevel=0.006, parent=R)
    box((0.93, 0.13, 0.078), (0, 0.56, 0.039), M["stand"], bevel=0.01, parent=R)
    top = 0.0605
    text("Da fare", F_SERIF, 0.1, (-0.36, 0.38, top), M["ink"], align="LEFT", parent=R)
    lens = [0.42, 0.3, 0.5, 0.36, 0.26, 0.44]
    for i, L in enumerate(lens):
        y = 0.22 - i * 0.145
        done = i in (0, 2)
        box((0.07, 0.07, 0.002), (-0.33, y, top + 0.0005), M["ink"], parent=R)
        if not done:
            box((0.052, 0.052, 0.002), (-0.33, y, top + 0.0012), M["paper"], parent=R)
        box((L, 0.014, 0.0015), (-0.25 + L / 2, y, top + 0.0005), M["ink"] if not done else M["stand"], parent=R)
        if done:
            box((L + 0.04, 0.006, 0.002), (-0.25 + L / 2, y, top + 0.0012), M["ink"], parent=R)
    # pencil, lying across the pad
    P = root("pencil", (0.18, -0.05, 0.06 + 0.032), 0)
    P.parent = R
    P.rotation_euler = (0, 0, math.radians(58))
    cyl(0.032, 0.86, (0, 0, 0), M["wood"], rot=(0, math.pi / 2, 0), verts=6, parent=P)
    bpy.ops.mesh.primitive_cone_add(vertices=6, radius1=0.032, radius2=0.004, depth=0.11, location=(0.485, 0, 0), rotation=(0, math.pi / 2, 0))
    t = bpy.context.object; t.data.materials.append(M["eraser"]); t.parent = P
    cyl(0.033, 0.07, (-0.465, 0, 0), M["shell_dark"], rot=(0, math.pi / 2, 0), parent=P)
    cyl(0.03, 0.06, (-0.53, 0, 0), M["eraser"], rot=(0, math.pi / 2, 0), parent=P)
    return R


# ── press card ───────────────────────────────────────────────────────────────
def card(origin, rz):
    R = root("card", origin, rz)
    bpy.ops.mesh.primitive_plane_add(size=1, location=(0, 0, 0.006))
    c = bpy.context.object; c.scale = (0.56, 0.86, 1); bpy.ops.object.transform_apply(scale=True)
    b = c.modifiers.new("b", "BEVEL"); b.affect = "VERTICES"; b.width, b.segments = 0.05, 8
    s = c.modifiers.new("s", "SOLIDIFY"); s.thickness = 0.012
    c.data.materials.append(M["paper"]); apply_all(c); c.parent = R
    z = 0.0125
    box((0.56, 0.17, 0.0015), (0, 0.27, z), M["ink"], parent=R)
    text("UFFICIO", F_LABEL, 0.07, (0, 0.27, z + 0.001), M["paper"], parent=R)
    box((0.11, 0.022, 0.003), (0, 0.395, z), M["cavity"], parent=R)
    text("Chronicles", F_FRAK, 0.085, (0, 0.11, z), M["ink"], parent=R)
    box((0.17, 0.21, 0.0015), (-0.14, -0.13, z), M["photo"], parent=R)
    box((0.2, 0.022, 0.0015), (0.1, -0.06, z), M["ink"], parent=R)
    box((0.15, 0.014, 0.0015), (0.075, -0.11, z), M["stand"], parent=R)
    box((0.18, 0.014, 0.0015), (0.09, -0.15, z), M["stand"], parent=R)
    box((0.44, 0.004, 0.0015), (0, -0.3, z), M["ink"], parent=R)
    return R


# ── cup ──────────────────────────────────────────────────────────────────────
def cup(origin):
    R = root("cup", origin, 0)
    cyl(0.34, 0.03, (0, 0, 0.015), M["ceramic"], parent=R, bevel=0.012)
    body = cyl(0.2, 0.3, (0, 0, 0.18), M["ceramic"], bevel=0.02)
    boolean(body, cyl(0.178, 0.3, (0, 0, 0.33), M["ceramic"]))
    select_only(body); bpy.ops.object.shade_smooth_by_angle(angle=math.radians(35)); body.parent = R
    cyl(0.18, 0.004, (0, 0, 0.27), M["coffee"], parent=R)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.085, minor_radius=0.024, location=(0.255, 0, 0.19), rotation=(math.pi / 2, 0, 0))
    t = bpy.context.object; t.data.materials.append(M["ceramic"]); bpy.ops.object.shade_smooth(); t.parent = R
    return R



# ── desk globe ───────────────────────────────────────────────────────────────
def globe(origin):
    R = root("globe", origin, 0)
    cyl(0.17, 0.035, (0, 0, 0.0175), M["stand"], parent=R, bevel=0.01)
    cyl(0.02, 0.2, (0, 0, 0.13), M["graphite"], parent=R)
    G = root("globe_tilt", (0, 0, 0.47), 0); G.parent = R
    G.rotation_euler = (math.radians(23), 0, 0)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=96, ring_count=48, radius=0.26, location=(0, 0, 0))
    sp = bpy.context.object; sp.data.materials.append(M["paper"]); bpy.ops.object.shade_smooth(); sp.parent = G
    for lat in (-0.13, 0.0, 0.13):                      # parallels
        r = math.sqrt(0.2615 ** 2 - lat ** 2)
        bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=0.0025, location=(0, 0, lat))
        t = bpy.context.object; t.data.materials.append(M["stand"]); bpy.ops.object.shade_smooth(); t.parent = G
    for k in range(6):                                  # meridians
        bpy.ops.mesh.primitive_torus_add(major_radius=0.2615, minor_radius=0.0025, location=(0, 0, 0), rotation=(math.pi / 2, 0, k * math.pi / 6))
        t = bpy.context.object; t.data.materials.append(M["stand"]); bpy.ops.object.shade_smooth(); t.parent = G
    bpy.ops.mesh.primitive_torus_add(major_radius=0.3, minor_radius=0.012, location=(0, 0, 0), rotation=(math.pi / 2, 0, math.pi / 2))
    t = bpy.context.object; t.data.materials.append(M["graphite"]); bpy.ops.object.shade_smooth(); t.parent = G
    return R

# ── scene ────────────────────────────────────────────────────────────────────
final = SHOT == "final"
ICON = SHOT.startswith("icon_")
if ICON:
    kind = SHOT[5:]
    if kind == "printer":
        printer((0, 0, 0), -14, 0.35, f"{HERE}/tex_hero.png")
    elif kind == "calendar":
        calendar((0, 0, 0), 14)
    elif kind == "notepad":
        notepad((0, 0, 0), 8)
else:
    printer((0.15, 0.55, 0), -6, 1.25 if final else 0.55, f"{HERE}/{'tex_print.png' if final else 'tex_hero.png'}")
    calendar((-1.45, 0.8, 0), 20)
    notepad((-1.15, -0.78, 0), 12)
    card((1.15, -0.78, 0), -16)
    cup((1.5, 0.92, 0))
    globe((-0.55, 1.75, 0))

bpy.ops.mesh.primitive_plane_add(size=60)
bpy.context.object.data.materials.append(M["desk"])
bpy.context.object.is_shadow_catcher = ICON
scene.render.film_transparent = ICON
world = bpy.data.worlds.new("w"); scene.world = world; world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.45, 0.45, 0.45, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.22

target = bpy.data.objects.new("target", None); scene.collection.objects.link(target)


def area(loc, energy, size):
    l = bpy.data.lights.new("a", "AREA"); l.energy, l.size = energy, size
    o = bpy.data.objects.new("a", l); scene.collection.objects.link(o); o.location = loc
    c = o.constraints.new("TRACK_TO"); c.target = target


SHOTS = {  # target, camera offset from target, lens, f-stop
    "wide": ((0.0, 0.05, 0.2), (0.0, -4.9, 5.3), 54, 11),
    "card": ((1.15, -0.78, 0.02), (0.5, -1.35, 1.8), 60, 1.8),
    "calendar": ((-1.45, 0.75, 0.36), (0.6, -2.0, 0.9), 60, 1.8),
    "notepad": ((-1.15, -0.78, 0.06), (0.35, -1.3, 1.9), 55, 2.0),
    "printer": ((0.15, 0.5, 0.5), (0.95, -2.5, 1.45), 60, 2.0),
    "final": ((0.15, 0.5, 0.75), (1.4, -3.9, 2.2), 45, 4.0),
    "weather": ((-0.55, 1.75, 0.42), (0.5, -2.0, 0.85), 60, 1.8),
    "icon_printer": ((0, 0, 0.42), (1.6, -3.0, 2.3), 50, 16),
    "icon_calendar": ((0, 0, 0.33), (1.0, -3.0, 1.9), 50, 16),
    "icon_notepad": ((0.05, 0, 0.05), (0.9, -2.2, 3.0), 50, 16),
}
tgt, off, lens, fstop = SHOTS[SHOT]
target.location = tgt
area((-3.2, -2.6, 5.2), 700, 4.5)
area((4.2, -2.2, 2.2), 150, 3.5)
area((1.0, 5.0, 3.2), 420, 2.0)

cd = bpy.data.cameras.new("cam"); cam = bpy.data.objects.new("cam", cd)
scene.collection.objects.link(cam); scene.camera = cam
cam.location = Vector(tgt) + Vector(off)
cd.lens = lens
cc = cam.constraints.new("TRACK_TO"); cc.target = target
cd.dof.use_dof = True; cd.dof.focus_object = target; cd.dof.aperture_fstop = fstop

scene.render.engine = "CYCLES"
try:
    prefs = bpy.context.preferences.addons["cycles"].preferences
    prefs.compute_device_type = "METAL"; prefs.get_devices()
    for dev in prefs.devices:
        dev.use = True
    scene.cycles.device = "GPU"
except Exception as ex:
    print("GPU not available:", ex)
scene.cycles.samples = SAMPLES
scene.cycles.use_denoising = True
scene.view_settings.view_transform = "AgX"
scene.render.resolution_x, scene.render.resolution_y = (800, 800) if ICON else (1170, 1410)
scene.render.resolution_percentage = PCT
scene.render.filepath = OUT
bpy.ops.render.render(write_still=True)
print("done", OUT)
