"""B2: participant avatar for video calls while the camera is off.

A hooded stone statue (motifs.py AVATARS) under a glass cabochon, one stone
per world, in two states: idle, and talk with the light ring switched on.
Used when a participant has no profile picture.

usage: blender --python tools/blender/live_queue.py -- avatar all <log> <out_dir> {} [samples] [px]
"""
import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import icons as ic  # noqa: E402
import icons_cabochon as cab  # noqa: E402
import photoreal as pr  # noqa: E402
import wb_common as wb  # noqa: E402

LIGHT = {"materie": "#4F9BFF", "energie": "#B45CFF", "vorhang": "#FFB84A", "ursprung": "#2FFFC0"}


def NAMES():
    return [f"{w}_{s}" for w in LIGHT for s in ("idle", "talk")]


def main():
    a = wb.argv()
    out, name = a[0], a[1]
    world, state = name.split("_")
    pr.setup(samples=int(a[2]) if len(a) > 2 else 128)
    view = cab.cabochon("avatar_" + world)
    bpy.ops.mesh.primitive_torus_add(major_radius=1.085, minor_radius=0.032, major_segments=192,
                                     location=(0, -0.02, 0), rotation=(math.radians(90), 0, 0))
    wb.assign(bpy.context.active_object, wb.principled(
        "Light", LIGHT[world], rough=0.3, emission=LIGHT[world], strength=5.0 if state == "talk" else 0.12))
    os.makedirs(out, exist_ok=True)
    ic.frame_and_render(os.path.join(out, f"{name}.png"), int(a[3]) if len(a) > 3 else 384, view=view)


if __name__ == "__main__":
    main()
