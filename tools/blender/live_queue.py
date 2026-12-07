"""Runs any asset script in a VISIBLE Blender window: model left, growing
render right. The scripts stay unchanged; their render calls are queued.

usage: blender --factory-startup --python tools/blender/live_queue.py -- \
           <module> <name,name,...|all> <log_file> <arg> <arg> ...
"{}" inside the args is replaced by the current name, e.g.
    ... -- crystals amethyst out/log.txt out {} 24 192 256
"all" needs a NAMES() / ICONS / SCENES listing in the module.
"""
import importlib
import math
import os
import sys
import traceback

import bpy

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import wb_common as wb  # noqa: E402

MOD, NAMES, LOG, *ARGS = sys.argv[sys.argv.index("--") + 1:]
mod = importlib.import_module(MOD)
if NAMES == "all":
    names = list(getattr(mod, "ICONS", None) or getattr(mod, "SCENES", None) or mod.NAMES())
else:
    names = NAMES.split(",")
state = {"want": None, "tries": 0, "first": True, "rename": None}


def log(t):
    os.makedirs(os.path.dirname(LOG), exist_ok=True)
    with open(LOG, "a", encoding="utf-8") as f:
        f.write(t + "\n")


def q_still(out_png, w, h):
    sc = bpy.context.scene
    sc.render.resolution_x, sc.render.resolution_y = w, h
    fr = sc.frame_current
    sc.frame_start = sc.frame_end = fr
    stem = os.path.splitext(out_png)[0]
    sc.render.filepath = stem + "_####"
    state["want"] = f"{stem}_{fr:04d}.png"
    state["rename"] = out_png


def q_turntable(piv, out_dir, frames=48, size=224, tilt_deg=0.0):
    sc = bpy.context.scene
    sc.render.resolution_x = sc.render.resolution_y = size
    os.makedirs(out_dir, exist_ok=True)
    piv.rotation_euler[0] = math.radians(tilt_deg)
    d = piv.driver_add("rotation_euler", 2).driver
    d.expression = f"-frame*{2 * math.pi / frames!r}"
    sc.frame_start, sc.frame_end = 0, frames - 1
    sc.frame_set(0)
    sc.render.filepath = os.path.join(out_dir, "f###")
    state["want"] = os.path.join(out_dir, f"f{frames - 1:03d}.png")
    state["rename"] = None


def q_range(out_dir, first, last):
    sc = bpy.context.scene
    os.makedirs(out_dir, exist_ok=True)
    sc.frame_start, sc.frame_end = first, last
    sc.frame_set(first)
    sc.render.filepath = os.path.join(out_dir, "f###")
    state["want"] = os.path.join(out_dir, f"f{last:03d}.png")
    state["rename"] = None


wb.render_still, wb.render_turntable, wb.render_range = q_still, q_turntable, q_range


def region(a):
    return next(r for r in a.regions if r.type == "WINDOW")


def layout(w):
    bpy.context.preferences.view.render_display_type = "NONE"
    a = max((x for x in w.screen.areas if x.type == "VIEW_3D"), key=lambda x: x.width)
    with bpy.context.temp_override(window=w, screen=w.screen, area=a, region=region(a)):
        bpy.ops.screen.area_split(direction="VERTICAL", factor=0.5)
    max((x for x in w.screen.areas if x.type == "VIEW_3D"), key=lambda x: x.x).type = "IMAGE_EDITOR"


def show(w):
    for a in w.screen.areas:
        if a.type == "VIEW_3D":
            a.spaces[0].shading.type = "SOLID"
            a.spaces[0].region_3d.view_perspective = "CAMERA"
            a.spaces[0].overlay.show_overlays = False
        if a.type == "IMAGE_EDITOR" and bpy.data.images.get("Render Result"):
            a.spaces[0].image = bpy.data.images["Render Result"]
            with bpy.context.temp_override(window=w, screen=w.screen, area=a, region=region(a)):
                bpy.ops.image.view_all(fit_view=True)


def tick():
    try:
        if bpy.app.is_job_running("RENDER"):
            return 0.2
        if state["want"]:
            if not os.path.exists(state["want"]):
                state["tries"] += 1
                if state["tries"] == 12:  # cancelled once (stray Esc): try again
                    log("RETRY " + state["want"])
                    w = bpy.context.window_manager.windows[0]
                    with bpy.context.temp_override(window=w, screen=w.screen):
                        bpy.ops.render.render("INVOKE_DEFAULT", animation=True)
                if state["tries"] > 40:
                    log("STOPPED " + state["want"])
                    return None
                return 0.3
            if state["rename"]:
                os.replace(state["want"], state["rename"])
        state["want"], state["tries"] = None, 0
        if not names:
            log("DONE")
            return None
        n = names.pop(0)
        w = bpy.context.window_manager.windows[0]
        with bpy.context.temp_override(window=w, screen=w.screen):
            sys.argv = ["blender", "--"] + [a.replace("{}", n) for a in ARGS]
            try:
                mod.main()
            except Exception:  # one broken item must not stop the queue
                log("FAILED " + n + "\n" + traceback.format_exc())
                state["want"] = None
                return 0.1
            if os.path.exists(state["want"]):
                os.remove(state["want"])
            show(w)
            log(n)
            bpy.ops.render.render("INVOKE_DEFAULT", animation=True)
        return 0.4
    except Exception:
        log("Traceback " + traceback.format_exc())
        return None


def start():
    try:
        bpy.context.preferences.view.show_splash = False
        bpy.context.preferences.edit.use_global_undo = False
        layout(bpy.context.window_manager.windows[0])
    except Exception:
        log(traceback.format_exc())
    bpy.app.timers.register(tick, first_interval=1, persistent=True)


bpy.app.timers.register(start, first_interval=3)
