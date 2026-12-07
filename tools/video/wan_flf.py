"""Local first/last-frame video with Wan 2.2 I2V A14B (GGUF, 4 steps).

usage: python tools/video/wan_flf.py <first.png> <last.png|-> <out_dir> <prompt> [seed] [frames] [w] [h]
Needs a local ComfyUI (127.0.0.1:8188). Free, offline. Writes f000.png ...
"""
import json
import os
import sys
import time
import urllib.parse
import urllib.request
import uuid

API = "http://127.0.0.1:8188"
NEG = "text, watermark, logo, people, face, slideshow, cross fade, static image, blurry, low quality, jpeg artifacts"


def get(path):
    return urllib.request.urlopen(API + path, timeout=120).read()


def upload(path):
    b = uuid.uuid4().hex
    name = "wb_" + b[:8] + ".png"
    with open(path, "rb") as f:
        body = (f'--{b}\r\nContent-Disposition: form-data; name="image"; filename="{name}"\r\n'
                "Content-Type: image/png\r\n\r\n").encode() + f.read() + f"\r\n--{b}--\r\n".encode()
    req = urllib.request.Request(API + "/upload/image", body, {"Content-Type": f"multipart/form-data; boundary={b}"})
    return json.loads(urllib.request.urlopen(req, timeout=60).read())["name"]


def flow(first, last, prompt, seed, frames, w, h):
    n = {}

    def add(i, cls, **inp):
        n[i] = {"class_type": cls, "inputs": inp}

    add("clip", "CLIPLoader", clip_name="umt5_xxl_fp8_e4m3fn_scaled.safetensors", type="wan")
    add("pos", "CLIPTextEncode", clip=["clip", 0], text=prompt)
    add("neg", "CLIPTextEncode", clip=["clip", 0], text=NEG)
    add("vae", "VAELoader", vae_name="wan_2.1_vae.safetensors")
    add("a", "LoadImage", image=first)
    cond = dict(positive=["pos", 0], negative=["neg", 0], vae=["vae", 0], width=w, height=h, length=frames,
                batch_size=1, start_image=["a", 0])
    if last:
        add("b", "LoadImage", image=last)
        cond["end_image"] = ["b", 0]
    add("cond", "WanFirstLastFrameToVideo", **cond)
    for k, f in (("hi", "High"), ("lo", "Low")):
        add(k + "u", "UnetLoaderGGUF", unet_name=f"Wan2.2-I2V-A14B-{f}Noise-Q4_K_M.gguf")
        add(k + "l", "LoraLoaderModelOnly", model=[k + "u", 0], strength_model=1.0,
            lora_name=f"wan2.2_i2v_lightx2v_4steps_lora_v1_{f.lower()}_noise.safetensors")
        add(k, "ModelSamplingSD3", model=[k + "l", 0], shift=5.0)
    base = dict(noise_seed=seed, steps=4, cfg=1.0, sampler_name="euler", scheduler="simple",
                positive=["cond", 0], negative=["cond", 1])
    add("s1", "KSamplerAdvanced", model=["hi", 0], add_noise="enable", latent_image=["cond", 2],
        start_at_step=0, end_at_step=2, return_with_leftover_noise="enable", **base)
    add("s2", "KSamplerAdvanced", model=["lo", 0], add_noise="disable", latent_image=["s1", 0],
        start_at_step=2, end_at_step=10000, return_with_leftover_noise="disable", **base)
    add("dec", "VAEDecodeTiled", samples=["s2", 0], vae=["vae", 0], tile_size=512, overlap=64,
        temporal_size=64, temporal_overlap=8)
    add("out", "PreviewImage", images=["dec", 0])
    return n


def generate(first, last, out, prompt, seed=7, frames=81, w=544, h=960):
    os.makedirs(out, exist_ok=True)
    body = {"prompt": flow(upload(first), upload(last) if last else None, prompt, seed, frames, w, h)}
    req = urllib.request.Request(API + "/prompt", json.dumps(body).encode(), {"Content-Type": "application/json"})
    pid = json.loads(urllib.request.urlopen(req, timeout=60).read())["prompt_id"]
    while True:
        x = json.loads(get("/history/" + pid)).get(pid)
        if x and x["status"]["status_str"] == "error":
            raise RuntimeError(json.dumps(x["status"])[-1500:])
        if x and "out" in x.get("outputs", {}):
            break
        time.sleep(1)
    for i, im in enumerate(x["outputs"]["out"]["images"]):
        with open(os.path.join(out, f"f{i:03d}.png"), "wb") as f:
            f.write(get("/view?" + urllib.parse.urlencode(im)))


if __name__ == "__main__":
    a = sys.argv[1:]
    generate(a[0], None if a[1] == "-" else a[1], a[2], a[3], *map(int, a[4:]))
