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


def text3d(body, size=1.0, extrude=0.12, bevel=0.02):
    bpy.ops.object.text_add()
    t = obj()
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

def frame_and_render(path, size, view=(0.0, -1.0, 0.42), lens=70, margin=0.8):
    sc = bpy.context.scene
    pts = []
    dg = bpy.context.evaluated_depsgraph_get()
    for o in sc.objects:
        if o.type not in {"MESH", "CURVE", "FONT", "META"}:
            continue
        ev = o.evaluated_get(dg)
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
    for slug, (emojis, _) in sorted(ICONS.items()):
        # only map icons that are actually rendered and committed
        if not os.path.exists(os.path.join(root, "assets", "images", "icons3d", f"{slug}.webp")):
            continue
        for e in emojis:
            key = e.replace("️", "").replace("‍", "")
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
    pr.sun((1.0, 0.55, 0.2), energy=6.0)  # light from behind-right -> crescent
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
    bpy.ops.mesh.primitive_circle_add(vertices=256, radius=1.7, fill_type="NOTHING")
    ring = obj()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.extrude_region_shrink_fatten(TRANSFORM_OT_shrink_fatten={"value": 0.7})
    bpy.ops.object.mode_set(mode="OBJECT")
    m, n, l = wb.new_mat("Rings")
    b = n["Principled BSDF"]
    t = n.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(pr.tex_path("2k_saturn_ring_alpha.png"), check_existing=True)
    tc = n.new("ShaderNodeTexCoord")
    sep = n.new("ShaderNodeVectorMath")
    sep.operation = "LENGTH"
    l.new(tc.outputs["Object"], sep.inputs[0])
    mr = n.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value = 1.0
    mr.inputs["From Max"].default_value = 1.7
    l.new(sep.outputs["Value"], mr.inputs["Value"])
    cmb = n.new("ShaderNodeCombineXYZ")
    l.new(mr.outputs["Result"], cmb.inputs["X"])
    cmb.inputs["Y"].default_value = 0.5
    l.new(cmb.outputs[0], t.inputs["Vector"])
    l.new(t.outputs["Color"], b.inputs["Base Color"])
    l.new(t.outputs["Alpha"], b.inputs["Alpha"])
    wb.assign(ring, m)
    for o in (p, ring):
        o.rotation_euler = (math.radians(20), math.radians(-18), 0)
    pr.sun((-0.6, -0.6, 0.5), energy=4.5)
    bpy.context.scene["no_studio"] = True
    return (0.0, -1.0, 0.25)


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
    m = pr.polished_stone("Parchment", [(0.0, "#C9A86A"), (0.6, "#E6CF9C"), (1.0, "#F2E3BC")],
                          scale=8, rough=0.85)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.18, depth=1.6, rotation=(0, math.radians(90), 0),
                                        location=(0, 0, 0.6))
    wb.assign(obj(), m)
    bpy.ops.mesh.primitive_plane_add(size=1, location=(0, -0.05, 0.0))
    sheet = obj()
    sheet.scale = (0.75, 0.6, 1)
    sheet.rotation_euler = (math.radians(80), 0, 0)
    wb.assign(sheet, m)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.14, depth=1.6, rotation=(0, math.radians(90), 0),
                                        location=(0, -0.1, -0.6))
    wb.assign(obj(), m)
    bpy.ops.mesh.primitive_torus_add(major_radius=0.2, minor_radius=0.025,
                                     rotation=(0, math.radians(90), 0), location=(0.2, 0, 0.6))
    wb.assign(obj(), mat_basic("Ribbon", "#8B1E2B", rough=0.5, sheen=1.0))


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


@icon("heart", "❤", "💖", "💗", "💜", "💕", "🧡", "💚", "💙", "🤍", "💝")
def _heart():
    mb = bpy.data.metaballs.new("Heart")
    o = bpy.data.objects.new("Heart", mb)
    bpy.context.collection.objects.link(o)
    for x in (-0.36, 0.36):
        e = mb.elements.new()
        e.co = (x, 0, 0.25)
        e.radius = 0.72
    e = mb.elements.new()
    e.co = (0, 0, -0.45)
    e.radius = 0.55
    e.type = "ELLIPSOID"
    e.size_x, e.size_y, e.size_z = 0.9, 0.55, 1.0
    for el in mb.elements:
        if el.type == "BALL":
            el.type = "ELLIPSOID"
            el.size_x, el.size_y, el.size_z = 1.0, 0.6, 1.0
    wb.assign(o, pr.dispersive_glass("RoseQuartz", tint="#FFE4EE", ior=1.54, spread=0.006,
                                     absorb="#FF7AAE", density=3.0, rough=0.08))
    pr.backlit_glass()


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
    bpy.ops.mesh.primitive_cylinder_add(radius=1.0, depth=0.18, vertices=128,
                                        rotation=(math.radians(90), 0, 0))
    d = obj()
    d.modifiers.new("b", "BEVEL").width = 0.04
    m, n, l = wb.new_mat("YinYang")
    b = n["Principled BSDF"]
    tc = n.new("ShaderNodeTexCoord")
    sep = n.new("ShaderNodeSeparateXYZ")
    l.new(tc.outputs["Object"], sep.inputs[0])
    # yin-yang mask: x>0 side, swapped inside the two half circles, plus dots
    script = n.new("ShaderNodeMath")
    script.operation = "GREATER_THAN"
    l.new(sep.outputs["X"], script.inputs[0])
    vm_top = n.new("ShaderNodeVectorMath")
    vm_top.operation = "DISTANCE"
    vm_top.inputs[1].default_value = (0, 0, 0.5)
    vm_bot = n.new("ShaderNodeVectorMath")
    vm_bot.operation = "DISTANCE"
    vm_bot.inputs[1].default_value = (0, 0, -0.5)
    for v in (vm_top, vm_bot):
        cmb = n.new("ShaderNodeCombineXYZ")
        l.new(sep.outputs["X"], cmb.inputs["X"])
        l.new(sep.outputs["Z"], cmb.inputs["Z"])
        l.new(cmb.outputs[0], v.inputs[0])
    in_top = n.new("ShaderNodeMath")
    in_top.operation = "LESS_THAN"
    in_top.inputs[1].default_value = 0.5
    l.new(vm_top.outputs["Value"], in_top.inputs[0])
    in_bot = n.new("ShaderNodeMath")
    in_bot.operation = "LESS_THAN"
    in_bot.inputs[1].default_value = 0.5
    l.new(vm_bot.outputs["Value"], in_bot.inputs[0])
    dot_t = n.new("ShaderNodeMath")
    dot_t.operation = "LESS_THAN"
    dot_t.inputs[1].default_value = 0.14
    l.new(vm_top.outputs["Value"], dot_t.inputs[0])
    dot_b = n.new("ShaderNodeMath")
    dot_b.operation = "LESS_THAN"
    dot_b.inputs[1].default_value = 0.14
    l.new(vm_bot.outputs["Value"], dot_b.inputs[0])
    # base = x>0 ; top half-circle -> white(1) ; bottom -> black(0); dots invert
    m1 = n.new("ShaderNodeMix")
    l.new(in_top.outputs[0], m1.inputs["Factor"])
    l.new(script.outputs[0], m1.inputs["A"])
    m1.inputs["B"].default_value = 1.0
    m2 = n.new("ShaderNodeMix")
    l.new(in_bot.outputs[0], m2.inputs["Factor"])
    l.new(m1.outputs["Result"], m2.inputs["A"])
    m2.inputs["B"].default_value = 0.0
    m3 = n.new("ShaderNodeMix")
    l.new(dot_t.outputs[0], m3.inputs["Factor"])
    l.new(m2.outputs["Result"], m3.inputs["A"])
    m3.inputs["B"].default_value = 0.0
    m4 = n.new("ShaderNodeMix")
    l.new(dot_b.outputs[0], m4.inputs["Factor"])
    l.new(m3.outputs["Result"], m4.inputs["A"])
    m4.inputs["B"].default_value = 1.0
    rp = n.new("ShaderNodeValToRGB")
    rp.color_ramp.elements[0].color = wb.hex_rgb("#0B0B0D")
    rp.color_ramp.elements[1].color = wb.hex_rgb("#F4F1EA")
    l.new(m4.outputs["Result"], rp.inputs["Fac"])
    l.new(rp.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.12
    b.inputs["Coat Weight"].default_value = 1.0
    wb.assign(d, m)
    d.rotation_euler = (math.radians(90), 0, math.radians(-20))
    return (0.15, -1.0, 0.2)


@icon("drop", "💧", "💦", "🌊")
def _drop():
    mb = bpy.data.metaballs.new("Drop")
    o = bpy.data.objects.new("Drop", mb)
    bpy.context.collection.objects.link(o)
    for z, r in [(-0.3, 0.75), (0.25, 0.42), (0.6, 0.22), (0.82, 0.1)]:
        e = mb.elements.new()
        e.co = (0, 0, z)
        e.radius = r
    wb.assign(o, pr.dispersive_glass("Water", tint="#F0FBFF", ior=1.333, spread=0.004,
                                     absorb="#6EC6FF", density=0.8))
    pr.backlit_glass()


@icon("fire", "🔥")
def _fire():
    for (x, z, s) in [(0, 0.0, 2.2), (-0.25, -0.15, 1.4), (0.27, -0.12, 1.5), (0.05, 0.25, 1.2)]:
        flame((x, 0, z), s)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.08, depth=1.0, location=(0, 0, -0.6),
                                        rotation=(0, math.radians(80), math.radians(20)))
    wb.assign(obj(), mat_basic("Log", "#2B1A10", rough=0.9))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.08, depth=1.0, location=(0, 0.05, -0.6),
                                        rotation=(0, math.radians(100), math.radians(-25)))
    wb.assign(obj(), mat_basic("Log", "#2B1A10", rough=0.9))
    bpy.context.scene.world.node_tree.nodes["Background"].inputs[1].default_value = 0.2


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
    o = tube_along(pts, 0.04, "Spiral")
    wb.assign(o, pr.metal("Gold", "#F2C255", rough=0.12, brushed=False))
    return (0.0, -1.0, 0.25)


@icon("eye", "👁", "👀", "🧿")
def _eye():
    # nazar glass amulet: concentric blue/white/blue/black glass discs
    layers = [(1.0, "#1D4ED8"), (0.62, "#F8FAFC"), (0.45, "#60A5FA"), (0.22, "#0B0B0D")]
    for i, (r, col) in enumerate(layers):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=96, ring_count=48)
        o = obj()
        o.scale = (1, 0.22, 1)
        o.location = (0, -0.02 * i, 0)
        wb.smooth(o)
        wb.assign(o, mat_basic(f"Nazar{i}", col, rough=0.06, coat=1.0))
    return (0.0, -1.0, 0.2)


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



if __name__ == "__main__":
    if "--dart" in sys.argv:
        dart_map()
    else:
        main()
