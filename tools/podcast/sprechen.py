"""Podcast voices with Qwen3-TTS on CPU: made-up people, and the owner's own
voice ("eigen": true in sprecher.json, recording only in private storage).

  python sprechen.py ref                 builds missing or changed made-up voices in ref/
  python sprechen.py offen               lists made-up voices that are missing or changed (one per line)
  python sprechen.py bauen NAME          builds one made-up voice and its moods (ref/NAME*.wav)
  python sprechen.py eigen               cuts ref/eigen-quelle.wav into the own voices' reference
  python sprechen.py gefuehle NAME...    builds the mood references of these voices (ref/NAME-MOOD.wav)
  python sprechen.py stimmprobe          speaks the sample sentence of every own voice into probe-NAME.mp3
  python sprechen.py zeilen SHARD SHARDS speaks this shard of zeilen.json into out/
  python sprechen.py mischen OUT.mp3 TITLE ALBUM [MUSIK]   joins out/*.wav into one MP3, with intro/outro melody
"""
import difflib, json, os, re, subprocess, sys, time

ROOT = os.path.dirname(os.path.abspath(__file__))
SPRECHER = {s['name']: s for s in json.load(open(os.path.join(ROOT, 'sprecher.json'), encoding='utf8'))}
# One sentence per mood. Each voice speaks it once in its own timbre; that take is the reference for
# lines with this mood, so laughter, joy or seriousness carry over while the voice stays the same.
GEFUEHLE = json.load(open(os.path.join(ROOT, 'gefuehle.json'), encoding='utf8'))
ENGLISCH = re.compile(r'«([^«»]{1,60})»')
NATURAL = (' Native German speaker, standard German without accent. A real person in a casual conversation, recorded '
           'with a good microphone in a quiet living room: audible breaths, small hesitations, natural pitch changes, '
           'uneven rhythm, real emotion and an audible smile where it fits. Not a narrator, not an announcer, not '
           'reading aloud, not robotic, no music, no reverb.')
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


def kennung(name):
    """Fingerprint of a made-up voice: a new description or sample means a new voice."""
    import hashlib
    s = SPRECHER[name]
    return hashlib.sha1((s['art'] + NATURAL + s['probe'] + json.dumps(GEFUEHLE, sort_keys=True)).encode()).hexdigest()[:16]


def offen():
    """Made-up voices whose files are missing or were built from an older description."""
    out = []
    for n, s in SPRECHER.items():
        if s.get('eigen'):
            continue
        k = f'ref/{n}.kennung'
        alt = open(k, encoding='utf8').read().strip() if os.path.exists(k) else ''
        if alt != kennung(n) or not os.path.exists(f'ref/{n}.wav') or fehlende_gefuehle([n]):
            out.append(n)
    return out


def bauen(name, model=None, ear=None):
    """Designs one made-up voice from scratch, then its mood references."""
    os.makedirs('ref', exist_ok=True)
    for f in [f'ref/{name}.wav'] + [f'ref/{name}-{g}.wav' for g in GEFUEHLE]:
        if os.path.exists(f):
            os.remove(f)
    s = SPRECHER[name]
    ear = ear or ohr()
    model = model or lade_tts('VoiceDesign')
    beste(ear, lambda: model.generate_voice_design(text=s['probe'], language='German', instruct=s['art'] + NATURAL,
                                                   max_new_tokens=400), s['probe'], f'ref/{name}.wav', 5)
    del model
    gefuehle([name], ear=ear)
    open(f'ref/{name}.kennung', 'w', encoding='utf8').write(kennung(name))


def ref():
    os.makedirs('ref', exist_ok=True)
    fehlt = offen()
    if not fehlt:
        print('alle Stimmen vorhanden')
        return
    ear = ohr()
    for n in fehlt:
        bauen(n, ear=ear)


def referenztext(name):
    """What is said in ref/NAME.wav (own voices: transcribed, never logged)."""
    t = f'ref/{name}.txt'
    return open(t, encoding='utf8').read().strip() if os.path.exists(t) else SPRECHER[name]['probe']


def lesetext(text):
    """Text as listeners read it: without the «» marks of English terms."""
    return ENGLISCH.sub(lambda m: m.group(1), text)


def sprechtext(text, aussprache):
    """Text for the voice: German as written, English terms in their German spelling of the English sound."""
    return ENGLISCH.sub(lambda m: (aussprache or {}).get(m.group(1).strip(), m.group(1)), text)


def vorlage(name, gefuehl):
    """Reference file and its text for a voice in a mood; neutral when that mood has none."""
    if gefuehl in GEFUEHLE and os.path.exists(f'ref/{name}-{gefuehl}.wav'):
        return f'ref/{name}-{gefuehl}.wav', GEFUEHLE[gefuehl]
    return f'ref/{name}.wav', referenztext(name)


def fehlende_gefuehle(namen):
    return [(n, g) for n in namen for g in GEFUEHLE if not os.path.exists(f'ref/{n}-{g}.wav')]


def gefuehle(namen, model=None, ear=None):
    fehlt = fehlende_gefuehle(namen)
    if not fehlt:
        return
    model, ear = model or lade_tts('Base'), ear or ohr()
    prompts = {}
    for n, g in fehlt:
        if n not in prompts:
            prompts[n] = model.create_voice_clone_prompt(ref_audio=f'ref/{n}.wav', ref_text=referenztext(n))
        beste(ear, lambda: model.generate_voice_clone(text=GEFUEHLE[g], language='German', voice_clone_prompt=prompts[n],
                                                      max_new_tokens=500), GEFUEHLE[g], f'ref/{n}-{g}.wav', 3)


def eigen():
    """Takes 8 to 16 seconds from the start of the own recording, at sentence
    boundaries, and writes ref/NAME.wav + ref/NAME.txt for every own voice."""
    import shutil
    quelle = 'ref/eigen-quelle.wav'
    if not os.path.exists(quelle):
        sys.exit('eigene Aufnahme fehlt')
    segmente, _ = ohr().transcribe(quelle, language='de')
    ende, text = 0.0, []
    for seg in segmente:
        if seg.end > 16 and ende >= 8:
            break
        ende, text = seg.end, text + [seg.text.strip()]
    if ende < 3 or not text:
        sys.exit('eigene Aufnahme unverständlich')
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', quelle, '-t', f'{ende + 0.2:.2f}', '-ac', '1',
                    '-ar', '24000', 'ref/eigen.wav'], check=True)
    for n, s in SPRECHER.items():
        if s.get('eigen'):
            shutil.copy('ref/eigen.wav', f'ref/{n}.wav')
            open(f'ref/{n}.txt', 'w', encoding='utf8').write(' '.join(text))
    os.remove(quelle)
    print(f'eigene Stimme vorbereitet ({ende:.0f} s)')


def stimmprobe():
    model, ear = lade_tts('Base'), ohr()
    for n, s in SPRECHER.items():
        if not s.get('eigen'):
            continue
        prompt = model.create_voice_clone_prompt(ref_audio=f'ref/{n}.wav', ref_text=referenztext(n))
        beste(ear, lambda: model.generate_voice_clone(text=s['probe'], language='German', voice_clone_prompt=prompt,
                                                      max_new_tokens=500), s['probe'], f'probe-{n}.wav', 3)
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', f'probe-{n}.wav', '-af',
                        'highpass=f=60,loudnorm=I=-16:TP=-1.5:LRA=11', '-ac', '1', '-ar', '44100', '-c:a', 'libmp3lame',
                        '-b:a', '96k', f'probe-{n}.mp3'], check=True)


def zeilen(shard, shards):
    os.makedirs('out', exist_ok=True)
    alle = json.load(open('zeilen.json', encoding='utf8'))
    meine = [z for z in alle if z['nr'] % shards == shard]
    if not meine:
        return
    model, ear = lade_tts('Base'), ohr()
    prompts = {}
    for z in meine:
        datei, text = vorlage(z['sprecher'], z.get('gefuehl', 'neutral'))
        if datei not in prompts:
            prompts[datei] = model.create_voice_clone_prompt(ref_audio=datei, ref_text=text)
        sagen = sprechtext(z['text'], z.get('aussprache'))
        # Checked against what listeners read (English spelling): Whisper hears English terms as English.
        beste(ear, lambda: model.generate_voice_clone(text=sagen, language='German', voice_clone_prompt=prompts[datei],
                                                      max_new_tokens=700), lesetext(z['text']), f"out/{z['nr']:05d}.wav", 3)


def mischen(ziel, titel, album, musik=None):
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
                    '-af', 'highpass=f=60,loudnorm=I=-16:TP=-1.5:LRA=11', '-ac', '1', '-ar', '44100', 'sprache.wav'],
                   check=True)
    tags = ['-c:a', 'libmp3lame', '-b:a', '96k', '-metadata', f'title={titel}', '-metadata', 'artist=Weltenbibliothek',
            '-metadata', f'album={album}', '-metadata', 'comment=Ein Podcast der Weltenbibliothek', ziel]
    if musik and os.path.exists(musik):
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', 'sprache.wav', '-i', musik,
                        '-filter_complex', musikgraph(dauer('sprache.wav')), '-map', '[a]'] + tags, check=True)
    else:
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', 'sprache.wav'] + tags, check=True)


# Like a professional show (same as TRENDO AI): the melody plays alone, the voice starts while it fades,
# and the melody comes back after the goodbye.
MUSIK_VOR_S, MUSIK_INTRO_S, MUSIK_OUTRO_ABSTAND_S, MUSIK_OUTRO_S = 7.0, 10.0, 0.8, 12.0


def dauer(datei):
    out = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', datei],
                         capture_output=True, text=True, check=True).stdout
    return float(out.strip())


def musikgraph(sprache_s):
    vor = int(MUSIK_VOR_S * 1000)
    nach = int((MUSIK_VOR_S + sprache_s + MUSIK_OUTRO_ABSTAND_S) * 1000)
    ton = 'aresample=44100,aformat=sample_fmts=fltp:channel_layouts=mono'
    return (f'[0:a]{ton},adelay={vor}:all=1[s];'
            f'[1:a]{ton},asplit=2[m1][m2];'
            f'[m1]atrim=0:{MUSIK_INTRO_S},asetpts=PTS-STARTPTS,afade=t=in:d=0.3,'
            f'afade=t=out:st={MUSIK_INTRO_S - 4}:d=4,loudnorm=I=-20:TP=-3,{ton}[intro];'
            f'[m2]atrim=0:{MUSIK_OUTRO_S},asetpts=PTS-STARTPTS,afade=t=in:d=1,'
            f'afade=t=out:st={MUSIK_OUTRO_S - 5}:d=5,loudnorm=I=-20:TP=-3,{ton},adelay={nach}:all=1[outro];'
            f'[s][intro][outro]amix=inputs=3:duration=longest:normalize=0,alimiter=limit=0.84,{ton}[a]')


def vorbereiten(ep_json, probe):
    """script rows -> zeilen.json with one entry per TTS call."""
    ep = json.load(open(ep_json, encoding='utf8'))
    skript = ep['script'][:6] if probe else ep['script']
    out, nr = [], 0
    for turn, z in enumerate(skript):
        for stueck in teile(z['text']):
            out.append({'nr': nr, 'turn': turn, 'sprecher': z['sprecher'], 'text': stueck,
                        'gefuehl': z.get('gefuehl', 'neutral'), 'aussprache': z.get('aussprache') or {}})
            nr += 1
    json.dump(out, open('zeilen.json', 'w', encoding='utf8'), ensure_ascii=False)
    print(f'{len(out)} Teile')


if __name__ == '__main__':
    art = sys.argv[1]
    if art == 'ref':
        ref()
    elif art == 'offen':
        print('\n'.join(offen()))
    elif art == 'bauen':
        bauen(sys.argv[2])
    elif art == 'eigen':
        eigen()
    elif art == 'gefuehle':
        gefuehle(sys.argv[2:])
    elif art == 'stimmprobe':
        stimmprobe()
    elif art == 'vorbereiten':
        vorbereiten(sys.argv[2], sys.argv[3] == 'ja')
    elif art == 'zeilen':
        zeilen(int(sys.argv[2]), int(sys.argv[3]))
    elif art == 'mischen':
        mischen(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5] if len(sys.argv) > 5 else None)
