"""Surfaces for the app as real objects: brass card frame, stone and amethyst
buttons, engraved slate panel. Seen straight from above, lit like the Spirit
still lifes, transparent outside. Flutter stretches them with centerSlice.

WB_SLABS = folder with the slab photos of tools/video/photo_text.py.
usage (visible): blender --factory-startup --python tools/blender/live_queue.py -- \
                     ui_surfaces <name|all> <log> <out_dir> {} [samples]
"""
import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import photoreal as pr  # noqa: E402
import wb_common as wb  # noqa: E402
from spirit_scenes import area  # noqa: E402

# kind: width, height, corner radius in px (3 px = 1 dp)
KINDS = {"frame": (540, 660, 60), "chip": (420, 132, 60), "active": (420, 132, 60), "panel": (1080, 390, 60)}
# world: panel slab, slab of the active button, its brightness (white text must
# stay readable), metal of the rim, roughness, colour of the second light
WORLDS = {
    "energie": ("slate", "amethyst", 0.3, "#A89068", 0.34, "#B79BFF"),
    "materie": ("basalt", "lapis", 0.8, "#8E969E", 0.30, "#A9C6F2"),
    "vorhang": ("velvet", "bronze", 0.55, "#B08D4F", 0.30, "#FFC98A"),
    "ursprung": ("wood", "malachite", 0.6, "#7C7350", 0.42, "#A8E0C4"),
    "neutral": ("leather", "tigereye", 0.8, "#A89068", 0.34, "#FFE2BE"),
}
SCENES = {f"{w}_{k}": None for w in WORLDS for k in KINDS}
PX = 0.01


def slab(w, h, r, depth, bevel, name, hole=0.0):
    """Rounded slab; hole > 0 leaves only a border of that width."""
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "2D"
    cu.fill_mode = "BOTH"
    cu.extrude = depth
    cu.bevel_depth = bevel
    cu.bevel_resolution = 6

    def ring(hw, hh, rad):
        pts = []
        for cx, cy, a0 in ((hw - rad, hh - rad, 0), (rad - hw, hh - rad, 90), (rad - hw, rad - hh, 180),
                           (hw - rad, rad - hh, 270)):
            for i in range(25):
                a = math.radians(a0 + i * 3.75)
                pts.append((cx + rad * math.cos(a), cy + rad * math.sin(a)))
        s = cu.splines.new("POLY")
        s.points.add(len(pts) - 1)
        for p, (x, y) in zip(s.points, pts):
            p.co = (x, y, 0, 1)
        s.use_cyclic_u = True

    e = bevel  # the bevel grows outwards
    ring(w / 2 - e, h / 2 - e, r - e)
    if hole:
        ring(w / 2 - hole + e, h / 2 - hole + e, r - hole + e)
    o = bpy.data.objects.new(name, cu)
    bpy.context.collection.objects.link(o)
    return o


def main():
    out, name, *rest = wb.argv()
    world, part = name.split("_")
    w, h, r = KINDS[part]
    base, gem, gem_value, metal, metal_rough, light = WORLDS[world]
    kind = {"frame": "frame", "active": gem}.get(part, base)
    sc = pr.setup(hdri="brown_photostudio_02.hdr", samples=int(rest[0]) if rest else 256, strength=0.5)
    sc.view_settings.look = "AgX - Medium High Contrast"
    W, H, R = w * PX, h * PX, r * PX
    pad = 2 * PX
    brass = pr.metal("Rim", metal, rough=metal_rough, brushed=False)
    rim = slab(W - pad, H - pad, R, 0.05, 0.028, "Rim", hole=0.075)
    wb.assign(rim, brass)
    if kind != "frame":
        face = slab(W - 0.12, H - 0.12, R - 0.05, 0.02, 0.03, "Face")
        # photographed slab (tools/video/photo_text.py), laid on flat
        m, n, l = wb.new_mat("Stone")
        bs = n["Principled BSDF"]
        tc = n.new("ShaderNodeTexCoord")
        mp = n.new("ShaderNodeMapping")
        im = n.new("ShaderNodeTexImage")
        im.image = bpy.data.images.load(os.path.join(os.environ["WB_SLABS"], f"slab_{kind}.png"))
        im.extension = "MIRROR"
        k = 1 / max(W, H * im.image.size[0] / im.image.size[1])
        mp.inputs["Scale"].default_value = (k, k * im.image.size[0] / im.image.size[1], 1)
        mp.inputs["Location"].default_value = (0.5, 0.5, 0)
        l.new(tc.outputs["Object"], mp.inputs["Vector"])
        l.new(mp.outputs["Vector"], im.inputs["Vector"])
        hs = n.new("ShaderNodeHueSaturation")  # white text must stay readable on it
        hs.inputs["Value"].default_value = gem_value if part == "active" else 1.0
        l.new(im.outputs["Color"], hs.inputs["Color"])
        l.new(hs.outputs["Color"], bs.inputs["Base Color"])
        bs.inputs["Roughness"].default_value = {"velvet": 0.95, "wood": 0.6, "leather": 0.55}.get(kind, 0.15 if part == "active" else 0.45)
        wb.assign(face, m)
    area((-W * 0.5, H * 0.5 + 3, 4), (0, 0, 0), 2.5, 420, "#FFD9B0")
    area((W * 0.5 + 3, -H * 0.5, 3), (0, 0, 0), 2.0, 160, light)
    bpy.ops.object.camera_add(location=(0, 0, 10))
    cam = bpy.context.active_object
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = max(W, H)
    sc.camera = cam
    os.makedirs(out, exist_ok=True)
    wb.render_still(os.path.join(out, f"{name}.png"), w, h)


if __name__ == "__main__":
    main()
