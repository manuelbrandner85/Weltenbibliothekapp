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
from mathutils import Vector

sys.path.insert(0, os.path.dirname(__file__))
import photoreal as pr  # noqa: E402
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
    """Druse: one main point, a ring of leaning points and small ones at the
    rim, all growing out of a rough matrix rock."""
    objs = []
    random.seed(7)
    # radius, height, tip, distance from the centre, lean angle, direction
    specs = [(0.25, 0.95, 0.34, 0.0, 0.06, 0.4)]
    for i in range(7):
        specs.append((random.uniform(0.12, 0.18), random.uniform(0.5, 0.8), 0.19,
                      0.3, random.uniform(0.3, 0.48), i * math.tau / 7 + random.uniform(-0.2, 0.2)))
    for i in range(11):
        specs.append((random.uniform(0.06, 0.1), random.uniform(0.2, 0.36), 0.1,
                      0.5, random.uniform(0.6, 0.85), i * math.tau / 11 + random.uniform(-0.2, 0.2)))
    for r, h, t, dist, lean, d in specs:
        axis = Vector((math.sin(lean) * math.cos(d), math.sin(lean) * math.sin(d), math.cos(lean)))
        foot = Vector((dist * math.cos(d), dist * math.sin(d), -0.5))
        o = quartz(r, h, t, loc=foot + axis * (h / 2 - 0.05))
        o.rotation_euler = axis.to_track_quat("Z", "Y").to_euler()
        bev = o.modifiers.new("bevel", "BEVEL")
        bev.width = 0.006
        bev.segments = 2
        wb.assign(o, mat)
        objs.append(o)
    base = pebble(3, scale=(0.92, 0.88, 0.36))
    base.location = (0, 0, -0.66)
    rough = bpy.data.textures.new("rock", "MUSGRAVE" if bpy.app.version < (4, 0) else "CLOUDS")
    rough.noise_scale = 0.16
    d = base.modifiers.new("rough", "DISPLACE")
    d.texture = rough
    d.strength = 0.1
    wb.assign(base, pr.polished_stone(
        "Matrix", [(0.25, "#3B3138"), (0.5, "#7A6A70"), (0.75, "#A79A98")], scale=5.0, rough=0.85))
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
    """Photoreal: real gem optics (dispersive glass with absorption) for the
    transparent minerals, textured polished stone for the opaque ones."""
    ps = pr.polished_stone
    dg = pr.dispersive_glass
    return {
        "amethyst": (lambda: cluster(dg("Am", tint="#F5EDFF", absorb="#C77DFF", density=4.0)), True),
        "rosenquarz": (lambda: stone(ps("Rq", [(0.0, "#F4B6CC"), (0.6, "#F9D3E0"), (1.0, "#EE9AB8")],
                                        rough=0.12, subsurface=0.6, ss_color="#FFB3CC"), 2), False),
        "bergkristall": (lambda: point(dg("Bk", tint="#FAFDFF", absorb="#DDEBFF", density=0.2)), True),
        "citrin": (lambda: point(dg("Ci", tint="#FFFBEA", absorb="#FFC83D", density=2.2)), True),
        "labradorit": (lambda: stone(ps("La", [(0.0, "#1F2937"), (0.45, "#374151"), (0.55, "#2563EB"),
                                               (0.65, "#22D3EE"), (0.75, "#374151"), (1.0, "#111827")],
                                        scale=2.2, rough=0.1, metallic=0.35), 3), False),
        "obsidian": (lambda: stone(ps("Ob", [(0.0, "#030304"), (1.0, "#15151A")], rough=0.03), 4,
                                   (1.0, 0.7, 0.5)), False),
        "malachit": (lambda: stone(ps("Ma", [(0.0, "#064E3B"), (0.3, "#10B981"), (0.5, "#065F46"),
                                             (0.7, "#34D399"), (1.0, "#022C22")],
                                      kind="wave", scale=1.3, rough=0.1), 5), False),
        "lapis_lazuli": (lambda: stone(ps("Lp", [(0.0, "#1E3A8A"), (0.6, "#1D4ED8"), (1.0, "#172554")],
                                          rough=0.2, flake="#E9C46A"), 6), False),
        "tuerkis": (lambda: stone(ps("Tu", [(0.0, "#3F3F2E"), (0.06, "#14B8A6"), (1.0, "#5EEAD4")],
                                     kind="voronoi", scale=5, rough=0.35), 7), False),
        "haematit": (lambda: stone(pr.metal("Ha", "#5B6270", rough=0.1, brushed=False), 8,
                                   (0.9, 0.9, 0.55)), False),
        "fluorit": (lambda: octa(dg("Fl", tint="#F3FFFB", absorb="#8B5CF6", density=2.5)), True),
        "tigerauge": (lambda: stone(ps("Ti", [(0.0, "#78350F"), (0.4, "#D97706"), (0.5, "#FCD34D"),
                                              (0.6, "#B45309"), (1.0, "#451A03")],
                                       kind="wave", scale=1.2, rough=0.08, metallic=0.45), 9), False),
        "selenit": (lambda: blade(ps("Se", [(0.0, "#E5E7EB"), (1.0, "#FFFFFF")], kind="wave", scale=8,
                                     rough=0.3, subsurface=0.8, ss_color="#FFFFFF")), False),
        "karneol": (lambda: stone(ps("Ka", [(0.0, "#9A3412"), (0.5, "#EA580C"), (1.0, "#FDBA74")],
                                     rough=0.08, subsurface=0.5, ss_color="#FF7A3D"), 10), False),
        "mondstein": (lambda: stone(dg("Mo", tint="#F1F5FF", absorb="#93C5FD", density=0.8, rough=0.12),
                                    11), True),
        "rhodonit": (lambda: stone(ps("Rh", [(0.0, "#111111"), (0.05, "#BE185D"), (1.0, "#F472B6")],
                                      kind="voronoi", scale=3, rough=0.2), 12), False),
        "aventurin": (lambda: stone(ps("Av", [(0.0, "#14532D"), (1.0, "#22C55E")], rough=0.15,
                                       flake="#BBF7D0"), 13), False),
        "amazonit": (lambda: stone(ps("Az", [(0.0, "#0F766E"), (0.45, "#2DD4BF"), (0.7, "#99F6E4"),
                                             (1.0, "#F0FDFA")], scale=4, rough=0.2), 14), False),
        "azurit": (lambda: stone(ps("Au", [(0.0, "#172554"), (0.5, "#1D4ED8"), (1.0, "#60A5FA")],
                                    kind="voronoi", scale=6, rough=0.15), 15), False),
        "moldavit": (lambda: stone(dg("Md", tint="#F4FFE6", absorb="#4D7C0F", density=3.5, rough=0.05), 16,
                                   (1.1, 0.55, 0.45)), True),
    }


def main():
    a = wb.argv()
    out = a[0]
    allm = minerals()
    names = list(allm) if len(a) < 2 or a[1] == "all" else a[1].split(",")
    frames = int(a[2]) if len(a) > 2 else 24
    size = int(a[3]) if len(a) > 3 else 192
    samples = int(a[4]) if len(a) > 4 else 48
    for name in names:
        pr.setup(samples=samples)
        piv = wb.pivot()
        build, glassy = allm[name]
        objs = build()
        wb.parent(objs, piv)
        if name == "amethyst":
            # tip at 0.72, rock at -0.9: centred in the tilted camera view
            piv.location = (0, 0, 0.1)
            piv.scale = (0.85, 0.85, 0.85)
            pr.crystal_light(hdri=0.35)
        elif glassy:
            pr.backlit_glass()
        bpy.ops.object.camera_add(location=(0, -3.0, 0.8), rotation=(math.radians(75), 0, 0))
        cam = bpy.context.active_object
        cam.data.lens = 50
        bpy.context.scene.camera = cam
        wb.render_turntable(piv, os.path.join(out, name), frames=frames, size=size)


if __name__ == "__main__":
    main()
