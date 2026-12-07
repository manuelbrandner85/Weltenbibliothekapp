"""Second icon set: signs that only work when the right glyph is visible.
Zodiac, runes, planets, moon phases, gem spheres and sacred symbols.
Imported by icons.py, which owns ICONS, rendering and the Dart map.
"""
import math

try:
    import bpy
except ImportError:  # --dart mode runs in plain python
    bpy = None

import icons as ic
from icons import icon

if bpy:
    import photoreal as pr
    import wb_common as wb


def medal(glyph, font, stops, gold="#F2C255", size=1.35, flake=None, scale=3.0):
    """Polished stone disc in a raised metal rim, the sign as metal inlay."""
    metal = pr.metal("Rim", gold, rough=0.16)
    rim = ic.lathe([(0.9, 0.0), (0.9, 0.1), (0.93, 0.15), (0.985, 0.17), (1.04, 0.15),
                    (1.07, 0.09), (1.07, -0.09), (1.04, -0.13), (0.0, -0.13)], "Rim", 160)
    rim.rotation_euler = (math.radians(90), 0, 0)
    wb.assign(rim, metal)
    # slightly domed cabochon
    dome = [(0.91 * math.sin(t * math.pi / 40), 0.03 + 0.07 * math.cos(t * math.pi / 40)) for t in range(21)]
    st = ic.lathe(dome[::-1], "Stone", 160)
    st.rotation_euler = (math.radians(90), 0, 0)
    wb.assign(st, pr.polished_stone("Stone", stops, scale=scale, rough=0.12, flake=flake))
    t = ic.text3d(glyph, size, 0.05, 0.016, font=font)
    # a flat face mirrors the dark room, so the inlay is satin, not polished
    wb.assign(t, pr.metal("Inlay", "#FFD98A", rough=0.38))
    bpy.context.view_layer.update()
    # centre the real outline: font side bearings are never symmetric
    xs = [c[0] for c in t.bound_box]
    ys = [c[1] for c in t.bound_box]
    k = 1.12 / max(max(xs) - min(xs), max(ys) - min(ys))
    t.scale = (k, k, 1)
    t.location = (-k * (max(xs) + min(xs)) / 2, -0.12, -k * (max(ys) + min(ys)) / 2)
    return (0.0, -1.0, 0.12)


def sym():
    return ic.font("seguisym.ttf", "DejaVuSans-Bold.ttf")


def his():
    return ic.font("seguihis.ttf", "NotoSansRunic-Regular.ttf")


LAPIS = [(0.2, "#0B1B52"), (0.55, "#17369B"), (0.85, "#0E2468")]
GARNET = [(0.2, "#3D0610"), (0.6, "#7A1020"), (0.9, "#4A0814")]
JADE = [(0.2, "#053B2C"), (0.55, "#0E6B4D"), (0.9, "#0A4A38")]
NIGHT = [(0.2, "#0B0B12"), (0.6, "#1D1B2E"), (0.9, "#121020")]
AMETHYST = [(0.2, "#2A0B52"), (0.55, "#5B2A9D"), (0.9, "#3B1270")]

# fire, earth, air, water
_ELEMENT = [GARNET, JADE, AMETHYST, LAPIS]
for _i, (_s, _g) in enumerate([
        ("aries", "♈"), ("taurus", "♉"), ("gemini", "♊"), ("cancer", "♋"), ("leo", "♌"), ("virgo", "♍"),
        ("libra", "♎"), ("scorpio", "♏"), ("sagittarius", "♐"), ("capricorn", "♑"), ("aquarius", "♒"),
        ("pisces", "♓")]):
    icon("zodiac_" + _s, _g)(lambda g=_g, i=_i: medal(g, sym(), _ELEMENT[i % 4], flake="#E9C46A" if i % 4 == 3 else None))

for _s, _g, _m in [
        ("ankh", "☥", LAPIS), ("dharma_wheel", "☸", GARNET), ("cross", "✝", NIGHT), ("chi_rho", "☧", GARNET),
        ("pentagram", "⛤", NIGHT), ("orthodox_cross", "☦", NIGHT), ("crescent_star", "☪", JADE),
        ("peace", "☮", JADE), ("scales", "⚖", NIGHT), ("swords", "⚔", GARNET), ("asclepius", "⚕", JADE), ("fleur", "⚜", LAPIS), ("triquetra_up", "△", GARNET), ("square_sign", "□", JADE)]:
    icon(_s, _g)(lambda g=_g, m=_m: medal(g, sym(), m))


# ── runes ──────────────────────────────────────────────────────────────────

def rune(glyph, seed):
    """River pebble, the rune inlaid in gold. Every stone has its own shape."""
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1.0, segments=128, ring_count=64)
    st = ic.obj()
    st.scale = (0.8 + 0.03 * (seed % 3), 0.3, 1.0)
    tx = bpy.data.textures.new("pebble", "CLOUDS")
    tx.noise_scale = 0.9
    d = st.modifiers.new("d", "DISPLACE")
    d.texture = tx
    d.texture_coords = "GLOBAL"
    d.strength = 0.07
    st.location = (0, 0, 0)
    wb.smooth(st)
    wb.assign(st, pr.polished_stone(
        "Pebble", [(0.3, "#3A3C40"), (0.5, "#5B5D60"), (0.62, "#777672"), (0.75, "#4A4B4E")],
        scale=2.0 + 0.4 * (seed % 5), rough=0.42))
    t = ic.text3d(glyph, 1.6, 0.0, 0.0, font=his())
    bpy.context.view_layer.update()
    xs = [c[0] for c in t.bound_box]
    ys = [c[1] for c in t.bound_box]
    k = 1.0 / (max(ys) - min(ys))
    t.data.extrude = 0.16
    t.data.bevel_depth = 0.014
    t.scale = (k, k, 1)
    t.location = (-k * (max(xs) + min(xs)) / 2, -0.2, -k * (max(ys) + min(ys)) / 2)
    wb.assign(t, pr.metal("RuneGold", "#FFD98A", rough=0.38))
    return (0.06, -1.0, 0.1)


for _i, (_s, _g) in enumerate([
        ("fehu", "ᚠ"), ("uruz", "ᚢ"), ("thurisaz", "ᚦ"), ("ansuz", "ᚨ"), ("raido", "ᚱ"), ("kenaz", "ᚲ"),
        ("gebo", "ᚷ"), ("wunjo", "ᚹ"), ("hagalaz", "ᚺ"), ("nauthiz", "ᚾ"), ("isa", "ᛁ"), ("jera", "ᛃ"),
        ("eihwaz", "ᛇ"), ("perthro", "ᛈ"), ("algiz", "ᛉ"), ("sowilo", "ᛊ"), ("tiwaz", "ᛏ"), ("berkano", "ᛒ"),
        ("ehwaz", "ᛖ"), ("mannaz", "ᛗ"), ("laguz", "ᛚ"), ("ingwaz", "ᛜ"), ("dagaz", "ᛞ"), ("othala", "ᛟ")]):
    icon("futhark_" + _s, _g)(lambda g=_g, i=_i: rune(g, i))


# ── moon phases and planets ────────────────────────────────────────────────

def space():
    sc = bpy.context.scene
    sc["no_studio"] = True
    sc.world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.0


def moon_phase(deg):
    """Real moon map lit by one sun. deg: 0 new, 90 first quarter, 180 full
    (northern hemisphere: the waxing moon is lit on the right)."""
    o = ic.textured_sphere("Moon", "2k_moon.jpg", rough=0.95)
    o.rotation_euler = (0, 0, math.radians(-90))
    space()
    a = math.radians(deg)
    pr.sun((math.sin(a), math.cos(a), 0.0), energy=7.5, angle=0.5)
    # earthshine keeps the dark side readable on the dark app background
    bg = bpy.context.scene.world.node_tree.nodes["Background"]
    bg.inputs["Strength"].default_value = 0.05
    return (0.0, -1.0, 0.0)


for _s, _d, _e in [("moon_new", 8, "🌑🌚"), ("moon_waxing_crescent", 48, "🌒"), ("moon_first_quarter", 90, "🌓"),
                   ("moon_waxing_gibbous", 132, "🌔"), ("moon_full", 180, "🌕🌝"),
                   ("moon_waning_gibbous", 228, "🌖"), ("moon_last_quarter", 270, "🌗"),
                   ("moon_waning_crescent", 312, "🌘")]:
    icon(_s, *_e)(lambda d=_d: moon_phase(d))


@icon("moon_sickle", "🌙", "🌛", "🌜", "☽", "☾")
def _sickle():
    """The decorative moon: wide sickle, so it still reads at 20 px."""
    view = moon_phase(68)
    bpy.context.scene.world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.16
    return view


def planet(tex, energy=4.5):
    o = ic.textured_sphere("Planet", tex, rough=0.8)
    for n in o.active_material.node_tree.nodes:
        if n.bl_idname == "ShaderNodeBump":  # colour is not height on gas planets
            n.inputs["Strength"].default_value = 0.06
    o.rotation_euler = (math.radians(8), math.radians(12), math.radians(40))
    space()
    bpy.context.scene.world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.08
    pr.sun((-0.75, -0.75, 0.45), energy=energy, angle=0.5)
    return (0.0, -1.0, 0.0)


for _s, _t, _g in [("mercury", "2k_mercury.jpg", "☿"), ("venus", "2k_venus_surface.jpg", "♀"),
                   ("mars", "2k_mars.jpg", "♂"), ("jupiter", "2k_jupiter.jpg", "♃"),
                   ("uranus", "2k_uranus.jpg", "♅"), ("neptune", "2k_neptune.jpg", "♆")]:
    icon("planet_" + _s, _g)(lambda t=_t: planet(t))


# ── gem spheres (chakras, colour dots) ─────────────────────────────────────

def gem_sphere(c_deep, c_mid, c_light, glassy):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1.0, segments=160, ring_count=80)
    o = ic.obj()
    wb.smooth(o)
    # turn the studio: two equal softbox highlights would look like eyes
    for n in bpy.context.scene.world.node_tree.nodes:
        if n.bl_idname == "ShaderNodeMapping":
            n.inputs["Rotation"].default_value = (0, 0, math.radians(55))
    wb.assign(o, pr.polished_stone("Gem", [(0.25, c_deep), (0.55, c_mid), (0.8, c_light)], scale=1.6,
                                   rough=0.06, subsurface=0.5 if glassy else 0.0, ss_color=c_mid))
    return (0.0, -1.0, 0.2)


for _s, _e, _c, _t in [
        ("gem_red", "🔴🟥", ("#5E0410", "#B80F20", "#E23A3F"), True),
        ("gem_orange", "🟠🟧", ("#8A2E03", "#DE6210", "#F8933C"), True),
        ("gem_yellow", "🟡🟨", ("#8F6503", "#E3AE14", "#F9DA5E"), True),
        ("gem_green", "🟢🟩", ("#05401F", "#0F8A45", "#4CBF73"), True),
        ("gem_blue", "🔵🟦🔷", ("#062A66", "#1163C9", "#4E9BEF"), True),
        ("gem_violet", "🟣🟪", ("#2F0A5E", "#7327C4", "#AE72EC"), True),
        ("gem_black", "⚫⬛", ("#050506", "#101014", "#26262C"), False),
        ("gem_white", "⚪⬜", ("#C9CED6", "#E6E9EE", "#F8FAFC"), True),
        ("gem_brown", "🟤🟫", ("#2E1608", "#6B3A17", "#A4682F"), False)]:
    icon(_s, *_e)(lambda c=_c, t=_t: gem_sphere(*c, t))
