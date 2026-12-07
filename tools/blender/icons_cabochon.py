"""Third icon set: photo motifs under a real glass cabochon with a gold rim.
The motif pictures come from motifs.py; set WB_MOTIFS to their folder.
"""
import math
import os

try:
    import bpy
except ImportError:
    bpy = None

import icons as ic
import motifs
from icons import icon

if bpy:
    import photoreal as pr
    import wb_common as wb


def picture_mat(path, glow=0.0):
    m, n, l = wb.new_mat("Motif")
    b = n["Principled BSDF"]
    t = n.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(path, check_existing=True)
    t.interpolation = "Cubic"
    l.new(t.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.5
    if glow:  # AgX darkens prints; a little emission restores the photo
        l.new(t.outputs["Color"], b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = glow
    return m


def cabochon(slug):
    rim = ic.lathe([(0.92, 0.0), (0.92, 0.08), (0.95, 0.13), (0.99, 0.15), (1.03, 0.13),
                    (1.055, 0.07), (1.055, -0.08), (1.02, -0.12), (0.0, -0.12)], "Rim", 160)
    rim.rotation_euler = (math.radians(90), 0, 0)
    wb.assign(rim, pr.metal("Rim", "#F2C255", rough=0.16))
    # domed picture with a clear coat: reads as glass, but stays sharp when
    # the icon is drawn at 30 px (real refraction would blur the motif)
    seg, rings = 160, 24
    verts, uvs, faces = [(0, -0.1, 0)], [(0.5, 0.5)], []
    for r in range(1, rings + 1):
        q = r / rings
        for s in range(seg):
            a = math.tau * s / seg
            x, z = 0.93 * q * math.cos(a), 0.93 * q * math.sin(a)
            verts.append((x, -0.1 * math.sqrt(max(0.0, 1 - (q * 0.98) ** 2)), z))
            uvs.append((0.5 + 0.49 * q * math.cos(a), 0.5 + 0.49 * q * math.sin(a)))
    for s in range(seg):
        faces.append((0, 1 + s, 1 + (s + 1) % seg))
        for r in range(rings - 1):
            a, b = 1 + r * seg, 1 + (r + 1) * seg
            faces.append((a + s, b + s, b + (s + 1) % seg, a + (s + 1) % seg))
    me = bpy.data.meshes.new("Dome")
    me.from_pydata(verts, [], faces)
    uv = me.uv_layers.new()
    for lp in me.loops:
        uv.data[lp.index].uv = uvs[lp.vertex_index]
    o = bpy.data.objects.new("Dome", me)
    bpy.context.collection.objects.link(o)
    wb.smooth(o)
    m = picture_mat(os.path.join(os.environ["WB_MOTIFS"], slug + ".png"), glow=0.75)
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Coat Weight"].default_value = 1.0
    b.inputs["Coat Roughness"].default_value = 0.02
    wb.assign(o, m)
    return (0.0, -1.0, 0.06)


for _slug, (_emojis, _p) in motifs.CABOCHONS.items():
    _keys = ["🐦‍⬛"] if _slug == "raven" else list(_emojis)
    # cab_ prefix: new file names, so apps never show an older cached render
    icon("cab_" + _slug, *_keys)(lambda s=_slug: cabochon(s))
