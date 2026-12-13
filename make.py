"""Speaks the lines of one shard with made-up voices (no real person)."""
import difflib, json, os, re, subprocess, sys, time

import soundfile as sf
import torch
import torchaudio
from faster_whisper import WhisperModel
from qwen_tts import Qwen3TTSModel

SHARD, SHARDS, MODE = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
NATURAL = (' Native German speaker, standard German without accent. Sounds like a real person talking in a quiet '
           'room, natural breaths and small pauses, uneven rhythm, not a narrator, not an announcer, no music.')
MED = 'Setz dich bequem hin. Lass die Schultern sinken. Und dann … atme einmal tief aus. Du musst gerade nirgendwo sein.'
gods = {r[0]: r for r in (l.split('|') for l in open('gods.txt', encoding='utf8').read().strip().split('\n'))}
torch.set_num_threads(os.cpu_count())
ear = WhisperModel('small', device='cpu', compute_type='int8')
letters = lambda t: re.sub(r'[^a-zäöüß]', '', t.lower())
os.makedirs('out', exist_ok=True)


def heard(path, text):
    wave, rate = sf.read(path, dtype='float32')
    wave = torchaudio.functional.resample(torch.from_numpy(wave), rate, 16000).numpy()
    said = ' '.join(s.text for s in ear.transcribe(wave, language='de')[0])
    return difflib.SequenceMatcher(None, letters(said), letters(text), autojunk=False).ratio()


def best(make, text, path, strict=True, least=0):
    """Up to four tries, keeps the one that is understood best."""
    top = -1
    for n in range(4 if strict else 1):
        torch.manual_seed(100 + n)
        t = time.time()
        wavs, rate = make()
        sf.write('try.wav', wavs[0], rate)
        long = len(wavs[0]) / rate
        score = heard('try.wav', text)
        if long > 4 + len(text) / 7:
            score -= 0.5
        if long < least:
            score -= 0.5
        print(f'{path} {long:.1f}s in {time.time() - t:.0f}s score {score:.2f}', flush=True)
        if score > top:
            top = score
            os.replace('try.wav', path)
        if top > 0.93:
            break
    return top


load = lambda kind: Qwen3TTSModel.from_pretrained(f'Qwen/Qwen3-TTS-12Hz-1.7B-{kind}', device_map='cpu', dtype=torch.float32)
report = {}
if MODE == 'ref':
    model = load('VoiceDesign')
    for i, (name, g) in enumerate(gods.items()):
        if i % SHARDS != SHARD or os.path.exists(f'ref/{name}.wav'):
            continue
        report[name] = best(lambda: model.generate_voice_design(text=g[2], language='German', instruct=g[1] + NATURAL,
                                                                max_new_tokens=300), g[2], f'out/{name}.wav')
else:
    model = load('Base')
    mine = [l for i, l in enumerate(json.load(open('lines.json', encoding='utf8'))) if i % SHARDS == SHARD]
    prompts = {}
    for l in mine:
        v = l['voice']
        if os.path.exists(f"done/{l['id']}.m4a"):
            continue
        if v not in prompts:
            prompts[v] = model.create_voice_clone_prompt(ref_audio=f'ref/{v}.wav', ref_text=gods[v][2] if v in gods else MED)
        wav = f"out/{l['id']}.wav"
        report[l['id']] = best(lambda: model.generate_voice_clone(text=l['say'], language='German', voice_clone_prompt=prompts[v],
                                                                  max_new_tokens=600), l['say'], wav, least=l.get('min', 0))
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-af', 'loudnorm=I=-19:TP=-2,aresample=24000', '-c:a', 'aac',
                        '-b:a', '48k', '-movflags', '+faststart', wav[:-3] + 'm4a'], check=True)
        os.remove(wav)
json.dump(report, open(f'out/report{SHARD}.json', 'w'))
