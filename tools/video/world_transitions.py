"""World change clips: every world to every other world, portal to world, and
a moving loading loop per world. Same still at each joint, so the end of one
clip is the start of the next.

usage: python tools/video/world_transitions.py <stills_dir> <work_dir> <out_dir> [name,name]
<stills_dir>: halle/materie/energie/vorhang/ursprung.png (720x1280).
"""
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import wan_flf  # noqa: E402

# Every world still has the same motif: a big ring of symbols. It is the gate.
LEAVE = {
    "materie": "fast low flight forward over heavy dark basalt rocks with blue mineral veins towards a colossal solid "
               "stone ring, the ground shakes, real rock splinters, gravel and dust fly past the camera",
    "energie": "fast low flight forward over black mirror water towards a raging vortex of violet plasma in a ring of "
               "violet symbols, branching lightning strikes all around the camera",
    "vorhang": "fast low flight forward over folds of golden silk between two huge golden curtains that blow open in "
               "strong wind, towards a ring of golden symbols",
    "ursprung": "fast low flight forward over glowing turquoise roots and black water towards a glowing ancient tree "
                "in front of a ring of turquoise symbols, light pulses through the roots, leaves whirl up",
}
ARRIVE = {
    "materie": "a colossal solid stone ring with engraved symbols above heavy dark basalt rocks with blue mineral veins",
    "energie": "a whirling vortex of violet plasma with a white hot core and branching lightning in front of a ring of "
               "violet symbols above black mirror water",
    "vorhang": "a ring of golden symbols between two huge golden silk curtains, golden silk on the floor",
    "ursprung": "an ancient tree glowing turquoise with huge glowing roots in front of a ring of turquoise symbols",
}
# The portal picture: library hall with four stone doorways.
DOOR = {
    "materie": "outer left doorway with the blue city at dusk",
    "energie": "second doorway from the left with the violet wisteria",
    "vorhang": "third doorway from the left with the golden curtain, the curtain is drawn aside",
    "ursprung": "outer right doorway with the misty green forest",
}
TINT = {"materie": "blue", "energie": "violet", "vorhang": "golden", "ursprung": "turquoise"}
IDLE = {
    "materie": "dust and fine gravel drift past the solid heavy rocks, blue light runs through the mineral veins and "
               "the engraved symbols, the massive stone ring slowly turns, stars twinkle",
    "energie": "the violet plasma vortex spins, branching lightning flickers and jumps, the white core pulses, the ring "
               "of symbols slowly turns, reflections dance on the water",
    "vorhang": "the golden silk curtains wave in the wind, the silk on the floor ripples, golden dust floats in the "
               "light, the ring of symbols slowly turns",
    "ursprung": "turquoise light pulses through the roots and the trunk, leaves move in the wind, water ripples, the "
                "ring of symbols slowly turns",
}
WORLDS = list(ARRIVE)
NAMES = [f"{a}_{b}" for a in WORLDS for b in WORLDS if a != b] + [f"halle_{b}" for b in WORLDS] +         [f"load_{b}" for b in WORLDS]


def prompt(a, b):
    if a == "load":
        return f"real film footage, locked camera, {IDLE[b]}, natural light, photorealistic, continuous motion"
    if a == "halle":
        return (f"real film footage, fast smooth camera flight forward over the wet stone floor of a dark old library "
                f"hall straight towards the {DOOR[b]}, the stone arch grows until it fills the picture, the camera "
                f"flies through it, {TINT[b]} light and mist rush past, behind it {ARRIVE[b]} appears and the camera "
                f"arrives there, one continuous shot, motion blur, photorealistic")
    return (f"real film footage, {LEAVE[a]}, the ring of symbols spins up and charges with energy, a raging vortex of "
            f"{TINT[a]} and {TINT[b]} plasma tears open inside the ring, branching electric arcs and sparks shoot past "
            f"the camera, through its centre {ARRIVE[b]} is already visible, the camera dives through the ring and "
            f"arrives there with a burst of energy, dynamic continuous motion, motion blur, photorealistic")


if __name__ == "__main__":
    src, work, out = sys.argv[1:4]
    os.makedirs(out, exist_ok=True)
    for n in (sys.argv[4].split(",") if len(sys.argv) > 4 else NAMES):
        a, b = n.split("_")
        d = os.path.join(work, n)
        wan_flf.generate(os.path.join(src, (b if a == "load" else a) + ".png"), os.path.join(src, b + ".png"), d,
                         prompt(a, b))
        # 24 fps: quicker than the 16 fps the model was trained on, on purpose
        loop = a == "load"
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", "16" if loop else "24", "-i",
                        os.path.join(d, "f%03d.png"), "-frames:v", "80" if loop else "81", "-vf",
                        "scale=720:1280:flags=lanczos:force_original_aspect_ratio=increase,crop=720:1280,"
                        "unsharp=5:5:0.4,format=yuv420p", "-c:v", "libx264", "-preset", "veryslow", "-crf", "25",
                        "-movflags", "+faststart", os.path.join(out, f"wt_{n}.mp4")], check=True)
        print(n, flush=True)
