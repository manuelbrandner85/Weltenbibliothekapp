"""Falling oracle objects: tarot card, rune stone, three I Ching coins.

Every fall is a rigid-body simulation (1 unit = 1 cm, half speed). Seeds are
searched until everything rests flat on the table, so nothing floats, leans or
balances. The result is chosen before the throw by turning the symmetric body
over, never by changing the motion.

usage (visible window, see live_queue.py):
  blender --factory-startup --python tools/blender/live_queue.py -- \
      oracle_motion coins_0_7,rune_fehu,tarot_back,tarot_5 log.txt out {}
Frames go to out/<name>/f###.png; tarot_<n> starts at the first frame that can
show the front, the frames before it come from tarot_back.
"""
import json
import math
import os
import random
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector

import photoreal as pr
import wb_common as wb

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
IMG = os.path.join(ROOT, "assets", "images")
RUNES = ("fehu uruz thurisaz ansuz raido kenaz gebo wunjo hagalaz nauthiz isa jera eihwaz "
         "perthro algiz sowilo tiwaz berkano ehwaz mannaz laguz ingwaz dagaz othala").split()
W, H, FPS, SAMPLES = 512, 640, 24, 64
CARD = (7.0, 10.9, 0.04)
STONE = (3.2, 4.1, 1.35)
COIN = (2.6, 2.6, 0.2)
SPECS = {  # size, shape, seeds start, longest fall, camera (location, target, lens)
    "tarot": (CARD, "BOX", 1, 46, ((0, 0, 42), (0, 0, 0), 85)),
    "rune": (STONE, "CONVEX_HULL", 1, 72, ((0, 0, 20), (0, 0, 0), 85)),
    "coins": (COIN, "CONVEX_HULL", 1, 84, ((0, -17, 29.5), (0, 0.2, 0), 85)),
}


def NAMES():
    return ([f"coins_{t}_{s}" for t in (0, 1) for s in (6, 7, 8, 9)]
            + [f"rune_{r}" for r in RUNES] + ["tarot_back"] + [f"tarot_{i}" for i in range(22)])


# ── Simulation ─────────────────────────────────────────────────────────────

def belly(z):
    """River pebble: flatter top and bottom than an egg."""
    return math.copysign(abs(z) ** 0.55, z)


def proxy(size, shape):
    if shape == "BOX":
        bpy.ops.mesh.primitive_cube_add(size=1)
    elif size == COIN:
        bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=0.5, depth=1)
    else:
        bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=16, radius=0.5)
    o = bpy.context.object
    if size == STONE:
        for v in o.data.vertices:
            v.co.z = belly(v.co.z * 2) / 2
    o.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return o


def body(o, kind, shape, friction, bounce):
    bpy.context.view_layer.objects.active = o
    bpy.ops.rigidbody.object_add(type=kind)
    b = o.rigid_body
    b.collision_shape = shape
    b.friction, b.restitution = friction, bounce
    b.use_margin, b.collision_margin = True, 0.004
    b.linear_damping, b.angular_damping = 0.12, 0.3
    return b


def simulate(kind, seed):
    """Matrices per body and frame after the release."""
    size, shape, _, frames, _ = SPECS[kind]
    rnd = random.Random(f"{kind}{seed}")
    sc = bpy.context.scene
    sc.gravity = (0, 0, -981 / 4)
    sc.render.fps = FPS
    sc.frame_start, sc.frame_end = 1, frames + 8
    made = []
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, -2))
    table = bpy.context.object
    table.scale = (200, 200, 4)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    body(table, "PASSIVE", "BOX", 0.7, 0.5)
    made.append(table)
    rw = sc.rigidbody_world
    rw.substeps_per_frame, rw.solver_iterations = 60, 60
    rw.point_cache.frame_end = frames + 8
    bodies = []
    for i in range(3 if kind == "coins" else 1):
        o = proxy(size, shape)
        b = body(o, "ACTIVE", shape, 0.55, {"tarot": 0.05, "rune": 0.3, "coins": 0.3}[kind])
        b.mass = 0.01
        # stands in for the rolling friction that Bullet lacks
        b.angular_damping = {"tarot": 0.3, "rune": 0.93, "coins": 0.6}[kind]
        o.rotation_mode = "QUATERNION"
        if kind == "coins":
            p = Vector(((i - 1) * 3.2 + rnd.uniform(-.4, .4), -13 + rnd.uniform(-.8, .8), 7 + rnd.uniform(0, 2)))
            v = Vector(((i - 1) * 2 + rnd.uniform(-4, 4), rnd.uniform(34, 46), rnd.uniform(5, 15)))
            w = Vector((rnd.uniform(-14, 14), rnd.uniform(-14, 14), rnd.uniform(-5, 5)))
        elif kind == "rune":
            p = Vector((rnd.uniform(-1, 1), -12, 5 + rnd.uniform(0, 2)))
            v = Vector((rnd.uniform(-5, 5), rnd.uniform(26, 36), rnd.uniform(0, 12)))
            w = Vector((rnd.uniform(-14, -5), rnd.uniform(-4, 4), rnd.uniform(-3, 3)))
        else:
            p = Vector((-19, rnd.uniform(-2, 2), 7 + rnd.uniform(0, 4)))
            v = Vector((rnd.uniform(40, 65), rnd.uniform(-3, 3), rnd.uniform(5, 20)))
            w = Vector((rnd.uniform(-1, 1), rnd.uniform(2.5, 9), rnd.uniform(-1, 1)))
        q = Quaternion((0, 0, 1), rnd.uniform(-.3, .3)) @ Quaternion((1, 0, 0), rnd.uniform(-.3, .3))
        for f in (1, 4):  # carried for three frames, then released with that speed
            dt = (f - 4) / FPS
            o.location = p + v * dt
            o.rotation_quaternion = Quaternion(w.normalized(), w.length * dt) @ q
            o.keyframe_insert("location", frame=f)
            o.keyframe_insert("rotation_quaternion", frame=f)
        for lay in o.animation_data.action.layers:
            for strip in lay.strips:
                for bag in strip.channelbags:
                    for fc in bag.fcurves:
                        for k in fc.keyframe_points:
                            k.interpolation = "LINEAR"
        b.kinematic = True
        b.keyframe_insert("kinematic", frame=1)
        b.kinematic = False
        b.keyframe_insert("kinematic", frame=4)
        bodies.append(o)
        made.append(o)
    out = [[] for _ in bodies]
    for f in range(1, frames + 8):
        sc.frame_set(f)
        if f >= 4:
            dg = bpy.context.evaluated_depsgraph_get()
            for k, o in enumerate(bodies):
                out[k].append(o.evaluated_get(dg).matrix_world.copy())
    bpy.ops.rigidbody.world_remove()
    for o in made:
        bpy.data.objects.remove(o, do_unlink=True)
    sc.frame_set(1)
    return out


def project(cam, p):
    """Picture position, -1..1 inside the frame."""
    loc, tgt, lens = cam
    z = (Vector(loc) - Vector(tgt)).normalized()
    x = Vector((1, 0, 0))
    y = z.cross(x)
    d = Vector(p) - Vector(loc)
    t = 2 * lens / 36 / max(-d.dot(z), .01)
    return d.dot(x) * t * H / W, d.dot(y) * t


def corners(size, m):
    return [m @ Vector((a * size[0] / 2, b * size[1] / 2, c * size[2] / 2))
            for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)]


def judge(kind, runs):
    """Aligned motion and its length, or the reason why it is no good."""
    size, _, _, _, cam = SPECS[kind]
    ends = [r[-1] for r in runs]
    for m in ends:
        if abs(m.col[2][2]) < (0.9985 if kind == "rune" else 0.9995):
            return "not flat"
        if abs(m.translation.z - size[2] / 2) > 0.03:
            return "not on the table"
    if kind == "coins":
        c = sum((m.translation for m in ends), Vector()) / 3
        fix = Matrix.Translation((-c.x, -c.y, 0))
        gap = min((ends[a].translation - ends[b].translation).length for a, b in ((0, 1), (0, 2), (1, 2)))
        if gap < size[0] + 0.15:
            return "coins touch"
    else:
        up = ends[0].col[1].to_3d()
        fix = (Matrix.Rotation(math.pi / 2 - math.atan2(up.y, up.x), 4, "Z")
               @ Matrix.Translation((-ends[0].translation.x, -ends[0].translation.y, 0)))
    runs = [[fix @ m for m in r] for r in runs]
    for r in runs:
        pts = [project(cam, p) for p in corners(size, r[-1])]
        if max(max(abs(x), abs(y)) for x, y in pts) > 0.9:
            return "outside the picture"
        pts = [project(cam, p) for p in corners(size, r[0])]
        if not any(all(s * p[a] > 1.02 for p in pts) for a in (0, 1) for s in (-1, 1)):
            return "starts inside the picture"
    if kind == "tarot" and runs[0][0].col[2][2] * runs[0][-1].col[2][2] > 0:
        return "shows the same side"
    if kind == "tarot":
        up = math.copysign(1, runs[0][-1].col[2][2])
        back = [m for m in runs[0] if up * m.col[2].to_3d().dot(Vector(cam[0]) - m.translation) < 0
                and max(abs(c) for c in project(cam, m.translation)) < 0.75]
        if len(back) < 5:
            return "back hardly seen"
    last = 0
    for r in runs:
        for f in range(len(r) - 1):
            if max((a - b).length for a, b in zip(corners(size, r[f]), corners(size, r[-1]))) > (0.06 if kind == "rune" else 0.02):
                last = max(last, f)
    if last > len(runs[0]) - 6:
        return "still moving"
    if last > {"tarot": 40, "rune": 60, "coins": 62}[kind]:
        return "too long"
    return [r[:last + 5] for r in runs]


def motion(kind, take, out_dir):
    """take-th good throw, kept in a small file so that all results share it."""
    path = os.path.join(out_dir, f"{kind}_{take}.json")
    if os.path.exists(path):
        return [[Matrix(m) for m in r] for r in json.load(open(path))]
    why, good, seed = {}, 0, SPECS[kind][2]
    while seed < 1500:
        res = judge(kind, simulate(kind, seed))
        if isinstance(res, str):
            why[res] = why.get(res, 0) + 1
        elif good == take:
            os.makedirs(out_dir, exist_ok=True)
            json.dump([[[list(v) for v in m] for m in r] for r in res], open(path, "w"))
            with open(os.path.join(out_dir, "seeds.txt"), "a") as f:
                f.write(f"{kind} {take} seed {seed} frames {len(res[0])} {why}\n")
            return res
        else:
            good += 1
        seed += 1
    raise RuntimeError(f"no good throw for {kind}: {why}")


# ── Looks ──────────────────────────────────────────────────────────────────

def image_node(n, path, color=True):
    t = n.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(path, check_existing=True)
    if not color:
        t.image.colorspace_settings.name = "Non-Color"
    return t


def table(tex, diff, rough, tile, dark):
    bpy.ops.mesh.primitive_plane_add(size=120)
    m, n, l = wb.new_mat("Table")
    b = n["Principled BSDF"]
    tc, mp = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (1 / tile,) * 3
    mp.inputs["Location"].default_value = (0.31, 0.17, 0)
    l.new(tc.outputs["Object"], mp.inputs["Vector"])
    c, r, nn = (image_node(n, pr.tex_path(tex + s), k) for s, k in ((diff, 1), (rough, 0), ("_nor_gl.jpg", 0)))
    for t in (c, r, nn):
        l.new(mp.outputs["Vector"], t.inputs["Vector"])
    g = n.new("ShaderNodeHueSaturation")
    g.inputs["Value"].default_value = dark
    l.new(c.outputs["Color"], g.inputs["Color"])
    l.new(g.outputs["Color"], b.inputs["Base Color"])
    l.new(r.outputs["Color"], b.inputs["Roughness"])
    nm = n.new("ShaderNodeNormalMap")
    l.new(nn.outputs["Color"], nm.inputs["Color"])
    l.new(nm.outputs["Normal"], b.inputs["Normal"])
    bpy.context.object.data.materials.append(m)


def light(loc, size, power, color):
    d = bpy.data.lights.new("Softbox", "AREA")
    d.size, d.energy, d.color = size, power, color
    o = bpy.data.objects.new("Softbox", d)
    o.location = loc
    o.rotation_euler = (-Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    bpy.context.collection.objects.link(o)


def mesh(name, verts, faces, uvs=None, mats=(), smooth=True):
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    if uvs:
        lay = me.uv_layers.new()
        for lp in me.loops:
            lay.data[lp.index].uv = uvs[lp.vertex_index]
    for m in mats:
        me.materials.append(m)
    me.update()
    for p in me.polygons:
        p.use_smooth = smooth
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    return o


def card_mat(path):
    m, n, l = wb.new_mat(os.path.basename(path))
    b = n["Principled BSDF"]
    t = image_node(n, path)
    l.new(t.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.42
    b.inputs["Coat Weight"].default_value = 0.25
    b.inputs["Coat Roughness"].default_value = 0.25
    return m


def make_card(front):
    """Two printed sides and a paper edge, corners rounded like the artwork."""
    w, h, t = CARD
    r, ring = 0.42, []
    for cx, cy, a0 in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
        for k in range(9):
            a = math.radians(a0 + k * 90 / 8)
            ring.append((cx * (w / 2 - r) + r * math.cos(a), cy * (h / 2 - r) + r * math.sin(a)))
    n = len(ring)
    verts = [(x, y, t / 2) for x, y in ring] + [(x, y, -t / 2) for x, y in ring]
    # 0.6 % inside the picture, so the transparent rim never shows
    uv = [(0.5 + x / w * .988, 0.5 + y / h * .988) for x, y in ring]
    uvs = uv + [(1 - u, v) for u, v in uv]
    faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))]
    faces += [(i + n, (i + 1) % n + n, (i + 1) % n, i) for i in range(n)]
    paper = wb.new_mat("Paper")[0]
    paper.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.75, .7, .6, 1)
    o = mesh("Card", verts, faces, uvs, [card_mat(front), card_mat(os.path.join(IMG, "tarot", "back.webp")), paper], False)
    for i, p in enumerate(o.data.polygons):
        p.material_index = min(i, 2)
    return o


def make_stone(rune):
    """Pebble with the outline and the surface of the rune photo."""
    path = os.path.join(IMG, "spirit", f"rune_{rune}.webp")
    im = bpy.data.images.load(path, check_existing=True)
    iw, ih = im.size
    px = im.pixels[:]
    w, h, t = STONE

    def inside(u, v):
        x, y = int(u * iw), int(v * ih)
        return 0 <= x < iw and 0 <= y < ih and px[(y * iw + x) * 4 + 3] > 0.6

    seg, rings = 96, 28
    rim = []
    for s in range(seg):
        a = 2 * math.pi * s / seg
        k = 0.3
        while k < 1.1 and inside(.5 + math.cos(a) * k / 2, .5 + math.sin(a) * k / 2):
            k += 0.004
        rim.append(k - 0.012)
    rim = [sum(rim[(s + d) % seg] for d in range(-2, 3)) / 5 for s in range(seg)]
    verts, uvs, faces = [], [], []
    for j in range(2 * rings + 1):  # top centre -> rim -> bottom centre
        f = math.pi * j / (2 * rings)
        rr, zz = math.sin(f), belly(round(math.cos(f), 6))
        for s in range(seg):
            a = 2 * math.pi * s / seg
            x, y = math.cos(a) * rim[s] * rr, math.sin(a) * rim[s] * rr
            verts.append((x * w / 2, y * h / 2, zz * t / 2))
            uvs.append((.5 + x / 2, .5 + y / 2))
    for j in range(2 * rings):
        for s in range(seg):
            a, b = j * seg + s, j * seg + (s + 1) % seg
            faces.append((a, a + seg, b + seg, b))
    m, n, l = wb.new_mat("Stone")
    b = n["Principled BSDF"]
    ph = image_node(n, path)
    tc = n.new("ShaderNodeTexCoord")
    rock = image_node(n, pr.tex_path("rock_wall_10_Diffuse.jpg"))
    rock.projection, rock.projection_blend = "BOX", 0.4
    mp = n.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (.12,) * 3
    l.new(tc.outputs["Object"], mp.inputs["Vector"])
    l.new(mp.outputs["Vector"], rock.inputs["Vector"])
    grey = n.new("ShaderNodeHueSaturation")
    grey.inputs["Saturation"].default_value = 0.25
    grey.inputs["Value"].default_value = 0.35
    l.new(rock.outputs["Color"], grey.inputs["Color"])
    sep = n.new("ShaderNodeSeparateXYZ")
    l.new(tc.outputs["Object"], sep.inputs["Vector"])
    mr = n.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value = 0.02
    mr.inputs["From Max"].default_value = 0.2
    l.new(sep.outputs["Z"], mr.inputs["Value"])
    mix = n.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    l.new(mr.outputs["Result"], mix.inputs["Factor"])
    l.new(grey.outputs["Color"], mix.inputs["A"])
    dim = n.new("ShaderNodeHueSaturation")  # the photo already holds light
    dim.inputs["Value"].default_value = 0.5
    l.new(ph.outputs["Color"], dim.inputs["Color"])
    l.new(dim.outputs["Color"], mix.inputs["B"])
    l.new(mix.outputs["Result"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.72
    bw, bump = n.new("ShaderNodeRGBToBW"), n.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.35
    bump.inputs["Distance"].default_value = 0.03
    l.new(mix.outputs["Result"], bw.inputs["Color"])
    l.new(bw.outputs["Val"], bump.inputs["Height"])
    l.new(bump.outputs["Normal"], b.inputs["Normal"])
    return mesh("Stone", verts, faces, uvs, [m])


def make_coin(mat):
    """Cast bronze coin, Kaiyuan Tongbao: writing on one side, the other plain."""
    r, t = COIN[0] / 2, COIN[2]
    hole, seg = 0.3, 96
    prof = [(1.0, t / 2 - .02), (.985, t / 2), (.87, t / 2), (.85, t / 2 - .045)]
    verts, faces = [], []

    def add(pts):
        verts.extend(pts)
        return len(verts) - len(pts)

    def sq(a, k):  # square with the same angles as the circle
        c, s = math.cos(a), math.sin(a)
        return k * c / max(abs(c), abs(s)), k * s / max(abs(c), abs(s))

    ang = [2 * math.pi * (i + .5) / seg + math.pi / 4 - math.pi / seg for i in range(seg)]
    loops = [[(r * k * math.cos(a), r * k * math.sin(a), z) for a in ang] for k, z in prof]
    for k, z in ((hole + .12, t / 2 - .045), (hole + .1, t / 2), (hole + .02, t / 2), (hole, t / 2 - .02)):
        loops.append([(*sq(a, k), z) for a in ang])
    loops = loops + [[(x, y, -z) for x, y, z in lp] for lp in reversed(loops)]
    idx = [add(lp) for lp in loops]
    for a, b in zip(idx, idx[1:] + idx[:1]):
        for i in range(seg):
            j = (i + 1) % seg
            faces.append((a + i, b + i, b + j, a + j)[::-1])
    coin = mesh("Coin", verts, faces, None, [mat], False)
    font = bpy.data.fonts.load(next(p for p in (r"C:\Windows\Fonts\simkai.ttf", r"C:\Windows\Fonts\msjhbd.ttc",
                                                r"C:\Windows\Fonts\msjh.ttc", r"C:\Windows\Fonts\simsun.ttc") if os.path.exists(p)),
                               check_existing=True)
    parts = [coin]
    for ch, x, y in (("\u958b", 0, .74), ("\u5143", 0, -.74), ("\u901a", .74, 0), ("\u5bf6", -.74, 0)):
        c = bpy.data.curves.new("Sign", "FONT")
        c.body, c.font, c.size = ch, font, 0.56
        c.align_x, c.align_y = "CENTER", "CENTER"
        c.extrude, c.bevel_depth, c.offset = 0.022, 0.006, 0.004
        o = bpy.data.objects.new("Sign", c)
        o.location = (x, y, t / 2 - .04)
        bpy.context.collection.objects.link(o)
        parts.append(o)
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action="DESELECT")
    for o in parts[1:]:
        o.select_set(True)
    bpy.context.view_layer.objects.active = parts[1]
    bpy.ops.object.convert(target="MESH")
    for o in parts[1:]:
        o.data.materials.clear()
        o.data.materials.append(mat)
    coin.select_set(True)
    bpy.context.view_layer.objects.active = coin
    bpy.ops.object.join()
    return coin


def bronze():
    """Old bronze: worn bright on the raised parts, dark green-brown below."""
    m, n, l = wb.new_mat("Bronze")
    b = n["Principled BSDF"]
    tc = n.new("ShaderNodeTexCoord")
    ao = n.new("ShaderNodeAmbientOcclusion")
    ao.inputs["Distance"].default_value = 0.12
    no = n.new("ShaderNodeTexNoise")
    no.inputs["Scale"].default_value = 5
    no.inputs["Detail"].default_value = 10
    l.new(tc.outputs["Object"], no.inputs["Vector"])
    wear = n.new("ShaderNodeMath")
    wear.operation = "MULTIPLY_ADD"
    l.new(no.outputs["Fac"], wear.inputs[0])
    wear.inputs[1].default_value = 0.9
    l.new(ao.outputs["AO"], wear.inputs[2])
    mr = n.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value, mr.inputs["From Max"].default_value = 1.12, 1.75
    l.new(wear.outputs[0], mr.inputs["Value"])
    mix = n.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.inputs["A"].default_value = (.03, .034, .022, 1)
    mix.inputs["B"].default_value = (.46, .27, .1, 1)
    l.new(mr.outputs["Result"], mix.inputs["Factor"])
    l.new(mix.outputs["Result"], b.inputs["Base Color"])
    met = n.new("ShaderNodeMapRange")
    met.inputs["To Min"].default_value, met.inputs["To Max"].default_value = 0.35, 1
    l.new(mr.outputs["Result"], met.inputs["Value"])
    l.new(met.outputs["Result"], b.inputs["Metallic"])
    ro = n.new("ShaderNodeMapRange")
    ro.inputs["To Min"].default_value, ro.inputs["To Max"].default_value = 0.62, 0.24
    l.new(mr.outputs["Result"], ro.inputs["Value"])
    l.new(ro.outputs["Result"], b.inputs["Roughness"])
    bump = n.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value, bump.inputs["Distance"].default_value = 0.25, 0.01
    fine = n.new("ShaderNodeTexNoise")
    fine.inputs["Scale"].default_value = 24
    fine.inputs["Detail"].default_value = 8
    l.new(tc.outputs["Object"], fine.inputs["Vector"])
    l.new(fine.outputs["Fac"], bump.inputs["Height"])
    l.new(bump.outputs["Normal"], b.inputs["Normal"])
    return m


# ── Scene ──────────────────────────────────────────────────────────────────

def main():
    out, name = sys.argv[sys.argv.index("--") + 1:][:2]
    kind, *rest = name.split("_")
    sc = pr.setup("brown_photostudio_02.hdr", 0.3 if name.startswith("coins") else 0.12, SAMPLES, transparent=False, show_hdri=True)
    pr.backlit_glass()
    sc.view_settings.look = "AgX - Medium High Contrast"
    runs = motion(kind, int(rest[0]) if kind == "coins" else 0, out)
    sc = bpy.context.scene
    if kind == "rune":
        table("brown_leather", "_Diffuse.jpg", "_Rough.jpg", 10, 0.3)
    else:
        table("dark_wood", "_diff.jpg", "_rough.jpg", 34, 0.32)
    k = {"tarot": 1.0, "rune": 0.3, "coins": 0.55}[kind]
    s = math.sqrt(k)
    light((-26 * s, 20 * s, 30 * s), 14 * s, 52000 * k, (1, .86, .68))
    light((24 * s, -14 * s, 26 * s), 20 * s, 6000 * k, (.75, .85, 1))

    if kind == "tarot":
        objs = [make_card(os.path.join(IMG, "tarot", "back.webp" if rest[0] == "back" else f"major_{rest[0]}.webp"))]
        tops = [True]
    elif kind == "rune":
        objs, tops = [make_stone(rest[0])], [True]
    else:
        mat = bronze()
        objs = [make_coin(mat) for _ in range(3)]
        plain = int(rest[1]) - 6  # plain side counts 3, written side 2
        order = [1, 0, 2] if rest[0] == "0" else [2, 1, 0]
        tops = [order[i] >= plain for i in range(3)]
    for o, r, top in zip(objs, runs, tops):
        turn = Matrix.Identity(4)
        if (r[-1].col[2][2] > 0) != top:
            turn = Matrix.Rotation(math.pi, 4, "Y")
        o.rotation_mode = "QUATERNION"
        prev = None
        for f, m in enumerate(r):
            loc, q, _ = (m @ turn).decompose()
            if prev and prev.dot(q) < 0:
                q.negate()
            prev = q.copy()
            o.location, o.rotation_quaternion = loc, q
            o.keyframe_insert("location", frame=f)
            o.keyframe_insert("rotation_quaternion", frame=f)
        for lay in o.animation_data.action.layers:
            for strip in lay.strips:
                for bag in strip.channelbags:
                    for fc in bag.fcurves:
                        for p in fc.keyframe_points:
                            p.interpolation = "LINEAR"

    loc, tgt, lens = SPECS[kind][4]
    cd = bpy.data.cameras.new("Cam")
    cd.lens = lens
    cam = bpy.data.objects.new("Cam", cd)
    cam.location = loc
    cam.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    bpy.context.collection.objects.link(cam)
    sc.camera = cam
    cd.dof.use_dof = True
    cd.dof.focus_distance = (Vector(tgt) - Vector(loc)).length
    cd.dof.aperture_fstop = 0.11  # f/11 at 1 unit = 1 cm
    sc.render.use_motion_blur = True
    sc.render.motion_blur_shutter = 0.45
    sc.render.resolution_x, sc.render.resolution_y = W, H

    first, last = 0, len(runs[0]) - 1
    if kind == "tarot":
        eye, up = Vector(loc), 1 if runs[0][-1].col[2][2] > 0 else -1
        seen = [up * m.col[2].to_3d().dot(eye - m.translation) for m in runs[0]]
        front = max(1, min(f for f, v in enumerate(seen) if v > 0) - 1)  # -1: motion blur
        first, last = (0, front - 1) if rest[0] == "back" else (front, last)
    only = os.environ.get("ORACLE_FRAMES")  # quick look, e.g. "10-12"
    if only:
        first, last = (int(x) for x in only.split("-"))
        last = min(last, len(runs[0]) - 1)
    wb.render_range(os.path.join(out, name), first, last)
