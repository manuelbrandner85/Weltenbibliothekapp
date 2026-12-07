"""The "Kaninchenbau" of the research page: a red burrow of rock and twisted
roots that pulls the camera in. Secret files, prints and maps are carried by
the same draught, turn to the camera for a moment and rush past.

The wall repeats every W metres, the papers every S metres; the camera moves
exactly one period per film, so it loops seamlessly.

usage: first python tools/video/case_papers.py <papers_dir> photos, then (visible)
blender --factory-startup --python tools/blender/live_queue.py -- \
    burrow <still|loop> <log> <out_dir> {} <papers_dir> [samples] [frames]
then: ffmpeg -framerate 24 -i f%03d.png -c:v libx264 -crf 25 -pix_fmt yuv420p -movflags +faststart out.mp4
"""
import glob
import math
import os
import random
import sys

import bpy
from mathutils import Euler, Matrix, Vector, noise

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import photoreal as pr  # noqa: E402
import wb_common as wb  # noqa: E402

R, W, TURNS, ARMS = 1.75, 15.0, 5, 5  # TURNS: ridge phase turns per period, a multiple of ARMS
S, COPIES, SWIRL = 9.0, 3, math.radians(130)  # papers: period, copies in depth, turn per period
TAU = 2 * math.pi


def soft(x, y, z, f):
    """Noise on the tunnel wall that repeats after W."""
    t = z / W
    a = noise.noise(Vector((x * f, y * f, z * f)))
    b = noise.noise(Vector((x * f, y * f, (z - W) * f)))
    return a * (1 - t) + b * t


def radius(a, z):
    x, y = R * math.cos(a), R * math.sin(a)
    ridge = abs(math.sin((ARMS * a + TAU * TURNS * z / W) / 2 + soft(x, y, z, .7)))
    return R + .34 * soft(x, y, z, .8) - .2 * ridge ** 3 + .16 * abs(soft(x, y, z, 2.6)) + .09 * abs(soft(x, y, z, 6)) + .03 * soft(x, y, z, 15)


def rock():
    m, n, l = wb.new_mat("rock")
    b = n["Principled BSDF"]
    tc, mp = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (9 / W,) * 3
    l.new(tc.outputs["Object"], mp.inputs["Vector"])

    def img(part):
        i = n.new("ShaderNodeTexImage")
        i.image = bpy.data.images.load(pr.tex_path(f"rock_wall_10_{part}.jpg"))
        i.projection, i.projection_blend = "BOX", .3
        l.new(mp.outputs[0], i.inputs[0])
        return i.outputs[0]

    col = img("Diffuse")
    mix = n.new("ShaderNodeMix")
    mix.data_type, mix.blend_type = "RGBA", "MULTIPLY"
    mix.inputs["Factor"].default_value = 1
    mix.inputs["B"].default_value = (1.5, .95, .8, 1)
    l.new(col, mix.inputs["A"])
    l.new(mix.outputs["Result"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = .58  # damp
    bump = n.new("ShaderNodeBump")
    bump.inputs["Distance"].default_value, bump.inputs["Strength"].default_value = .07, 1
    l.new(col, bump.inputs["Height"])
    l.new(bump.outputs[0], b.inputs["Normal"])
    return m


def bark():
    m, n, l = wb.new_mat("bark")
    b = n["Principled BSDF"]
    tc, no, cr = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeTexNoise"), n.new("ShaderNodeValToRGB")
    no.inputs["Scale"].default_value, no.inputs["Detail"].default_value = 60, 10
    no.inputs["Distortion"].default_value = 1.6
    cr.color_ramp.elements[0].color, cr.color_ramp.elements[1].color = (.05, .026, .017, 1), (.3, .19, .12, 1)
    cr.color_ramp.elements[0].position, cr.color_ramp.elements[1].position = .35, .7
    l.new(tc.outputs["Object"], no.inputs["Vector"])
    l.new(no.outputs[0], cr.inputs[0])
    l.new(cr.outputs[0], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = .7
    bump = n.new("ShaderNodeBump")
    bump.inputs["Distance"].default_value = .012
    l.new(no.outputs[0], bump.inputs["Height"])
    l.new(bump.outputs[0], b.inputs["Normal"])
    return m


def tunnel(col):
    na, nz = 300, 720
    v = []
    for j in range(nz + 1):
        z = W * j / nz
        for i in range(na):
            a = TAU * i / na
            r = radius(a, z)
            v.append((r * math.cos(a), r * math.sin(a), z))
    f = [(j * na + i, j * na + (i + 1) % na, (j + 1) * na + (i + 1) % na, (j + 1) * na + i)
         for j in range(nz) for i in range(na)]
    me = bpy.data.meshes.new("wall")
    me.from_pydata(v, [], f)
    me.polygons.foreach_set("use_smooth", [True] * len(f))
    me.materials.append(rock())
    col.objects.link(bpy.data.objects.new("wall", me))
    # Roots grow along the same screw as the ridges, half sunk into the wall.
    rnd, mat = random.Random(4), bark()
    for k in range(46):
        cu = bpy.data.curves.new("root", "CURVE")
        cu.dimensions, cu.bevel_depth, cu.bevel_resolution = "3D", 1, 4
        size, a0, sh = rnd.choice((.012, .018, .025, .04, .065)), rnd.uniform(0, TAU), rnd.uniform(0, 50)
        sp = cu.splines.new("POLY")
        sp.points.add(260)
        for q, p in enumerate(sp.points):
            z = W * q / 260
            w1 = math.sin(TAU * 2 * z / W + sh) * .3 + math.sin(TAU * 5 * z / W + sh * 3) * .13 \
                + math.sin(TAU * 17 * z / W + sh * 7) * .03
            a = a0 - TAU * TURNS / ARMS * z / W + w1
            r = radius(a, z) - size * (.5 + .9 * math.sin(TAU * 3 * z / W + sh))
            p.co = (r * math.cos(a), r * math.sin(a), z, 1)
            p.radius = size * (1 + .3 * math.sin(TAU * 4 * z / W + sh) + .12 * math.sin(TAU * 31 * z / W + sh))
        cu.materials.append(mat)
        col.objects.link(bpy.data.objects.new("root", cu))


def sheet(name, w, h, bend, mat):
    """A sheet of paper, curled around a slanted axis. Faces +Z."""
    n, v, f = 14, [], []
    for j in range(n + 1):
        for i in range(n + 1):
            x, y = (i / n - .5) * w, (j / n - .5) * h
            t = (x * bend[0] + y * bend[1]) / max(w, h)
            v.append((x, y, bend[2] * t * t * w + .02 * w * math.sin(5 * t + 9 * bend[0])))
    for j in range(n):
        for i in range(n):
            k = j * (n + 1) + i
            f.append((k, k + 1, k + n + 2, k + n + 1))
    me = bpy.data.meshes.new(name)
    me.from_pydata(v, [], f)
    uv = me.uv_layers.new()
    for lo in me.loops:
        uv.data[lo.index].uv = ((lo.vertex_index % (n + 1)) / n, (lo.vertex_index // (n + 1)) / n)
    me.polygons.foreach_set("use_smooth", [True] * len(f))
    me.materials.append(mat)
    return me


def paper_mat(path):
    m, n, l = wb.new_mat(os.path.basename(path))
    b = n["Principled BSDF"]
    i = n.new("ShaderNodeTexImage")
    i.image = bpy.data.images.load(path)
    l.new(i.outputs[0], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = .5 if "print_" in path else .8
    tr, mix = n.new("ShaderNodeBsdfTranslucent"), n.new("ShaderNodeMixShader")
    mix.inputs[0].default_value = .05 if "print_" in path else .22  # red light shines through thin paper
    l.new(i.outputs[0], tr.inputs[0])
    l.new(b.outputs[0], mix.inputs[1])
    l.new(tr.outputs[0], mix.inputs[2])
    l.new(mix.outputs[0], n["Material Output"].inputs["Surface"])
    return m, i.image.size[0] / i.image.size[1]


def papers(folder, screw, frames):
    rnd = random.Random(21)
    files = sorted(glob.glob(os.path.join(folder, "*.jpg")))
    prints = [f for f in files if "print_" in f]
    other = [f for f in files if "print_" not in f]
    rnd.shuffle(prints)
    rnd.shuffle(other)
    order = [x for a, b in zip(prints, zip(other[::2], other[1::2])) for x in (a, *b)]
    col = bpy.context.scene.collection
    for k, path in enumerate(order):
        mat, asp = paper_mat(path)
        big = .5 if "print_" in path else .24 if "note_" in path else .42
        w, h = (big, big / asp) if asp > 1 else (big * asp, big)
        me = sheet("p", w, h, (rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(.25, .7)), mat)
        d0 = S * (k + rnd.uniform(0, .5)) / len(order)
        a = math.radians(137.5) * k  # spread evenly around the middle
        rad = rnd.uniform(.5, .82)
        tilt = (rnd.uniform(.15, .4), rnd.uniform(0, TAU))
        roll = rnd.uniform(-.2, .2)
        # One set behind the camera (it shades the lamp) and one in the far
        # haze, so that the last frame meets the first.
        for c in range(-1, COPIES + 1):
            d = d0 + c * S
            # upright when it is one metre in front of the camera
            turn = SWIRL * (d - 1) / S
            o = bpy.data.objects.new("paper", me)
            o.parent = screw
            o.location = (rad * math.cos(a + turn), rad * math.sin(a + turn), -d)
            o.rotation_euler = (0, 0, turn + roll)
            o.rotation_mode = "ZYX"  # flutter in the sheet's own axes, then the roll
            for ax, q in ((0, 0), (1, 1.7)):
                o.driver_add("rotation_euler", ax).driver.expression = (
                    f"{tilt[0]:.3f}*sin({tilt[1] + q:.3f}+{TAU * 2 / S:.4f}*({d:.4f}-frame*{S / frames!r}))"
                    f"*(1+0.25*max(0,{d:.4f}-frame*{S / frames!r}-2))")
            col.objects.link(o)
    # Torn scraps and dust.
    scrap = wb.principled("scrap", "#CDBE9A", 0, .85)
    kinds = [sheet("s", rnd.uniform(.012, .05), rnd.uniform(.01, .035), (1, rnd.uniform(-1, 1), .8), scrap)
             for _ in range(8)]
    for _ in range(90):
        d0, a, rad = rnd.uniform(0, S), rnd.uniform(0, TAU), rnd.uniform(.3, 1.25)
        me, e = rnd.choice(kinds), Euler([rnd.uniform(0, TAU) for _ in range(3)])
        for c in range(-1, 3):
            t = SWIRL * c
            o = bpy.data.objects.new("scrap", me)
            o.parent = screw
            o.matrix_local = Matrix.Rotation(t, 4, "Z") @ Matrix.Translation(
                (rad * math.cos(a), rad * math.sin(a), -d0 - c * S)) @ e.to_matrix().to_4x4()
            col.objects.link(o)


def light(name, kind, parent, loc, energy, color, size, **kw):
    li = bpy.data.lights.new(name, kind)
    li.energy, li.color = energy, color
    if kind == "AREA":
        li.shape, li.size = "DISK", size
    else:
        li.shadow_soft_size = size
    for k, x in kw.items():
        setattr(li, k, x)
    o = bpy.data.objects.new(name, li)
    o.parent, o.location = parent, loc
    bpy.context.scene.collection.objects.link(o)
    return o


def main():
    out, kind, folder, *rest = wb.argv()
    os.makedirs(out, exist_ok=True)
    samples = int(rest[0]) if rest else 72
    frames = int(rest[1]) if len(rest) > 1 else 192
    sc = pr.setup(samples=samples, strength=0.0, transparent=False)
    sc.view_settings.look = "AgX - High Contrast"
    sc.cycles.use_light_tree = True
    sc.cycles.max_bounces, sc.cycles.volume_bounces = 5, 0
    sc.render.use_persistent_data = True
    sc.render.use_motion_blur, sc.render.motion_blur_shutter = True, .28
    col = bpy.data.collections.new("wall")
    tunnel(col)
    for k in range(-4, 2):
        e = bpy.data.objects.new(f"w{k}", None)
        e.instance_type, e.instance_collection = "COLLECTION", col
        e.location.z = k * W
        sc.collection.objects.link(e)
    # Everything below travels with the camera.
    rig = bpy.data.objects.new("rig", None)
    sc.collection.objects.link(rig)
    rig.driver_add("location", 2).driver.expression = f"{W * .5}-frame*{W / frames!r}"
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    sc.camera, cam.parent = cam, rig
    cam.data.lens, cam.data.sensor_fit, cam.data.sensor_height = 18, "VERTICAL", 36
    cam.data.clip_start, cam.data.clip_end = .02, 100
    w = TAU / frames
    cam.driver_add("location", 0).driver.expression = f".06*sin(frame*{w!r})"
    cam.driver_add("location", 1).driver.expression = f".07*cos(frame*{w!r})"
    cam.driver_add("rotation_euler", 2).driver.expression = f".07*sin(frame*{w!r}+1)"
    screw = bpy.data.objects.new("screw", None)
    sc.collection.objects.link(screw)
    screw.parent = rig
    screw.driver_add("location", 2).driver.expression = f"frame*{S / frames!r}"
    screw.driver_add("rotation_euler", 2).driver.expression = f"-frame*{SWIRL / frames!r}"
    papers(folder, screw, frames)
    # Red glow out of the depth, a weak neutral lamp at the camera for the papers.
    red = (1, .065, .032)
    for d, e in ((2.6, 26), (5, 75), (9, 190), (14, 420), (21, 1200)):
        light("red", "POINT", rig, (0, 0, -d), e, red, .5)
    light("lamp", "AREA", rig, (.15, .4, 1.3), 75, (1, .86, .7), .35)
    bpy.ops.mesh.primitive_cylinder_add(radius=R + .6, depth=50, location=(0, 0, -20), vertices=48)
    haze = bpy.context.active_object
    haze.parent = rig
    m, n, l = wb.new_mat("haze")
    n.clear()
    vol, o = n.new("ShaderNodeVolumePrincipled"), n.new("ShaderNodeOutputMaterial")
    vol.inputs["Density"].default_value, vol.inputs["Color"].default_value = .028, (.5, .26, .22, 1)
    vol.inputs["Anisotropy"].default_value = .3
    l.new(vol.outputs[0], o.inputs["Volume"])
    wb.assign(haze, m)
    sc.render.resolution_x, sc.render.resolution_y = 720, 1280
    if kind == "still":
        sc.frame_set(frames // 3)
        wb.render_still(os.path.join(out, "burrow.png"), 720, 1280)
        return
    import __main__
    q = getattr(__main__, "state", None)
    sc.frame_start, sc.frame_end = 0, frames - 1
    sc.render.filepath = os.path.join(out, "f###")
    if q is None:
        bpy.ops.render.render(animation=True)
    else:
        q["want"], q["rename"] = os.path.join(out, f"f{frames - 1:03d}.png"), None


if __name__ == "__main__":
    main()
