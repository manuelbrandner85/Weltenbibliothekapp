"""Shared helpers for headless Blender asset generation (Weltenbibliothek).

Run with: blender -b --python tools/blender/<script>.py -- <args>
Everything is procedural: no external textures, so renders are reproducible.
"""
import math
import os
import sys

import bpy


def argv():
    return sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []


def use_gpu(scene):
    """Cycles on the GPU (OptiX on Nvidia, HIP on AMD), CPU as fallback.
    Must run after read_factory_settings, which clears the device choice."""
    prefs = bpy.context.preferences.addons["cycles"].preferences
    for backend in ("OPTIX", "HIP"):
        try:
            prefs.compute_device_type = backend
        except TypeError:  # backend not built into this Blender
            continue
        prefs.refresh_devices()
        gpus = [d for d in prefs.devices if d.type == backend]
        if gpus:
            for d in prefs.devices:
                d.use = d.type == backend
            scene.cycles.device = "GPU"
            print("Cycles device:", backend, ", ".join(d.name for d in gpus))
            return
    prefs.compute_device_type = "NONE"
    scene.cycles.device = "CPU"
    print("Cycles device: CPU")


def reset_scene():
    if bpy.app.background:
        bpy.ops.wm.read_factory_settings(use_empty=True)
    else:
        # visible Blender: keep the window open, only drop the old content
        for coll in (bpy.data.objects, bpy.data.meshes, bpy.data.materials,
                     bpy.data.lights, bpy.data.cameras, bpy.data.worlds):
            bpy.data.batch_remove(list(coll))
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    use_gpu(scene)
    scene.cycles.samples = 32
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 6
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.01, 0.01, 0.02, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.4
    return scene


def hex_rgb(h, a=1.0):
    h = h.lstrip("#")
    srgb = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in srgb]
    return (*lin, a)


def new_mat(name):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    return m, m.node_tree.nodes, m.node_tree.links


def principled(name, color, metallic=0.0, rough=0.4, emission=None, strength=0.0,
               transmission=0.0, ior=1.45, alpha=1.0, coat=0.0):
    m, n, _ = new_mat(name)
    b = n["Principled BSDF"]
    b.inputs["Base Color"].default_value = hex_rgb(color)
    b.inputs["Metallic"].default_value = metallic
    b.inputs["Roughness"].default_value = rough
    b.inputs["Transmission Weight"].default_value = transmission
    b.inputs["IOR"].default_value = ior
    b.inputs["Alpha"].default_value = alpha
    b.inputs["Coat Weight"].default_value = coat
    if emission:
        b.inputs["Emission Color"].default_value = hex_rgb(emission)
        b.inputs["Emission Strength"].default_value = strength
    return m


def glow_shell(name, color, strength=3.0, power=3.0):
    """Fresnel-weighted emissive shell: rim glow / atmosphere."""
    m, n, l = new_mat(name)
    n.remove(n["Principled BSDF"])
    out = n["Material Output"]
    lw = n.new("ShaderNodeLayerWeight")
    lw.inputs["Blend"].default_value = 0.35
    pw = n.new("ShaderNodeMath")
    pw.operation = "POWER"
    pw.inputs[1].default_value = power
    em = n.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = hex_rgb(color)
    em.inputs["Strength"].default_value = strength
    tr = n.new("ShaderNodeBsdfTransparent")
    mix = n.new("ShaderNodeMixShader")
    l.new(lw.outputs["Facing"], pw.inputs[0])
    l.new(pw.outputs[0], mix.inputs[0])
    l.new(tr.outputs[0], mix.inputs[1])
    l.new(em.outputs[0], mix.inputs[2])
    l.new(mix.outputs[0], out.inputs["Surface"])
    m.blend_method = "BLEND"
    return m


def assign(obj, mat):
    obj.data.materials.clear()
    obj.data.materials.append(mat)


def smooth(obj):
    for p in obj.data.polygons:
        p.use_smooth = True


def uv_sphere(r=1.0, seg=96, rings=48, loc=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, segments=seg, ring_count=rings, location=loc)
    o = bpy.context.active_object
    smooth(o)
    return o


def camera_and_lights(dist=4.2, lens=50, key="#FFFFFF", rim="#8AA3FF", key_e=900, rim_e=600):
    scene = bpy.context.scene
    bpy.ops.object.camera_add(location=(0, -dist, 0), rotation=(math.radians(90), 0, 0))
    cam = bpy.context.active_object
    cam.data.lens = lens
    scene.camera = cam
    bpy.ops.object.light_add(type="AREA", location=(-3, -3, 2.5))
    k = bpy.context.active_object
    k.data.energy = key_e
    k.data.size = 3
    k.data.color = hex_rgb(key)[:3]
    k.rotation_euler = (math.radians(55), 0, math.radians(-45))
    bpy.ops.object.light_add(type="AREA", location=(3.2, 2.5, 1.5))
    r = bpy.context.active_object
    r.data.energy = rim_e
    r.data.size = 2
    r.data.color = hex_rgb(rim)[:3]
    r.rotation_euler = (math.radians(70), 0, math.radians(130))
    return cam


def pivot():
    bpy.ops.object.empty_add(location=(0, 0, 0))
    return bpy.context.active_object


def parent(objs, p):
    for o in objs:
        o.parent = p


def render_turntable(piv, out_dir, frames=48, size=224, tilt_deg=0.0):
    """Renders [frames] views rotating [piv] 360 deg around Z into out_dir.
    Pack them into an atlas afterwards with pack_atlas.py (system python)."""
    scene = bpy.context.scene
    scene.render.resolution_x = size
    scene.render.resolution_y = size
    os.makedirs(out_dir, exist_ok=True)
    piv.rotation_euler[0] = math.radians(tilt_deg)
    for i in range(frames):
        piv.rotation_euler[2] = -2 * math.pi * i / frames
        scene.render.filepath = os.path.join(out_dir, f"f{i:03d}.png")
        bpy.ops.render.render(write_still=True)


def render_still(out_png, w, h):
    scene = bpy.context.scene
    scene.render.resolution_x = w
    scene.render.resolution_y = h
    scene.render.filepath = out_png
    bpy.ops.render.render(write_still=True)
