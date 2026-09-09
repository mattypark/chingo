"""Render the app icons that mark how long you have been away.

    Blender --background bear.blend --python icons.py -- <out-dir>

Three faces, one per day, and the drop between them is deliberate rather than linear: day one
is barely a change, day two is unmistakable, day three is the one that earns a notification.
A ramp that moves the same amount every day teaches you to stop noticing on day two.

**They are the same bear, posed.** Drawing three sad bears by hand would give three characters
who happen to look alike; posing one rig gives the same animal in three moods, which is the
only version where the change reads as *him* rather than as the icon being swapped.
"""

import bpy
import math
import os
import sys
from math import radians

out = sys.argv[-1]
os.makedirs(out, exist_ok=True)

rig = bpy.data.objects["BearRig"]
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode="POSE")
for bone in rig.pose.bones:
    bone.rotation_mode = "XYZ"


def pose(**bones):
    for bone in rig.pose.bones:
        bone.rotation_euler = (0, 0, 0)
        bone.location = (0, 0, 0)
        bone.scale = (1, 1, 1)
    for name, values in bones.items():
        bone = rig.pose.bones[name.replace("_", ".")]
        if "rot" in values:
            bone.rotation_euler = [radians(a) for a in values["rot"]]
        if "loc" in values:
            bone.location = values["loc"]
        if "scale" in values:
            bone.scale = values["scale"]


# Ears are the loudest signal on this face. They come down first and furthest, because a
# drooping ear reads as mood from across a home screen where a tilted head does not.
MOODS = {
    "Day1": dict(
        head={"rot": (3, 0, 0)},
        ear_L={"rot": (13, 0, 0)}, ear_R={"rot": (11, 0, 0)},
        eyes={"scale": (1, 1, 0.88)},
    ),
    "Day2": dict(
        head={"rot": (6, 0, 3)},
        spine={"rot": (2, 0, 0), "loc": (0, -0.02, 0)},
        ear_L={"rot": (28, 0, 0)}, ear_R={"rot": (25, 0, 0)},
        eyes={"scale": (1, 1, 0.72)},
        arm_L={"rot": (9, 0, 0)}, arm_R={"rot": (9, 0, 0)},
    ),
    "Day3": dict(
        # Head down, but barely. Tipped far enough to look sorry for itself and the face goes
        # over the top of the icon -- and a sad bear you cannot see the face of is just a
        # brown lump. The ears and the eyes carry this one; the head only hints.
        head={"rot": (9, 0, 4)},
        spine={"rot": (4, 0, 0), "loc": (0, -0.035, 0)},
        ear_L={"rot": (42, 0, 0)}, ear_R={"rot": (38, 0, 0)},
        # Not shut. A closed eye is asleep; the whole point of this one is that it is looking
        # at you. Big and low is what "puppy eyes" actually is.
        eyes={"scale": (1.18, 1, 0.62), "loc": (0, 0, -0.012)},
        arm_L={"rot": (17, 0, -6)}, arm_R={"rot": (17, 0, 6)},
    ),
}

scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE"
scene.render.resolution_x = 1024
scene.render.resolution_y = 1024
scene.render.film_transparent = False

scene.world = bpy.data.worlds.new("W")
scene.world.use_nodes = True
scene.world.node_tree.nodes["Background"].inputs[0].default_value = (0.93, 0.90, 0.83, 1)
scene.world.node_tree.nodes["Background"].inputs[1].default_value = 0.55

for name, loc, energy, rot in (("Key", (2.0, -2.8, 2.6), 220, 38), ("Fill", (-2.2, -1.8, 1.0), 90, -50)):
    light = bpy.data.lights.new(name, "AREA")
    light.energy = energy
    light.size = 4.0
    obj = bpy.data.objects.new(name, light)
    obj.location = loc
    obj.rotation_euler = (radians(58), 0, radians(rot))
    scene.collection.objects.link(obj)

# The icon's own ground, so it is not a bear floating on nothing.
bpy.ops.mesh.primitive_plane_add(size=14, location=(0, 0, 0))
floor = bpy.context.active_object
mat = bpy.data.materials.new("Floor")
mat.use_nodes = True
mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.94, 0.91, 0.84, 1)
mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
floor.data.materials.append(mat)

cam_data = bpy.data.cameras.new("Cam")
cam_data.lens = 85
cam = bpy.data.objects.new("Cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam
# Close on the face. An app icon is 60 points on a home screen — a whole body at that size is
# a smudge, and the expression is the entire message.
cam.location = (0, -2.35, 0.78)
cam.rotation_euler = (radians(83), 0, 0)

# Back to the rig. Adding the floor made *it* the active object, and `mode_set` acts on
# whatever is active — an armature mode on a mesh is not an error anybody would guess from
# "enum POSE not found".
bpy.ops.object.mode_set(mode="OBJECT")
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode="POSE")

for name, mood in MOODS.items():
    pose(**mood)
    scene.render.filepath = os.path.join(out, f"{name}.png")
    bpy.ops.render.render(write_still=True)
    print("ICON", name, scene.render.filepath)
