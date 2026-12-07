"""B3: luminous meditating figure with the seven chakras (turntable).

usage: blender -b --python tools/blender/chakra_body.py -- <out_dir> [frames] [size]
The body is a metaball sculpture (smooth, organic, no external assets) in a
translucent glass-like light material; chakras glow along the spine.
"""
import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(__file__))
import wb_common as wb  # noqa: E402

CHAKRAS = [  # (height, color) root -> crown
    (-0.62, "#EF4444"), (-0.45, "#F97316"), (-0.27, "#FACC15"), (-0.05, "#22C55E"),
    (0.17, "#38BDF8"), (0.43, "#6366F1"), (0.66, "#C084FC"),
]


def body():
    mb = bpy.data.metaballs.new("Body")
    mb.resolution = 0.03
    mb.render_resolution = 0.02
    obj = bpy.data.objects.new("Body", mb)
    bpy.context.collection.objects.link(obj)

    def ball(co, r, kind="BALL", size=None, rot=None):
        e = mb.elements.new()
        e.co = co
        e.radius = r * 1.7  # metaball influence radius vs. visible size
        e.type = kind
        if size:
            e.size_x, e.size_y, e.size_z = size
        if rot:
            e.rotation = rot
        return e

    ball((0, 0, 0.47), 0.19)                                   # head
    ball((0, 0, 0.30), 0.08)                                   # neck
    ball((0, 0, 0.0), 0.32, "ELLIPSOID", (0.75, 0.5, 1.1))     # chest
    ball((0, 0, -0.32), 0.3, "ELLIPSOID", (0.85, 0.6, 0.8))    # belly / hips
    def limb(p0, p1, r0, r1, step=0.04):
        """Chain of balls from p0 to p1 so limbs merge into smooth tubes."""
        n = max(2, int(math.dist(p0, p1) / step))
        for i in range(n + 1):
            t = i / n
            ball(tuple(p0[k] + (p1[k] - p0[k]) * t for k in range(3)), r0 + (r1 - r0) * t)

    for s in (-1, 1):
        ball((s * 0.22, 0, 0.14), 0.1)                                     # shoulder
        limb((s * 0.25, 0, 0.12), (s * 0.34, 0.0, -0.18), 0.075, 0.06)     # upper arm
        limb((s * 0.34, 0.0, -0.18), (s * 0.36, -0.2, -0.44), 0.06, 0.05)  # forearm
        ball((s * 0.36, -0.22, -0.47), 0.055)                              # hand on knee
        limb((s * 0.14, 0, -0.5), (s * 0.44, -0.12, -0.6), 0.11, 0.085)    # thigh
        limb((s * 0.44, -0.12, -0.6), (-s * 0.14, -0.3, -0.62), 0.08, 0.06)  # shin crossing
    # translucent light body: faint lavender volume + bright fresnel rim
    mat = wb.glow_shell("Aura", "#DDD6FE", strength=1.3, power=1.6)
    n, l = mat.node_tree.nodes, mat.node_tree.links
    em = n.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = wb.hex_rgb("#7C3AED")
    em.inputs["Strength"].default_value = 0.25
    add = n.new("ShaderNodeAddShader")
    mix = [x for x in n if x.bl_idname == "ShaderNodeMixShader"][0]
    l.new(mix.outputs[0], add.inputs[0])
    l.new(em.outputs[0], add.inputs[1])
    l.new(add.outputs[0], n["Material Output"].inputs["Surface"])
    obj.data.materials.append(mat)
    return obj


def build(piv):
    objs = [body()]
    for z, col in CHAKRAS:
        s = wb.uv_sphere(0.055, seg=32, rings=16, loc=(0, 0, z))
        wb.assign(s, wb.principled("C" + col, col, emission=col, strength=4))
        glow = wb.uv_sphere(0.11, seg=32, rings=16, loc=(0, 0, z))
        wb.assign(glow, wb.glow_shell("G" + col, col, strength=1.2, power=1.5))
        objs += [s, glow]
    # energy channel (sushumna)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.012, depth=1.4, location=(0, 0, 0.02))
    ch = bpy.context.active_object
    wb.assign(ch, wb.principled("Channel", "#FFFFFF", emission="#F5F3FF", strength=4))
    objs.append(ch)
    # lotus seat ring
    bpy.ops.mesh.primitive_torus_add(major_radius=0.55, minor_radius=0.01, location=(0, 0, -0.8))
    ring = bpy.context.active_object
    wb.assign(ring, wb.principled("Seat", "#C084FC", emission="#C084FC", strength=5))
    objs.append(ring)
    halo = wb.uv_sphere(1.05)
    wb.assign(halo, wb.glow_shell("Halo", "#7C3AED", strength=0.7, power=4))
    objs.append(halo)
    wb.parent(objs, piv)


def main():
    a = wb.argv()
    out = a[0]
    frames = int(a[1]) if len(a) > 1 else 36
    size = int(a[2]) if len(a) > 2 else 360
    wb.reset_scene()
    piv = wb.pivot()
    build(piv)
    cam = wb.camera_and_lights(dist=3.3, rim="#C084FC", key_e=300, rim_e=300)
    cam.location = (0, -3.1, 0.35)
    cam.rotation_euler = (math.radians(84), 0, 0)
    wb.render_turntable(piv, os.path.join(out, "chakra_body"), frames=frames, size=size)


if __name__ == "__main__":
    main()
