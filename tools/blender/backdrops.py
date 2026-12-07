"""B4: photoreal re-renders of the existing world backdrops (720x1280).

usage: blender -b --python tools/blender/backdrops.py -- <out_dir> [name|all] [samples]

Each scene rebuilds the motif of the current backdrop as real 3D
(volumetric light, real Earth maps, silk curtains, books) so the app keeps
its look, only rendered physically:
  world_materie    blue light filaments over the night side of a planet
  world_energie    rising pink/violet silk-like energy plume
  world_vorhang    golden curtain folds with small masks, side-lit
  world_ursprung   mirror-symmetric teal plasma with a central star
  onboarding_hero  red/violet galaxy vortex in a library, floating books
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


# ── helpers ────────────────────────────────────────────────────────────────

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


def aim(obj, target):
    d = Vector(target) - obj.location
    obj.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()


def black_world(color="#000000", strength=1.0):
    w = bpy.context.scene.world.node_tree
    n = w.nodes
    for x in list(n):
        if x.bl_idname != "ShaderNodeOutputWorld":
            n.remove(x)
    bg = n.new("ShaderNodeBackground")
    bg.inputs["Color"].default_value = wb.hex_rgb(color)
    bg.inputs["Strength"].default_value = strength
    w.links.new(bg.outputs[0], n["World Output"].inputs["Surface"])
    bpy.context.scene.render.film_transparent = False


def bloom(threshold=0.8, size=8, mix=-0.75):
    """Lens bloom like a real camera (compositor Fog Glow)."""
    sc = bpy.context.scene
    sc.use_nodes = True
    t = sc.node_tree
    for x in list(t.nodes):
        t.nodes.remove(x)
    rl = t.nodes.new("CompositorNodeRLayers")
    gl = t.nodes.new("CompositorNodeGlare")
    gl.glare_type = "FOG_GLOW"
    gl.threshold = threshold
    gl.size = size
    gl.mix = mix
    out = t.nodes.new("CompositorNodeComposite")
    t.links.new(rl.outputs["Image"], gl.inputs["Image"])
    t.links.new(gl.outputs["Image"], out.inputs["Image"])


def domain(loc, scale, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=2, location=loc, rotation=rot)
    d = bpy.context.active_object
    d.scale = scale
    return d


def plasma(name, colors, scale=2.0, ridge=6.0, gain=3.0, emit=12.0, mirror_x=False,
           stretch=(1.0, 1.0, 1.0), warp=1.5, seed=0.0, mask=None):
    """Emissive volume of thin, silky light filaments.

    Domain-warped noise is folded into ridges (1-|2f-1|)^ridge, which gives
    the long glowing strands of real plasma / smoke lit from inside.
    mask(n, l, coord) may return a 0..1 socket to shape the cloud."""
    m, n, l = wb.new_mat(name)
    n.remove(n["Principled BSDF"])
    tc = n.new("ShaderNodeTexCoord")
    co = tc.outputs["Object"]
    if mirror_x:
        sep = n.new("ShaderNodeSeparateXYZ")
        l.new(co, sep.inputs[0])
        ab = n.new("ShaderNodeMath")
        ab.operation = "ABSOLUTE"
        l.new(sep.outputs["X"], ab.inputs[0])
        cmb = n.new("ShaderNodeCombineXYZ")
        l.new(ab.outputs[0], cmb.inputs["X"])
        l.new(sep.outputs["Y"], cmb.inputs["Y"])
        l.new(sep.outputs["Z"], cmb.inputs["Z"])
        co = cmb.outputs[0]
    mp = n.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = stretch
    mp.inputs["Location"].default_value = (seed, seed * 0.7, seed * 1.3)
    l.new(co, mp.inputs["Vector"])
    w = n.new("ShaderNodeTexNoise")
    w.inputs["Scale"].default_value = scale * 0.6
    w.inputs["Detail"].default_value = 4
    l.new(mp.outputs[0], w.inputs["Vector"])
    wm = n.new("ShaderNodeVectorMath")
    wm.operation = "MULTIPLY_ADD"
    wm.inputs[1].default_value = (warp, warp, warp)
    l.new(w.outputs["Color"], wm.inputs[0])
    l.new(mp.outputs[0], wm.inputs[2])
    no = n.new("ShaderNodeTexNoise")
    no.inputs["Scale"].default_value = scale
    no.inputs["Detail"].default_value = 12
    no.inputs["Roughness"].default_value = 0.55
    l.new(wm.outputs[0], no.inputs["Vector"])
    # thin filaments along the noise iso-surface f = 0.5:
    # ridge = clamp(1 - |f - 0.5| * sharpness) ^ 3
    a = n.new("ShaderNodeMath")
    a.operation = "MULTIPLY_ADD"
    a.inputs[1].default_value = ridge * 4.0
    a.inputs[2].default_value = -ridge * 2.0
    l.new(no.outputs["Fac"], a.inputs[0])
    b = n.new("ShaderNodeMath")
    b.operation = "ABSOLUTE"
    l.new(a.outputs[0], b.inputs[0])
    c = n.new("ShaderNodeMath")
    c.operation = "SUBTRACT"
    c.use_clamp = True
    c.inputs[0].default_value = 1.0
    l.new(b.outputs[0], c.inputs[1])
    r = n.new("ShaderNodeMath")
    r.operation = "POWER"
    r.inputs[1].default_value = 3.0
    l.new(c.outputs[0], r.inputs[0])
    dens = r.outputs[0]
    if mask is not None:
        mm = n.new("ShaderNodeMath")
        mm.operation = "MULTIPLY"
        l.new(dens, mm.inputs[0])
        l.new(mask(n, l, tc.outputs["Object"]), mm.inputs[1])
        dens = mm.outputs[0]
    pv = n.new("ShaderNodeVolumePrincipled")
    pv.inputs["Color"].default_value = (0.02, 0.02, 0.02, 1)
    dg = n.new("ShaderNodeMath")
    dg.operation = "MULTIPLY"
    dg.inputs[1].default_value = gain
    l.new(dens, dg.inputs[0])
    l.new(dg.outputs[0], pv.inputs["Density"])
    ramp = n.new("ShaderNodeValToRGB")
    el = ramp.color_ramp.elements
    el[0].position, el[0].color = colors[0][0], wb.hex_rgb(colors[0][1])
    el[1].position, el[1].color = colors[-1][0], wb.hex_rgb(colors[-1][1])
    for pos, col in colors[1:-1]:
        el.new(pos).color = wb.hex_rgb(col)
    l.new(w.outputs["Fac"], ramp.inputs["Fac"])
    l.new(ramp.outputs["Color"], pv.inputs["Emission Color"])
    em = n.new("ShaderNodeMath")
    em.operation = "MULTIPLY"
    em.inputs[1].default_value = emit
    l.new(dens, em.inputs[0])
    l.new(em.outputs[0], pv.inputs["Emission Strength"])
    l.new(pv.outputs[0], n["Material Output"].inputs["Volume"])
    return m


def radial_mask(axes=("X", "Y"), radius=1.0, power=2.0):
    """Mask that is 1 on the domain axis and fades out radially."""
    def build(n, l, co):
        sep = n.new("ShaderNodeSeparateXYZ")
        l.new(co, sep.inputs[0])
        cmb = n.new("ShaderNodeCombineXYZ")
        for ax in axes:
            l.new(sep.outputs[ax], cmb.inputs[ax])
        ln = n.new("ShaderNodeVectorMath")
        ln.operation = "LENGTH"
        l.new(cmb.outputs[0], ln.inputs[0])
        mr = n.new("ShaderNodeMapRange")
        mr.inputs["From Min"].default_value = 0.0
        mr.inputs["From Max"].default_value = radius
        mr.inputs["To Min"].default_value = 1.0
        mr.inputs["To Max"].default_value = 0.0
        l.new(ln.outputs["Value"], mr.inputs["Value"])
        pw = n.new("ShaderNodeMath")
        pw.operation = "POWER"
        pw.inputs[1].default_value = power
        l.new(mr.outputs["Result"], pw.inputs[0])
        return pw.outputs[0]
    return build


def specks(count, colors, center, spread, seed, strength=8.0, size=(0.006, 0.02)):
    random.seed(seed)
    for _ in range(count):
        loc = tuple(c + random.uniform(-s, s) for c, s in zip(center, spread))
        o = wb.uv_sphere(random.uniform(*size), seg=10, rings=5, loc=loc)
        col = random.choice(colors)
        wb.assign(o, wb.principled("S" + col, col, emission=col, strength=strength))


def volume_quality(step=1.0, bounces=0):
    sc = bpy.context.scene
    sc.cycles.volume_step_rate = step
    sc.cycles.volume_bounces = bounces


# ── scenes ─────────────────────────────────────────────────────────────────

def scene_materie(samples):
    """Night side of a planet with a thin blue atmosphere at the bottom,
    fine blue light filaments sweeping across a dark star field."""
    pr.setup(samples=samples)
    pr.space_sky(0.12)
    piv = wb.pivot()
    objs = pr.earth(1.0, sun_dir=(0.1, 1.0, 0.35))
    wb.parent(objs, piv)
    pr.sun((0.1, 1.0, 0.35), energy=5.0)
    piv.scale = (9, 9, 9)
    piv.location = (1.5, 6, -12.2)
    d = domain((0, 2.0, 0.6), (4.2, 1.2, 6.0), rot=(0, math.radians(-28), 0))
    wb.assign(d, plasma("Filaments", [(0.0, "#0B3D91"), (0.5, "#1E90FF"), (1.0, "#7FD6FF")],
                        scale=2.2, ridge=14.0, gain=6.0, emit=14.0, stretch=(1.0, 1.0, 0.45),
                        seed=3.0, mask=radial_mask(("X",), 1.0, 1.5)))
    specks(140, ["#9CC4FF", "#E0F0FF"], (0, 2.0, 0.5), (4, 1.5, 7), seed=2, strength=6)
    # faint diagonal meteor streak like in the original
    bpy.ops.mesh.primitive_cylinder_add(radius=0.006, depth=9, location=(-0.6, 3.5, 2.5),
                                        rotation=(0, math.radians(-22), 0))
    wb.assign(bpy.context.active_object, wb.principled("Streak", "#BFE4FF", emission="#BFE4FF",
                                                         strength=6))
    volume_quality(1.5)
    cam((0, -9, 0.3), (88, 0, 0), lens=30)
    bloom(0.6, 8, -0.6)


def scene_energie(samples):
    """Rising plume of pink / violet light ribbons, bright glow on top,
    glittering sparks drifting down."""
    pr.setup(samples=samples)
    black_world("#0B0418")

    def funnel(n, l, co):
        # narrow at the bottom, widening towards the top
        sep = n.new("ShaderNodeSeparateXYZ")
        l.new(co, sep.inputs[0])
        cmb = n.new("ShaderNodeCombineXYZ")
        l.new(sep.outputs["X"], cmb.inputs["X"])
        l.new(sep.outputs["Y"], cmb.inputs["Y"])
        ln = n.new("ShaderNodeVectorMath")
        ln.operation = "LENGTH"
        l.new(cmb.outputs[0], ln.inputs[0])
        wz = n.new("ShaderNodeMapRange")
        wz.inputs["From Min"].default_value = -1.0
        wz.inputs["From Max"].default_value = 0.6
        wz.inputs["To Min"].default_value = 0.15
        wz.inputs["To Max"].default_value = 1.0
        l.new(sep.outputs["Z"], wz.inputs["Value"])
        dv = n.new("ShaderNodeMath")
        dv.operation = "DIVIDE"
        l.new(ln.outputs["Value"], dv.inputs[0])
        l.new(wz.outputs["Result"], dv.inputs[1])
        mr = n.new("ShaderNodeMapRange")
        mr.inputs["From Min"].default_value = 0.0
        mr.inputs["From Max"].default_value = 1.0
        mr.inputs["To Min"].default_value = 1.0
        mr.inputs["To Max"].default_value = 0.0
        l.new(dv.outputs[0], mr.inputs["Value"])
        return mr.outputs["Result"]

    d = domain((0, 0, 0.3), (2.6, 1.4, 4.4), rot=(0, math.radians(-8), 0))
    wb.assign(d, plasma("Plume", [(0.0, "#7C3AED"), (0.45, "#D946EF"), (0.7, "#FF6FA8"),
                                  (1.0, "#FFD1E8")],
                        scale=1.6, ridge=10.0, gain=5.0, emit=18.0, stretch=(1.0, 1.0, 0.5),
                        warp=2.2, seed=7.0, mask=funnel))
    s = wb.uv_sphere(0.35, loc=(0.4, 1.0, 3.6))
    wb.assign(s, wb.principled("TopGlow", "#FFFFFF", emission="#F5D0FE", strength=25))
    specks(160, ["#FF8FC7", "#F0ABFC", "#FFD1E8"], (0.6, -0.5, -2.6), (1.2, 1.0, 1.4), seed=3,
           strength=10, size=(0.005, 0.015))
    volume_quality(1.5)
    cam((0, -9, 0.2), (89, 0, 0), lens=34)
    bloom(0.7, 9, -0.4)


def curtain(x0, x1, color, folds=12, depth=0.35):
    w = abs(x1 - x0)
    bpy.ops.mesh.primitive_grid_add(x_subdivisions=400, y_subdivisions=8, size=1)
    g = bpy.context.active_object
    random.seed(int(x0 * 10))
    ph = [random.uniform(0, 1) for _ in range(4)]
    for v in g.data.vertices:
        u = v.co.x + 0.5
        x = x0 + u * w
        # irregular folds like real heavy fabric
        y = depth * (math.sin(u * folds * 2 * math.pi + ph[0])
                     + 0.35 * math.sin(u * folds * 4.3 * math.pi + ph[1] * 6))
        v.co = (x, 1.5 + y, v.co.y * 14)
    m, n, l = wb.new_mat("Silk" + str(x0))
    b = n["Principled BSDF"]
    b.inputs["Base Color"].default_value = wb.hex_rgb(color)
    b.inputs["Roughness"].default_value = 0.45
    b.inputs["Sheen Weight"].default_value = 1.0
    b.inputs["Sheen Tint"].default_value = wb.hex_rgb("#FFE6A8")
    b.inputs["Anisotropic"].default_value = 0.6
    b.inputs["Subsurface Weight"].default_value = 0.15
    b.inputs["Subsurface Radius"].default_value = wb.hex_rgb("#FFC870")[:3]
    wb.assign(g, m)
    wb.smooth(g)
    return g


def mask_face(loc, scale, tilt):
    """Small porcelain face mask hanging on the curtain."""
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1, segments=48, ring_count=24, location=loc)
    f = bpy.context.active_object
    f.scale = (0.7 * scale, 0.35 * scale, 1.0 * scale)
    f.rotation_euler = (0, tilt, 0)
    wb.smooth(f)
    wb.assign(f, pr.polished_stone("Porcelain", [(0.0, "#D9CBB0"), (1.0, "#F3EBDD")], scale=6,
                                   rough=0.35))
    for ex in (-0.28, 0.28):
        e = wb.uv_sphere(0.13 * scale, loc=(loc[0] + ex * scale, loc[1] - 0.33 * scale,
                                             loc[2] + 0.18 * scale))
        wb.assign(e, wb.principled("Hole", "#050403", rough=0.9))


def scene_vorhang(samples):
    """Golden curtain filling the frame, raking light from the left, small
    porcelain masks scattered over the folds."""
    pr.setup(samples=samples, strength=0.05)
    black_world("#020302")
    curtain(-7, 7, "#8A6A2E", folds=16)
    random.seed(11)
    for _ in range(14):
        x = random.uniform(-2.3, 2.3)
        z = random.uniform(-4.5, 4.5)
        mask_face((x, 1.05, z), random.uniform(0.09, 0.12), random.uniform(-0.2, 0.2))
    key = light("SPOT", (-6, -2, 5), 4500, "#FFD79A")
    aim(key, (0.5, 1.5, 0))
    key.data.spot_size = math.radians(55)
    key.data.spot_blend = 0.8
    fill = light("AREA", (5, -3, -2), 120, "#3A5A40", size=6)
    aim(fill, (0, 1.5, 0))
    c = cam((0.6, -7.0, 0.0), (90, 0, 12), lens=32)
    pr.dof(c, (0, 1.5, 0), fstop=5.6)
    bloom(0.9, 7, -0.85)


def scene_ursprung(samples):
    """Mirror-symmetric teal plasma rising like wings, a bright star in a
    ring of sacred circles in the centre."""
    pr.setup(samples=samples)
    pr.space_sky(0.18)
    d = domain((0, 1.0, 0.4), (3.6, 1.2, 6.0))
    wb.assign(d, plasma("Mirror", [(0.0, "#035E59"), (0.5, "#14C4B4"), (1.0, "#B8FFF6")],
                        scale=1.7, ridge=11.0, gain=5.0, emit=16.0, mirror_x=True,
                        stretch=(0.8, 1.0, 0.45), warp=2.0, seed=4.0))
    teal = wb.principled("Ring", "#7FFFEA", emission="#7FFFEA", strength=5)
    for i in range(7):
        if i == 0:
            loc = (0, 0, 2.0)
        else:
            a = (i - 1) * math.pi / 3
            loc = (0.55 * math.cos(a), 0, 2.0 + 0.55 * math.sin(a))
        bpy.ops.mesh.primitive_torus_add(major_radius=0.55, minor_radius=0.006, major_segments=128,
                                         location=loc, rotation=(math.radians(90), 0, 0))
        wb.assign(bpy.context.active_object, teal)
    bpy.ops.mesh.primitive_torus_add(major_radius=1.1, minor_radius=0.01, major_segments=128,
                                     location=(0, 0, 2.0), rotation=(math.radians(90), 0, 0))
    wb.assign(bpy.context.active_object, teal)
    s = wb.uv_sphere(0.06, loc=(0, -0.1, 2.0))
    wb.assign(s, wb.principled("Star", "#FFFFFF", emission="#FFFFFF", strength=200))
    volume_quality(1.5)
    cam((0, -9, 0.4), (88, 0, 0), lens=32)
    bloom(0.5, 9, -0.3)


def book(loc, rot, scale=1.0, seed=0):
    random.seed(seed)
    cover = random.choice([("#2A1208", "#4A2414"), ("#1A1410", "#3A2A1C"), ("#2B0F10", "#4E1E1A")])
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    c = bpy.context.active_object
    c.scale = (0.8 * scale, 1.1 * scale, 0.24 * scale)
    c.modifiers.new("b", "BEVEL").width = 0.03 * scale
    wb.assign(c, pr.polished_stone("Leather" + str(seed), [(0.0, cover[0]), (1.0, cover[1])],
                                   scale=30, rough=0.6))
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    p = bpy.context.active_object
    p.scale = (0.82 * scale, 1.06 * scale, 0.2 * scale)
    wb.assign(p, wb.principled("Pages", "#EADCBE", rough=0.85))


def scene_onboarding(samples):
    """Looking up a circular library well into a red / violet galaxy vortex
    with a bright core; old books float through the light."""
    pr.setup(samples=samples)
    black_world("#030208")
    for name, cols, seed, rot in [
        ("ArmRed", [(0.0, "#5A0A0A"), (0.5, "#E11D2E"), (1.0, "#FF8A6A")], 2.0, 0),
        ("ArmViolet", [(0.0, "#2E1065"), (0.5, "#8B5CF6"), (1.0, "#D8C8FF")], 9.0, 180),
    ]:
        d = domain((0, 6, 0), (4.5, 0.6, 4.5), rot=(0, math.radians(rot), 0))
        tw = d.modifiers.new("tw", "SIMPLE_DEFORM")
        tw.deform_method = "TWIST"
        tw.angle = math.radians(220)
        tw.deform_axis = "Y"
        wb.assign(d, plasma(name, cols, scale=1.4, ridge=9.0, gain=4.0, emit=14.0,
                            stretch=(0.35, 1.0, 1.0), warp=1.6, seed=seed,
                            mask=radial_mask(("X", "Z"), 1.0, 1.2)))
    core = wb.uv_sphere(0.18, loc=(0.2, 5.5, -0.2))
    wb.assign(core, wb.principled("Core", "#FFFFFF", emission="#FFE9C2", strength=120))
    light("POINT", (0.2, 5.0, -0.2), 3000, "#FFD9A8")
    # circular library wall around the camera axis
    bpy.ops.mesh.primitive_cylinder_add(radius=7, depth=16, vertices=96, location=(0, 2, 0),
                                        rotation=(math.radians(90), 0, 0))
    wall = bpy.context.active_object
    m, n, l = wb.new_mat("Shelves")
    b = n["Principled BSDF"]
    br = n.new("ShaderNodeTexBrick")
    br.inputs["Scale"].default_value = 18
    br.inputs["Color1"].default_value = wb.hex_rgb("#3B2614")
    br.inputs["Color2"].default_value = wb.hex_rgb("#5A3A1E")
    br.inputs["Mortar"].default_value = wb.hex_rgb("#120A05")
    l.new(br.outputs["Color"], b.inputs["Base Color"])
    bump = n.new("ShaderNodeBump")
    l.new(br.outputs["Fac"], bump.inputs["Height"])
    l.new(bump.outputs[0], b.inputs["Normal"])
    b.inputs["Roughness"].default_value = 0.6
    wb.assign(wall, m)
    random.seed(5)
    for i, (x, z) in enumerate([(-2.0, -2.4), (1.8, -1.2), (-1.4, 0.9), (2.2, 1.9), (-0.6, -3.6),
                                (0.9, 3.4)]):
        book((x, random.uniform(1.0, 3.0), z),
             (random.uniform(0, 6), random.uniform(0, 6), random.uniform(0, 6)),
             scale=random.uniform(0.35, 0.55), seed=i)
    specks(120, ["#FFD9A8", "#C4B5FD", "#FF8A6A"], (0, 4, 0), (4, 2, 6), seed=6, strength=6)
    volume_quality(1.5)
    c = cam((0, -6, 0), (90, 0, 0), lens=24)
    pr.dof(c, (0, 5.5, 0), fstop=8)
    bloom(0.6, 9, -0.3)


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
    names = list(SCENES) if len(a) < 2 or a[1] == "all" else a[1].split(",")
    samples = int(a[2]) if len(a) > 2 else 96
    os.makedirs(out, exist_ok=True)
    for name in names:
        SCENES[name](samples)
        sc = bpy.context.scene
        sc.render.resolution_percentage = int(os.environ.get("WB_PCT", "100"))
        wb.render_still(os.path.join(out, f"{name}.png"), 720, 1280)


if __name__ == "__main__":
    main()
