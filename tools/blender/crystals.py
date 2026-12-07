"""B3: one turntable per mineral of the crystal library.

usage: blender -b --python tools/blender/crystals.py -- <out_dir> [slug|all] [frames] [size]
Each mineral gets a habit (point, cluster, octahedron, blade, tumbled stone)
and a procedural material close to the real stone.
"""
import math
import os
import random
import sys

import bpy

sys.path.insert(0, os.path.dirname(__file__))
import wb_common as wb  # noqa: E402
from world_orbs import quartz  # noqa: E402


def pebble(seed, scale=(1.0, 0.8, 0.62)):
    """Tumbled stone: displaced, smoothed ico sphere."""
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=5, radius=0.8)
    o = bpy.context.active_object
    o.scale = scale
    tex = bpy.data.textures.new(f"peb{seed}", "CLOUDS")
    tex.noise_scale = 0.9
    d = o.modifiers.new("disp", "DISPLACE")
    d.texture = tex
    d.strength = 0.12
    random.seed(seed)
    o.rotation_euler = (random.uniform(-0.4, 0.4), random.uniform(-0.4, 0.4), 0)
    wb.smooth(o)
    return o


def layered(name, colors, scale=3.0, rough=0.25, metallic=0.0, kind="noise",
            coat=1.0, sparkle=None, emission=None, strength=0.0, transmission=0.0):
    """Stone material: texture -> multi-stop ramp; optional glitter."""
    m, n, l = wb.new_mat(name)
    b = n["Principled BSDF"]
    tc = n.new("ShaderNodeTexCoord")
    if kind == "wave":
        tex = n.new("ShaderNodeTexWave")
        tex.inputs["Scale"].default_value = scale
        tex.inputs["Distortion"].default_value = 6
        tex.inputs["Detail"].default_value = 4
        fac = tex.outputs["Fac"]
    elif kind == "voronoi":
        tex = n.new("ShaderNodeTexVoronoi")
        tex.inputs["Scale"].default_value = scale
        fac = tex.outputs["Distance"]
    else:
        tex = n.new("ShaderNodeTexNoise")
        tex.inputs["Scale"].default_value = scale
        tex.inputs["Detail"].default_value = 10
        fac = tex.outputs["Fac"]
    l.new(tc.outputs["Object"], tex.inputs["Vector"])
    ramp = n.new("ShaderNodeValToRGB")
    els = ramp.color_ramp.elements
    els[0].position, els[0].color = colors[0][0], wb.hex_rgb(colors[0][1])
    els[1].position, els[1].color = colors[-1][0], wb.hex_rgb(colors[-1][1])
    for pos, c in colors[1:-1]:
        els.new(pos).color = wb.hex_rgb(c)
    l.new(fac, ramp.inputs["Fac"])
    l.new(ramp.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metallic
    b.inputs["Coat Weight"].default_value = coat
    b.inputs["Transmission Weight"].default_value = transmission
    if emission:
        b.inputs["Emission Color"].default_value = wb.hex_rgb(emission)
        b.inputs["Emission Strength"].default_value = strength
    if sparkle:
        vo = n.new("ShaderNodeTexVoronoi")
        vo.inputs["Scale"].default_value = 60
        l.new(tc.outputs["Object"], vo.inputs["Vector"])
        th = n.new("ShaderNodeMath")
        th.operation = "LESS_THAN"
        th.inputs[1].default_value = 0.08
        l.new(vo.outputs["Distance"], th.inputs[0])
        mix = n.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.inputs["B"].default_value = wb.hex_rgb(sparkle)
        l.new(th.outputs[0], mix.inputs["Factor"])
        l.new(ramp.outputs["Color"], mix.inputs["A"])
        l.new(mix.outputs["Result"], b.inputs["Base Color"])
        l.new(th.outputs[0], b.inputs["Metallic"])
    return m


def gem(name, color, emission, rough=0.05, strength=0.5):
    m = wb.principled(name, color, metallic=0.3, rough=rough, emission=emission,
                      strength=strength, coat=1.0)
    n, l = m.node_tree.nodes, m.node_tree.links
    lw = n.new("ShaderNodeLayerWeight")
    lw.inputs["Blend"].default_value = 0.5
    mul = n.new("ShaderNodeMath")
    mul.operation = "MULTIPLY"
    mul.inputs[1].default_value = strength * 2
    l.new(lw.outputs["Facing"], mul.inputs[0])
    l.new(mul.outputs[0], n["Principled BSDF"].inputs["Emission Strength"])
    return m


def point(mat):
    o = quartz(0.32, 1.1, 0.42, rot=(0.25, 0.15, 0))
    wb.assign(o, mat)
    return [o]


def cluster(mat):
    objs = []
    random.seed(7)
    specs = [(0.3, 1.0, 0.38, (0, 0, -0.1), (0.05, 0.05, 0))]
    for i in range(6):
        a = i * math.pi / 3 + random.uniform(-0.2, 0.2)
        specs.append((random.uniform(0.14, 0.22), random.uniform(0.45, 0.75), 0.22,
                      (0.3 * math.cos(a), 0.3 * math.sin(a), -0.35),
                      (0.55 * math.sin(a), -0.55 * math.cos(a), 0)))
    for r, h, t, loc, rot in specs:
        o = quartz(r, h, t, loc=loc, rot=(rot[1], rot[0], 0))
        wb.assign(o, mat)
        objs.append(o)
    # matrix rock the points grow from
    base = pebble(3, scale=(0.75, 0.75, 0.3))
    base.location = (0, 0, -0.62)
    wb.assign(base, layered("Matrix", [(0.0, "#2A2530"), (1.0, "#4A4250")], rough=0.8, coat=0))
    objs.append(base)
    return objs


def octa(mat):
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.active_object
    # octahedron = dual of the cube: use an ico of subdivision 0? -> build directly
    bpy.data.objects.remove(o)
    verts = [(0.8, 0, 0), (-0.8, 0, 0), (0, 0.8, 0), (0, -0.8, 0), (0, 0, 0.95), (0, 0, -0.95)]
    faces = [(0, 2, 4), (2, 1, 4), (1, 3, 4), (3, 0, 4), (2, 0, 5), (1, 2, 5), (3, 1, 5), (0, 3, 5)]
    me = bpy.data.meshes.new("Octa")
    me.from_pydata(verts, [], faces)
    o = bpy.data.objects.new("Octa", me)
    bpy.context.collection.objects.link(o)
    bev = o.modifiers.new("bevel", "BEVEL")
    bev.width = 0.02
    bev.segments = 2
    o.rotation_euler = (0.3, 0.2, 0)
    wb.assign(o, mat)
    return [o]


def blade(mat):
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.active_object
    o.scale = (0.32, 0.18, 1.55)
    o.rotation_euler = (0.15, 0.35, 0)
    bev = o.modifiers.new("bevel", "BEVEL")
    bev.width = 0.03
    bev.segments = 3
    wb.assign(o, mat)
    return [o]


def stone(mat, seed=1, scale=(1.0, 0.8, 0.62)):
    o = pebble(seed, scale)
    wb.assign(o, mat)
    return [o]


def minerals():
    return {
        "amethyst": (lambda: cluster(gem("Am", "#6D28D9", "#A855F7")), "#C084FC"),
        "rosenquarz": (lambda: stone(layered("Rq", [(0.0, "#F9A8D4"), (0.6, "#FBCFE8"), (1.0, "#F472B6")],
                                             rough=0.18, transmission=0.3), 2), "#F9A8D4"),
        "bergkristall": (lambda: point(gem("Bk", "#C7D7EE", "#E0F2FE", rough=0.03, strength=0.35)),
                         "#E0F2FE"),
        "citrin": (lambda: point(gem("Ci", "#F59E0B", "#FCD34D", strength=0.4)), "#FCD34D"),
        "labradorit": (lambda: stone(layered("La", [(0.0, "#1F2937"), (0.45, "#374151"), (0.55, "#2563EB"),
                                                    (0.65, "#22D3EE"), (0.75, "#374151"), (1.0, "#111827")],
                                             scale=2.2, rough=0.15, metallic=0.4), 3), "#60A5FA"),
        "obsidian": (lambda: stone(layered("Ob", [(0.0, "#050505"), (1.0, "#1C1C22")], rough=0.04), 4,
                                   (1.0, 0.7, 0.5)), "#9CA3AF"),
        "malachit": (lambda: stone(layered("Ma", [(0.0, "#064E3B"), (0.3, "#10B981"), (0.5, "#065F46"),
                                                  (0.7, "#34D399"), (1.0, "#022C22")],
                                           kind="wave", scale=1.3, rough=0.2), 5), "#34D399"),
        "lapis_lazuli": (lambda: stone(layered("Lp", [(0.0, "#1E3A8A"), (0.6, "#1D4ED8"), (1.0, "#172554")],
                                               rough=0.3, sparkle="#FBBF24"), 6), "#3B82F6"),
        "tuerkis": (lambda: stone(layered("Tu", [(0.0, "#3F3F2E"), (0.06, "#14B8A6"), (1.0, "#5EEAD4")],
                                          kind="voronoi", scale=5, rough=0.45), 7), "#2DD4BF"),
        "haematit": (lambda: stone(wb.principled("Ha", "#4B5563", metallic=1.0, rough=0.12), 8,
                                   (0.9, 0.9, 0.55)), "#CBD5E1"),
        "fluorit": (lambda: octa(gem("Fl", "#7C3AED", "#2DD4BF", strength=0.4)), "#A78BFA"),
        "tigerauge": (lambda: stone(layered("Ti", [(0.0, "#78350F"), (0.4, "#D97706"), (0.5, "#FCD34D"),
                                                   (0.6, "#B45309"), (1.0, "#451A03")],
                                            kind="wave", scale=1.2, rough=0.1, metallic=0.5), 9), "#F59E0B"),
        "selenit": (lambda: blade(wb.principled("Se", "#F8FAFC", rough=0.35, transmission=0.6,
                                                emission="#E2E8F0", strength=0.3)), "#F1F5F9"),
        "karneol": (lambda: stone(layered("Ka", [(0.0, "#9A3412"), (0.5, "#EA580C"), (1.0, "#FDBA74")],
                                          rough=0.12, transmission=0.35), 10), "#FB923C"),
        "mondstein": (lambda: stone(wb.principled("Mo", "#E2E8F0", rough=0.15, transmission=0.4,
                                                  emission="#93C5FD", strength=0.6, coat=1.0), 11), "#BFDBFE"),
        "rhodonit": (lambda: stone(layered("Rh", [(0.0, "#111111"), (0.05, "#BE185D"), (1.0, "#F472B6")],
                                           kind="voronoi", scale=3, rough=0.3), 12), "#F472B6"),
        "aventurin": (lambda: stone(layered("Av", [(0.0, "#14532D"), (1.0, "#22C55E")], rough=0.25,
                                            sparkle="#BBF7D0"), 13), "#4ADE80"),
        "amazonit": (lambda: stone(layered("Az", [(0.0, "#0F766E"), (0.45, "#2DD4BF"), (0.7, "#99F6E4"),
                                                  (1.0, "#F0FDFA")], scale=4, rough=0.3), 14), "#5EEAD4"),
        "azurit": (lambda: stone(layered("Au", [(0.0, "#172554"), (0.5, "#1D4ED8"), (1.0, "#60A5FA")],
                                         kind="voronoi", scale=6, rough=0.2), 15), "#60A5FA"),
        "moldavit": (lambda: stone(gem("Md", "#4D7C0F", "#A3E635", rough=0.08, strength=0.35), 16,
                                   (1.1, 0.55, 0.45)), "#A3E635"),
    }


def main():
    a = wb.argv()
    out = a[0]
    allm = minerals()
    names = list(allm) if len(a) < 2 or a[1] == "all" else [a[1]]
    frames = int(a[2]) if len(a) > 2 else 24
    size = int(a[3]) if len(a) > 3 else 192
    for name in names:
        wb.reset_scene()
        piv = wb.pivot()
        build, rim = allm[name]
        objs = build()
        wb.parent(objs, piv)
        cam = wb.camera_and_lights(dist=4.0, rim=rim)
        cam.location = (0, -3.0, 0.8)
        cam.rotation_euler = (math.radians(75), 0, 0)
        # brighter ambient so metallic / glossy stones have something to reflect
        bg = bpy.context.scene.world.node_tree.nodes["Background"]
        bg.inputs[0].default_value = (0.09, 0.08, 0.13, 1)
        bg.inputs[1].default_value = 1.6
        wb.render_turntable(piv, os.path.join(out, name), frames=frames, size=size)


if __name__ == "__main__":
    main()
