"""Intro film of the app start: a dark round library, the sun breaks through
the skylight, the camera rises towards it. Cut to assets/audio/splash_intro.mp3
(swell until 4.6 s). The title is drawn by the app.

usage: python tools/video/intro.py <library.png> <work_dir> <out.mp4>
"""
import os
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import wan_flf  # noqa: E402
from PIL import Image, ImageEnhance  # noqa: E402

STYLE = "real film footage shot on 35mm film, natural light, muted colours, quiet, photorealistic, no effects"
SUN = ("inside a monumental dark round library at dawn, the camera stands almost still, clouds move away above the "
       "round skylight, daylight grows and a soft shaft of light falls into the dark hall, fine dust drifts through "
       "it, the shelves slowly become visible, " + STYLE)
RISE = ("inside a monumental dark round library, slow smooth crane shot, the camera rises straight up towards the round "
        "skylight, the rings of bookshelves glide down past the camera, fine dust drifts in the soft shaft of light, "
        + STYLE)

if __name__ == "__main__":
    still, work, out = sys.argv[1:4]
    shutil.rmtree(work, ignore_errors=True)
    os.makedirs(work)
    night = os.path.join(work, "night.png")
    ImageEnhance.Brightness(ImageEnhance.Color(Image.open(still).convert("RGB")).enhance(0.6)).enhance(0.13).save(night)
    wan_flf.generate(night, still, os.path.join(work, "sun"), SUN)
    last = os.path.join(work, "sun", "f080.png")  # carry on from the real last frame
    wan_flf.generate(last, None, os.path.join(work, "rise"), RISE)
    # 30 fps: the sunrise quicker (light hits the floor on the swell at 4.6 s),
    # the second shot at 20 fps with in-between frames, then the last picture
    # rests. A slow push towards the skylight runs through all of it.
    subprocess.run([
        "ffmpeg", "-v", "error", "-y", "-framerate", "30", "-i", os.path.join(work, "sun", "f%03d.png"),
        "-framerate", "20", "-start_number", "1", "-i", os.path.join(work, "rise", "f%03d.png"), "-filter_complex",
        "[1:v]minterpolate=fps=30:mi_mode=mci:mc_mode=aobmc:vsbmc=1,tpad=stop_mode=clone:stop_duration=3[b];"
        "[0:v][b]concat=n=2,fps=30,scale=2160:3840:flags=lanczos:force_original_aspect_ratio=increase,crop=2160:3840,"
        "zoompan=z='1+0.13*on/270':x='(iw-iw/zoom)/2':y='(ih-ih/zoom)*0.3':d=1:s=1080x1920:fps=30,"
        "unsharp=5:5:0.4,fade=in:0:20,noise=alls=3:allf=t,format=yuv420p",
        "-frames:v", "270", "-c:v", "libx264", "-preset", "veryslow", "-crf", "25", "-movflags", "+faststart", out],
        check=True)
