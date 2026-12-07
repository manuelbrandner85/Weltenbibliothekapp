"""B3/F1: turntables of the FreeCAD-exact sacred geometry.

usage: blender -b --python tools/blender/sacred_turntables.py -- <stl_dir> <out_dir> [name|all] [frames] [size]
Photoreal: the platonic solids are cut crystal glass (dispersion, bevelled
edges, faint element tint), the merkaba is polished gold, Metatron and the
Flower of Life are gold wire sculptures. The torus is a glass ring.
"""
import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(__file__))
import photoreal as pr  # noqa: E402
import wb_common as wb  # noqa: E402

SOLIDS = ["tetrahedron", "cube", "octahedron", "icosahedron", "dodecahedron", "merkaba"]
LINES = ["metatron", "flower_of_life"]
ACCENT = {
    "tetrahedron": "#FF7A3D",   # fire
    "cube": "#7BD88F",          # earth
    "octahedron": "#7FD3FF",    # air
    "icosahedron": "#4F8BFF",   # water
    "dodecahedron": "#C084FC",  # ether
    "merkaba": "#FFD479",
    "metatron": "#5EEAD4",
    "flower_of_life": "#FFD479",
    "torus": "#5EEAD4",
}


def import_stl(path):
    bpy.ops.wm.stl_import(filepath=path)
    o = bpy.context.selected_objects[0]
    bpy.context.view_layer.objects.active = o
    return o


def merge_and_bevel(o, width=0.012):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=1e-5)
    bpy.ops.mesh.dissolve_limited(angle_limit=math.radians(1))
    bpy.ops.object.mode_set(mode="OBJECT")
    m = o.modifiers.new("bevel", "BEVEL")
    m.width = width
    m.segments = 4
    m.limit_method = "ANGLE"
    o.modifiers.new("wn", "WEIGHTED_NORMAL")
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def build(name, stl_dir, piv):
    accent = ACCENT[name]
    gold = pr.metal("Gold", "#F2C255", rough=0.12)
    if name == "torus":
        bpy.ops.mesh.primitive_torus_add(major_radius=0.62, minor_radius=0.3,
                                         major_segments=160, minor_segments=64,
                                         rotation=(math.radians(70), 0, 0))
        t = bpy.context.active_object
        wb.smooth(t)
        wb.assign(t, pr.dispersive_glass("TorusGlass", absorb=accent, density=1.6))
        objs = [t]
    else:
        o = import_stl(os.path.join(stl_dir, f"{name}.stl"))
        if name == "merkaba":
            merge_and_bevel(o, 0.008)
            wb.assign(o, gold)
        elif name in SOLIDS:
            merge_and_bevel(o, 0.014)
            wb.assign(o, pr.dispersive_glass("Crystal" + name, absorb=accent, density=2.2))
        else:
            wb.smooth(o)
            k = 1.0 if name == "metatron" else 1.35
            o.scale = (k, k, k)
            wb.assign(o, gold)
        o.scale = o.scale * 1.05 if name in SOLIDS else o.scale
        objs = [o]
    wb.parent(objs, piv)
    return accent


def main():
    a = wb.argv()
    stl_dir, out = a[0], a[1]
    names = SOLIDS + LINES + ["torus"]
    if len(a) > 2 and a[2] != "all":
        names = [a[2]]
    frames = int(a[3]) if len(a) > 3 else 36
    size = int(a[4]) if len(a) > 4 else 360
    samples = int(a[5]) if len(a) > 5 else 64
    for name in names:
        pr.setup(samples=samples)
        piv = wb.pivot()
        accent = build(name, stl_dir, piv)
        if name in SOLIDS[:5]:
            pr.backlit_glass()  # clear crystal needs light from behind
        cam = wb.camera_and_lights(dist=4.4, key="#FFFFFF", rim=accent, key_e=200, rim_e=150)
        # slightly from above so the figures read as 3D while spinning
        cam.location = (0, -4.2, 1.3)
        cam.rotation_euler = (math.radians(73), 0, 0)
        wb.render_turntable(piv, os.path.join(out, name), frames=frames, size=size)


if __name__ == "__main__":
    main()
