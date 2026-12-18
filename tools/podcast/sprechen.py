"""Podcast voices (made-up people, no real person) with Qwen3-TTS on CPU.

  python sprechen.py ref                 builds missing speaker voices in ref/
  python sprechen.py zeilen SHARD SHARDS speaks this shard of zeilen.json into out/
  python sprechen.py mischen OUT.mp3 TITLE ALBUM   joins out/*.wav into one MP3
"""
import difflib, json, os, re, subprocess, sys, time

ROOT = os.path.dirname(os.path.abspath(__file__))
SPRECHER = {s['name']: s for s in json.load(open(os.path.join(ROOT, 'sprecher.json'), encoding='utf8'))}
NATURAL = (' Native German speaker, standard German without accent. Sounds like a real person talking in a quiet '
           'room, natural breaths and small pauses, uneven rhythm, not a narrator, not an announcer, no music.')
letters = lambda t: re.sub(r'[^a-zäöüß]', '', t.lower())


def lade_tts(kind):
    import torch
    from qwen_tts import Qwen3TTSModel
    torch.set_num_threads(os.cpu_count())
    return Qwen3TTSModel.from_pretrained(f'Qwen/Qwen3-TTS-12Hz-1.7B-{kind}', device_map='cpu', dtype=torch.float32)


def ohr():
    from faster_whisper import WhisperModel
    return WhisperModel('small', device='cpu', compute_type='int8')


def verstanden(ear, path, text):
    import soundfile as sf, torch, torchaudio
    wave, rate = sf.read(path, dtype='float32')
    wave = torchaudio.functional.resample(torch.from_numpy(wave), rate, 16000).numpy()
    said = ' '.join(s.text for s in ear.transcribe(wave, language='de')[0])
    return difflib.SequenceMatcher(None, letters(said), letters(text), autojunk=False).ratio()


def beste(ear, make, text, path, versuche):
    """Keeps the try that is understood best; too long or too short counts against it."""
    import soundfile as sf, torch
    top = -1
    for n in range(versuche):
        torch.manual_seed(100 + n)
        t = time.time()
        wavs, rate = make()
        sf.write('try.wav', wavs[0], rate)
        lang = len(wavs[0]) / rate
        score = verstanden(ear, 'try.wav', text)
        if lang > 4 + len(text) / 7 or lang < len(text) / 40:
            score -= 0.5
        print(f'{os.path.basename(path)} {lang:.1f}s in {time.time() - t:.0f}s score {score:.2f}', flush=True)
        if score > top:
            top = score
            os.replace('try.wav', path)
        if top > 0.9:
            break
    return top


def teile(text, grenze=220):
    """Splits long lines at sentence ends so one TTS call stays short."""
    saetze = re.split(r'(?<=[.!?…])\s+', text.strip())
    out, cur = [], ''
    for s in saetze:
        if cur and len(cur) + len(s) + 1 > grenze:
            out.append(cur)
            cur = s
        else:
            cur = f'{cur} {s}'.strip()
    if cur:
        out.append(cur)
    return out


def ref():
    os.makedirs('ref', exist_ok=True)
    fehlt = [n for n in SPRECHER if not os.path.exists(f'ref/{n}.wav')]
    if not fehlt:
        print('alle Stimmen vorhanden')
        return
    model, ear = lade_tts('VoiceDesign'), ohr()
    for n in fehlt:
        s = SPRECHER[n]
        beste(ear, lambda: model.generate_voice_design(text=s['probe'], language='German', instruct=s['art'] + NATURAL,
                                                       max_new_tokens=300), s['probe'], f'ref/{n}.wav', 4)


def zeilen(shard, shards):
    os.makedirs('out', exist_ok=True)
    alle = json.load(open('zeilen.json', encoding='utf8'))
    meine = [z for z in alle if z['nr'] % shards == shard]
    if not meine:
        return
    model, ear = lade_tts('Base'), ohr()
    prompts = {}
    for z in meine:
        v = z['sprecher']
        if v not in prompts:
            prompts[v] = model.create_voice_clone_prompt(ref_audio=f'ref/{v}.wav', ref_text=SPRECHER[v]['probe'])
        beste(ear, lambda: model.generate_voice_clone(text=z['text'], language='German', voice_clone_prompt=prompts[v],
                                                      max_new_tokens=700), z['text'], f"out/{z['nr']:05d}.wav", 2)


def mischen(ziel, titel, album):
    """Joins the parts in order: short pause inside a turn, longer at a speaker change."""
    alle = json.load(open('zeilen.json', encoding='utf8'))
    with open('liste.txt', 'w') as f:
        for i, z in enumerate(alle):
            wav = f"out/{z['nr']:05d}.wav"
            if not os.path.exists(wav):
                sys.exit(f'Teil {z["nr"]} fehlt')
            subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-ac', '1', '-ar', '24000', f'n{i:05d}.wav'], check=True)
            f.write(f"file 'n{i:05d}.wav'\n")
            pause = 0.15 if i + 1 < len(alle) and alle[i + 1]['sprecher'] == z['sprecher'] and alle[i + 1]['turn'] == z['turn'] else 0.45
            if i + 1 < len(alle):
                name = f'p{int(pause * 100)}.wav'
                if not os.path.exists(name):
                    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'lavfi', '-i', 'anullsrc=r=24000:cl=mono',
                                    '-t', str(pause), name], check=True)
                f.write(f"file '{name}'\n")
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', 'liste.txt',
                    '-af', 'highpass=f=60,loudnorm=I=-16:TP=-1.5:LRA=11', '-ac', '1', '-ar', '44100',
                    '-c:a', 'libmp3lame', '-b:a', '80k', '-metadata', f'title={titel}', '-metadata', 'artist=Weltenbibliothek',
                    '-metadata', f'album={album}', '-metadata', 'comment=Ein Podcast der Weltenbibliothek', ziel], check=True)


def vorbereiten(ep_json, probe):
    """script rows -> zeilen.json with one entry per TTS call."""
    ep = json.load(open(ep_json, encoding='utf8'))
    skript = ep['script'][:6] if probe else ep['script']
    out, nr = [], 0
    for turn, z in enumerate(skript):
        for stueck in teile(z['text']):
            out.append({'nr': nr, 'turn': turn, 'sprecher': z['sprecher'], 'text': stueck})
            nr += 1
    json.dump(out, open('zeilen.json', 'w', encoding='utf8'), ensure_ascii=False)
    print(f'{len(out)} Teile')


if __name__ == '__main__':
    art = sys.argv[1]
    if art == 'ref':
        ref()
    elif art == 'vorbereiten':
        vorbereiten(sys.argv[2], sys.argv[3] == 'ja')
    elif art == 'zeilen':
        zeilen(int(sys.argv[2]), int(sys.argv[3]))
    elif art == 'mischen':
        mischen(sys.argv[2], sys.argv[3], sys.argv[4])
