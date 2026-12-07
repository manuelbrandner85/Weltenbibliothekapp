"""B1: the four world orbs for the portal, photoreal (Materie, Energie,
Vorhang, Ursprung).

usage: blender -b --python tools/blender/world_orbs.py -- <out_dir> [world|all] [frames] [size] [samples]
Needs tools/blender/fetch_assets.sh (Earth maps, HDRIs). Writes turntable
frames to <out_dir>/<world>/f000.png ...
"""
import math
import os
import random
import sys

import bpy

sys.path.insert(0, os.path.dirname(__file__))
import photoreal as pr  # noqa: E402
import wb_common as wb  # noqa: E402

SUN = (-0.75, -0.55, 0.35)


def quartz(radius, height, tip, loc=(0, 0, 0), rot=(0, 0, 0)):
    """Hexagonal quartz point: prism with pyramidal terminations."""
    h = height / 2
    verts = [(0, 0, h + tip), (0, 0, -h - tip)]
    for z in (h, -h):
        for i in range(6):
            a = math.pi / 3 * i
            verts.append((radius * math.cos(a), radius * math.sin(a), z))
    faces = []
    for i in range(6):
        j = (i + 1) % 6
        faces.append((0, 2 + i, 2 + j))            # top pyramid
        faces.append((1, 8 + j, 8 + i))            # bottom pyramid
        faces.append((2 + i, 8 + i, 8 + j, 2 + j))  # prism side
    me = bpy.data.meshes.new("Quartz")
    me.from_pydata(verts, [], faces)
    me.update()
    o = bpy.data.objects.new("Quartz", me)
    bpy.context.collection.objects.link(o)
    o.location = loc
    o.rotation_euler = rot
    return o


def bevel(o, width=0.012, seg=3):
    m = o.modifiers.new("bevel", "BEVEL")
    m.width = width
    m.segments = seg
    m.limit_method = "ANGLE"
    return o


def build_materie(piv):
    objs = pr.earth(1.0, sun_dir=SUN)
    pr.sun(SUN, energy=4.5)
    wb.parent(objs, piv)
    piv.rotation_euler[1] = math.radians(-12)  # slight axial tilt
    return "studio_small_09.hdr", 0.05


def amethyst_cluster(scale=1.0):
    """Amethyst druse: dispersive purple quartz points on a rough matrix."""
    gem = pr.dispersive_glass("Amethyst", tint="#F5EDFF", ior=1.544, absorb="#C77DFF",
                              density=4.0)
    objs = []
    random.seed(11)
    specs = [(0.26, 0.95, 0.34, (0, 0, -0.05), (0.04, 0.03))]
    for i in range(9):
        a = i * 2 * math.pi / 9 + random.uniform(-0.25, 0.25)
        rr = random.uniform(0.18, 0.42)
        specs.append((random.uniform(0.1, 0.19), random.uniform(0.35, 0.7), 0.2,
                      (rr * math.cos(a), rr * math.sin(a), -0.38),
                      (0.65 * math.sin(a) * rr / 0.42 + 0.1, -0.65 * math.cos(a) * rr / 0.42)))
    for r, h, t, loc, (rx, ry) in specs:
        o = bevel(quartz(r * scale, h * scale, t * scale,
                         loc=tuple(c * scale for c in loc), rot=(ry, rx, random.uniform(0, 1))),
                  width=0.006)
        wb.assign(o, gem)
        objs.append(o)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=5, radius=0.62 * scale)
    rock = bpy.context.active_object
    rock.scale = (1.0, 1.0, 0.38)
    rock.location = (0, 0, -0.66 * scale)
    tex = bpy.data.textures.new("rock", "CLOUDS")
    tex.noise_scale = 0.35
    d = rock.modifiers.new("d", "DISPLACE")
    d.texture = tex
    d.strength = 0.18 * scale
    wb.smooth(rock)
    wb.assign(rock, pr.polished_stone("Matrix", [(0.0, "#141210"), (0.5, "#2A2522"), (1.0, "#3D3530")],
                                      scale=6, rough=0.85))
    objs.append(rock)
    return objs


def build_energie(piv):
    objs = amethyst_cluster(1.3)
    wb.parent(objs, piv)
    pr.backlit_glass()
    piv.location = (0, 0, 0.18)
    return "studio_small_09.hdr", 1.0


def build_vorhang(piv):
    orb = wb.uv_sphere(0.88)
    m, n, l = wb.new_mat("ObsidianGold")
    stone = pr.polished_stone("tmp", [(0.0, "#050505"), (1.0, "#141218")], rough=0.04)
    # kintsugi: gold fills voronoi cracks on polished obsidian
    gold = pr.metal("Gold", "#F2C255", rough=0.14)
    tc = n.new("ShaderNodeTexCoord")
    vo = n.new("ShaderNodeTexVoronoi")
    vo.feature = "DISTANCE_TO_EDGE"
    vo.inputs["Scale"].default_value = 3.2
    warp = n.new("ShaderNodeTexNoise")
    warp.inputs["Scale"].default_value = 2.0
    mixv = n.new("ShaderNodeMix")
    mixv.data_type = "VECTOR"
    mixv.inputs["Factor"].default_value = 0.25
    l.new(tc.outputs["Object"], mixv.inputs["A"])
    l.new(tc.outputs["Object"], warp.inputs["Vector"])
    l.new(warp.outputs["Color"], mixv.inputs["B"])
    l.new(mixv.outputs["Result"], vo.inputs["Vector"])
    th = n.new("ShaderNodeMath")
    th.operation = "LESS_THAN"
    th.inputs[1].default_value = 0.018
    l.new(vo.outputs["Distance"], th.inputs[0])
    obs = n["Principled BSDF"]
    obs.inputs["Base Color"].default_value = wb.hex_rgb("#08070A")
    obs.inputs["Roughness"].default_value = 0.03
    obs.inputs["Coat Weight"].default_value = 1.0
    g = n.new("ShaderNodeBsdfPrincipled")
    g.inputs["Base Color"].default_value = wb.hex_rgb("#F2C255")
    g.inputs["Metallic"].default_value = 1.0
    g.inputs["Roughness"].default_value = 0.18
    mix = n.new("ShaderNodeMixShader")
    l.new(th.outputs[0], mix.inputs[0])
    l.new(obs.outputs[0], mix.inputs[1])
    l.new(g.outputs[0], mix.inputs[2])
    l.new(mix.outputs[0], n["Material Output"].inputs["Surface"])
    bmp = n.new("ShaderNodeBump")
    bmp.inputs["Strength"].default_value = 0.25
    bmp.invert = True
    l.new(th.outputs[0], bmp.inputs["Height"])
    l.new(bmp.outputs["Normal"], g.inputs["Normal"])
    wb.assign(orb, m)
    bpy.data.materials.remove(stone)
    objs = [orb]
    for (maj, mnr, rx, ry) in [(1.2, 0.028, 72, 18), (1.34, 0.016, -64, -25)]:
        bpy.ops.mesh.primitive_torus_add(major_radius=maj, minor_radius=mnr, major_segments=192,
                                         minor_segments=24,
                                         rotation=(math.radians(rx), math.radians(ry), 0))
        r = bpy.context.active_object
        wb.smooth(r)
        wb.assign(r, gold)
        objs.append(r)
    wb.parent(objs, piv)
    return "studio_small_09.hdr", 1.0


def build_ursprung(piv):
    shell = wb.uv_sphere(0.78)
    wb.assign(shell, pr.dispersive_glass("Shell", ior=1.5, spread=0.012, absorb="#2FE3B8",
                                         density=0.25))
    core = wb.uv_sphere(0.3)
    m, n, l = wb.new_mat("Plasma")
    n.remove(n["Principled BSDF"])
    tc = n.new("ShaderNodeTexCoord")
    no = n.new("ShaderNodeTexNoise")
    no.inputs["Scale"].default_value = 7
    no.inputs["Detail"].default_value = 10
    l.new(tc.outputs["Object"], no.inputs["Vector"])
    rp = n.new("ShaderNodeValToRGB")
    rp.color_ramp.elements[0].color = wb.hex_rgb("#00382D")
    rp.color_ramp.elements[1].color = wb.hex_rgb("#3DFFD0")
    rp.color_ramp.elements[0].position = 0.35
    l.new(no.outputs["Fac"], rp.inputs["Fac"])
    em = n.new("ShaderNodeEmission")
    em.inputs["Strength"].default_value = 4
    l.new(rp.outputs["Color"], em.inputs["Color"])
    l.new(em.outputs[0], n["Material Output"].inputs["Surface"])
    wb.assign(core, m)
    bpy.ops.object.light_add(type="POINT", location=(0, 0, 0))
    pl = bpy.context.active_object
    pl.data.energy = 12
    pl.data.color = wb.hex_rgb("#5FFFD8")[:3]
    pl.data.shadow_soft_size = 0.3
    brass = pr.metal("Brass", "#D9A54A", rough=0.2)
    pearl = pr.metal("Silver", "#E8EEF2", rough=0.08, brushed=False)
    objs = [shell, core, pl]
    for i, (rx, ry) in enumerate([(90, 0), (30, 60), (-30, -60)]):
        rot = (math.radians(rx), math.radians(ry), 0)
        bpy.ops.mesh.primitive_torus_add(major_radius=1.18, minor_radius=0.018, major_segments=192,
                                         minor_segments=20, rotation=rot)
        t = bpy.context.active_object
        wb.smooth(t)
        wb.assign(t, brass)
        objs.append(t)
        bpy.ops.object.empty_add()
        holder = bpy.context.active_object
        holder.rotation_euler = rot
        a = math.radians(40 + i * 110)
        e = wb.uv_sphere(0.06, seg=48, rings=24, loc=(1.18 * math.cos(a), 1.18 * math.sin(a), 0))
        wb.assign(e, pearl)
        e.parent = holder
        objs.append(holder)
    wb.parent(objs, piv)
    return "studio_small_09.hdr", 1.0


BUILDERS = {
    "materie": build_materie,
    "energie": build_energie,
    "vorhang": build_vorhang,
    "ursprung": build_ursprung,
}


def stage(world, samples):
    """Fresh photoreal scene with [world]'s orb on a pivot; returns pivot."""
    pr.setup(samples=samples)
    piv = wb.pivot()
    hdri, strength = BUILDERS[world](piv)
    w = bpy.context.scene.world.node_tree.nodes
    env = [x for x in w if x.bl_idname == "ShaderNodeTexEnvironment"][0]
    env.image = bpy.data.images.load(pr.tex_path(hdri), check_existing=True)
    w["Background"].inputs["Strength"].default_value = strength
    return piv


def main():
    a = wb.argv()
    out = a[0]
    worlds = [a[1]] if len(a) > 1 and a[1] != "all" else list(BUILDERS)
    frames = int(a[2]) if len(a) > 2 else 48
    size = int(a[3]) if len(a) > 3 else 224
    samples = int(a[4]) if len(a) > 4 else 96
    for w in worlds:
        piv = stage(w, samples)
        cam = wb.camera_and_lights(dist=4.0 if w in ("materie", "energie") else 4.7, key_e=150 if w != "materie" else 0,
                                   rim_e=120 if w != "materie" else 0)
        cam.data.lens = 50
        wb.render_turntable(piv, os.path.join(out, w), frames=frames, size=size)


if __name__ == "__main__":
    main()
