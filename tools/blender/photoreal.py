"""Photoreal building blocks: HDRI lighting, real Earth, dispersive glass,
real metals, polished stone. Uses textures fetched by fetch_assets.sh.
"""
import math
import os

import bpy
from mathutils import Vector

import wb_common as wb

CACHE = os.path.join(os.path.dirname(__file__), "_cache")


def tex_path(name):
    p = os.path.join(CACHE, name)
    if not os.path.exists(p):
        raise SystemExit(f"missing {p} - run tools/blender/fetch_assets.sh first")
    return p


def setup(hdri="studio_small_09.hdr", strength=1.0, samples=96, transparent=True,
          show_hdri=False, rotation=0.0):
    """Cycles with an HDRI world. The HDRI lights and reflects, but stays
    invisible to the camera (transparent film) unless show_hdri."""
    sc = wb.reset_scene()
    sc.cycles.samples = samples
    sc.cycles.use_adaptive_sampling = True
    sc.cycles.adaptive_threshold = 0.02
    sc.cycles.max_bounces = 12
    sc.cycles.transmission_bounces = 12
    sc.cycles.glossy_bounces = 8
    sc.cycles.caustics_reflective = False
    sc.cycles.caustics_refractive = False
    sc.cycles.blur_glossy = 1.0
    sc.view_settings.look = "AgX - Base Contrast"
    sc.render.film_transparent = transparent and not show_hdri
    w = sc.world
    n, l = w.node_tree.nodes, w.node_tree.links
    env = n.new("ShaderNodeTexEnvironment")
    env.image = bpy.data.images.load(tex_path(hdri))
    mp = n.new("ShaderNodeMapping")
    mp.inputs["Rotation"].default_value = (0, 0, rotation)
    tc = n.new("ShaderNodeTexCoord")
    l.new(tc.outputs["Generated"], mp.inputs["Vector"])
    l.new(mp.outputs["Vector"], env.inputs["Vector"])
    bg = n["Background"]
    # Rays that passed through glass see the app's dark backdrop instead of
    # the bright studio, so glass looks right when composited in the app.
    lp = n.new("ShaderNodeLightPath")
    dark = n.new("ShaderNodeMix")
    dark.data_type = "RGBA"
    dark.inputs["B"].default_value = (0.004, 0.003, 0.01, 1)
    l.new(lp.outputs["Is Transmission Ray"], dark.inputs["Factor"])
    l.new(env.outputs["Color"], dark.inputs["A"])
    l.new(dark.outputs["Result"], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = strength
    return sc


def backlit_glass():
    """Undo the dark-transmission world (for gems that need backlight)."""
    w = bpy.context.scene.world.node_tree
    for lk in list(w.links):
        if lk.to_node.bl_idname == "ShaderNodeMix" and lk.to_socket.name == "Factor":
            w.links.remove(lk)
    for x in w.nodes:
        if x.bl_idname == "ShaderNodeMix":
            x.inputs["Factor"].default_value = 0.0


# Softboxes of the crystal studio: direction, half angle in degrees, brightness,
# share of the half angle that is fully bright (0 = one long gradient).
# Camera looks along +Y, so positive Y is behind the figure.
CRYSTAL_BOXES = [
    ((0.1, 1.0, -0.2), 15, 1.1, 0.0),       # glow behind: gradient inside the core
    ((-0.9, 0.7, 0.35), 20, 2.4, 0.55),    # back left
    ((0.95, 0.5, 0.1), 16, 2.0, 0.55),     # back right
    ((0.15, 0.35, 1.0), 26, 2.2, 0.3),    # overhead
    ((-0.5, -0.5, -0.8), 18, 1.0, 0.3),   # low front, lifts the lower facets
    ((0.7, -0.6, 0.45), 11, 3.0, 0.7),    # small front key -> crisp reflections
    ((-0.75, -0.75, 0.2), 9, 2.2, 0.7),   # small front fill
    ((0.3, 0.6, -0.8), 22, 1.4, 0.2),     # below, behind
]


def crystal_light(hdri=0.07):
    """Dark-field studio for cut crystal: a dark room with feathered softboxes,
    so facets show gradients and contrast instead of flat grey studio walls.
    A trace of the HDRI stays in for natural reflection detail."""
    backlit_glass()
    t = bpy.context.scene.world.node_tree
    n, l = t.nodes, t.links
    bg = n["Background"]
    total = n.new("ShaderNodeValue").outputs[0]
    total.default_value = 0.004
    tc = n.new("ShaderNodeTexCoord")
    for d, half, power, core in CRYSTAL_BOXES:
        dot = n.new("ShaderNodeVectorMath")
        dot.operation = "DOT_PRODUCT"
        dot.inputs[1].default_value = Vector(d).normalized()
        l.new(tc.outputs["Generated"], dot.inputs[0])
        mr = n.new("ShaderNodeMapRange")
        mr.interpolation_type = "SMOOTHSTEP"
        mr.inputs["From Min"].default_value = math.cos(math.radians(half * 1.35))
        mr.inputs["From Max"].default_value = math.cos(math.radians(half * core))
        mr.inputs["To Max"].default_value = power
        l.new(dot.outputs["Value"], mr.inputs["Value"])
        add = n.new("ShaderNodeMath")
        l.new(total, add.inputs[0])
        l.new(mr.outputs["Result"], add.inputs[1])
        total = add.outputs[0]
    boxes = n.new("ShaderNodeBackground")
    l.new(total, boxes.inputs["Strength"])
    boxes.inputs["Color"].default_value = (1, 1, 1, 1)
    bg.inputs["Strength"].default_value = hdri
    both = n.new("ShaderNodeAddShader")
    l.new(bg.outputs[0], both.inputs[0])
    l.new(boxes.outputs[0], both.inputs[1])
    l.new(both.outputs[0], n["World Output"].inputs["Surface"])


def dof(cam, target, fstop=2.8):
    cam.data.dof.use_dof = True
    cam.data.dof.focus_distance = (Vector(target) - cam.location).length
    cam.data.dof.aperture_fstop = fstop


# ── Materials ──────────────────────────────────────────────────────────────

def metal(name, color="#F6C35A", rough=0.16, brushed=True):
    """Gold/brass/silver with micro-variation in roughness (no CG-flat look)."""
    m, n, l = wb.new_mat(name)
    b = n["Principled BSDF"]
    b.inputs["Base Color"].default_value = wb.hex_rgb(color)
    b.inputs["Metallic"].default_value = 1.0
    b.inputs["Roughness"].default_value = rough
    if brushed:
        tc = n.new("ShaderNodeTexCoord")
        no = n.new("ShaderNodeTexNoise")
        no.inputs["Scale"].default_value = 40
        no.inputs["Detail"].default_value = 6
        l.new(tc.outputs["Object"], no.inputs["Vector"])
        mr = n.new("ShaderNodeMapRange")
        mr.inputs["To Min"].default_value = rough * 0.6
        mr.inputs["To Max"].default_value = rough * 1.5
        l.new(no.outputs["Fac"], mr.inputs["Value"])
        l.new(mr.outputs["Result"], b.inputs["Roughness"])
    return m


def dispersive_glass(name, tint="#FFFFFF", ior=1.544, spread=0.018, absorb=None, density=1.5,
                     rough=0.0):
    """Glass with RGB-split IOR (fake dispersion -> rainbow fire) and optional
    coloured volume absorption (deep colour in thick parts, like real gems)."""
    m, n, l = wb.new_mat(name)
    n.remove(n["Principled BSDF"])
    out = n["Material Output"]
    adds = []
    for i, (col, d) in enumerate([((1, 0, 0, 1), -spread), ((0, 1, 0, 1), 0.0), ((0, 0, 1, 1), spread)]):
        g = n.new("ShaderNodeBsdfGlass")
        g.inputs["IOR"].default_value = ior + d
        g.inputs["Roughness"].default_value = rough
        t = wb.hex_rgb(tint)
        g.inputs["Color"].default_value = (col[0] * t[0], col[1] * t[1], col[2] * t[2], 1)
        adds.append(g)
    a1 = n.new("ShaderNodeAddShader")
    a2 = n.new("ShaderNodeAddShader")
    l.new(adds[0].outputs[0], a1.inputs[0])
    l.new(adds[1].outputs[0], a1.inputs[1])
    l.new(a1.outputs[0], a2.inputs[0])
    l.new(adds[2].outputs[0], a2.inputs[1])
    l.new(a2.outputs[0], out.inputs["Surface"])
    if absorb:
        v = n.new("ShaderNodeVolumeAbsorption")
        v.inputs["Color"].default_value = wb.hex_rgb(absorb)
        v.inputs["Density"].default_value = density
        l.new(v.outputs[0], out.inputs["Volume"])
    return m


def polished_stone(name, stops, scale=3.0, kind="noise", rough=0.08, subsurface=0.0,
                   ss_color=None, metallic=0.0, flake=None):
    """Polished mineral: texture-driven colour, clear-coat gloss, optional
    subsurface (translucent stones) and glitter flakes (aventurine, lapis)."""
    m = wb.new_mat(name)[0]
    n, l = m.node_tree.nodes, m.node_tree.links
    b = n["Principled BSDF"]
    tc = n.new("ShaderNodeTexCoord")
    if kind == "wave":
        tx = n.new("ShaderNodeTexWave")
        tx.inputs["Scale"].default_value = scale
        tx.inputs["Distortion"].default_value = 7
        tx.inputs["Detail"].default_value = 6
        tx.inputs["Detail Scale"].default_value = 2
        fac = tx.outputs["Fac"]
    elif kind == "voronoi":
        tx = n.new("ShaderNodeTexVoronoi")
        tx.inputs["Scale"].default_value = scale
        fac = tx.outputs["Distance"]
    else:
        tx = n.new("ShaderNodeTexNoise")
        tx.inputs["Scale"].default_value = scale
        tx.inputs["Detail"].default_value = 12
        tx.inputs["Roughness"].default_value = 0.6
        fac = tx.outputs["Fac"]
    # domain warp for natural, non-repeating patterns
    warp = n.new("ShaderNodeTexNoise")
    warp.inputs["Scale"].default_value = 1.5
    mixv = n.new("ShaderNodeMix")
    mixv.data_type = "VECTOR"
    mixv.inputs["Factor"].default_value = 0.35
    l.new(tc.outputs["Object"], warp.inputs["Vector"])
    l.new(tc.outputs["Object"], mixv.inputs["A"])
    l.new(warp.outputs["Color"], mixv.inputs["B"])
    l.new(mixv.outputs["Result"], tx.inputs["Vector"])
    ramp = n.new("ShaderNodeValToRGB")
    e = ramp.color_ramp.elements
    e[0].position, e[0].color = stops[0][0], wb.hex_rgb(stops[0][1])
    e[1].position, e[1].color = stops[-1][0], wb.hex_rgb(stops[-1][1])
    for p, c in stops[1:-1]:
        e.new(p).color = wb.hex_rgb(c)
    l.new(fac, ramp.inputs["Fac"])
    base = ramp.outputs["Color"]
    if flake:
        vo = n.new("ShaderNodeTexVoronoi")
        vo.inputs["Scale"].default_value = 140
        l.new(tc.outputs["Object"], vo.inputs["Vector"])
        th = n.new("ShaderNodeMath")
        th.operation = "LESS_THAN"
        th.inputs[1].default_value = 0.06
        l.new(vo.outputs["Distance"], th.inputs[0])
        mx = n.new("ShaderNodeMix")
        mx.data_type = "RGBA"
        mx.inputs["B"].default_value = wb.hex_rgb(flake)
        l.new(th.outputs[0], mx.inputs["Factor"])
        l.new(base, mx.inputs["A"])
        base = mx.outputs["Result"]
        l.new(th.outputs[0], b.inputs["Metallic"])
    l.new(base, b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rough
    b.inputs["Coat Weight"].default_value = 1.0 if rough < 0.5 else 0.0
    b.inputs["Coat Roughness"].default_value = 0.03
    if not flake:
        b.inputs["Metallic"].default_value = metallic
    if subsurface:
        b.inputs["Subsurface Weight"].default_value = subsurface
        b.inputs["Subsurface Scale"].default_value = 0.2
        if ss_color:
            b.inputs["Subsurface Radius"].default_value = wb.hex_rgb(ss_color)[:3]
    # micro surface relief
    bump = n.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.04
    l.new(fac, bump.inputs["Height"])
    l.new(bump.outputs["Normal"], b.inputs["Normal"])
    return m


# ── Earth ─────────────────────────────────────────────────────────────────

def _img(n, name, non_color=False):
    t = n.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(tex_path(name), check_existing=True)
    if non_color:
        t.image.colorspace_settings.name = "Non-Color"
    t.interpolation = "Cubic"
    return t


def earth(radius=1.0, sun_dir=(-0.6, -0.5, 0.6), clouds=True):
    """Real Earth: NASA-derived day map, shiny oceans, normal relief, city
    lights on the night side, cloud layer, blue atmospheric rim."""
    bpy.ops.mesh.primitive_uv_sphere_add(radius=radius, segments=192, ring_count=96)
    o = bpy.context.active_object
    wb.smooth(o)
    m, n, l = wb.new_mat("Earth")
    b = n["Principled BSDF"]
    tc = n.new("ShaderNodeTexCoord")
    day = _img(n, "8k_earth_daymap.jpg")
    spec = _img(n, "8k_earth_specular_map.tif", True)
    nrm = _img(n, "8k_earth_normal_map.tif", True)
    night = _img(n, "8k_earth_nightmap.jpg")
    for t in (day, spec, nrm, night):
        l.new(tc.outputs["UV"], t.inputs["Vector"])
    l.new(day.outputs["Color"], b.inputs["Base Color"])
    # specular map: oceans white -> low roughness
    inv = n.new("ShaderNodeMapRange")
    inv.inputs["To Min"].default_value = 0.75
    inv.inputs["To Max"].default_value = 0.22
    l.new(spec.outputs["Color"], inv.inputs["Value"])
    l.new(inv.outputs["Result"], b.inputs["Roughness"])
    nm = n.new("ShaderNodeNormalMap")
    nm.inputs["Strength"].default_value = 0.6
    l.new(nrm.outputs["Color"], nm.inputs["Color"])
    l.new(nm.outputs["Normal"], b.inputs["Normal"])
    # night lights: world-space normal facing away from the sun
    geo = n.new("ShaderNodeNewGeometry")
    dot = n.new("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    dot.inputs[1].default_value = Vector(sun_dir).normalized()
    l.new(geo.outputs["Normal"], dot.inputs[0])
    mask = n.new("ShaderNodeMapRange")
    mask.inputs["From Min"].default_value = 0.05
    mask.inputs["From Max"].default_value = -0.25
    l.new(dot.outputs["Value"], mask.inputs["Value"])
    em = n.new("ShaderNodeMath")
    em.operation = "MULTIPLY"
    em.inputs[1].default_value = 3.0
    l.new(mask.outputs["Result"], em.inputs[0])
    l.new(night.outputs["Color"], b.inputs["Emission Color"])
    l.new(em.outputs[0], b.inputs["Emission Strength"])
    wb.assign(o, m)
    objs = [o]
    if clouds:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=radius * 1.006, segments=192, ring_count=96)
        c = bpy.context.active_object
        wb.smooth(c)
        cm, cn, cl = wb.new_mat("Clouds")
        cb = cn["Principled BSDF"]
        ct = _img(cn, "8k_earth_clouds.jpg", True)
        ctc = cn.new("ShaderNodeTexCoord")
        cl.new(ctc.outputs["UV"], ct.inputs["Vector"])
        cb.inputs["Base Color"].default_value = (1, 1, 1, 1)
        cb.inputs["Roughness"].default_value = 0.95
        cl.new(ct.outputs["Color"], cb.inputs["Alpha"])
        wb.assign(c, cm)
        objs.append(c)
    # atmosphere: thin scattering rim, brighter on the lit side
    bpy.ops.mesh.primitive_uv_sphere_add(radius=radius * 1.025, segments=128, ring_count=64)
    a = bpy.context.active_object
    wb.smooth(a)
    am = wb.glow_shell("Atmosphere", "#4D8DFF", strength=1.2, power=4.0)
    an, al = am.node_tree.nodes, am.node_tree.links
    g2 = an.new("ShaderNodeNewGeometry")
    d2 = an.new("ShaderNodeVectorMath")
    d2.operation = "DOT_PRODUCT"
    d2.inputs[1].default_value = Vector(sun_dir).normalized()
    al.new(g2.outputs["Normal"], d2.inputs[0])
    lit = an.new("ShaderNodeMapRange")
    lit.inputs["From Min"].default_value = -0.3
    lit.inputs["From Max"].default_value = 0.6
    lit.inputs["To Min"].default_value = 0.05
    lit.inputs["To Max"].default_value = 2.2
    al.new(d2.outputs["Value"], lit.inputs["Value"])
    emn = [x for x in an if x.bl_idname == "ShaderNodeEmission"][0]
    al.new(lit.outputs["Result"], emn.inputs["Strength"])
    wb.assign(a, am)
    objs.append(a)
    return objs


def sun(direction=(-0.6, -0.5, 0.6), energy=4.0, color="#FFF6E8", angle=0.6):
    """Sun lamp shining from [direction] (pointing from scene to sun)."""
    bpy.ops.object.light_add(type="SUN")
    s = bpy.context.active_object
    s.data.energy = energy
    s.data.color = wb.hex_rgb(color)[:3]
    s.data.angle = math.radians(angle)
    d = Vector(direction).normalized()
    s.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    return s


def space_sky(strength=0.35):
    """Milky-way star background (visible to camera) for space scenes."""
    w = bpy.context.scene.world
    n, l = w.node_tree.nodes, w.node_tree.links
    for x in list(n):
        if x.bl_idname not in ("ShaderNodeOutputWorld",):
            n.remove(x)
    env = n.new("ShaderNodeTexEnvironment")
    env.image = bpy.data.images.load(tex_path("8k_stars_milky_way.jpg"))
    bg = n.new("ShaderNodeBackground")
    bg.inputs["Strength"].default_value = strength
    l.new(env.outputs["Color"], bg.inputs["Color"])
    l.new(bg.outputs[0], n["World Output"].inputs["Surface"])
    bpy.context.scene.render.film_transparent = False
