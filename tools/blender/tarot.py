"""All 78 tarot cards plus the card back as real printed cards.

usage: blender --python tools/blender/live_queue.py -- tarot all <log> <out> {}
WB_MOTIFS holds the pictures from motifs.py. Suit signs on the number cards
are modelled and placed one by one, so the count is always right.
"""
import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import icons as ic  # noqa: E402
import photoreal as pr  # noqa: E402
import wb_common as wb  # noqa: E402
from icons_cabochon import picture_mat  # noqa: E402

CW, CH = 1.8, 2.8  # card proportions used by the app (180 x 280)
SUITS = ["wands", "cups", "swords", "pentacles"]
ROMAN = ["0", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV",
         "XVI", "XVII", "XVIII", "XIX", "XX", "XXI"]
TITLE = ["Der Narr", "Der Magier", "Die Hohepriesterin", "Die Herrscherin", "Der Herrscher", "Der Hierophant",
         "Die Liebenden", "Der Wagen", "Die Kraft", "Der Eremit", "Rad des Schicksals", "Gerechtigkeit",
         "Der Gehängte", "Der Tod", "Die Mäßigung", "Der Teufel", "Der Turm", "Der Stern", "Der Mond",
         "Die Sonne", "Das Gericht", "Die Welt"]
SUIT_DE = {"wands": "Stäbe", "cups": "Kelche", "swords": "Schwerter", "pentacles": "Münzen"}
RANK_DE = {1: "Ass", 11: "Bube", 12: "Ritter", 13: "Königin", 14: "König"}
FIELD = {"wands": "#4A1710", "cups": "#0E2A4D", "swords": "#272E3A", "pentacles": "#123A27"}
# classic pip layouts for cups and coins: (column -1..1, row -1..1)
PIPS = {2: [(0, .5), (0, -.5)], 3: [(0, .66), (0, 0), (0, -.66)],
        4: [(x, y) for x in (-.5, .5) for y in (.5, -.5)]}
PIPS[5] = PIPS[4] + [(0, 0)]
PIPS[6] = [(x, y) for x in (-.5, .5) for y in (.64, 0, -.64)]
PIPS[7] = PIPS[6] + [(0, .32)]
PIPS[8] = PIPS[6] + [(0, .32), (0, -.32)]
PIPS[9] = [(x, y) for x in (-.5, .5) for y in (.75, .25, -.25, -.75)] + [(0, 0)]
PIPS[10] = [(x, y) for x in (-.5, .5) for y in (.75, .25, -.25, -.75)] + [(0, .5), (0, -.5)]
PIP_SIZE = {2: .86, 3: .6, 4: .64, 5: .58, 6: .58, 7: .54, 8: .5, 9: .46, 10: .44}


def upright_rows(num):
    """Swords and staffs stand side by side: one row up to 3, then two.
    Returns (x, z, height) per sign."""
    rows = [num] if num <= 3 else [num - num // 2, num // 2]
    out = []
    for r, k in enumerate(rows):
        h = 1.75 if len(rows) == 1 else 0.94
        z = 0.0 if len(rows) == 1 else (0.51 if r == 0 else -0.51)
        step = min(0.42, 1.3 / k)
        out += [((i - (k - 1) / 2) * step, z, h) for i in range(k)]
    return out


def NAMES():
    return ["back"] + [f"major_{i}" for i in range(22)] + [f"{s}_{n}" for s in SUITS for n in range(1, 15)]


def slab(w, h, y, thick, r, mat, name="Slab"):
    """Rounded rectangle plate in the XZ plane, front face at [y]."""
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "2D"
    cu.fill_mode = "BOTH"
    cu.extrude = thick / 2
    cu.bevel_depth = min(0.006, thick / 4)
    sp = cu.splines.new("POLY")
    pts = []
    for cx, cz, a0 in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
        for k in range(13):
            a = math.radians(a0 + k * 7.5)
            pts.append((cx * (w / 2 - r) + r * math.cos(a), cz * (h / 2 - r) + r * math.sin(a)))
    sp.points.add(len(pts) - 1)
    for p, (x, z) in zip(sp.points, pts):
        p.co = (x, z, 0, 1)
    sp.use_cyclic_u = True
    o = bpy.data.objects.new(name, cu)
    bpy.context.collection.objects.link(o)
    o.rotation_euler = (math.radians(90), 0, 0)
    o.location = (0, y + thick / 2, 0)
    wb.assign(o, mat)
    return o


def frame_line(w, h, y, t, r, mat):
    """Thin raised foil line."""
    o = slab(w, h, y, 0.004, r, mat, "Line")
    o.data.fill_mode = "FULL" if o.data.dimensions == "3D" else "NONE"
    o.data.extrude = 0
    o.data.bevel_depth = t
    return o


def picture(path, w, h, z, y):
    bpy.ops.mesh.primitive_plane_add(size=1, location=(0, y, z), rotation=(math.radians(90), 0, 0))
    o = ic.obj()
    o.scale = (w, h, 1)
    wb.assign(o, picture_mat(path, glow=0.55))
    # crop the picture (832 x 1152) to the window without stretching
    uv = o.data.uv_layers[0].data
    pw, win = 832 / 1152, w / h
    for d in uv:
        if win < pw:
            d.uv[0] = 0.5 + (d.uv[0] - 0.5) * win / pw
        else:
            d.uv[1] = 0.5 + (d.uv[1] - 0.5) * pw / win
    return o


def label(text, z, size, mat, y, max_w=1.45):
    t = ic.text3d(text, size, 0.003, 0.0015, font=ic.font("timesbd.ttf", "DejaVuSerif-Bold.ttf"))
    bpy.context.view_layer.update()
    k = min(1.0, max_w / max(t.dimensions.x, 0.01))
    t.scale = (k, k, 1)
    t.location = (0, y, z)
    wb.assign(t, mat)


def smooth_profile(p, n=6):
    """Catmull-Rom through the lathe points, so turned metal has no edges."""
    out = []
    for i in range(len(p) - 1):
        a, b, c, d = p[max(i - 1, 0)], p[i], p[i + 1], p[min(i + 2, len(p) - 1)]
        for k in range(n):
            t = k / n
            out.append(tuple(0.5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t * t
                                    + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t ** 3) for j in (0, 1)))
    return [(max(0.0, r), z) for r, z in out + [p[-1]]]


def leaf_mesh():
    """Pointed leaf, folded along the midrib."""
    n, vs, fs = 12, [], []
    for i in range(n + 1):
        t = i / n
        w = 0.34 * math.sin(math.pi * t ** 0.75) * (1 - 0.25 * t)
        vs += [(-w, -0.09 * (w > 0), t), (0, 0.0, t), (w, -0.09 * (w > 0), t)]
    for i in range(n):
        k = i * 3
        fs += [(k, k + 1, k + 4, k + 3), (k + 1, k + 2, k + 5, k + 4)]
    me = bpy.data.meshes.new("Leaf")
    me.from_pydata(vs, [], fs)
    o = bpy.data.objects.new("Leaf", me)
    bpy.context.collection.objects.link(o)
    return o


def sign(suit, x, z, s, flip=False):
    """One modelled suit sign, about 1 unit high, scaled by [s]."""
    objs = []
    if suit == "pentacles":
        gold = pr.metal("Coin", "#F2C255", rough=0.22)
        c = ic.lathe([(0.0, 0.03), (0.38, 0.03), (0.4, 0.06), (0.45, 0.06), (0.47, 0.03), (0.47, 0.0)], "Coin", 96)
        c.rotation_euler = (math.radians(90), 0, 0)
        wb.assign(c, gold)
        st = ic.star_mesh(5, 0.34, 0.13, 0.07)
        st.location = (0, -0.03, 0)
        wb.assign(st, pr.metal("Star", "#FFE09A", rough=0.3))
        objs = [c, st]
    elif suit == "cups":
        c = ic.lathe(smooth_profile([(0.0, -0.5), (0.25, -0.49), (0.24, -0.45), (0.09, -0.39), (0.045, -0.28),
                                     (0.1, -0.2), (0.045, -0.13), (0.13, -0.08), (0.27, 0.04), (0.32, 0.22),
                                     (0.335, 0.46), (0.36, 0.5), (0.31, 0.49)]), "Cup", 128)
        c.scale = (1, 0.35, 1)
        wb.assign(c, pr.metal("CupGold", "#F2C255", rough=0.2))
        objs = [c]
    elif suit == "swords":
        steel = pr.metal("Steel", "#DDE3EC", rough=0.24, brushed=False)
        gold = pr.metal("Hilt", "#E2B04A", rough=0.25, brushed=False)
        w, top, foot = 0.042, 0.5, -0.26
        # diamond section blade with a slight taper
        vs = [(0, 0, top), (w * 0.7, 0, top - 0.09), (w, 0, foot), (-w, 0, foot), (-w * 0.7, 0, top - 0.09),
              (0, -0.022, top - 0.09), (0, -0.026, foot)]
        me = bpy.data.meshes.new("Blade")
        me.from_pydata(vs, [], [(0, 5, 1), (0, 4, 5), (1, 5, 6, 2), (4, 3, 6, 5)])
        me.update()
        b = bpy.data.objects.new("Blade", me)
        bpy.context.collection.objects.link(b)
        wb.assign(b, steel)
        objs = [b]
        guard = ic.tube_along([(-0.11, 0, foot + 0.02), (-0.05, 0, foot), (0.05, 0, foot), (0.11, 0, foot + 0.02)],
                              0.018, "Guard")
        wb.assign(guard, gold)
        grip = ic.lathe(smooth_profile([(0.014, foot), (0.024, foot - 0.06), (0.018, foot - 0.16),
                                        (0.016, foot - 0.18)]), "Grip", 32)
        wb.assign(grip, wb.principled("Leather", "#3A1D12", rough=0.5))
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.034, location=(0, 0, foot - 0.2))
        pommel = ic.obj()
        wb.smooth(pommel)
        wb.assign(pommel, gold)
        objs += [guard, grip, pommel]
    else:
        wood, n, l = wb.new_mat("Wood")
        bs = n["Principled BSDF"]
        bs.inputs["Roughness"].default_value = 0.6
        tc, mp = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeMapping")
        mp.inputs["Scale"].default_value = (26, 26, 3)  # grain runs along the staff
        no, rp, bu = n.new("ShaderNodeTexNoise"), n.new("ShaderNodeValToRGB"), n.new("ShaderNodeBump")
        no.inputs["Detail"].default_value = 8
        rp.color_ramp.elements[0].position, rp.color_ramp.elements[0].color = 0.3, wb.hex_rgb("#4A2A14")
        rp.color_ramp.elements[1].position, rp.color_ramp.elements[1].color = 0.75, wb.hex_rgb("#B98650")
        bu.inputs["Strength"].default_value = 0.5
        l.new(tc.outputs["Object"], mp.inputs["Vector"])
        l.new(mp.outputs["Vector"], no.inputs["Vector"])
        l.new(no.outputs["Fac"], rp.inputs["Fac"])
        l.new(rp.outputs["Color"], bs.inputs["Base Color"])
        l.new(no.outputs["Fac"], bu.inputs["Height"])
        l.new(bu.outputs["Normal"], bs.inputs["Normal"])
        o = ic.lathe(smooth_profile([(0.0, -0.5), (0.026, -0.495), (0.028, -0.3), (0.038, -0.22), (0.029, -0.15),
                                     (0.03, 0.08), (0.041, 0.15), (0.031, 0.22), (0.034, 0.42), (0.046, 0.47),
                                     (0.03, 0.5), (0.0, 0.5)]), "Staff", 48)
        wb.assign(o, wood)
        objs = [o]
        leaf = wb.principled("Leaf", "#4F8F3A", rough=0.42)
        for lz, side, a, size in ((0.4, 1, 38, 0.1), (0.3, -1, 46, 0.1), (0.12, 1, 52, 0.09), (-0.18, -1, 50, 0.075)):
            lf = leaf_mesh()
            lf.scale = (size, size, size)
            lf.location = (side * 0.025, -0.03, lz)
            lf.rotation_euler = (0, math.radians(a) * side, 0)
            wb.smooth(lf)
            wb.assign(lf, leaf)
            objs.append(lf)
    piv = wb.pivot()
    wb.parent(objs, piv)
    piv.scale = (s, s, s)
    piv.location = (x, -0.06, z)
    piv.rotation_euler = (0, math.pi if flip else 0, 0)


def card(name):
    paper = pr.polished_stone("Paper", [(0.3, "#F0DDB4"), (0.7, "#FBEBC8")], scale=9, rough=0.7)
    foil = pr.metal("Foil", "#D9A441", rough=0.28)
    ink = wb.principled("Ink", "#2B1A12", rough=0.6)
    if name == "back":
        slab(CW, CH, 0, 0.03, 0.12, pr.polished_stone("Back", [(0.2, "#170A38"), (0.6, "#2A1260"), (0.9, "#1C0C46")],
                                                      scale=2.5, rough=0.35))
        frame_line(1.6, 2.6, -0.006, 0.012, 0.08, foil)
        frame_line(1.48, 2.48, -0.006, 0.005, 0.05, foil)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.2, segments=64, ring_count=32, location=(0, 0.0, 0))
        wb.smooth(ic.obj())
        ic.obj().scale = (1, 0.25, 1)
        wb.assign(ic.obj(), foil)
        for i in range(24):
            a, r1 = i * math.tau / 24, 0.62 if i % 2 == 0 else 0.46
            o = ic.tube_along([(0.27 * math.cos(a), -0.004, 0.27 * math.sin(a)),
                               (r1 * math.cos(a), -0.004, r1 * math.sin(a))], 0.011, "Ray", resolution=2)
            o.data.splines[0].order_u = 2
            wb.assign(o, foil)
        for sx in (-1, 1):
            for sz in (-1, 1):
                st = ic.star_mesh(8, 0.14, 0.045, 0.02)
                st.location = (sx * 0.5, -0.004, sz * 0.97)
                wb.assign(st, foil)
        return
    suit, num = name.split("_")
    num = int(num)
    slab(CW, CH, 0, 0.03, 0.12, paper)
    if suit == "major":
        top, bottom = ROMAN[num], TITLE[num]
    else:
        top, bottom = RANK_DE.get(num) or ROMAN[num], SUIT_DE[suit]
    w, h = 1.5, 2.1
    label(top, 1.215, 0.2, ink, -0.008)
    label(bottom, -1.215, 0.17, ink, -0.008)
    if num in PIPS and suit != "major":
        slab(w, h, -0.012, 0.006, 0.03, pr.polished_stone(
            "Field", [(0.2, FIELD[suit]), (0.8, FIELD[suit])], scale=3, rough=0.6))
        if suit in ("wands", "swords"):
            for x, z, k in upright_rows(num):
                sign(suit, x, z, k)
        else:
            for x, z in PIPS[num]:
                sign(suit, x * 0.84, z * h * 0.5, PIP_SIZE[num])
    else:
        picture(os.path.join(os.environ["WB_MOTIFS"], name + ".png"), w, h, 0, -0.012)
    frame_line(w, h, -0.014, 0.012, 0.02, foil)


def main():
    out, name = wb.argv()[:2]
    samples = int(wb.argv()[2]) if len(wb.argv()) > 2 else 96
    pr.setup(samples=samples)
    card(name)
    bpy.ops.object.light_add(type="AREA", location=(-2.2, -3.0, 3.0), rotation=(math.radians(48), 0, math.radians(-36)))
    ic.obj().data.energy = 190
    ic.obj().data.size = 2.5
    bpy.ops.object.camera_add(location=(0, -8, 0), rotation=(math.radians(90), 0, 0))
    cam = ic.obj()
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = CH + 0.02
    bpy.context.scene.camera = cam
    wb.render_still(os.path.join(out, name + ".png"), 360, 560)


if __name__ == "__main__":
    main()
