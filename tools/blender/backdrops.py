"""B4: cinematic portrait backdrops per world (720x1280).

usage: blender -b --python tools/blender/backdrops.py -- <out_dir> [name|all] [samples]
Scenes reuse the orb builders so app icons, orbs and backdrops share one look.
"""
import math
import os
import random
import sys

import bpy

sys.path.insert(0, os.path.dirname(__file__))
import wb_common as wb  # noqa: E402
import world_orbs as orbs  # noqa: E402
from crystals import cluster, gem  # noqa: E402


def sky(nebula_a, nebula_b, star_density=260, strength=1.0):
    """Big emissive sphere around the scene: noise nebula + voronoi stars."""
    bpy.ops.mesh.primitive_uv_sphere_add(radius=60, segments=64, ring_count=32)
    s = bpy.context.active_object
    m, n, l = wb.new_mat("Sky")
    n.remove(n["Principled BSDF"])
    tc = n.new("ShaderNodeTexCoord")
    noise = n.new("ShaderNodeTexNoise")
    noise.inputs["Scale"].default_value = 3.0
    noise.inputs["Detail"].default_value = 8
    noise.inputs["Roughness"].default_value = 0.55
    l.new(tc.outputs["Generated"], noise.inputs["Vector"])
    ramp = n.new("ShaderNodeValToRGB")
    e = ramp.color_ramp.elements
    e[0].position, e[0].color = 0.42, (0, 0, 0, 1)
    e[1].position, e[1].color = 0.78, wb.hex_rgb(nebula_b)
    e.new(0.6).color = wb.hex_rgb(nebula_a)
    l.new(noise.outputs["Fac"], ramp.inputs["Fac"])
    stars = n.new("ShaderNodeTexVoronoi")
    stars.inputs["Scale"].default_value = star_density
    l.new(tc.outputs["Generated"], stars.inputs["Vector"])
    st0 = n.new("ShaderNodeMath")
    st0.operation = "LESS_THAN"
    st0.inputs[1].default_value = 0.025
    l.new(stars.outputs["Distance"], st0.inputs[0])
    # random brightness per star so the field has depth
    sep = n.new("ShaderNodeSeparateColor")
    l.new(stars.outputs["Color"], sep.inputs[0])
    pw = n.new("ShaderNodeMath")
    pw.operation = "POWER"
    pw.inputs[1].default_value = 3.0
    l.new(sep.outputs[0], pw.inputs[0])
    st = n.new("ShaderNodeMath")
    st.operation = "MULTIPLY"
    st.inputs[1].default_value = 3.0
    l.new(st0.outputs[0], st.inputs[0])
    st2 = n.new("ShaderNodeMath")
    st2.operation = "MULTIPLY"
    l.new(st.outputs[0], st2.inputs[0])
    l.new(pw.outputs[0], st2.inputs[1])
    st = st2
    add = n.new("ShaderNodeMix")
    add.data_type = "RGBA"
    add.blend_type = "ADD"
    add.inputs["Factor"].default_value = 1.0
    l.new(ramp.outputs["Color"], add.inputs["A"])
    l.new(st.outputs[0], add.inputs["B"])
    em = n.new("ShaderNodeEmission")
    em.inputs["Strength"].default_value = strength
    l.new(add.outputs["Result"], em.inputs["Color"])
    l.new(em.outputs[0], n["Material Output"].inputs["Surface"])
    wb.assign(s, m)
    # render inside-out
    for p in s.data.polygons:
        p.flip()
    return s


def particles(count, color, radius, center=(0, 0, 0), size=(0.01, 0.03), seed=1, strength=8):
    random.seed(seed)
    mat = wb.principled("P" + color, color, emission=color, strength=strength)
    for _ in range(count):
        th = random.uniform(0, 2 * math.pi)
        ph = random.uniform(-1, 1)
        r = radius * random.uniform(0.3, 1.0)
        loc = (center[0] + r * math.sqrt(1 - ph * ph) * math.cos(th),
               center[1] + r * math.sqrt(1 - ph * ph) * math.sin(th) * 0.6,
               center[2] + r * ph)
        o = wb.uv_sphere(random.uniform(*size), seg=12, rings=6, loc=loc)
        wb.assign(o, mat)


def haze(density=0.015, color="#FFFFFF"):
    """Thin volumetric fog so lights draw visible beams."""
    bpy.ops.mesh.primitive_cube_add(size=20)
    c = bpy.context.active_object
    m, n, l = wb.new_mat("Haze")
    n.remove(n["Principled BSDF"])
    v = n.new("ShaderNodeVolumePrincipled")
    v.inputs["Density"].default_value = density
    v.inputs["Color"].default_value = wb.hex_rgb(color)
    l.new(v.outputs[0], n["Material Output"].inputs["Volume"])
    wb.assign(c, m)
    bpy.context.scene.cycles.volume_step_rate = 4
    return c


def cam(loc, rot_deg, lens=35):
    bpy.ops.object.camera_add(location=loc, rotation=tuple(math.radians(a) for a in rot_deg))
    c = bpy.context.active_object
    c.data.lens = lens
    bpy.context.scene.camera = c
    return c


def light(kind, loc, energy, color="#FFFFFF", size=2.0, rot=(0, 0, 0)):
    bpy.ops.object.light_add(type=kind, location=loc, rotation=tuple(math.radians(a) for a in rot))
    o = bpy.context.active_object
    o.data.energy = energy
    o.data.color = wb.hex_rgb(color)[:3]
    if kind == "AREA":
        o.data.size = size
    return o


def scene_materie():
    sky("#0B2A5C", "#3B82F6", strength=0.6)
    piv = wb.pivot()
    orbs.build_materie(piv)
    piv.scale = (3.2, 3.2, 3.2)
    piv.location = (0.6, 0, -3.9)
    piv.rotation_euler = (0.3, 0, 1.2)
    light("SUN", (0, 0, 0), 6.0, "#FFF4E0", rot=(55, -35, 0))
    particles(30, "#9CC4FF", 3.0, center=(0, 2, 1.5), seed=2, strength=4)
    cam((0, -9, 0.4), (88, 0, 0), lens=32)


def scene_energie():
    sky("#3B0D6E", "#C084FC", strength=0.8)
    piv = wb.pivot()
    for o in cluster(gem("Am", "#6D28D9", "#A855F7", strength=0.6)):
        o.parent = piv
    piv.scale = (2.0, 2.0, 2.0)
    piv.location = (0, 0, -2.2)
    light("AREA", (-3, -3, 3), 900, "#F5E8FF", size=4, rot=(50, 0, -45))
    light("AREA", (3, 2, 1), 700, "#A855F7", size=3, rot=(70, 0, 130))
    haze(0.02, "#E9D5FF")
    particles(140, "#E9D5FF", 4.0, center=(0, 1, 1.0), seed=3, strength=6)
    cam((0, -8.5, 0.0), (90, 0, 0), lens=32)


def curtain(x0, x1, color, folds=7):
    """Velvet drape: vertical folds that get deeper towards the outer edge."""
    w = abs(x1 - x0)
    bpy.ops.mesh.primitive_grid_add(x_subdivisions=220, y_subdivisions=6, size=1)
    g = bpy.context.active_object
    for v in g.data.vertices:
        u = v.co.x + 0.5                      # 0..1 across the drape
        x = x0 + u * w
        depth = 0.18 + 0.22 * (u if x0 > 0 else 1 - u)
        v.co = (x, 1.5 + depth * math.sin(u * folds * 2 * math.pi), v.co.y * 9)
    m, n, l = wb.new_mat("Velvet")
    b = n["Principled BSDF"]
    b.inputs["Base Color"].default_value = wb.hex_rgb(color)
    b.inputs["Roughness"].default_value = 0.5
    b.inputs["Sheen Weight"].default_value = 1.0
    b.inputs["Sheen Tint"].default_value = wb.hex_rgb("#FFE9A0")
    b.inputs["Metallic"].default_value = 0.25
    wb.assign(g, m)
    wb.smooth(g)
    return g


def scene_vorhang():
    sky("#1A1500", "#3A2C05", strength=0.25)
    curtain(-4.6, -0.3, "#5A3E0C")
    curtain(0.3, 4.6, "#5A3E0C")
    haze(0.03, "#FFE7B0")
    piv = wb.pivot()
    orbs.build_vorhang(piv)
    piv.location = (0, 3.2, 0.6)
    piv.scale = (0.75, 0.75, 0.75)
    # light breaking through the gap
    beam = light("SPOT", (0, 8, 2.5), 20000, "#FFE3A0", rot=(-80, 0, 180))
    beam.rotation_euler = (math.radians(-100), 0, 0)
    beam.data.spot_size = math.radians(22)
    beam.data.spot_blend = 0.6
    light("AREA", (0, -4, 4), 500, "#FFF1C8", size=6, rot=(40, 0, 0))
    bpy.context.scene.world.node_tree.nodes["Background"].inputs[1].default_value = 0.05
    particles(90, "#FFD97A", 3.5, center=(0, 0, 0.5), seed=4, strength=5)
    cam((0, -8, 0.3), (88, 0, 0), lens=30)


def scene_ursprung():
    sky("#002B22", "#00D4AA", strength=0.6)
    piv = wb.pivot()
    orbs.build_ursprung(piv)
    piv.scale = (1.9, 1.9, 1.9)
    piv.location = (0, 0, -0.4)
    piv.rotation_euler = (0.4, 0.2, 0.3)
    light("AREA", (-3, -3, 3), 500, "#D8FFF4", size=4, rot=(50, 0, -45))
    particles(160, "#7FFFE0", 4.5, center=(0, 1, 0), seed=5, strength=5)
    cam((0, -9, 0), (90, 0, 0), lens=32)


def scene_onboarding():
    sky("#1A1240", "#8AA3FF", strength=0.7)
    builders = [orbs.build_materie, orbs.build_energie, orbs.build_vorhang, orbs.build_ursprung]
    spots = [(0, 0, 2.2), (2.0, 0, 0), (0, 0, -2.2), (-2.0, 0, 0)]
    for b, loc in zip(builders, spots):
        piv = wb.pivot()
        b(piv)
        piv.location = loc
        piv.scale = (0.75, 0.75, 0.75)
    bpy.ops.mesh.primitive_torus_add(major_radius=1.0, minor_radius=0.03, rotation=(math.radians(90), 0, 0))
    ring = bpy.context.active_object
    wb.assign(ring, wb.principled("Portal", "#FFFFFF", emission="#C7D2FE", strength=12))
    bpy.ops.mesh.primitive_circle_add(radius=0.97, fill_type="NGON", rotation=(math.radians(90), 0, 0))
    disc = bpy.context.active_object
    wb.assign(disc, wb.glow_shell("PortalGlow", "#8AA3FF", strength=0.6, power=1.0))
    light("AREA", (-3, -4, 3), 800, "#FFFFFF", size=5, rot=(50, 0, -40))
    particles(160, "#E0E7FF", 4.5, seed=6, strength=5)
    cam((0, -10, 0), (90, 0, 0), lens=34)


SCENES = {
    "world_materie": scene_materie,
    "world_energie": scene_energie,
    "world_vorhang": scene_vorhang,
    "world_ursprung": scene_ursprung,
    "onboarding_hero": scene_onboarding,
}


def main():
    a = wb.argv()
    out = a[0]
    names = list(SCENES) if len(a) < 2 or a[1] == "all" else [a[1]]
    samples = int(a[2]) if len(a) > 2 else 64
    os.makedirs(out, exist_ok=True)
    for name in names:
        sc = wb.reset_scene()
        sc.render.film_transparent = False
        sc.cycles.samples = samples
        sc.render.resolution_percentage = int(os.environ.get("WB_PCT", "100"))
        SCENES[name]()
        wb.render_still(os.path.join(out, f"{name}.png"), 720, 1280)


if __name__ == "__main__":
    main()
