"""The morning edition as a 3D newspaper, for the app's home. Folded in two, lying on a
transparent floor (shadow kept); it turns by a few degrees and opens to show the inner spread.
blender -b --factory-startup -P newspaper.py -- <textures_dir> <out_dir> [samples] [percent]
Writes out_dir/turn_XX.png and out_dir/open_XX.png."""
import json
import math
import os
import sys

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
TEX, OUT = argv[0], argv[1]
SAMPLES = int(argv[2]) if len(argv) > 2 else 32
PERCENT = int(argv[3]) if len(argv) > 3 else 100
TURN_FRAMES = int(os.environ.get("TURN_FRAMES", 25))
OPEN_FRAMES = int(os.environ.get("OPEN_FRAMES", 30))
os.makedirs(OUT, exist_ok=True)

scene = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)


def page_material(name, front, back):
    """Two-sided paper: [front] on the face the normal points to, [back] on the other."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.7
    bsdf.inputs["Subsurface Weight"].default_value = 0.05
    a = nt.nodes.new("ShaderNodeTexImage")
    a.image = bpy.data.images.load(os.path.join(TEX, front))
    b = nt.nodes.new("ShaderNodeTexImage")
    b.image = bpy.data.images.load(os.path.join(TEX, back))
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    nt.links.new(geo.outputs["Backfacing"], mix.inputs["Factor"])
    nt.links.new(a.outputs["Color"], mix.inputs[6])
    nt.links.new(b.outputs["Color"], mix.inputs[7])
    nt.links.new(mix.outputs[2], bsdf.inputs["Base Color"])
    return m


PW, PH = 0.62, 0.9   # one page
rig = bpy.data.objects.new("rig", None)
scene.collection.objects.link(rig)


def page(name, x0, material, curl, lift=0.0):
    """A page from x0 to x0+PW (or -PW), finely cut across so it can curl."""
    bpy.ops.mesh.primitive_grid_add(x_subdivisions=48, y_subdivisions=2, size=1)
    o = bpy.context.object
    o.name = name
    o.scale = (PW, PH, 1)
    o.location = (x0 + math.copysign(PW / 2, curl), 0, 0)
    bpy.ops.object.transform_apply(location=True, scale=True)
    o.data.materials.append(material)
    for p in o.data.polygons:
        p.use_smooth = True
    # Lift the outer edge a little, like paper that was folded and pressed.
    for v in o.data.vertices:
        t = abs(v.co.x) / PW
        v.co.z += lift * t * t
    return o


right = page("right", 0, page_material("right", "inner_right.png", "inner_right.png"), +1, lift=0.012)
right.location.z = 0.002
right.parent = rig

hinge = bpy.data.objects.new("hinge", None)
scene.collection.objects.link(hinge)
hinge.location = (0, 0, 0.004)
hinge.parent = rig
# Left page: inner spread on top when open; its underside carries the front page.
left = page("left", 0, page_material("left", "inner_left.png", "front_mirrored.png"), -1)
left.data.update()
left.parent = hinge

bpy.ops.mesh.primitive_plane_add(size=60)
floor = bpy.context.object
floor.is_shadow_catcher = True
world = bpy.data.worlds.new("w")
scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0.8, 0.79, 0.76, 1)
world.node_tree.nodes["Background"].inputs[1].default_value = 0.45

target = bpy.data.objects.new("target", None)
scene.collection.objects.link(target)
target.location = (0, 0.02, 0)


def area(name, loc, energy, size, color=(1, 0.97, 0.92)):
    l = bpy.data.lights.new(name, "AREA")
    l.energy, l.size, l.color = energy, size, color
    o = bpy.data.objects.new(name, l)
    scene.collection.objects.link(o)
    o.location = loc
    o.constraints.new("TRACK_TO").target = target


area("key", (-2.2, -1.6, 3.4), 420, 2.4)
area("fill", (2.6, -1.4, 1.6), 120, 3.0, (0.92, 0.95, 1.0))
area("rim", (0.8, 2.6, 2.2), 260, 1.4)

cam_data = bpy.data.cameras.new("cam")
cam = bpy.data.objects.new("cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam
cam.location = (0, -2.35, 2.55)
cam_data.lens = 82
cam.constraints.new("TRACK_TO").target = target
scene.render.resolution_x = scene.render.resolution_y = 1000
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
for look in ("AgX - Medium High Contrast", "AgX - High Contrast", "Medium High Contrast"):
    try:
        scene.view_settings.look = look
        break
    except TypeError:
        pass
scene.view_settings.exposure = -0.35
scene.render.film_transparent = True
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"


FRONT = json.load(open(os.path.join(TEX, "front.json")))
corners = {}


def masthead_quad():
    """Screen corners (0..1, top-left origin) of the blank masthead box on the front page,
    tl, tr, br, bl as read on the page, plus whether the front page faces the camera."""
    bpy.context.view_layer.update()
    w, h = FRONT["width"], FRONT["height"]
    x0, y0, x1, y1 = FRONT["masthead"]
    mw = left.matrix_world
    def world(fx, fy):
        # The front page is the underside of the left page, mirrored: texture x runs
        # from the hinge outwards, along -x in the page's local space.
        return mw @ Vector((-fx / w * PW, (0.5 - fy / h) * PH, 0.0))
    pts = [world(x0, y0), world(x1, y0), world(x1, y1), world(x0, y1)]
    out = []
    for p in pts:
        v = world_to_camera_view(scene, cam, p)
        out.append([round(v.x, 5), round(1 - v.y, 5)])
    normal = (mw.to_3x3() @ Vector((0, 0, -1))).normalized()       # underside normal
    centre = sum(pts, Vector()) / 4
    facing = normal.dot((cam.matrix_world.translation - centre).normalized()) > 0.05
    return {"quad": out, "visible": facing}


def shot(path):
    corners[os.path.basename(path)[:-4]] = masthead_quad()
    if os.environ.get("CORNERS_ONLY"):
        return
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


BASE = math.radians(-10)
TURN = math.radians(16)
CLOSED = math.radians(178)
# Closed, the folded paper sits on the right half: shift it so it stays centred.
for i in range(TURN_FRAMES):
    rig.rotation_euler[2] = BASE - TURN + 2 * TURN * i / (TURN_FRAMES - 1)
    rig.location = (-PW / 2 * math.cos(rig.rotation_euler[2]), -PW / 2 * math.sin(rig.rotation_euler[2]), 0)
    hinge.rotation_euler[1] = CLOSED
    shot(os.path.join(OUT, f"turn_{i:02d}.png"))

for i in range(OPEN_FRAMES):
    t = i / (OPEN_FRAMES - 1)
    e = t * t * (3 - 2 * t)                      # ease in-out
    rig.rotation_euler[2] = BASE
    shift = -PW / 2 * (1 - e)                    # recentre as it opens
    rig.location = (shift * math.cos(BASE), shift * math.sin(BASE), 0)
    hinge.rotation_euler[1] = CLOSED * (1 - e) + math.radians(4) * e   # stays a hair lifted, like paper
    shot(os.path.join(OUT, f"open_{i:02d}.png"))
json.dump(corners, open(os.path.join(OUT, "masthead.json"), "w"))
print("done", OUT)
