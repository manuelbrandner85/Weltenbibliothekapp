"""Photoreal icon renders that replace emoji on cards and tool tiles.

usage: blender -b --python tools/blender/icons.py -- <out_dir> [slug,slug|all] [size] [samples]
       python3 tools/blender/icons.py --dart   (prints the emoji -> slug map)

Every icon is a real object (glass, metal, stone, wax, paper, planet maps)
in a studio HDRI, auto-framed in a 3/4 product view on a transparent
background. ICONS maps slug -> (emoji list, builder).
"""
import math
import os
import sys

try:
    import bpy
    from mathutils import Vector
except ImportError:  # --dart mode runs in plain python
    bpy = None

if bpy:
    sys.path.insert(0, os.path.dirname(__file__))
    import photoreal as pr  # noqa: E402
    import wb_common as wb  # noqa: E402

ICONS = {}


def icon(slug, *emojis):
    def deco(fn):
        ICONS[slug] = (list(emojis), fn)
        return fn
    return deco


# ── helpers ────────────────────────────────────────────────────────────────

def obj():
    return bpy.context.active_object


def mat_basic(name, color, rough=0.4, metallic=0.0, subsurface=0.0, emission=None, strength=0.0,
              coat=0.0, transmission=0.0, ior=1.45, sheen=0.0):
    m = wb.principled(name, color, metallic=metallic, rough=rough, emission=emission,
                      strength=strength, transmission=transmission, ior=ior, coat=coat)
    b = m.node_tree.nodes["Principled BSDF"]
    if subsurface:
        b.inputs["Subsurface Weight"].default_value = subsurface
        b.inputs["Subsurface Radius"].default_value = wb.hex_rgb(color)[:3]
        b.inputs["Subsurface Scale"].default_value = 0.1
    if sheen:
        b.inputs["Sheen Weight"].default_value = sheen
    return m


def textured_sphere(name, image, radius=1.0, emission=0.0, rough=0.8):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=radius, segments=128, ring_count=64)
    o = obj()
    wb.smooth(o)
    m, n, l = wb.new_mat(name)
    b = n["Principled BSDF"]
    t = n.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(pr.tex_path(image), check_existing=True)
    tc = n.new("ShaderNodeTexCoord")
    l.new(tc.outputs["UV"], t.inputs["Vector"])
    l.new(t.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rough
    bump = n.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.35
    l.new(t.outputs["Color"], bump.inputs["Height"])
    l.new(bump.outputs["Normal"], b.inputs["Normal"])
    if emission:
        l.new(t.outputs["Color"], b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = emission
    wb.assign(o, m)
    return o


def text3d(body, size=1.0, extrude=0.12, bevel=0.02, font=None):
    bpy.ops.object.text_add()
    t = obj()
    if font:
        t.data.font = bpy.data.fonts.load(font, check_existing=True)
    t.data.body = body
    t.data.size = size
    t.data.extrude = extrude
    t.data.bevel_depth = bevel
    t.data.bevel_resolution = 3
    t.data.align_x = "CENTER"
    t.data.align_y = "CENTER"
    t.rotation_euler = (math.radians(90), 0, 0)
    return t


def star_mesh(points=5, r_out=1.0, r_in=0.42, depth=0.28, name="Star"):
    """Faceted star (like a cut metal ornament): ridge in the middle."""
    verts = [(0, -depth, 0), (0, depth, 0)]
    for i in range(points * 2):
        a = math.pi / 2 + i * math.pi / points
        r = r_out if i % 2 == 0 else r_in
        verts.append((r * math.cos(a), 0, r * math.sin(a)))
    faces = []
    n = points * 2
    for i in range(n):
        j = (i + 1) % n
        faces.append((0, 2 + j, 2 + i))
        faces.append((1, 2 + i, 2 + j))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    return o


def lathe(profile, name="Lathe", segments=96):
    """Revolve a (r, z) profile around Z (bowls, vases, candles, bells)."""
    verts, faces = [], []
    k = len(profile)
    for s in range(segments):
        a = 2 * math.pi * s / segments
        for r, z in profile:
            verts.append((r * math.cos(a), r * math.sin(a), z))
    for s in range(segments):
        t = (s + 1) % segments
        for i in range(k - 1):
            faces.append((s * k + i, t * k + i, t * k + i + 1, s * k + i + 1))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def tube_along(points, radius, name="Tube", cyclic=False, resolution=24):
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = radius
    cu.bevel_resolution = 6
    cu.resolution_u = resolution
    sp = cu.splines.new("NURBS")
    sp.points.add(len(points) - 1)
    for p, co in zip(sp.points, points):
        p.co = (*co, 1)
    sp.use_cyclic_u = cyclic
    sp.use_endpoint_u = not cyclic
    sp.order_u = 4
    o = bpy.data.objects.new(name, cu)
    bpy.context.collection.objects.link(o)
    return o


def flame(loc, scale=1.0):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.1 * scale, location=loc, segments=48, ring_count=24)
    f = obj()
    f.scale = (1, 1, 2.6)
    wb.smooth(f)
    m, n, l = wb.new_mat("Flame")
    n.remove(n["Principled BSDF"])
    lw = n.new("ShaderNodeLayerWeight")
    lw.inputs["Blend"].default_value = 0.4
    rp = n.new("ShaderNodeValToRGB")
    rp.color_ramp.elements[0].color = wb.hex_rgb("#FFF4D6")
    rp.color_ramp.elements[1].color = wb.hex_rgb("#FF7A1A")
    l.new(lw.outputs["Facing"], rp.inputs["Fac"])
    em = n.new("ShaderNodeEmission")
    em.inputs["Strength"].default_value = 18
    l.new(rp.outputs["Color"], em.inputs["Color"])
    l.new(em.outputs[0], n["Material Output"].inputs["Surface"])
    wb.assign(f, m)
    bpy.ops.object.light_add(type="POINT", location=(loc[0], loc[1], loc[2] + 0.05 * scale))
    pl = obj()
    pl.data.energy = 25 * scale
    pl.data.color = wb.hex_rgb("#FFB25A")[:3]
    pl.data.shadow_soft_size = 0.05
    return f


# ── framing / render ───────────────────────────────────────────────────────

def frame_and_render(path, size, view=(0.0, -1.0, 0.42), lens=70, margin=1.0):
    sc = bpy.context.scene
    pts = []
    dg = bpy.context.evaluated_depsgraph_get()
    for o in sc.objects:
        if o.type not in {"MESH", "CURVE", "FONT", "META"}:
            continue
        ev = o.evaluated_get(dg)
        # use real evaluated vertices: curve bound boxes are far too loose
        try:
            me = ev.to_mesh()
        except RuntimeError:
            me = None
        if me is not None and len(me.vertices):
            mw = ev.matrix_world
            pts += [mw @ v.co for v in me.vertices]
            ev.to_mesh_clear()
        else:
            pts += [ev.matrix_world @ Vector(c) for c in ev.bound_box]
    lo = Vector([min(p[i] for p in pts) for i in range(3)])
    hi = Vector([max(p[i] for p in pts) for i in range(3)])
    center = (lo + hi) / 2
    radius = max((p - center).length for p in pts)
    bpy.ops.object.camera_add()
    cam = obj()
    cam.data.lens = lens
    sc.camera = cam
    fov = cam.data.angle
    dist = radius * margin / math.sin(fov / 2)
    d = Vector(view).normalized()
    cam.location = center + d * dist
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    if sc.get("no_studio"):
        wb.render_still(path, size, size)
        return
    # soft key + rim for product look
    bpy.ops.object.light_add(type="AREA", location=center + Vector((-2.5, -2.5, 2.5)) * radius)
    k = obj()
    k.data.energy = 120 * radius * radius
    k.data.size = 2 * radius
    k.rotation_euler = (center - k.location).to_track_quat("-Z", "Y").to_euler()
    bpy.ops.object.light_add(type="AREA", location=center + Vector((2.5, 2.0, 1.2)) * radius)
    r = obj()
    r.data.energy = 90 * radius * radius
    r.data.size = 1.5 * radius
    r.rotation_euler = (center - r.location).to_track_quat("-Z", "Y").to_euler()
    wb.render_still(path, size, size)


def main():
    a = wb.argv()
    out = a[0]
    slugs = list(ICONS) if len(a) < 2 or a[1] == "all" else a[1].split(",")
    size = int(a[2]) if len(a) > 2 else 256
    samples = int(a[3]) if len(a) > 3 else 64
    os.makedirs(out, exist_ok=True)
    for slug in slugs:
        pr.setup(samples=samples)
        view = ICONS[slug][1]() or (0.0, -1.0, 0.42)
        frame_and_render(os.path.join(out, f"{slug}.png"), size, view=view)


def dart_map():
    lines = ["// GENERATED by tools/blender/icons.py --dart. Do not edit by hand.",
             "// Emoji (without variation selectors) -> render slug in",
             "// assets/images/icons3d/<slug>.webp.", "",
             "const Map<String, String> kWBEmojiArt = {"]
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
    seen = set()
    for slug, (emojis, _) in sorted(ICONS.items()):
        # only map icons that are actually rendered and committed
        if not os.path.exists(os.path.join(root, "assets", "images", "icons3d", f"{slug}.webp")):
            continue
        for e in emojis:
            key = e.replace("️", "").replace("‍", "")
            if key in seen:  # a const map literal must not repeat keys
                continue
            seen.add(key)
            lines.append(f"  '{key}': '{slug}',")
    lines.append("};")
    print("\n".join(lines))


# ── builders: see icons_library section below ─────────────────────────────

@icon("crystal_ball", "🔮")
def _crystal_ball():
    s = wb.uv_sphere(0.8, loc=(0, 0, 0.55))
    wb.assign(s, pr.dispersive_glass("Ball", ior=1.5, spread=0.01))
    core = wb.uv_sphere(0.28, loc=(0, 0, 0.55))
    wb.assign(core, mat_basic("Mist", "#6D28D9", emission="#8B5CF6", strength=1.2, rough=1))
    base = lathe([(0.0, -0.45), (0.55, -0.45), (0.6, -0.38), (0.42, -0.25), (0.36, -0.05),
                  (0.5, 0.0), (0.46, 0.05), (0.0, 0.05)], "Stand")
    wb.assign(base, pr.metal("Brass", "#D9A54A", rough=0.22))


@icon("moon", "🌙", "🌛", "🌜", "🌕", "🌝", "🌖", "🌗", "🌘", "🌑", "🌒", "🌓", "🌔")
def _moon():
    textured_sphere("Moon", "2k_moon.jpg", 1.0, rough=0.95)
    pr.sun((1.0, 0.25, 0.2), energy=6.0)  # light from the side -> crescent
    bpy.context.scene["no_studio"] = True
    bpy.context.scene.world.node_tree.nodes["Background"].inputs[1].default_value = 0.08
    return (0.0, -1.0, 0.1)


@icon("sun", "☀", "🌞", "🔆")
def _sun():
    textured_sphere("Sun", "2k_sun.jpg", 1.0, emission=1.6)
    bpy.context.scene["no_studio"] = True
    return (0.0, -1.0, 0.1)


@icon("earth", "🌍", "🌎", "🌏", "🗺")
def _earth():
    pr.earth(1.0, sun_dir=(-0.75, -0.55, 0.35))
    pr.sun((-0.75, -0.55, 0.35), energy=4.5)
    bpy.context.scene["no_studio"] = True
    bpy.context.scene.world.node_tree.nodes["Background"].inputs[1].default_value = 0.05
    return (0.0, -1.0, 0.15)


@icon("saturn", "🪐")
def _saturn():
    p = textured_sphere("Saturn", "2k_saturn.jpg", 0.8, rough=0.7)
    ring = lathe([(1.05, 0.0), (1.9, 0.0)], "Rings", segments=256)
    m, n, l = wb.new_mat("Rings")
    b = n["Principled BSDF"]
    t = n.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(pr.tex_path("2k_saturn_ring_alpha.png"), check_existing=True)
    tc = n.new("ShaderNodeTexCoord")
    ln = n.new("ShaderNodeVectorMath")
    ln.operation = "LENGTH"
    l.new(tc.outputs["Object"], ln.inputs[0])
    mr = n.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value = 1.05
    mr.inputs["From Max"].default_value = 1.9
    l.new(ln.outputs["Value"], mr.inputs["Value"])
    cmb = n.new("ShaderNodeCombineXYZ")
    l.new(mr.outputs["Result"], cmb.inputs["X"])
    cmb.inputs["Y"].default_value = 0.5
    l.new(cmb.outputs[0], t.inputs["Vector"])
    l.new(t.outputs["Color"], b.inputs["Base Color"])
    l.new(t.outputs["Alpha"], b.inputs["Alpha"])
    b.inputs["Roughness"].default_value = 0.8
    wb.assign(ring, m)
    for o in (p, ring):
        o.rotation_euler = (math.radians(14), math.radians(-20), 0)
    pr.sun((-0.6, -0.6, 0.5), energy=4.5)
    bpy.context.scene["no_studio"] = True
    return (0.0, -1.0, 0.3)

@icon("star", "⭐", "🌟")
def _star():
    s = star_mesh()
    s.modifiers.new("b", "BEVEL").width = 0.01
    wb.assign(s, pr.metal("Gold", "#F2C255", rough=0.12, brushed=False))
    s.rotation_euler = (0, 0, math.radians(8))


@icon("sparkles", "✨", "💫", "🎇")
def _sparkles():
    glass = pr.dispersive_glass("Spark", ior=1.6, spread=0.03)
    for (x, z, sc) in [(0, 0, 1.0), (0.85, 0.75, 0.45), (-0.7, 0.8, 0.32)]:
        s = star_mesh(4, sc, sc * 0.22, sc * 0.18)
        s.location = (x, 0, z)
        wb.assign(s, glass)
    for (x, z) in [(0.3, -0.6), (-0.5, -0.3)]:
        d = wb.uv_sphere(0.05, loc=(x, 0, z))
        wb.assign(d, mat_basic("Glint", "#FFF7D6", emission="#FFF2C2", strength=12))
    pr.backlit_glass()


@icon("gem", "💎")
def _gem():
    # round brilliant: 8-fold crown (table + bezel) over a pavilion point
    verts, faces = [(0, 0, -0.75)], []
    rings = [(1.0, 0.0), (0.98, 0.04), (0.62, 0.32)]
    k = 16
    for r, z in rings:
        for i in range(k):
            a = 2 * math.pi * (i + (0.5 if z > 0.1 else 0)) / k
            verts.append((r * math.cos(a), r * math.sin(a), z))
    for i in range(k):
        j = (i + 1) % k
        faces.append((0, 1 + j, 1 + i))
        for ri in range(2):
            a0, b0 = 1 + ri * k, 1 + (ri + 1) * k
            faces.append((a0 + i, a0 + j, b0 + j, b0 + i))
    faces.append(tuple(1 + 2 * k + i for i in range(k)))
    me = bpy.data.meshes.new("Gem")
    me.from_pydata(verts, [], faces)
    o = bpy.data.objects.new("Gem", me)
    bpy.context.collection.objects.link(o)
    o.rotation_euler = (math.radians(-18), 0, 0)
    wb.assign(o, pr.dispersive_glass("Diamond", tint="#EAF6FF", ior=2.42, spread=0.04,
                                     absorb="#9BD3FF", density=0.6))
    pr.backlit_glass()


@icon("candle", "🕯")
def _candle():
    c = lathe([(0.0, 0.0), (0.42, 0.0), (0.44, 0.04), (0.44, 1.35), (0.40, 1.42), (0.2, 1.38),
               (0.0, 1.36)], "Wax")
    wb.assign(c, mat_basic("Wax", "#F3E6CF", rough=0.45, subsurface=0.8))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.012, depth=0.14, location=(0, 0, 1.43))
    wb.assign(obj(), mat_basic("Wick", "#1A1410", rough=0.9))
    flame((0, 0, 1.6), 1.0)
    bpy.context.scene.world.node_tree.nodes["Background"].inputs[1].default_value = 0.35


@icon("tarot", "🃏", "🎴", "🂠")
def _tarot():
    bpy.ops.mesh.primitive_cube_add(size=1)
    c = obj()
    c.scale = (0.7, 0.012, 1.2)
    c.modifiers.new("b", "BEVEL").width = 0.03
    m, n, l = wb.new_mat("CardBack")
    b = n["Principled BSDF"]
    tc = n.new("ShaderNodeTexCoord")
    vo = n.new("ShaderNodeTexVoronoi")
    vo.feature = "DISTANCE_TO_EDGE"
    vo.inputs["Scale"].default_value = 9
    l.new(tc.outputs["Object"], vo.inputs["Vector"])
    th = n.new("ShaderNodeMath")
    th.operation = "LESS_THAN"
    th.inputs[1].default_value = 0.03
    l.new(vo.outputs["Distance"], th.inputs[0])
    mx = n.new("ShaderNodeMix")
    mx.data_type = "RGBA"
    mx.inputs["A"].default_value = wb.hex_rgb("#141B4D")
    mx.inputs["B"].default_value = wb.hex_rgb("#E8C46A")
    l.new(th.outputs[0], mx.inputs["Factor"])
    l.new(mx.outputs["Result"], b.inputs["Base Color"])
    l.new(th.outputs[0], b.inputs["Metallic"])
    b.inputs["Roughness"].default_value = 0.35
    wb.assign(c, m)
    c.rotation_euler = (0, math.radians(8), math.radians(-24))
    back = c.copy()
    back.data = c.data.copy()
    bpy.context.collection.objects.link(back)
    back.location = (-0.35, 0.25, -0.05)
    back.rotation_euler = (0, math.radians(-10), math.radians(-34))
    return (0.15, -1.0, 0.3)


@icon("book", "📖", "📚", "📕", "📗", "📘", "📙", "📓", "📔")
def _book():
    bpy.ops.mesh.primitive_cube_add(size=1)
    cover = obj()
    cover.scale = (0.8, 1.1, 0.2)
    cover.modifiers.new("b", "BEVEL").width = 0.025
    wb.assign(cover, pr.polished_stone("Leather", [(0.0, "#3A1A12"), (1.0, "#5C2A1A")], scale=40,
                                       rough=0.55))
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0.03, 0, 0))
    pages = obj()
    pages.scale = (0.76, 1.06, 0.17)
    wb.assign(pages, mat_basic("Pages", "#EFE4C8", rough=0.8))
    t = text3d("✦", 0.5, 0.01, 0.003)
    t.rotation_euler = (0, 0, 0)
    t.location = (0, 0, 0.101)
    wb.assign(t, pr.metal("GoldFoil", "#E2B85A", rough=0.2))
    for o in (cover, pages, t):
        o.rotation_euler[2] += math.radians(25)
    return (0.0, -0.8, 0.8)


@icon("scroll", "📜")
def _scroll():
    m = pr.polished_stone("Parchment", [(0.0, "#B8925A"), (0.6, "#DCC28C"), (1.0, "#F0DFB4")],
                          scale=8, rough=0.85)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.32, depth=1.8, vertices=96,
                                        rotation=(0, math.radians(90), 0))
    roll = obj()
    wb.smooth(roll)
    wb.assign(roll, m)
    for x in (-0.95, 0.95):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.06, depth=0.2, location=(x, 0, 0),
                                            rotation=(0, math.radians(90), 0))
        wb.assign(obj(), pr.metal("Brass", "#C9953F", rough=0.25))
    bpy.ops.mesh.primitive_torus_add(major_radius=0.335, minor_radius=0.03,
                                     rotation=(0, math.radians(90), 0))
    wb.assign(obj(), mat_basic("Ribbon", "#8B1E2B", rough=0.5, sheen=1.0))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.14, depth=0.05, vertices=48, location=(0, -0.34, 0),
                                        rotation=(math.radians(90), 0, 0))
    seal = obj()
    seal.modifiers.new("b", "BEVEL").width = 0.02
    wb.assign(seal, mat_basic("Wax", "#9B111E", rough=0.3, coat=1.0))
    for o in bpy.context.scene.objects:
        if o.type == "MESH":
            o.rotation_euler[2] += math.radians(-15)
    return (0.0, -1.0, 0.45)

@icon("key", "🗝", "🔑")
def _key():
    brass = pr.metal("OldBrass", "#B8893A", rough=0.3)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.32, minor_radius=0.07, location=(-0.9, 0, 0),
                                     rotation=(math.radians(90), 0, 0))
    wb.assign(obj(), brass)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.06, depth=1.5, location=(0.15, 0, 0),
                                        rotation=(0, math.radians(90), 0))
    wb.assign(obj(), brass)
    for x, h in [(0.72, 0.32), (0.55, 0.22)]:
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x, 0, -h / 2 - 0.03))
        b = obj()
        b.scale = (0.1, 0.06, h)
        wb.assign(b, brass)
    for o in bpy.context.scene.objects:
        if o.type == "MESH":
            o.rotation_euler[1] += math.radians(-25)


@icon("hourglass", "⏳", "⌛")
def _hourglass():
    g = lathe([(0.0, -0.9), (0.45, -0.88), (0.5, -0.6), (0.3, -0.2), (0.07, 0.0), (0.3, 0.2),
               (0.5, 0.6), (0.45, 0.88), (0.0, 0.9)], "Glass")
    wb.assign(g, pr.dispersive_glass("HGlass", ior=1.5, spread=0.01))
    sand = lathe([(0.0, -0.88), (0.43, -0.86), (0.4, -0.62), (0.0, -0.45)], "Sand")
    wb.assign(sand, mat_basic("Sand", "#D9B26B", rough=0.9))
    sand2 = lathe([(0.0, 0.05), (0.18, 0.15), (0.32, 0.35), (0.0, 0.35)], "Sand2")
    wb.assign(sand2, mat_basic("Sand", "#D9B26B", rough=0.9))
    wood = pr.polished_stone("Walnut", [(0.0, "#3B2314"), (1.0, "#6B4226")], kind="wave", scale=3,
                             rough=0.35)
    for z in (-0.98, 0.98):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.62, depth=0.12, location=(0, 0, z))
        wb.assign(obj(), wood)
    for i in range(3):
        a = 2 * math.pi * i / 3
        bpy.ops.mesh.primitive_cylinder_add(radius=0.035, depth=1.9,
                                            location=(0.55 * math.cos(a), 0.55 * math.sin(a), 0))
        wb.assign(obj(), pr.metal("Brass", "#D9A54A", rough=0.25))


@icon("compass", "🧭")
def _compass():
    pr.backlit_glass()
    case = lathe([(0.0, -0.1), (0.95, -0.1), (1.0, -0.05), (1.0, 0.1), (0.92, 0.12), (0.9, 0.05),
                  (0.0, 0.05)], "Case")
    wb.assign(case, pr.metal("Brass", "#C9953F", rough=0.22))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.9, depth=0.01, location=(0, 0, 0.055))
    wb.assign(obj(), mat_basic("Dial", "#EFE6D2", rough=0.6))
    nd = star_mesh(2, 0.75, 0.08, 0.02, "Needle")
    nd.rotation_euler = (math.radians(90), 0, math.radians(30))
    nd.location = (0, 0, 0.08)
    wb.assign(nd, mat_basic("Needle", "#B91C1C", rough=0.3, metallic=0.4))
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.9, location=(0, 0, -0.66))
    dome = obj()
    dome.scale = (1, 1, 0.25)
    dome.location = (0, 0, 0.06)
    wb.assign(dome, pr.dispersive_glass("Cover", ior=1.5, spread=0.005))
    return (0.0, -0.7, 0.9)


@icon("heart", "❤", "💖", "💗", "💜", "💕", "🧡", "💚", "💙", "🤍", "💝", "💞")
def _heart():
    # puffy heart: metaballs along the classic heart curve plus a filled core
    mb = bpy.data.metaballs.new("Heart")
    mb.resolution = 0.04
    mb.render_resolution = 0.02
    o = bpy.data.objects.new("Heart", mb)
    bpy.context.collection.objects.link(o)
    for i in range(40):
        t = 2 * math.pi * i / 40
        x = 16 * math.sin(t) ** 3 / 17
        z = (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)) / 17
        e = mb.elements.new()
        e.co = (x * 0.8, 0, z * 0.8)
        e.radius = 0.32
    for (x, z, r) in [(-0.3, 0.05, 0.5), (0.3, 0.05, 0.5), (0, -0.3, 0.45)]:
        e = mb.elements.new()
        e.co = (x, 0, z)
        e.radius = r
    o.scale = (1, 0.7, 1)
    o.rotation_euler = (0, 0, math.radians(-12))
    wb.assign(o, pr.dispersive_glass("RoseQuartz", tint="#FFE4EE", ior=1.54, spread=0.006,
                                     absorb="#FF5C9A", density=2.0, rough=0.05))
    pr.backlit_glass()
    return (0.15, -1.0, 0.2)

@icon("lotus", "🪷", "🌸", "🌺", "💮")
def _lotus():
    petal_m = mat_basic("Petal", "#F9C6DA", rough=0.5, subsurface=0.6)
    for ring, (n, r, tilt, sc) in enumerate([(8, 0.55, 30, 1.0), (8, 0.38, 55, 0.85), (6, 0.2, 75, 0.7)]):
        for i in range(n):
            a = 2 * math.pi * (i + ring * 0.5) / n
            bpy.ops.mesh.primitive_uv_sphere_add(radius=0.45 * sc, segments=48, ring_count=24)
            p = obj()
            p.scale = (0.42, 0.16, 1.0)
            wb.smooth(p)
            p.rotation_euler = (0, math.radians(90 - tilt), a)
            p.location = (r * math.cos(a), r * math.sin(a), 0.25 + ring * 0.08)
            sd = p.modifiers.new("taper", "SIMPLE_DEFORM")
            sd.deform_method = "TAPER"
            sd.factor = -0.6
            wb.assign(p, petal_m)
    c = wb.uv_sphere(0.16, loc=(0, 0, 0.45))
    wb.assign(c, mat_basic("Seed", "#E9C24A", rough=0.6))
    return (0.0, -1.0, 0.75)


@icon("yin_yang", "☯")
def _yinyang():
    bpy.ops.mesh.primitive_cylinder_add(radius=1.0, depth=0.18, vertices=128)
    d = obj()
    bv = d.modifiers.new("b", "BEVEL")
    bv.width = 0.04
    bv.segments = 4
    m, n, l = wb.new_mat("YinYang")
    b = n["Principled BSDF"]
    tc = n.new("ShaderNodeTexCoord")
    sep = n.new("ShaderNodeSeparateXYZ")
    l.new(tc.outputs["Object"], sep.inputs[0])

    def dist_to(cy):
        cmb = n.new("ShaderNodeCombineXYZ")
        l.new(sep.outputs["X"], cmb.inputs["X"])
        l.new(sep.outputs["Y"], cmb.inputs["Y"])
        v = n.new("ShaderNodeVectorMath")
        v.operation = "DISTANCE"
        v.inputs[1].default_value = (0, cy, 0)
        l.new(cmb.outputs[0], v.inputs[0])
        return v.outputs["Value"]

    def lt(x, c):
        m_ = n.new("ShaderNodeMath")
        m_.operation = "LESS_THAN"
        m_.inputs[1].default_value = c
        l.new(x, m_.inputs[0])
        return m_.outputs[0]

    def op(kind, a_, b_):
        m_ = n.new("ShaderNodeMath")
        m_.operation = kind
        l.new(a_, m_.inputs[0])
        l.new(b_, m_.inputs[1])
        return m_.outputs[0]

    dt, db = dist_to(0.5), dist_to(-0.5)
    left = lt(sep.outputs["X"], 0.0)
    in_top, in_bot = lt(dt, 0.5), lt(db, 0.5)
    dot_top, dot_bot = lt(dt, 0.13), lt(db, 0.13)
    not_bot = n.new("ShaderNodeMath")
    not_bot.operation = "SUBTRACT"
    not_bot.inputs[0].default_value = 1.0
    l.new(in_bot, not_bot.inputs[1])
    black = op("MULTIPLY", op("MAXIMUM", left, in_top), not_bot.outputs[0])
    nt = n.new("ShaderNodeMath")
    nt.operation = "SUBTRACT"
    nt.inputs[0].default_value = 1.0
    l.new(dot_top, nt.inputs[1])
    black = op("MAXIMUM", op("MULTIPLY", black, nt.outputs[0]), dot_bot)
    rp = n.new("ShaderNodeValToRGB")
    rp.color_ramp.elements[0].color = wb.hex_rgb("#F4F1EA")
    rp.color_ramp.elements[1].color = wb.hex_rgb("#0B0B0D")
    l.new(black, rp.inputs["Fac"])
    l.new(rp.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.12
    b.inputs["Coat Weight"].default_value = 1.0
    wb.assign(d, m)
    d.rotation_euler = (math.radians(90), 0, math.radians(-20))
    return (0.15, -1.0, 0.2)

@icon("drop", "💧", "💦")
def _drop():
    prof = []
    for i in range(41):
        t = math.pi * i / 40          # 0 = tip, pi = bottom
        r = 0.75 * math.sin(t) * (1 - math.cos(t)) / 2 ** 0.5 * 0.9
        z = 0.95 * math.cos(t)
        prof.append((max(r, 0.0), z + 0.0))
    prof[0] = (0.0, prof[0][1])
    prof[-1] = (0.0, prof[-1][1])
    o = lathe(prof, "Drop")
    wb.assign(o, pr.dispersive_glass("Water", tint="#F0FBFF", ior=1.333, spread=0.004,
                                     absorb="#4FB3FF", density=1.2))
    pr.backlit_glass()

@icon("fire", "🔥")
def _fire():
    # volumetric flame: noise density shaped by a vertical gradient,
    # emission from blackbody temperature (like real fire)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1.0, segments=48, ring_count=24, location=(0, 0, 0.4))
    dom = obj()
    dom.scale = (0.55, 0.55, 1.2)
    m, n, l = wb.new_mat("Fire")
    n.remove(n["Principled BSDF"])
    tc = n.new("ShaderNodeTexCoord")
    sep = n.new("ShaderNodeSeparateXYZ")
    l.new(tc.outputs["Object"], sep.inputs[0])
    no = n.new("ShaderNodeTexNoise")
    no.inputs["Scale"].default_value = 3.5
    no.inputs["Detail"].default_value = 8
    no.inputs["Distortion"].default_value = 1.2
    l.new(tc.outputs["Object"], no.inputs["Vector"])
    ln = n.new("ShaderNodeVectorMath")
    ln.operation = "LENGTH"
    cmb = n.new("ShaderNodeCombineXYZ")
    l.new(sep.outputs["X"], cmb.inputs["X"])
    l.new(sep.outputs["Y"], cmb.inputs["Y"])
    l.new(cmb.outputs[0], ln.inputs[0])
    # radius allowed shrinks with height -> flame shape
    hz = n.new("ShaderNodeMapRange")
    hz.inputs["From Min"].default_value = -1.0
    hz.inputs["From Max"].default_value = 1.0
    hz.inputs["To Min"].default_value = 1.05
    hz.inputs["To Max"].default_value = 0.0
    l.new(sep.outputs["Z"], hz.inputs["Value"])
    sub = n.new("ShaderNodeMath")
    sub.operation = "SUBTRACT"
    l.new(hz.outputs["Result"], sub.inputs[0])
    l.new(ln.outputs["Value"], sub.inputs[1])
    nz = n.new("ShaderNodeMath")
    nz.operation = "MULTIPLY_ADD"
    nz.inputs[1].default_value = 0.5
    l.new(no.outputs["Fac"], nz.inputs[0])
    l.new(sub.outputs[0], nz.inputs[2])
    den = n.new("ShaderNodeMath")
    den.operation = "MAXIMUM"
    den.inputs[1].default_value = 0.0
    l.new(nz.outputs[0], den.inputs[0])
    den2 = n.new("ShaderNodeMath")
    den2.operation = "SUBTRACT"
    den2.inputs[1].default_value = 0.08
    den2.use_clamp = True
    l.new(den.outputs[0], den2.inputs[0])
    temp = n.new("ShaderNodeMapRange")
    temp.inputs["From Min"].default_value = 0.0
    temp.inputs["From Max"].default_value = 0.5
    temp.inputs["To Min"].default_value = 1100
    temp.inputs["To Max"].default_value = 2300
    l.new(den2.outputs[0], temp.inputs["Value"])
    vol = n.new("ShaderNodeVolumePrincipled")
    vol.inputs["Color"].default_value = (0.05, 0.03, 0.02, 1)
    dmul = n.new("ShaderNodeMath")
    dmul.operation = "MULTIPLY"
    dmul.inputs[1].default_value = 12.0
    l.new(den2.outputs[0], dmul.inputs[0])
    l.new(dmul.outputs[0], vol.inputs["Density"])
    l.new(den2.outputs[0], vol.inputs["Blackbody Intensity"])
    l.new(temp.outputs["Result"], vol.inputs["Temperature"])
    l.new(vol.outputs[0], n["Material Output"].inputs["Volume"])
    vol.inputs["Blackbody Intensity"].default_value = 1.0
    mul = n.new("ShaderNodeMath")
    mul.operation = "MULTIPLY"
    mul.inputs[1].default_value = 16.0
    l.new(den2.outputs[0], mul.inputs[0])
    l.new(mul.outputs[0], vol.inputs["Blackbody Intensity"])
    wb.assign(dom, m)
    bpy.ops.object.light_add(type="POINT", location=(0, 0, 0.2))
    pl = obj()
    pl.data.energy = 80
    pl.data.color = wb.hex_rgb("#FF9A3D")[:3]
    for ang in (20, -25, 70):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.1, depth=1.3, location=(0, 0, -0.75),
                                            rotation=(0, math.radians(82), math.radians(ang)))
        wb.assign(obj(), pr.polished_stone("Log", [(0.0, "#1A0F08"), (0.7, "#3B2414"), (1.0, "#C2410C")],
                                           kind="voronoi", scale=10, rough=0.9))
    flame((0, 0, -0.35), scale=3.2)
    bpy.context.scene.cycles.volume_step_rate = 0.5
    bpy.context.scene.world.node_tree.nodes["Background"].inputs[1].default_value = 0.15
    bpy.context.scene["no_studio"] = True
    return (0.0, -1.0, 0.25)

@icon("leaf", "🍃", "🌿", "🌱", "☘", "🍀")
def _leaf():
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1.0, segments=64, ring_count=32)
    lf = obj()
    lf.scale = (0.45, 0.04, 1.0)
    sd = lf.modifiers.new("bend", "SIMPLE_DEFORM")
    sd.deform_method = "BEND"
    sd.deform_axis = "X"
    sd.angle = math.radians(40)
    wb.smooth(lf)
    m = pr.polished_stone("Leaf", [(0.0, "#1F5A2A"), (0.5, "#2F7D3A"), (1.0, "#4CAF50")], kind="wave",
                          scale=2, rough=0.4, subsurface=0.4)
    wb.assign(lf, m)
    tube_along([(0, -0.05, -1.25), (0, -0.04, -0.9), (0, -0.03, 0.0), (0, -0.02, 0.9)], 0.02, "Vein")
    wb.assign(obj() if False else bpy.data.objects["Vein"], mat_basic("Vein", "#A5D67A", rough=0.5))
    for o in (lf, bpy.data.objects["Vein"]):
        o.rotation_euler = (0, math.radians(-35), math.radians(10))


@icon("infinity", "♾")
def _infinity():
    pts = []
    for i in range(32):
        t = 2 * math.pi * i / 32
        d = 1 + math.sin(t) ** 2
        pts.append((1.2 * math.cos(t) / d, 0.12 * math.sin(2 * t), 1.2 * math.sin(t) * math.cos(t) / d))
    o = tube_along(pts, 0.09, "Inf", cyclic=True)
    wb.assign(o, pr.metal("Gold", "#F2C255", rough=0.12, brushed=False))
    return (0.0, -1.0, 0.25)


@icon("bowl", "🎵", "🎶", "🔔", "🥣")
def _bowl():
    b = lathe([(0.0, 0.0), (0.45, 0.0), (0.85, 0.2), (1.0, 0.55), (0.98, 0.6), (0.92, 0.58),
               (0.8, 0.25), (0.42, 0.06), (0.0, 0.06)], "Bowl")
    wb.assign(b, pr.metal("Bronze", "#B07A3A", rough=0.28))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.06, depth=1.3, location=(0.9, -0.3, 0.75),
                                        rotation=(0, math.radians(70), math.radians(-20)))
    wb.assign(obj(), pr.polished_stone("Wood", [(0.0, "#5A3A22"), (1.0, "#8A5A35")], kind="wave",
                                       scale=4, rough=0.45))
    bpy.ops.mesh.primitive_torus_add(major_radius=0.7, minor_radius=0.12, location=(0, 0, -0.05))
    wb.assign(obj(), mat_basic("Cushion", "#7A1F3D", rough=0.7, sheen=1.0))
    return (0.0, -1.0, 0.6)


@icon("mala", "📿")
def _mala():
    wood = pr.polished_stone("Rudraksha", [(0.0, "#3E2414"), (1.0, "#7A4A2A")], kind="voronoi",
                             scale=18, rough=0.5)
    n = 36
    for i in range(n):
        a = 2 * math.pi * i / n
        r = 0.9
        x, z = r * math.cos(a), r * math.sin(a) * 1.15
        wb.assign(wb.uv_sphere(0.075, seg=32, rings=16, loc=(x, 0, z)), wood)
    g = wb.uv_sphere(0.12, loc=(0, 0, -1.13))
    wb.assign(g, pr.metal("Guru", "#E2B85A", rough=0.2))
    for i in range(5):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.025, depth=0.35,
                                            location=(0.02 * (i - 2), 0, -1.45))
        wb.assign(obj(), mat_basic("Tassel", "#B5122E", rough=0.8, sheen=1.0))


@icon("hexagram", "✡", "🔯")
def _hexagram():
    gold = pr.metal("Gold", "#F2C255", rough=0.14)
    for rot in (0, 180):
        pts = []
        for i in range(3):
            a = math.radians(90 + rot + i * 120)
            pts.append((math.cos(a), 0, math.sin(a)))
        o = tube_along(pts + pts[:1], 0.07, f"Tri{rot}", cyclic=False, resolution=2)
        o.data.splines[0].order_u = 2
        wb.assign(o, gold)
        o.location[1] = 0.04 if rot else -0.04
    return (0.1, -1.0, 0.2)


@icon("atom", "⚛")
def _atom():
    import world_orbs as orbs
    piv = wb.pivot()
    orbs.build_ursprung(piv)


@icon("amethyst", "🔷", "🟣")
def _amethyst():
    import world_orbs as orbs
    orbs.amethyst_cluster(1.0)
    pr.backlit_glass()


@icon("meditation", "🧘", "🧘‍♀", "🧘‍♂")
def _meditation():
    import chakra_body as cb
    cb.build(wb.pivot())
    return (0.0, -1.0, 0.1)


@icon("lightning", "⚡")
def _lightning():
    pts2d = [(0.15, 1.0), (-0.45, -0.05), (-0.02, -0.05), (-0.2, -1.0), (0.48, 0.18), (0.05, 0.18),
             (0.35, 1.0)]
    verts = [(x, -0.12, z) for x, z in pts2d] + [(x, 0.12, z) for x, z in pts2d]
    k = len(pts2d)
    faces = [tuple(range(k)), tuple(range(2 * k - 1, k - 1, -1))]
    for i in range(k):
        j = (i + 1) % k
        faces.append((i, j, k + j, k + i))
    me = bpy.data.meshes.new("Bolt")
    me.from_pydata(verts, [], faces)
    o = bpy.data.objects.new("Bolt", me)
    bpy.context.collection.objects.link(o)
    o.modifiers.new("b", "BEVEL").width = 0.03
    wb.assign(o, mat_basic("Bolt", "#FFD54A", metallic=1.0, rough=0.15, emission="#FFC233",
                           strength=1.5))


@icon("spiral", "🌀")
def _spiral():
    pts = []
    for i in range(70):
        t = i / 69 * 4 * math.pi
        r = 0.08 * math.exp(0.3063 * t)  # golden spiral growth
        pts.append((r * math.cos(t), 0, r * math.sin(t)))
    o = tube_along(pts, 0.07, "Spiral")
    wb.assign(o, pr.metal("Gold", "#F2C255", rough=0.12, brushed=False))
    return (0.0, -1.0, 0.25)


@icon("eye", "👁", "👀", "🧿")
def _eye():
    # nazar amulet: stacked glass discs, each one in front of the previous
    layers = [(1.0, "#1D4ED8"), (0.66, "#F8FAFC"), (0.46, "#7DB7FF"), (0.24, "#0B0B0D")]
    for i, (r, col) in enumerate(layers):
        bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=0.12, vertices=128,
                                            location=(0, -0.08 * i, 0),
                                            rotation=(math.radians(90), 0, 0))
        o = obj()
        bv = o.modifiers.new("b", "BEVEL")
        bv.width = 0.05
        bv.segments = 5
        wb.smooth(o)
        wb.assign(o, mat_basic(f"Nazar{i}", col, rough=0.05, coat=1.0))
    return (0.15, -1.0, 0.15)

@icon("dna", "🧬")
def _dna():
    for ph, col in [(0, "#60A5FA"), (math.pi, "#C084FC")]:
        pts = [(0.45 * math.cos(t / 6 + ph), 0.45 * math.sin(t / 6 + ph), -1.1 + t * 0.055)
               for t in range(41)]
        o = tube_along(pts, 0.06, "Strand")
        wb.assign(o, mat_basic("S" + col, col, rough=0.1, coat=1.0, metallic=0.3))
    for t in range(0, 41, 3):
        z = -1.1 + t * 0.055
        a = t / 6
        bpy.ops.mesh.primitive_cylinder_add(radius=0.025, depth=0.9, location=(0, 0, z),
                                            rotation=(0, math.radians(90), a))
        wb.assign(obj(), pr.metal("Rung", "#E8EEF2", rough=0.15))


@icon("numbers", "🔢", "🔟", "#️⃣")
def _numbers():
    gold = pr.metal("Gold", "#F2C255", rough=0.14)
    for i, ch in enumerate("137"):
        t = text3d(ch, 1.0, 0.18, 0.025)
        t.location = ((i - 1) * 0.7, 0.1 * abs(i - 1), 0.1 * (1 - abs(i - 1)))
        t.rotation_euler = (math.radians(90), 0, math.radians((i - 1) * -12))
        wb.assign(t, gold)
    return (0.0, -1.0, 0.25)


@icon("chakras", "🌈")
def _chakras():
    cols = ["#EF4444", "#F97316", "#FACC15", "#22C55E", "#38BDF8", "#6366F1", "#C084FC"]
    for i, c in enumerate(cols):
        a = math.radians(180 - i * 30)
        s = wb.uv_sphere(0.24, loc=(1.1 * math.cos(a), 0, 1.1 * math.sin(a)))
        wb.assign(s, pr.dispersive_glass("Ch" + c, tint="#FFFFFF", absorb=c, density=5.0))
    pr.backlit_glass()
    return (0.0, -1.0, 0.2)



# ── second batch: every Spirit-grid / card emoji ──────────────────────────

SERIF = "/usr/share/fonts/truetype/freefont/FreeSerifBold.ttf"
DEJAVU = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def _rune_stone(strokes, slug):
    """River pebble with a carved, gold-filled rune made of straight strokes."""
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1.0, segments=96, ring_count=48)
    st = obj()
    st.scale = (0.85, 0.32, 1.0)
    d = st.modifiers.new("d", "DISPLACE")
    tx = bpy.data.textures.new("pebble" + slug, "CLOUDS")
    tx.noise_scale = 0.8
    d.texture = tx
    d.strength = 0.06
    wb.smooth(st)
    wb.assign(st, pr.polished_stone("Pebble", [(0.0, "#1C1D20"), (0.5, "#2F3135"), (1.0, "#45474B")],
                                    scale=6, rough=0.6))
    gold = pr.metal("RuneGold", "#E9B949", rough=0.2)
    for a, b in strokes:
        o = tube_along([(a[0], -0.33, a[1]), (b[0], -0.33, b[1])], 0.045, "Stroke", resolution=2)
        o.data.splines[0].order_u = 2
        wb.assign(o, gold)
    return (0.1, -1.0, 0.15)


@icon("rune_raido", "ᚱ")
def _rune_r():
    return _rune_stone([((-0.25, 0.6), (-0.25, -0.6)), ((-0.25, 0.6), (0.25, 0.3)),
                        ((0.25, 0.3), (-0.25, 0.05)), ((-0.25, 0.05), (0.28, -0.6))], "r")


@icon("rune_fehu", "ᚠ")
def _rune_f():
    return _rune_stone([((-0.2, 0.6), (-0.2, -0.6)), ((-0.2, 0.3), (0.3, 0.6)),
                        ((-0.2, -0.02), (0.3, 0.28))], "f")


@icon("om", "🕉", "ॐ")
def _om():
    t = text3d("ॐ", 1.6, 0.16, 0.025, font=SERIF)
    wb.assign(t, pr.metal("OmGold", "#F2C255", rough=0.15))
    bpy.ops.mesh.primitive_cylinder_add(radius=1.05, depth=0.08, vertices=128, location=(0, 0.12, 0),
                                        rotation=(math.radians(90), 0, 0))
    disc = obj()
    disc.modifiers.new("b", "BEVEL").width = 0.03
    wb.assign(disc, pr.polished_stone("OmBack", [(0.0, "#3B0764"), (0.6, "#5B21B6"), (1.0, "#7C3AED")],
                                      scale=4, rough=0.25))
    return (0.0, -1.0, 0.15)


@icon("pisces", "♓", "♈", "♉", "♊", "♋", "♌", "♍", "♎", "♏", "♐", "♑", "♒")
def _zodiac():
    # brass astrolabe ring with the glyph in the middle
    brass = pr.metal("Astro", "#C9953F", rough=0.22)
    for r, w in [(1.0, 0.06), (0.82, 0.03)]:
        bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=w, major_segments=128,
                                         rotation=(math.radians(90), 0, 0))
        wb.assign(obj(), brass)
    for i in range(12):
        a = i * math.pi / 6
        bpy.ops.mesh.primitive_cube_add(size=1, location=(0.91 * math.cos(a), 0, 0.91 * math.sin(a)),
                                        rotation=(0, -a, 0))
        o = obj()
        o.scale = (0.12, 0.03, 0.025)
        wb.assign(o, brass)
    t = text3d("♓", 1.0, 0.1, 0.02, font=DEJAVU)
    wb.assign(t, pr.metal("ZGold", "#F2C255", rough=0.12))
    return (0.0, -1.0, 0.2)


@icon("drum", "🥁", "🪘")
def _drum():
    shell = lathe([(0.0, -0.55), (0.82, -0.55), (0.9, -0.3), (0.92, 0.0), (0.9, 0.3), (0.85, 0.5),
                   (0.0, 0.5)], "Drum")
    wb.assign(shell, pr.polished_stone("Wood", [(0.0, "#4A2412"), (0.5, "#6B3519"), (1.0, "#8A4B24")],
                                       scale=2, rough=0.35))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.86, depth=0.02, vertices=128, location=(0, 0, 0.51))
    wb.assign(obj(), mat_basic("Hide", "#E9D8B4", rough=0.7, subsurface=0.2))
    for i in range(16):
        a = 2 * math.pi * i / 16
        o = tube_along([(0.86 * math.cos(a), 0.86 * math.sin(a), 0.5),
                        (0.92 * math.cos(a + 0.2), 0.92 * math.sin(a + 0.2), -0.5)], 0.012, "Lace",
                       resolution=2)
        o.data.splines[0].order_u = 2
        wb.assign(o, mat_basic("Lace", "#5A3A1E", rough=0.8))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.035, depth=1.4, location=(0.35, -0.2, 0.95),
                                        rotation=(math.radians(35), math.radians(30), 0))
    wb.assign(obj(), pr.polished_stone("Stick", [(0.0, "#C8A06A"), (1.0, "#E3C08A")], scale=8, rough=0.5))
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.11, location=(0.08, -0.55, 0.42))
    wb.assign(obj(), mat_basic("Felt", "#8B1E2B", rough=0.9, sheen=1.0))
    return (0.0, -1.0, 0.55)


@icon("magnifier", "🔍", "🔎")
def _magnifier():
    bpy.ops.mesh.primitive_torus_add(major_radius=0.62, minor_radius=0.07, major_segments=128,
                                     rotation=(math.radians(90), 0, 0), location=(-0.2, 0, 0.25))
    wb.assign(obj(), pr.metal("MagRim", "#C9953F", rough=0.2))
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1.0, segments=96, ring_count=48, location=(-0.2, 0, 0.25))
    lens = obj()
    lens.scale = (0.6, 0.08, 0.6)
    wb.smooth(lens)
    wb.assign(lens, pr.dispersive_glass("Lens", tint="#F4FBFF", absorb="#BFE3FF", density=0.3))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.09, depth=0.9, location=(0.45, 0, -0.42),
                                        rotation=(0, math.radians(-45), 0))
    h = obj()
    h.modifiers.new("b", "BEVEL").width = 0.03
    wb.assign(h, pr.polished_stone("Handle", [(0.0, "#2A140A"), (0.6, "#5C2E15"), (1.0, "#7A3F1D")],
                                   kind="wave", scale=4, rough=0.3))
    return (0.0, -1.0, 0.2)


@icon("tree", "🌳", "🌲", "🌴")
def _tree():
    bark = pr.polished_stone("Bark", [(0.0, "#2E1C0F"), (0.6, "#4E3320"), (1.0, "#6B4A2E")],
                             kind="wave", scale=8, rough=0.9)
    pts = [(0, 0, -1.0), (0.02, 0, -0.5), (-0.03, 0, 0.0), (0, 0, 0.25)]
    o = tube_along(pts, 0.14, "Trunk")
    wb.assign(o, bark)
    import random
    random.seed(7)
    for i in range(5):
        a = i * 2 * math.pi / 5
        o = tube_along([(0, 0, 0.0), (0.3 * math.cos(a), 0.3 * math.sin(a), 0.35),
                        (0.55 * math.cos(a), 0.55 * math.sin(a), 0.55)], 0.05, "Branch")
        wb.assign(o, bark)
    leaves = mat_basic("Foliage", "#2F7D32", rough=0.6, subsurface=0.3, sheen=0.4)
    for i in range(90):
        th = random.uniform(0, 2 * math.pi)
        ph = random.uniform(0.1, 1.0)
        r = random.uniform(0.12, 0.24)
        loc = (0.65 * math.cos(th) * math.sqrt(1 - ph * ph) * 1.2, 0.65 * math.sin(th) * math.sqrt(1 - ph * ph),
               0.55 + 0.45 * ph)
        bpy.ops.mesh.primitive_ico_sphere_add(radius=r, subdivisions=3, location=loc)
        b = obj()
        dm = b.modifiers.new("d", "DISPLACE")
        tx = bpy.data.textures.get("leafy") or bpy.data.textures.new("leafy", "VORONOI")
        tx.noise_scale = 0.08
        dm.texture = tx
        dm.strength = 0.12
        wb.smooth(b)
        wb.assign(b, leaves)
    for i in range(3):
        a = i * 2.1
        o = tube_along([(0, 0, -0.95), (0.35 * math.cos(a), 0.35 * math.sin(a), -1.02),
                        (0.6 * math.cos(a + 0.3), 0.6 * math.sin(a + 0.3), -1.05)], 0.045, "Root")
        wb.assign(o, bark)
    return (0.0, -1.0, 0.25)


@icon("hamsa", "🪬")
def _hamsa():
    # silver hand of Fatima with a blue glass eye in the palm
    mb = bpy.data.metaballs.new("Hamsa")
    mb.resolution = 0.03
    mb.render_resolution = 0.015
    o = bpy.data.objects.new("Hamsa", mb)
    bpy.context.collection.objects.link(o)
    def ball(x, z, r):
        e = mb.elements.new()
        e.co = (x, 0, z)
        e.radius = r
    for x in [i * 0.08 for i in range(-4, 5)]:
        for z in [i * 0.08 for i in range(-5, 4)]:
            ball(x, z, 0.16)
    for fx, top in [(-0.3, 0.75), (-0.1, 0.95), (0.1, 0.95), (0.3, 0.75)]:
        z = 0.3
        while z < top:
            ball(fx, z, 0.17)
            z += 0.05
    for s in (-1, 1):
        for k in range(6):
            ball(s * (0.42 + k * 0.03), -0.1 - k * 0.07, 0.12)
    o.scale = (1, 0.35, 1)
    wb.assign(o, pr.metal("Silver", "#E6E8EC", rough=0.18))
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.2, segments=64, ring_count=32, location=(0, -0.12, -0.05))
    e = obj()
    e.scale = (1.0, 0.35, 0.7)
    wb.smooth(e)
    wb.assign(e, pr.dispersive_glass("HEye", tint="#E0F2FF", absorb="#1D4ED8", density=6.0))
    pr.backlit_glass()
    return (0.0, -1.0, 0.1)


@icon("rock", "🪨")
def _rock():
    bpy.ops.mesh.primitive_ico_sphere_add(radius=1.0, subdivisions=5)
    r = obj()
    r.scale = (1.1, 0.8, 0.75)
    d = r.modifiers.new("d", "DISPLACE")
    tx = bpy.data.textures.new("rocky", "MUSGRAVE") if hasattr(bpy.types, "MusgraveTexture") else \
        bpy.data.textures.new("rocky", "CLOUDS")
    tx.noise_scale = 0.6
    d.texture = tx
    d.strength = 0.35
    wb.smooth(r)
    wb.assign(r, pr.polished_stone("Schungit", [(0.0, "#121214"), (0.5, "#26272B"), (1.0, "#4A4B50")],
                                   kind="voronoi", scale=5, rough=0.55))
    return (0.0, -1.0, 0.35)


@icon("coin", "🪙", "💰")
def _coin():
    gold = pr.metal("CoinGold", "#E8B54A", rough=0.2, brushed=False)
    for i, (x, z, rx) in enumerate([(-0.35, -0.25, 20), (0.35, 0.05, -15), (0.0, 0.45, 5)]):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.55, depth=0.08, vertices=128, location=(x, i * 0.05, z),
                                            rotation=(math.radians(90 + rx), 0, math.radians(rx)))
        c = obj()
        c.modifiers.new("b", "BEVEL").width = 0.02
        wb.assign(c, gold)
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x, i * 0.05 - 0.05, z),
                                        rotation=(math.radians(90 + rx), 0, math.radians(rx)))
        sq = obj()
        sq.scale = (0.16, 0.16, 0.06)
        wb.assign(sq, mat_basic("Hole", "#1A1206", rough=0.6))
    return (0.0, -1.0, 0.3)


@icon("pendulum", "🪀")
def _pendulum():
    crystal = lathe([(0.0, -0.95), (0.18, -0.55), (0.3, -0.2), (0.28, -0.05), (0.0, 0.0)], "Pend",
                    segments=8)
    for p in crystal.data.polygons:
        p.use_smooth = False
    wb.assign(crystal, pr.dispersive_glass("PendGlass", tint="#FAF5FF", absorb="#A855F7", density=2.5))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.08, depth=0.1, location=(0, 0, 0.04))
    wb.assign(obj(), pr.metal("PendCap", "#E6E8EC", rough=0.15))
    links = [(0, 0, 0.1 + i * 0.09) for i in range(12)]
    for i, l0 in enumerate(links):
        bpy.ops.mesh.primitive_torus_add(major_radius=0.035, minor_radius=0.01, location=l0,
                                         rotation=(math.radians(90), 0, math.radians(90 * (i % 2))))
        wb.assign(obj(), pr.metal("Chain", "#E6E8EC", rough=0.15))
    pr.backlit_glass()
    return (0.0, -1.0, 0.15)


@icon("brain", "🧠")
def _brain():
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1.0, segments=128, ring_count=64)
    b = obj()
    b.scale = (0.8, 1.05, 0.72)
    d = b.modifiers.new("d", "DISPLACE")
    tx = bpy.data.textures.new("gyri", "MARBLE")
    tx.marble_type = "SHARPER"
    tx.noise_scale = 0.12
    tx.turbulence = 12
    d.texture = tx
    d.strength = 0.13
    s = b.modifiers.new("s", "SUBSURF")
    s.levels = s.render_levels = 1
    wb.smooth(b)
    wb.assign(b, mat_basic("Brain", "#E8A2A8", rough=0.4, subsurface=0.5, coat=0.4))
    # midline fissure
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0.6))
    cut = obj()
    cut.scale = (0.03, 2.4, 0.7)
    bo = b.modifiers.new("cut", "BOOLEAN")
    bo.object = cut
    bo.operation = "DIFFERENCE"
    cut.hide_render = True
    cut.display_type = "WIRE"
    bpy.context.view_layer.objects.active = b
    bpy.ops.object.modifier_apply(modifier="cut")
    bpy.data.objects.remove(cut)
    b.rotation_euler = (0, 0, math.radians(70))
    return (0.15, -1.0, 0.45)


@icon("butterfly", "🦋")
def _butterfly():
    def wing(sign, upper):
        pts = []
        for i in range(48):
            t = math.pi * i / 47
            r = (1.0 if upper else 0.65) * max(0.0, math.sin(t)) ** 0.7
            a = (0.15 + 0.9 * t / math.pi) if upper else (-0.15 - 0.6 * t / math.pi)
            pts.append((sign * r * math.cos(a * 1.4), r * math.sin(a * 1.4) * 1.2))
        verts = [(0, 0, 0)] + [(x, 0, z) for x, z in pts]
        faces = [(0, i, i + 1) for i in range(1, len(verts) - 1)]
        me = bpy.data.meshes.new("Wing")
        me.from_pydata(verts, [], faces)
        o = bpy.data.objects.new("Wing", me)
        bpy.context.collection.objects.link(o)
        o.modifiers.new("s", "SOLIDIFY").thickness = 0.01
        o.rotation_euler = (0, 0, math.radians(sign * 25))
        return o
    m, n, l = wb.new_mat("Morpho")
    b = n["Principled BSDF"]
    lw = n.new("ShaderNodeLayerWeight")
    lw.inputs["Blend"].default_value = 0.5
    rp = n.new("ShaderNodeValToRGB")
    rp.color_ramp.elements[0].color = wb.hex_rgb("#22D3EE")
    rp.color_ramp.elements[1].color = wb.hex_rgb("#1E1B4B")
    l.new(lw.outputs["Facing"], rp.inputs["Fac"])
    l.new(rp.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Metallic"].default_value = 0.7
    b.inputs["Roughness"].default_value = 0.25
    b.inputs["Coat Weight"].default_value = 0.6
    b.inputs["Thin Film Thickness"].default_value = 450
    for s in (-1, 1):
        for up in (True, False):
            wb.assign(wing(s, up), m)
    body = tube_along([(0, -0.02, -0.55), (0, -0.04, 0.0), (0, -0.02, 0.45)], 0.05, "Body")
    wb.assign(body, mat_basic("BBody", "#111111", rough=0.6, sheen=1.0))
    for s in (-1, 1):
        a = tube_along([(0, -0.02, 0.45), (s * 0.12, -0.05, 0.75), (s * 0.25, -0.05, 0.95)], 0.008, "Ant")
        wb.assign(a, mat_basic("Ant", "#111111"))
    return (0.0, -1.0, 0.5)


@icon("trident", "🔱")
def _trident():
    gold = pr.metal("Trident", "#F2C255", rough=0.14)
    o = tube_along([(0, 0, -1.2), (0, 0, 0.2)], 0.05, "Shaft", resolution=2)
    o.data.splines[0].order_u = 2
    wb.assign(o, gold)
    o = tube_along([(-0.5, 0, 0.9), (-0.5, 0, 0.35), (-0.25, 0, 0.15), (0.25, 0, 0.15), (0.5, 0, 0.35),
                    (0.5, 0, 0.9)], 0.045, "Prongs")
    wb.assign(o, gold)
    o = tube_along([(0, 0, 0.15), (0, 0, 1.0)], 0.05, "Mid", resolution=2)
    o.data.splines[0].order_u = 2
    wb.assign(o, gold)
    for x, z in [(-0.5, 0.9), (0, 1.0), (0.5, 0.9)]:
        bpy.ops.mesh.primitive_cone_add(radius1=0.09, depth=0.3, location=(x, 0, z + 0.15), vertices=4)
        wb.assign(obj(), gold)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.09, minor_radius=0.04, location=(0, 0, 0.0))
    wb.assign(obj(), gold)
    return (0.0, -1.0, 0.2)


@icon("chain", "🔗", "⛓")
def _chain():
    steel = pr.metal("Steel", "#D9DDE3", rough=0.18)
    for i in range(3):
        bpy.ops.mesh.primitive_torus_add(major_radius=0.35, minor_radius=0.08, major_segments=96,
                                         location=((i - 1) * 0.55, 0, (i - 1) * 0.3),
                                         rotation=(math.radians(90 * (i % 2)), 0, math.radians(-28)))
        o = obj()
        o.scale = (1.5, 1, 1)
        wb.assign(o, steel)
    return (0.0, -1.0, 0.3)


@icon("camera", "📸", "📷")
def _camera():
    bpy.ops.mesh.primitive_cube_add(size=1)
    body = obj()
    body.scale = (1.6, 0.6, 1.0)
    body.modifiers.new("b", "BEVEL").width = 0.08
    wb.assign(body, mat_basic("Leather", "#1C1C1E", rough=0.7, sheen=0.3))
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0.62))
    top = obj()
    top.scale = (1.4, 0.55, 0.25)
    top.modifiers.new("b", "BEVEL").width = 0.05
    wb.assign(top, pr.metal("Chrome", "#E6E8EC", rough=0.1, brushed=True))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.38, depth=0.5, vertices=96, location=(0, -0.5, -0.02),
                                        rotation=(math.radians(90), 0, 0))
    wb.assign(obj(), pr.metal("LensBarrel", "#2A2A2D", rough=0.3, brushed=False))
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.3, location=(0, -0.72, -0.02))
    g = obj()
    g.scale = (1, 0.25, 1)
    wb.smooth(g)
    wb.assign(g, pr.dispersive_glass("CamLens", tint="#E8F0FF", absorb="#3B2A7A", density=4.0))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.12, depth=0.1, location=(0.5, 0, 0.8))
    wb.assign(obj(), pr.metal("Shutter", "#E6E8EC", rough=0.15))
    pr.backlit_glass()
    return (0.25, -1.0, 0.3)


@icon("chart", "📊", "📈")
def _chart():
    cols = ["#60A5FA", "#A78BFA", "#F472B6", "#34D399"]
    for i, (h, c) in enumerate(zip([0.6, 1.1, 0.8, 1.5], cols)):
        bpy.ops.mesh.primitive_cube_add(size=1, location=((i - 1.5) * 0.5, 0, -0.7 + h / 2))
        b = obj()
        b.scale = (0.36, 0.36, h)
        b.modifiers.new("b", "BEVEL").width = 0.03
        wb.assign(b, pr.dispersive_glass("Bar" + c, tint="#FFFFFF", absorb=c, density=3.0))
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, -0.75))
    base = obj()
    base.scale = (2.2, 0.7, 0.08)
    base.modifiers.new("b", "BEVEL").width = 0.03
    wb.assign(base, pr.metal("Base", "#C9CDD3", rough=0.3))
    pr.backlit_glass()
    return (0.35, -1.0, 0.4)


@icon("thought", "💭", "💬", "🗨")
def _thought():
    glass = pr.dispersive_glass("Bubble", tint="#FFFFFF", absorb="#C4B5FD", density=0.6, ior=1.33)
    mb = bpy.data.metaballs.new("Cloud")
    mb.resolution = 0.04
    mb.render_resolution = 0.02
    o = bpy.data.objects.new("Cloud", mb)
    bpy.context.collection.objects.link(o)
    for x, z, r in [(-0.5, 0.3, 0.5), (0.0, 0.5, 0.6), (0.5, 0.3, 0.5), (-0.25, 0.0, 0.5), (0.3, 0.0, 0.5)]:
        e = mb.elements.new()
        e.co = (x, 0, z)
        e.radius = r
    o.scale = (1, 0.6, 1)
    wb.assign(o, glass)
    for x, z, r in [(-0.55, -0.55, 0.14), (-0.8, -0.8, 0.08)]:
        s = wb.uv_sphere(r, loc=(x, 0, z))
        wb.assign(s, glass)
    pr.backlit_glass()
    return (0.0, -1.0, 0.15)


@icon("house", "🏠", "🏡")
def _house():
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, -0.3))
    w = obj()
    w.scale = (1.3, 1.0, 0.9)
    wb.assign(w, pr.polished_stone("Plaster", [(0.0, "#D9CBB0"), (1.0, "#EFE6D2")], scale=12, rough=0.85))
    verts = [(-0.75, -0.6, 0.15), (0.75, -0.6, 0.15), (0.75, 0.6, 0.15), (-0.75, 0.6, 0.15),
             (0, -0.6, 0.75), (0, 0.6, 0.75)]
    faces = [(0, 1, 4), (3, 5, 2), (0, 4, 5, 3), (1, 2, 5, 4)]
    me = bpy.data.meshes.new("Roof")
    me.from_pydata(verts, [], faces)
    r = bpy.data.objects.new("Roof", me)
    bpy.context.collection.objects.link(r)
    r.modifiers.new("s", "SOLIDIFY").thickness = 0.06
    wb.assign(r, pr.polished_stone("Tiles", [(0.0, "#7F1D1D"), (1.0, "#B4532A")], kind="wave", scale=14,
                                   rough=0.6))
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, -0.51, -0.5))
    d = obj()
    d.scale = (0.3, 0.04, 0.5)
    wb.assign(d, pr.polished_stone("Door", [(0.0, "#3B1F0E"), (1.0, "#6B3A1E")], kind="wave", scale=6,
                                   rough=0.5))
    for x in (-0.42, 0.42):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x, -0.51, -0.15))
        win = obj()
        win.scale = (0.26, 0.03, 0.26)
        wb.assign(win, mat_basic("Window", "#FFC66B", emission="#FFB547", strength=3.0, rough=0.2))
    return (0.45, -1.0, 0.35)


@icon("temple", "🏛", "⛩")
def _temple():
    marble = pr.polished_stone("Marble", [(0.0, "#C9C6BF"), (0.55, "#ECE9E2"), (1.0, "#FFFFFF")],
                               kind="wave", scale=3, rough=0.25)
    for z, sx in [(-0.95, 2.2), (-0.85, 2.0)]:
        bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, z))
        o = obj()
        o.scale = (sx, 0.9, 0.1)
        wb.assign(o, marble)
    for i in range(5):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.12, depth=1.2, vertices=20, location=((i - 2) * 0.42, 0, -0.2))
        c = obj()
        c.modifiers.new("b", "BEVEL").width = 0.01
        wb.assign(c, marble)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0.47))
    o = obj()
    o.scale = (2.0, 0.9, 0.14)
    wb.assign(o, marble)
    verts = [(-1.05, -0.45, 0.54), (1.05, -0.45, 0.54), (0, -0.45, 0.95), (-1.05, 0.45, 0.54),
             (1.05, 0.45, 0.54), (0, 0.45, 0.95)]
    me = bpy.data.meshes.new("Ped")
    me.from_pydata(verts, [], [(0, 1, 2), (3, 5, 4), (0, 2, 5, 3), (1, 4, 5, 2), (0, 3, 4, 1)])
    p = bpy.data.objects.new("Ped", me)
    bpy.context.collection.objects.link(p)
    wb.assign(p, marble)
    return (0.3, -1.0, 0.3)


@icon("masks", "🎭")
def _masks():
    for sx, rot, col, smile in [(-0.35, 15, "#F2C255", 1), (0.35, -15, "#E6E8EC", -1)]:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.55, segments=64, ring_count=32, location=(sx, 0, 0))
        m = obj()
        m.scale = (0.85, 0.35, 1.1)
        bpy.ops.object.transform_apply(scale=True)
        m.rotation_euler = (0, math.radians(rot), 0)
        sol = m.modifiers.new("s", "SOLIDIFY")
        sol.thickness = 0.04
        for ex in (-0.17, 0.17):
            bpy.ops.mesh.primitive_uv_sphere_add(radius=0.1, location=(sx + ex, -0.2, 0.15))
            h = obj()
            h.scale = (1.2, 3, 0.7)
            b = m.modifiers.new("h", "BOOLEAN")
            b.object = h
            b.operation = "DIFFERENCE"
            h.hide_render = True
        bpy.ops.mesh.primitive_torus_add(major_radius=0.2, minor_radius=0.05, location=(sx, -0.2, -0.3 + 0.1 * smile),
                                         rotation=(math.radians(90), 0, 0))
        mo = obj()
        mo.scale = (1, 1, 0.4 * smile)
        mo.hide_render = True
        b = m.modifiers.new("m", "BOOLEAN")
        b.object = mo
        b.operation = "DIFFERENCE"
        wb.smooth(m)
        wb.assign(m, pr.metal("Mask" + col, col, rough=0.15))
    for o in list(bpy.context.scene.objects):
        if o.hide_render:
            o.display_type = "WIRE"
    return (0.0, -1.0, 0.1)


@icon("headphones", "🎧")
def _headphones():
    o = tube_along([(-0.75, 0, -0.1), (-0.75, 0, 0.5), (0, 0, 0.95), (0.75, 0, 0.5), (0.75, 0, -0.1)], 0.06,
                   "Band")
    wb.assign(o, pr.metal("Band", "#2A2A2D", rough=0.25, brushed=False))
    for s in (-1, 1):
        bpy.ops.mesh.primitive_cylinder_add(radius=0.38, depth=0.22, vertices=96, location=(s * 0.75, 0, -0.35),
                                            rotation=(0, math.radians(90), 0))
        c = obj()
        c.modifiers.new("b", "BEVEL").width = 0.05
        wb.assign(c, pr.metal("Cup", "#C9CDD3", rough=0.2))
        bpy.ops.mesh.primitive_torus_add(major_radius=0.3, minor_radius=0.1, location=(s * 0.6, 0, -0.35),
                                         rotation=(0, math.radians(90), 0))
        wb.assign(obj(), mat_basic("Pad", "#141416", rough=0.8, sheen=0.6))
    return (0.3, -1.0, 0.2)


@icon("microphone", "🎤", "🎙")
def _microphone():
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.42, segments=64, ring_count=32, location=(0, 0, 0.55))
    head = obj()
    wb.smooth(head)
    m, n, l = wb.new_mat("Grille")
    b = n["Principled BSDF"]
    b.inputs["Metallic"].default_value = 1.0
    b.inputs["Base Color"].default_value = wb.hex_rgb("#D9DDE3")
    b.inputs["Roughness"].default_value = 0.3
    br = n.new("ShaderNodeTexBrick")
    br.inputs["Scale"].default_value = 40
    br.inputs["Mortar Size"].default_value = 0.3
    bump = n.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.6
    l.new(br.outputs["Fac"], bump.inputs["Height"])
    l.new(bump.outputs[0], b.inputs["Normal"])
    wb.assign(head, m)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.42, minor_radius=0.03, location=(0, 0, 0.55))
    wb.assign(obj(), pr.metal("Ring", "#F2C255", rough=0.15))
    body = lathe([(0.0, -1.0), (0.12, -1.0), (0.14, -0.6), (0.2, 0.15), (0.22, 0.25), (0.0, 0.25)], "MicBody")
    wb.assign(body, pr.metal("MicBody", "#1C1C1E", rough=0.3, brushed=False))
    return (0.0, -1.0, 0.25)


@icon("grad_cap", "🎓")
def _grad_cap():
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0.2))
    b = obj()
    b.scale = (1.6, 1.6, 0.06)
    b.rotation_euler = (math.radians(8), 0, math.radians(45))
    wb.assign(b, mat_basic("Cap", "#141416", rough=0.7, sheen=0.5))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.55, depth=0.5, location=(0, 0, -0.08))
    wb.assign(obj(), mat_basic("CapB", "#141416", rough=0.7, sheen=0.5))
    o = tube_along([(0, 0, 0.26), (0.5, -0.1, 0.24), (0.75, -0.35, 0.1), (0.78, -0.4, -0.45)], 0.025, "Tassel")
    wb.assign(o, pr.metal("Tassel", "#F2C255", rough=0.3))
    bpy.ops.mesh.primitive_cone_add(radius1=0.08, depth=0.3, location=(0.78, -0.4, -0.55))
    wb.assign(obj(), pr.metal("Tassel2", "#F2C255", rough=0.4))
    return (0.2, -1.0, 0.5)


@icon("birthstone", "🎂", "💍")
def _birthstone():
    bpy.ops.mesh.primitive_torus_add(major_radius=0.6, minor_radius=0.07, major_segments=128,
                                     rotation=(math.radians(75), 0, 0), location=(0, 0, -0.3))
    wb.assign(obj(), pr.metal("Ring", "#F2C255", rough=0.12))
    ICONS["gem"][1]()
    for o in bpy.context.scene.objects:
        if o.type == "MESH" and o.name.startswith(("Gem", "Brill", "Cut")):
            o.scale = tuple(v * 0.45 for v in o.scale)
            o.location = (0, 0, 0.4)
    return (0.0, -1.0, 0.35)


@icon("galaxy", "🌌", "🌠")
def _galaxy():
    # spiral galaxy as a thin emissive volume disc
    bpy.ops.mesh.primitive_cylinder_add(radius=1.2, depth=0.35, vertices=96)
    d = obj()
    m, n, l = wb.new_mat("Galaxy")
    n.remove(n["Principled BSDF"])
    tc = n.new("ShaderNodeTexCoord")
    tw = n.new("ShaderNodeVectorMath")
    sep = n.new("ShaderNodeSeparateXYZ")
    l.new(tc.outputs["Object"], sep.inputs[0])
    # polar coords -> spiral arms
    ang = n.new("ShaderNodeMath")
    ang.operation = "ARCTAN2"
    l.new(sep.outputs["Y"], ang.inputs[0])
    l.new(sep.outputs["X"], ang.inputs[1])
    rad = n.new("ShaderNodeVectorMath")
    rad.operation = "LENGTH"
    l.new(tc.outputs["Object"], rad.inputs[0])
    lg = n.new("ShaderNodeMath")
    lg.operation = "MULTIPLY"
    lg.inputs[1].default_value = 7.0
    l.new(rad.outputs["Value"], lg.inputs[0])
    arm = n.new("ShaderNodeMath")
    arm.operation = "SUBTRACT"
    l.new(ang.outputs[0], arm.inputs[0])
    l.new(lg.outputs[0], arm.inputs[1])
    arm2 = n.new("ShaderNodeMath")
    arm2.operation = "MULTIPLY"
    arm2.inputs[1].default_value = 2.0
    l.new(arm.outputs[0], arm2.inputs[0])
    sn = n.new("ShaderNodeMath")
    sn.operation = "COSINE"
    l.new(arm2.outputs[0], sn.inputs[0])
    no = n.new("ShaderNodeTexNoise")
    no.inputs["Scale"].default_value = 6
    no.inputs["Detail"].default_value = 10
    l.new(tc.outputs["Object"], no.inputs["Vector"])
    mx = n.new("ShaderNodeMath")
    mx.operation = "MULTIPLY_ADD"
    mx.inputs[1].default_value = 0.5
    l.new(sn.outputs[0], mx.inputs[0])
    l.new(no.outputs["Fac"], mx.inputs[2])
    fall = n.new("ShaderNodeMapRange")
    fall.inputs["From Min"].default_value = 0.0
    fall.inputs["From Max"].default_value = 1.15
    fall.inputs["To Min"].default_value = 1.0
    fall.inputs["To Max"].default_value = 0.0
    l.new(rad.outputs["Value"], fall.inputs["Value"])
    zf = n.new("ShaderNodeMath")
    zf.operation = "ABSOLUTE"
    l.new(sep.outputs["Z"], zf.inputs[0])
    zf2 = n.new("ShaderNodeMapRange")
    zf2.inputs["From Min"].default_value = 0.0
    zf2.inputs["From Max"].default_value = 0.17
    zf2.inputs["To Min"].default_value = 1.0
    zf2.inputs["To Max"].default_value = 0.0
    l.new(zf.outputs[0], zf2.inputs["Value"])
    a1 = n.new("ShaderNodeMath")
    a1.operation = "MULTIPLY"
    l.new(mx.outputs[0], a1.inputs[0])
    l.new(fall.outputs["Result"], a1.inputs[1])
    a2 = n.new("ShaderNodeMath")
    a2.operation = "MULTIPLY"
    l.new(a1.outputs[0], a2.inputs[0])
    l.new(zf2.outputs["Result"], a2.inputs[1])
    a3 = n.new("ShaderNodeMath")
    a3.operation = "POWER"
    a3.inputs[1].default_value = 1.6
    a3.use_clamp = True
    l.new(a2.outputs[0], a3.inputs[0])
    col = n.new("ShaderNodeValToRGB")
    e = col.color_ramp.elements
    e[0].color = wb.hex_rgb("#4C1D95")
    e[1].color = wb.hex_rgb("#FFF1D6")
    e.new(0.5).color = wb.hex_rgb("#60A5FA")
    l.new(fall.outputs["Result"], col.inputs["Fac"])
    # emission-only volumes have zero alpha on a transparent film, so give
    # the dust lanes real density as well
    pv = n.new("ShaderNodeVolumePrincipled")
    pv.inputs["Color"].default_value = (0.02, 0.015, 0.03, 1)
    dd = n.new("ShaderNodeMath")
    dd.operation = "MULTIPLY"
    dd.inputs[1].default_value = 12.0
    l.new(a3.outputs[0], dd.inputs[0])
    l.new(dd.outputs[0], pv.inputs["Density"])
    ee = n.new("ShaderNodeMath")
    ee.operation = "MULTIPLY"
    ee.inputs[1].default_value = 70.0
    l.new(a3.outputs[0], ee.inputs[0])
    l.new(ee.outputs[0], pv.inputs["Emission Strength"])
    l.new(col.outputs["Color"], pv.inputs["Emission Color"])
    l.new(pv.outputs[0], n["Material Output"].inputs["Volume"])
    wb.assign(d, m)
    d.rotation_euler = (math.radians(62), 0, math.radians(20))
    bpy.context.scene["no_studio"] = True
    return (0.0, -1.0, 0.1)


@icon("wave", "〰", "🌊")
def _wave():
    o = tube_along([(x * 0.1 - 1.2, 0, 0.35 * math.sin(x * 0.1 * 4)) for x in range(25)], 0.09, "Wave")
    wb.assign(o, pr.dispersive_glass("WaveGlass", tint="#F0FDFF", absorb="#06B6D4", density=3.5))
    return (0.0, -1.0, 0.2)


if __name__ == "__main__":
    if "--dart" in sys.argv:
        dart_map()
    else:
        main()
