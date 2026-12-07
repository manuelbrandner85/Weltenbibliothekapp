"""B3/F1: turntables of the FreeCAD-exact sacred geometry.

usage: blender -b --python tools/blender/sacred_turntables.py -- <stl_dir> <out_dir> [name|all] [frames] [size] [samples]
Photoreal: the platonic solids are cut crystal glass (dispersion, bevelled
edges, faint element tint), the merkaba is polished gold, Metatron and the
Flower of Life are gold wire sculptures. The torus is a glass ring.
"""
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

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


def pale(h, k=0.55):
    """Accent mixed towards white: tint applied at each glass surface."""
    c = [int(h[i:i + 2], 16) for i in (1, 3, 5)]
    return "#" + "".join(f"{round(x + (255 - x) * k):02X}" for x in c)


def stand_upright(o):
    """Turn the (1,1,1) symmetry axis vertical: tetrahedron on its base,
    merkaba on its spin axis."""
    o.data.transform(Vector((1, 1, 1)).rotation_difference(Vector((0, 0, 1))).to_matrix().to_4x4())


def build(name, stl_dir, piv):
    accent = ACCENT[name]
    gold = pr.metal("Gold", "#F2C255", rough=0.12)
    if name == "torus":
        bpy.ops.mesh.primitive_torus_add(major_radius=0.62, minor_radius=0.3,
                                         major_segments=160, minor_segments=64,
                                         rotation=(math.radians(70), 0, 0))
        bpy.context.active_object.scale = (1.3, 1.3, 1.3)
        t = bpy.context.active_object
        wb.smooth(t)
        wb.assign(t, pr.dispersive_glass("TorusGlass", tint=pale(accent), absorb=accent, density=1.2))
        objs = [t]
    else:
        o = import_stl(os.path.join(stl_dir, f"{name}.stl"))
        if name in ("merkaba", "tetrahedron"):
            stand_upright(o)
        if name == "merkaba":
            merge_and_bevel(o, 0.008)
            wb.assign(o, gold)
        elif name in SOLIDS:
            merge_and_bevel(o, 0.014)
            wb.assign(o, pr.dispersive_glass("Crystal" + name, tint=pale(accent),
                                              absorb=accent, density=1.2))
        else:
            wb.smooth(o)
            k = 1.0 if name == "metatron" else 1.6
            o.scale = (k, k, k)
            wb.assign(o, gold)
        o.scale = o.scale * 1.3 if name in SOLIDS else o.scale
        objs = [o]
    wb.parent(objs, piv)
    if name == "tetrahedron":  # centre the visible height (base sits at -1/3)
        objs[0].data.transform(Matrix.Translation((0, 0, -1 / 3)))
    return accent


def setup_figure(name, stl_dir, samples=None):
    """Complete scene for one figure; returns the pivot to spin."""
    crystal = name in SOLIDS[:5] + ["torus"]
    # glass needs more samples, else the denoiser leaves flickering smears
    pr.setup(samples=samples or (384 if crystal else 48))
    piv = wb.pivot()
    accent = build(name, stl_dir, piv)
    if crystal:
        pr.crystal_light()  # brings its own softboxes, lamps stay off
    cam = wb.camera_and_lights(dist=4.4, key="#FFFFFF", rim=accent,
                               key_e=0 if crystal else 200, rim_e=0 if crystal else 150)
    # slightly from above so the figures read as 3D while spinning
    cam.location = (0, -4.2, 1.3)
    cam.rotation_euler = (math.radians(73), 0, 0)
    return piv


def main():
    a = wb.argv()
    stl_dir, out = a[0], a[1]
    names = SOLIDS + LINES + ["torus"]
    if len(a) > 2 and a[2] != "all":
        names = [a[2]]
    frames = int(a[3]) if len(a) > 3 else 36
    size = int(a[4]) if len(a) > 4 else 360
    samples = int(a[5]) if len(a) > 5 else None
    for name in names:
        piv = setup_figure(name, stl_dir, samples)
        wb.render_turntable(piv, os.path.join(out, name), frames=frames, size=size)


if __name__ == "__main__":
    main()
