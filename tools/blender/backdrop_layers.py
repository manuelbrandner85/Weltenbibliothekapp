"""B4: keep the original backdrops, add physically rendered layers on top.

usage: blender -b --python tools/blender/backdrop_layers.py -- <src_dir> <out_dir> [name|all] [samples] [pct]

<src_dir> holds the cleaned originals (see prep_backdrops.py). The original
image is placed as an exactly framed, colour-neutral plate (Standard view
transform, emission 1.0 -> pixel values unchanged) behind real 3D:

* dust / sparks from a simulated particle system (Newtonian physics with a
  turbulence force field and brownian motion), rendered with real motion
  blur and depth of field, so near specks become lens bokeh
* a thin participating-media volume lit by a spot light placed on the
  image's own light source, which produces physically correct light shafts
* photographic finish in the compositor: fog-glow bloom and a touch of
  lens dispersion (chromatic aberration)
"""
import math
import os
import random
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(__file__))
import wb_common as wb  # noqa: E402

W, H = 720, 1280
LENS = 35.0
SENSOR_H = 36.0
PLATE_D = 30.0

# light: (u, v) position of the light source in the image (0..1, v down),
# colour, spot energy; dust: colours, count, emit box in image space
# (u0, v0, u1, v1) and depth range; turb: turbulence strength.
SCENES = {
    "world_materie": dict(
        light=((0.35, 0.95), "#7FC4FF", 2500), haze=0.0024,
        dust=(["#9CD2FF", "#E2F2FF", "#4FA8FF"], 156, (0.0, 0.25, 1.0, 1.0), (3.0, 16.0)),
        turb=1.2, spark=(0.004, 0.014), strength=1.75),
    "world_energie": dict(
        light=((0.62, 0.06), "#FFB8E8", 6000), haze=0.0024,
        dust=(["#FF8FCB", "#F5B8FF", "#FFD6EC", "#C48BFF"], 156, (0.3, 0.4, 0.85, 1.0), (4.0, 16.0)),
        turb=1.6, spark=(0.003, 0.012), strength=2.1),
    "world_vorhang": dict(
        light=((0.0, 0.18), "#FFD58A", 9000), haze=0.0084,
        dust=(["#FFE2A8", "#FFF1D2", "#E8B860"], 165, (0.0, 0.0, 1.0, 1.0), (3.0, 14.0)),
        turb=0.8, spark=(0.002, 0.006), strength=0.35, lit=True),
    "world_ursprung": dict(
        light=((0.5, 0.19), "#8BFFF0", 5000), haze=0.0024,
        dust=(["#7FFFEA", "#C8FFF7", "#3DE6D0"], 144, (0.05, 0.05, 0.95, 1.0), (4.0, 16.0)),
        turb=1.2, spark=(0.003, 0.012), strength=1.75),
    "onboarding_hero": dict(
        light=((0.52, 0.47), "#FFD9A8", 7000), haze=0.0024,
        dust=(["#FFB070", "#FF6A4A", "#C4A8FF", "#FFE2C0"], 180, (0.0, 0.0, 1.0, 1.0), (4.0, 16.0)),
        turb=2.0, spark=(0.003, 0.012), strength=2.1),
}


def frame_h(depth):
    return depth * SENSOR_H / LENS


def img_to_world(u, v, depth):
    """Point at [depth] in front of the camera that projects to image (u, v)."""
    h = frame_h(depth)
    w = h * W / H
    return Vector(((u - 0.5) * w, depth, (0.5 - v) * h))


def setup(samples, pct):
    sc = wb.reset_scene()
    sc.render.film_transparent = False
    sc.render.resolution_x, sc.render.resolution_y = W, H
    sc.render.resolution_percentage = pct
    sc.cycles.samples = samples
    sc.cycles.use_adaptive_sampling = True
    sc.cycles.use_denoising = True
    sc.cycles.volume_step_rate = 1.0
    sc.cycles.volume_bounces = 0
    # Standard keeps the original plate colours byte-identical
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    sc.render.use_motion_blur = True
    sc.render.motion_blur_shutter = 0.6
    w = sc.world.node_tree.nodes["Background"]
    w.inputs["Color"].default_value = (0, 0, 0, 1)
    w.inputs["Strength"].default_value = 0.0
    bpy.ops.object.camera_add(location=(0, 0, 0), rotation=(math.radians(90), 0, 0))
    c = bpy.context.active_object
    c.data.lens = LENS
    c.data.sensor_fit = "VERTICAL"
    c.data.sensor_height = SENSOR_H
    sc.camera = c
    return sc, c


def plate(path):
    h = frame_h(PLATE_D)
    w = h * W / H
    bpy.ops.mesh.primitive_plane_add(size=1, location=(0, PLATE_D, 0), rotation=(math.radians(90), 0, 0))
    p = bpy.context.active_object
    p.scale = (w, h, 1)
    m, n, l = wb.new_mat("Plate")
    n.remove(n["Principled BSDF"])
    tex = n.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(path)
    tex.interpolation = "Cubic"
    tc = n.new("ShaderNodeTexCoord")
    l.new(tc.outputs["UV"], tex.inputs["Vector"])
    em = n.new("ShaderNodeEmission")
    em.inputs["Strength"].default_value = 1.0
    l.new(tex.outputs["Color"], em.inputs["Color"])
    l.new(em.outputs[0], n["Material Output"].inputs["Surface"])
    wb.assign(p, m)
    # the plate is a picture, it must not light or shadow the 3D layers
    p.visible_shadow = False
    p.visible_diffuse = False
    p.visible_glossy = False
    p.visible_transmission = False
    p.visible_volume_scatter = False
    return p


def light_shafts(uv, color, energy, density):
    """Thin haze lit by a spot placed on the image's own light source."""
    src = img_to_world(uv[0], uv[1], 26.0)
    bpy.ops.object.light_add(type="SPOT", location=src)
    s = bpy.context.active_object
    s.data.energy = energy * 0.6
    s.data.color = wb.hex_rgb(color)[:3]
    s.data.spot_size = math.radians(70)
    s.data.spot_blend = 1.0
    s.data.shadow_soft_size = 0.5
    s.rotation_euler = (Vector((0, 4, 0)) - src).to_track_quat("-Z", "Y").to_euler()
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 15.5, 0))
    v = bpy.context.active_object
    hh = frame_h(PLATE_D) * 1.2
    v.scale = (hh * W / H * 1.2, 24.0, hh)
    m, n, l = wb.new_mat("Haze")
    n.remove(n["Principled BSDF"])
    pv = n.new("ShaderNodeVolumePrincipled")
    pv.inputs["Density"].default_value = density
    pv.inputs["Anisotropy"].default_value = 0.6  # forward scattering like real dust
    # uneven haze so shafts break up naturally
    no = n.new("ShaderNodeTexNoise")
    no.inputs["Scale"].default_value = 0.25
    no.inputs["Detail"].default_value = 3
    mr = n.new("ShaderNodeMapRange")
    mr.inputs["To Min"].default_value = density * 0.3
    mr.inputs["To Max"].default_value = density * 1.7
    l.new(no.outputs["Fac"], mr.inputs["Value"])
    l.new(mr.outputs["Result"], pv.inputs["Density"])
    l.new(pv.outputs[0], n["Material Output"].inputs["Volume"])
    wb.assign(v, m)
    # occluder blades in front of the spot -> distinct shafts (like light
    # through gaps), positioned between the light and the scene
    random.seed(int(energy))
    to_scene = (Vector((0, 8, 0)) - src).normalized()
    side = to_scene.cross(Vector((0, 1, 0))).normalized()
    if side.length < 0.1:
        side = Vector((1, 0, 0))
    for i in range(7):
        c = src + to_scene * 2.0 + side * random.uniform(-1.6, 1.6)
        bpy.ops.mesh.primitive_cube_add(size=1, location=c)
        b = bpy.context.active_object
        b.scale = (0.12, 0.12, 3.5)
        b.rotation_euler = to_scene.to_track_quat("Z", "Y").to_euler()
        b.rotation_euler.rotate_axis("X", math.radians(90))
        b.visible_camera = False
        wb.assign(b, wb.principled("Blade", "#000000", rough=1.0))


def dust(cfg, turb, spark, strength, frames=40, lit=False):
    """Physically simulated particles: Newtonian motion, turbulence field,
    brownian jitter. Simulated for [frames] then rendered with motion blur."""
    colors, count, box, (d0, d1) = cfg
    # emitter box covering the chosen image region over the depth range
    dm = (d0 + d1) / 2
    a = img_to_world(box[0], box[1], dm)
    b = img_to_world(box[2], box[3], dm)
    center = (a + b) / 2
    bpy.ops.mesh.primitive_cube_add(size=1, location=(center.x, dm, center.z))
    em = bpy.context.active_object
    em.scale = (abs(b.x - a.x), d1 - d0, abs(b.z - a.z))
    # NOTE: instances inherit ray visibility from the emitter in Cycles, so
    # the emitter stays camera-visible and is hidden via show_instancer only
    em.show_instancer_for_render = False
    per = max(1, count // len(colors))
    for i, col in enumerate(colors):
        bpy.ops.mesh.primitive_ico_sphere_add(radius=1, subdivisions=2, location=(0, -50, -50 - i))
        speck = bpy.context.active_object
        if lit:
            # dust in a beam only ever adds light. An opaque speck outside the
            # beam would show as a black dot in front of the bright curtain.
            m, n, l = wb.new_mat("Dust" + col)
            n.remove(n["Principled BSDF"])
            em_n = n.new("ShaderNodeEmission")
            em_n.inputs["Color"].default_value = wb.hex_rgb(col)
            em_n.inputs["Strength"].default_value = strength
            add = n.new("ShaderNodeAddShader")
            l.new(n.new("ShaderNodeBsdfTransparent").outputs[0], add.inputs[0])
            l.new(em_n.outputs[0], add.inputs[1])
            l.new(add.outputs[0], n["Material Output"].inputs["Surface"])
            wb.assign(speck, m)
        else:
            wb.assign(speck, wb.principled("Speck" + col, col, emission=col, strength=strength))
        ps_mod = em.modifiers.new(f"ps{i}", "PARTICLE_SYSTEM")
        ps = ps_mod.particle_system
        ps.seed = 17 + i
        st = ps.settings
        st.count = per
        st.frame_start = 1
        st.frame_end = 1
        st.lifetime = frames + 50
        st.emit_from = "VOLUME"
        st.distribution = "RAND"
        st.physics_type = "NEWTON"
        st.normal_factor = 0.0
        st.factor_random = 0.25
        st.brownian_factor = 0.08
        st.mass = 0.01
        st.effector_weights.gravity = 0.02
        st.render_type = "OBJECT"
        st.instance_object = speck
        st.particle_size = sum(spark)
        st.size_random = 0.95
        st.use_rotations = False
    # turbulence force field drives the drift (air currents)
    bpy.ops.object.effector_add(type="TURBULENCE", location=(center.x, dm, center.z))
    f = bpy.context.active_object
    f.field.strength = turb
    f.field.size = 1.5
    f.field.flow = 0.4
    sc = bpy.context.scene
    sc.frame_start = 1
    sc.frame_end = frames
    for fr in range(1, frames + 1):  # step the simulation
        sc.frame_set(fr)
    return em


def finish(cfg):
    """Fog-glow bloom and a touch of dispersion (Blender 5 compositor)."""
    sc = bpy.context.scene
    t = bpy.data.node_groups.new("Finish", "CompositorNodeTree")
    sc.compositing_node_group = t
    t.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    rl = t.nodes.new("CompositorNodeRLayers")
    gl = t.nodes.new("CompositorNodeGlare")
    gl.inputs["Type"].default_value = "Fog Glow"
    gl.inputs["Quality"].default_value = "High"
    gl.inputs["Threshold"].default_value = 0.85
    gl.inputs["Size"].default_value = 0.5
    gl.inputs["Strength"].default_value = 0.18
    ld = t.nodes.new("CompositorNodeLensdist")
    ld.inputs["Dispersion"].default_value = 0.008
    out = t.nodes.new("NodeGroupOutput")
    t.links.new(rl.outputs["Image"], gl.inputs["Image"])
    t.links.new(gl.outputs["Image"], ld.inputs["Image"])
    t.links.new(ld.outputs["Image"], out.inputs["Image"])


def build(name, src_dir, samples, pct):
    cfg = SCENES[name]
    sc, c = setup(samples, pct)
    plate(os.path.join(src_dir, f"{name}.png"))
    uv, col, energy = cfg["light"]
    light_shafts(uv, col, energy, cfg["haze"])
    dust(cfg["dust"], cfg["turb"], cfg["spark"], cfg["strength"], lit=cfg.get("lit", False))
    if cfg.get("lit"):
        # closer key light from the image's light direction for the dust
        k = img_to_world(uv[0], uv[1], 9.0)
        bpy.ops.object.light_add(type="SPOT", location=k + Vector((-2.0, -3.0, 0)))
        kl = bpy.context.active_object
        kl.data.energy = 15000
        kl.data.color = wb.hex_rgb(col)[:3]
        kl.data.spot_size = math.radians(40)
        kl.data.spot_blend = 0.9
        kl.rotation_euler = (Vector((0.5, 8, 0)) - kl.location).to_track_quat("-Z", "Y").to_euler()
    c.data.dof.use_dof = True
    c.data.dof.focus_distance = 9.0
    c.data.dof.aperture_fstop = 2.8
    finish(cfg)
    return sc


def main():
    a = wb.argv()
    src, out = a[0], a[1]
    names = list(SCENES) if len(a) < 3 or a[2] == "all" else a[2].split(",")
    samples = int(a[3]) if len(a) > 3 else 128
    pct = int(a[4]) if len(a) > 4 else 100
    os.makedirs(out, exist_ok=True)
    for name in names:
        build(name, src, samples, pct)
        wb.render_still(os.path.join(out, f"{name}.png"), W, H)


if __name__ == "__main__":
    main()
