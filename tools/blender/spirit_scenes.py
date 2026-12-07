"""Photo still lifes for the Spirit tools: every tool is a real object on a
dark table, an amethyst druse out of focus behind it, candle light from the
left and a quiet violet window light from the right.

usage (visible): blender --factory-startup --python tools/blender/live_queue.py -- \
                     spirit_scenes <slug,slug|all> <log> <out_dir> {} [samples]
"""
import math
import os
import random
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import crystals  # noqa: E402
import icons as ic  # noqa: E402
import photoreal as pr  # noqa: E402
import wb_common as wb  # noqa: E402

W, H = 560, 684

# slug: (table, main object, [props]). "ball:" puts a sphere on a brass ring,
# "flat:" lays the object on the table, "row:" sets gem spheres in an arc. Props: left, right, front.
SCENES = {
    "mondphasen": ("slate", "ball:moon_waxing_gibbous", ["ball:moon_waxing_crescent", "ball:moon_full"]),
    "erd_resonanz": ("slate", "ball:earth", ["wave", "gem_blue"]),
    "tages_mantra": ("wood", "om", ["candle", "gem_violet"]),
    "bio_rhythmus": ("wood", "heart", ["hourglass", "gem_red"]),
    "numerologie": ("wood", "numbers", ["flat:scroll", "gem_violet"]),
    "numerologie_quiz": ("wood", "grad_cap", ["numbers", "book"]),
    "alltags_numerologie": ("wood", "house", ["key", "numbers"]),
    "beziehungs_numerologie": ("leather", "heart", ["gem_red", "numbers"]),
    "archetypen": ("leather", "brain", ["key", "gem_violet"]),
    "archetypen_quiz": ("leather", "tarot", ["eye", "gem_orange"]),
    "chakren": ("slate", "row:red,orange,yellow,green,blue,black,violet", []),
    "kabbala": ("wood", "tree", ["scroll", "candle"]),
    "hermetik": ("slate", "hexagram", ["book", "candle"]),
    "reality_check": ("wood", "magnifier", ["eye", "gem_white"]),
    "gematria": ("wood", "scroll", ["candle", "numbers"]),
    "lernreihen": ("wood", "book", ["candle", "grad_cap"]),
    "spirit_profil": ("slate", "star", ["gem_violet", "candle"]),
    "mondkalender": ("slate", "ball:moon_full", ["hourglass", "gem_white"]),
    "tarot": ("leather", "tarot", ["candle", "amethyst"]),
    "pendel": ("leather", "pendulum", ["gem_blue", "gem_white"]),
    "kristalle": ("slate", "amethyst", ["gem", "gem_white"]),
    "kristall_foto_ki": ("slate", "camera", ["amethyst", "gem_green"]),
    "meditation": ("wood", "meditation", ["candle", "mala"]),
    "audio_meditation": ("wood", "headphones", ["bowl", "candle"]),
    "aura_quiz": ("slate", "ball:gem_violet", ["gem_blue", "gem_orange"]),
    "epigenetik": ("slate", "dna", ["leaf", "gem_green"]),
    "frequenzen": ("wood", "bowl", ["wave", "gem_blue"]),
    "akasha_chronik": ("wood", "book", ["key", "crystal_ball"]),
    "mantras": ("wood", "mala", ["om", "candle"]),
    "mantra_guide": ("wood", "om", ["book", "lotus"]),
    "mantra_praxis": ("wood", "mala", ["bowl", "gem_violet"]),
    "heilige_geometrie": ("slate", "hexagram", ["compass", "gem_white"]),
    "animierte_geometrie": ("slate", "spiral", ["gem_violet", "compass"]),
    "erdung": ("wood", "rock", ["leaf", "gem_brown"]),
    "transformation": ("wood", "lotus", ["hourglass", "gem_green"]),
    "vor_nach_foto": ("wood", "camera", ["hourglass", "gem_white"]),
    "heilige_symbole": ("slate", "trident", ["ankh", "yin_yang"]),
    "yoga": ("wood", "meditation", ["lotus", "drop"]),
    "goetter_orakel": ("slate", "temple", ["candle", "lotus"]),
    "goetter_dialog": ("slate", "temple", ["scroll", "fire"]),
    "traumdeutung": ("leather", "ball:moon_sickle", ["book", "gem_blue"]),
    "traum_muster": ("leather", "crystal_ball", ["ball:moon_sickle", "gem_violet"]),
    "koerperscan": ("slate", "meditation", ["gem_red", "gem_blue"]),
    "audio_koerperscan": ("slate", "microphone", ["meditation", "gem_white"]),
    "stammbaum": ("wood", "tree", ["book", "key"]),
    "tarot_orakel": ("leather", "tarot", ["crystal_ball", "gem_red"]),
    "tarot_lexikon": ("leather", "book", ["tarot", "gem_yellow"]),
    "ahnenarbeit": ("wood", "candle", ["tree", "flat:scroll"]),
    "schamanen_reise": ("leather", "drum", ["fire", "gem_brown"]),
    "trommel_timer": ("leather", "drum", ["hourglass", "gem_orange"]),
    "geburtshoroskop": ("slate", "zodiac_pisces", ["ball:planet_venus", "ball:planet_mars"]),
    "horoskop_lexikon": ("wood", "book", ["zodiac_leo", "ball:saturn"]),
    "human_design": ("slate", "chakras", ["zodiac_virgo", "gem_yellow"]),
    "hd_lexikon": ("wood", "book", ["chakras", "gem_yellow"]),
    "runen_orakel": ("leather", "futhark_raido", ["futhark_algiz", "futhark_othala"]),
    "galdr": ("leather", "futhark_fehu", ["candle", "futhark_ansuz"]),
    "bind_rune": ("leather", "futhark_algiz", ["futhark_tiwaz", "chain"]),
    "kristall_finder": ("slate", "gem", ["magnifier", "gem_green"]),
    "kristall_kombi": ("slate", "amethyst", ["rock", "gem_orange"]),
    "geburtsstein": ("slate", "birthstone", ["gem_red", "gem_blue"]),
    "meine_kristalle": ("wood", "gem", ["amethyst", "gem_yellow"]),
    "synastrie": ("leather", "zodiac_libra", ["zodiac_leo", "heart"]),
    "affirmationen": ("wood", "sun", ["gem_yellow", "lotus"]),
    "voice_affirmation": ("wood", "microphone", ["heart", "gem_orange"]),
    "biorhythmus_chart": ("slate", "chart", ["hourglass", "gem_blue"]),
    "biorhythmus_kompat": ("slate", "chain", ["heart", "gem_red"]),
    "biometrie": ("slate", "heart", ["chart", "drop"]),
    "i_ging": ("leather", "flat:coin", []),
    "planeten": ("slate", "ball:saturn", ["ball:planet_jupiter", "ball:planet_mars"]),
    "spirit_recherche": ("wood", "crystal_ball", ["book", "magnifier"]),
}

# thin or pointed things that cannot stand alone: they sit in a wooden block
NEEDS_STAND = ("zodiac_", "futhark_", "ankh", "yin_yang", "hexagram", "om", "heart")

TABLES = {"slate": ("slate_floor_02", 0.28, 0.45), "wood": ("dark_wood", 0.22, 0.6),
          "leather": ("brown_leather", 0.3, 0.8)}


def surface(tex, scale, dark, name="Table"):
    """Scanned surface (colour, roughness, normal), a little darker."""
    m, n, l = wb.new_mat(name)
    b = n["Principled BSDF"]
    tc = n.new("ShaderNodeTexCoord")
    mp = n.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (scale,) * 3
    l.new(tc.outputs["Object"], mp.inputs["Vector"])

    def img(kind):
        t = pr._img(n, f"{tex}_{kind}.jpg", kind != "Diffuse")
        t.projection = "BOX"
        t.projection_blend = 0.2
        l.new(mp.outputs["Vector"], t.inputs["Vector"])
        return t.outputs["Color"]

    hs = n.new("ShaderNodeHueSaturation")
    hs.inputs["Value"].default_value = dark
    hs.inputs["Saturation"].default_value = 0.8
    l.new(img("Diffuse"), hs.inputs["Color"])
    l.new(hs.outputs["Color"], b.inputs["Base Color"])
    mr = n.new("ShaderNodeMapRange")
    mr.inputs["To Min"].default_value = 0.12
    mr.inputs["To Max"].default_value = 0.75
    l.new(img("Rough"), mr.inputs["Value"])
    l.new(mr.outputs["Result"], b.inputs["Roughness"])
    nm = n.new("ShaderNodeNormalMap")
    nm.inputs["Strength"].default_value = 0.8
    l.new(img("nor_gl"), nm.inputs["Color"])
    l.new(nm.outputs["Normal"], b.inputs["Normal"])
    return m


def bounds(objs):
    dg = bpy.context.evaluated_depsgraph_get()
    pts = []
    for o in objs:
        if o.type not in {"MESH", "CURVE", "FONT", "META"}:
            continue
        ev = o.evaluated_get(dg)
        me = ev.to_mesh()
        if me is not None and len(me.vertices):
            pts += [ev.matrix_world @ v.co for v in me.vertices]
        ev.to_mesh_clear()
    lo = Vector([min(p[i] for p in pts) for i in range(3)])
    hi = Vector([max(p[i] for p in pts) for i in range(3)])
    return lo, hi


def build(name):
    """Builds an icon object; its own lights and world changes are dropped."""
    sc = bpy.context.scene
    before = set(sc.objects)
    ic.ICONS[name][1]()
    sc.pop("no_studio", None)
    new = [o for o in sc.objects if o not in before]
    for o in [o for o in new if o.type in {"LIGHT", "CAMERA"}]:
        new.remove(o)
        bpy.data.objects.remove(o)
    return new


def place(spec, height, at, turn=0.0):
    """Builds [spec], scales it to [height] and sets it on the table."""
    mode, _, name = spec.rpartition(":")
    objs = build(name)
    bpy.context.view_layer.update()  # fresh objects still have an identity matrix_world
    top = [o for o in objs if o.parent not in objs]
    rot = Matrix.Rotation(turn, 4, "Z")
    if mode == "flat":
        rot = rot @ Matrix.Rotation(math.radians(-90), 4, "X")
    for o in top:
        o.matrix_world = rot @ o.matrix_world
    bpy.context.view_layer.update()
    lo, hi = bounds(objs)
    size = hi - lo
    k = height / max(size.z, 0.75 * max(size.x, size.y))
    lift = 0.0
    if mode == "ball":
        r = height * 0.3
        lift = height * 0.1
        bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=height * 0.035,
                                         major_segments=96, minor_segments=24,
                                         location=(at[0], at[1], height * 0.035))
        ring = bpy.context.active_object
        wb.smooth(ring)
        wb.assign(ring, pr.metal("Brass", "#C9974A", rough=0.24))
        # the ball sinks into the ring until it touches the inner edge
        inner = r - height * 0.02
        lift = height * 0.06 - (height / 2 - math.sqrt((height / 2) ** 2 - inner ** 2))
    if name.startswith(NEEDS_STAND) and mode != "flat":
        lift = height * 0.07
        bpy.ops.mesh.primitive_cube_add(size=1, location=(at[0], at[1], height * 0.08))
        block = bpy.context.active_object
        block.scale = (height * 0.62, height * 0.3, height * 0.16)
        block.rotation_euler = (0, 0, turn)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        bev = block.modifiers.new("bevel", "BEVEL")
        bev.width, bev.segments = height * 0.015, 3
        wb.assign(block, surface("dark_wood", 0.9, 0.9, "Block"))
    c = (lo + hi) / 2
    m = (Matrix.Translation((at[0], at[1], lift - 0.004)) @ Matrix.Scale(k, 4)
         @ Matrix.Translation((-c.x, -c.y, -lo.z)))
    for o in top:
        o.matrix_world = m @ o.matrix_world
    bpy.context.view_layer.update()
    return objs


def area(loc, target, size, energy, color):
    bpy.ops.object.light_add(type="AREA", location=loc)
    a = bpy.context.active_object
    a.data.shape = "DISK"
    a.data.size = size
    a.data.energy = energy
    a.data.color = wb.hex_rgb(color)[:3]
    a.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    return a


def world(strength, rotation):
    """The icon builders change the world, so it is set at the very end."""
    t = bpy.context.scene.world.node_tree
    pr.backlit_glass()
    t.nodes["Background"].inputs["Strength"].default_value = strength
    for n in t.nodes:
        if n.bl_idname == "ShaderNodeMapping":
            n.inputs["Rotation"].default_value = (0, 0, rotation)


def druse(at, scale, turn, density=1.6):
    objs = crystals.cluster(pr.dispersive_glass("Am", tint="#F5EDFF", absorb="#B06AF0", density=density,
                                                rough=0.02))
    e = bpy.data.objects.new("DrusePivot", None)
    bpy.context.collection.objects.link(e)
    for o in objs:
        o.parent = e
    e.location, e.scale = at, (scale,) * 3
    e.rotation_euler = (0, 0, turn)
    return e


def main():
    out, slug, *rest = wb.argv()
    os.makedirs(out, exist_ok=True)
    table, hero, props = SCENES[slug]
    random.seed(slug)
    sc = pr.setup(hdri="brown_photostudio_02.hdr", samples=int(rest[0]) if rest else 160, transparent=False)
    sc.view_settings.look = "AgX - Medium High Contrast"

    tex, scale, dark = TABLES[table]
    bpy.ops.mesh.primitive_plane_add(size=14, location=(random.uniform(-.5, .5), 3.0, 0))
    wb.assign(bpy.context.active_object, surface(tex, scale, dark))
    bpy.ops.mesh.primitive_plane_add(size=16, location=(0, 5.2, 4), rotation=(math.radians(90), 0, 0))
    wb.assign(bpy.context.active_object, surface("rock_wall_10", 0.2, 0.3, "Wall"))

    side = random.choice((-1, 1))
    if hero.startswith("row:"):
        gems = hero[4:].split(",")
        for i, g in enumerate(gems):
            x = (i - (len(gems) - 1) / 2) / len(gems)
            place("gem_" + g, 0.27, (x * 2.15, x * x * 2.2))
    else:
        place(hero, 1.25, (0, 0), turn=side * 0.18)
    spots = [((-side * 0.92, 0.62), 0.72), ((side * 0.74, -0.42), 0.36)]
    for p, (at, h) in zip(props, spots):
        small = p.rpartition(":")[2].startswith("gem_")
        place(p, min(h, 0.34) if small else max(h, 0.46), at, turn=-at[0] * 0.35)
    druse((side * 1.35, 2.1, 0.8), 1.25, random.uniform(0, 6))
    druse((-side * 1.75, 2.9, 0.7), 1.0, random.uniform(0, 6))

    area((-3.0, -1.6, 2.6), (0, 0, 0.5), 1.1, 210, "#FFD2A0")   # candle side
    area((2.8, 2.2, 2.4), (0, 0.3, 0.6), 1.6, 130, "#B79BFF")   # evening window
    area((0.4, 4.4, 0.5), (0, 2.2, 0.9), 1.4, 170, "#B58CFF")   # light in the druse
    world(0.22, random.uniform(0.6, 1.2))

    bpy.ops.object.camera_add(location=(0, -5.6, 1.75))
    cam = bpy.context.active_object
    cam.data.lens = 72
    target = Vector((0, 0, 0.28))  # leaves the lower third to the label
    cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
    pr.dof(cam, (0, -0.15, 0.6), fstop=0.7)
    sc.camera = cam
    wb.render_still(os.path.join(out, f"{slug}.png"), W, H)


if __name__ == "__main__":
    main()
