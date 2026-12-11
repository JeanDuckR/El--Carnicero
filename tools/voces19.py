"""v19: procesa las grabaciones de voz y genera src/v19/voices19.js

Uso:  python tools/voces19.py
Lee audio/v19/voces19.json, que dice qué grabación va en qué nota:
  {"clips": [{"src": "archivo.ogg" o ["parte1.ogg", "parte2.ogg"],   (en audio/v19/originales)
              "nota": 0 o "N1",          (índice de NOTES del juego base, o clave de NOTES18)
              "port": "capataz",         (retrato que aparece de fondo)
              "keep": [[ini, fin], ...]  (opcional: tramos en segundos que se usan; lo demás se descarta)
              "fx": {...}                (opcional: cambia los parámetros del efecto)}]}
Por cada clip: junta las partes, quita silencios del principio y del final, acorta todas las pausas,
empareja el volumen, aplica el efecto de cinta VHS (igual que las voces de Kimey, Gaspar y Valentino:
sin graves ni agudos, un poco saturado, con vaivén de cinta y soplido de fondo) y lo guarda como MP3
de 22 kHz en audio/v19/salida (para escucharlo) y en base64 dentro de src/v19/voices19.js.
Necesita ffmpeg y numpy.
"""
import json, os, subprocess, base64, sys
import numpy as np

BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
AUD = os.path.join(BASE, 'audio', 'v19')
SR = 44100

FX = {
    'hp': 330, 'lp': 6300, 'bump': 420, 'bump_db': 3.5,   # banda de la cinta
    'drive': 1.8,                                           # saturación suave
    'wow': .06, 'flutter': .02,                             # vaivén de la cinta (vibrato de ffmpeg, profundidad 0..1)
    'hiss_db': -38,                                         # soplido respecto del pico
    'rms_db': -18.5, 'peak_db': -1.5,                         # volumen final (como las voces que ya están)
    'gap': .08,                                             # pausa que queda entre frases (segundos)
    'min_gap': .12, 'th_db': 27,                                         # pausas más largas que esto se acortan
    'bitrate': '32k',
    'echo': None,                                           # eco opcional, p. ej. '0.8:0.5:90|170:0.3|0.18'
}
# frases dentro del juego (no son cintas): voz más limpia, sin soplido, con eco de patio
LINE_FX = {'hp': 110, 'lp': 8500, 'bump': 900, 'bump_db': 2, 'drive': 1.7, 'wow': .001, 'flutter': .001, 'hiss_db': -80,
           'rms_db': -17, 'echo': '0.8:0.5:95|190:0.22|0.11', 'bitrate': '40k'}


def load(path):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-vn', '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.float32).astype(np.float64)


def ffilter(x, af):
    p = subprocess.run(['ffmpeg', '-v', 'error', '-f', 'f32le', '-ar', str(SR), '-ac', '1', '-i', '-', '-af', af,
                        '-f', 'f32le', '-'], input=x.astype(np.float32).tobytes(), capture_output=True, check=True)
    y = np.frombuffer(p.stdout, dtype=np.float32).astype(np.float64)
    return np.nan_to_num(y)


def envelope_db(x, win):
    n = len(x) // win
    e = np.sqrt(np.mean(x[:n * win].reshape(n, win) ** 2, axis=1) + 1e-12)
    return 20 * np.log10(e)


def tighten(x, fx):
    """Quita silencios del principio y del final y acorta todas las pausas entre frases."""
    win = int(SR * .01)                      # ventanas de 10 ms
    d = envelope_db(x, win)
    floor = np.percentile(d, 8)
    voice = np.percentile(d, 90)
    th = max(floor + 8, voice - fx['th_db'])  # umbral: sobre el ruido de fondo, bajo la voz
    sp = d > th
    # descarta chasquidos y respiraciones sueltas (menos de 50 ms sobre el umbral)
    i, n = 0, len(sp)
    while i < n:
        if sp[i]:
            j = i
            while j < n and sp[j]: j += 1
            if j - i < 5: sp[i:j] = False
            i = j
        else:
            i += 1
    # margen antes y después de cada palabra (no cortar consonantes suaves)
    pre, post = 4, 7                         # 40 ms antes, 70 ms después
    m = sp.copy()
    for i in np.flatnonzero(sp):
        m[max(0, i - pre):i + post] = True
    # tramos con voz
    segs, i, n = [], 0, len(m)
    while i < n:
        if m[i]:
            j = i
            while j < n and m[j]: j += 1
            segs.append([i, j]); i = j
        else:
            i += 1
    if not segs:
        return x
    # pausas cortas se mantienen; las largas quedan en fx['gap']
    merged = [segs[0]]
    for a, b in segs[1:]:
        if (a - merged[-1][1]) * .01 < fx['min_gap']:
            merged[-1][1] = b
        else:
            merged.append([a, b])
    fade = int(SR * .012)
    gap = np.zeros(int(SR * fx['gap']))
    out = []
    for k, (a, b) in enumerate(merged):
        s = x[a * win:min(len(x), b * win)].copy()
        r = np.linspace(0, 1, fade)
        s[:fade] *= r; s[-fade:] *= r[::-1]
        if k: out.append(gap)
        out.append(s)
    return np.concatenate(out)


def vhs(x, fx, seed):
    rng = np.random.default_rng(seed)
    x = x / (np.max(np.abs(x)) + 1e-9)
    x = np.tanh(fx['drive'] * x) / np.tanh(fx['drive'])
    af = (f"highpass=f={fx['hp']}:p=2,highpass=f={fx['hp']*.85:.0f}:p=2,highpass=f={fx['hp']*.7:.0f}:p=2,lowpass=f={fx['lp']}:p=2,lowpass=f={fx['lp']*1.1:.0f}:p=2,"
          f"equalizer=f={fx['bump']}:t=q:w=1.1:g={fx['bump_db']},vibrato=f=0.6:d={fx['wow']},vibrato=f=6.5:d={fx['flutter']}" + (f",aecho={fx['echo']}" if fx.get('echo') else ''))
    y = ffilter(np.concatenate([np.zeros(int(SR * .05)), x, np.zeros(int(SR * .05))]), af)
    # volumen: RMS de las partes con voz, como las voces existentes
    d = envelope_db(y, int(SR * .02))
    act = d > np.percentile(d, 99) - 30
    rms = np.sqrt(np.mean(y[:len(act) * int(SR * .02)].reshape(len(act), -1)[act] ** 2))
    y *= 10 ** (fx['rms_db'] / 20) / (rms + 1e-9)
    lim = 10 ** (fx['peak_db'] / 20)
    y = np.where(np.abs(y) > lim * .8, np.sign(y) * (lim * .8 + (lim * .2) * np.tanh((np.abs(y) - lim * .8) / (lim * .2))), y)
    # soplido de cinta: ruido filtrado en la misma banda, siempre presente (nunca hay silencio total)
    hiss = ffilter(rng.standard_normal(len(y)) * .3, f"highpass=f=1800:p=2,lowpass=f={fx['lp']}:p=2")
    hiss *= 10 ** (fx['hiss_db'] / 20) * lim / (np.sqrt(np.mean(hiss ** 2)) + 1e-9)
    hum = (.0025 if fx['hiss_db'] > -60 else 0) * np.sin(2 * np.pi * 50 * np.arange(len(y)) / SR)
    y = y + hiss[:len(y)] + hum
    f = int(SR * .03); r = np.linspace(0, 1, f); y[:f] *= r; y[-f:] *= r[::-1]
    return np.clip(y, -1, 1)


def to_mp3(y, path, br):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '1', '-i', '-',
                    '-ar', '22050', '-ac', '1', '-codec:a', 'libmp3lame', '-b:a', br, path],
                   input=np.nan_to_num(y).astype(np.float32).tobytes(), check=True)


def main():
    cfg = json.load(open(os.path.join(AUD, 'voces19.json'), encoding='utf-8-sig'))
    os.makedirs(os.path.join(AUD, 'salida'), exist_ok=True)
    voices, ports, lines = {}, {}, {}
    for n, c in enumerate(cfg['clips']):
        fx = dict(FX, **(LINE_FX if c.get('linea') else {}), **c.get('fx', {}))
        key = str(c.get('linea') or c['nota'])
        out = os.path.join(AUD, 'salida', f"linea_{key}.mp3" if c.get('linea') else f"nota_{key}_{c['port']}.mp3")
        srcs = [f for f, a, b in c['parts']] if c.get('parts') else (c['src'] if isinstance(c['src'], list) else [c['src']])
        if not all(os.path.exists(os.path.join(AUD, 'originales', f)) for f in srcs):
            # las grabaciones originales no van a GitHub: si faltan, se usa el MP3 ya procesado de audio/v19/salida
            if not os.path.exists(out):
                sys.exit(f'Falta la grabación original de {key} ({", ".join(srcs)}) y tampoco está {out}')
            b64 = 'data:audio/mpeg;base64,' + base64.b64encode(open(out, 'rb').read()).decode()
            if c.get('linea'): lines[key] = b64
            else: voices[key] = b64; ports[key] = c['port']
            print(f"{key:>10} ({c.get('port', 'en el juego')}): sin original, se usa el MP3 ya procesado")
            continue
        if c.get('parts'):
            cache = {}
            for f, a, b in c['parts']:
                if f not in cache: cache[f] = load(os.path.join(AUD, 'originales', f))
            x = np.concatenate([cache[f][int(a * SR):int(b * SR)] for f, a, b in c['parts']])
        else:
            srcs = c['src'] if isinstance(c['src'], list) else [c['src']]
            x = np.concatenate([load(os.path.join(AUD, 'originales', s)) for s in srcs])
        if c.get('keep'):
            x = np.concatenate([x[int(a * SR):int(b * SR)] for a, b in c['keep']])
        d0 = len(x) / SR
        x = tighten(x, fx)
        y = vhs(x, fx, n + 7)
        to_mp3(y, out, fx['bitrate'])
        b64 = 'data:audio/mpeg;base64,' + base64.b64encode(open(out, 'rb').read()).decode()
        if c.get('linea'): lines[key] = b64
        else: voices[key] = b64; ports[key] = c['port']
        print(f"{key:>10} ({c.get('port', 'en el juego')}): {d0:5.1f}s -> {len(y)/SR:5.1f}s  {os.path.getsize(out)//1024} KB")
    js = ('/* ===== v19: voces nuevas (generado por tools/voces19.py; no editar a mano) ===== */\n'
          '{const V19=' + json.dumps(voices) + ',P19=' + json.dumps(ports) + ';\n'
          " const idx=k=>k[0]=='N'?NI18[k]:+k;\n"
          ' for(const k in V19){const i=idx(k);if(i==null)continue;VOICE_SRC[i]=V19[k];NOTE_PORT[i]=P19[k]}}\n'
          '/* frases habladas dentro del juego */\n'
          'const VL19=' + json.dumps(lines) + ';\n'
          'function vl19(k){const s=VL19[k];if(!s)return;try{const a=new Audio(s);a.volume=voiceVol();a.play().catch(()=>{})}catch(e){}}\n'
          '/* el capataz al aparecer en el patio y al morir (una sola vez por partida) */\n'
          'const _bi19=bossIntro;bossIntro=function(e){const first=!e.intro;_bi19(e);if(first)vl19(\'jefe_intro\')};\n'
          'const _die19=die;die=function(e){const j=e&&e.t==\'jefe\'&&!e.vl19;_die19(e);if(j){e.vl19=1;vl19(\'jefe_muere\')}};\n')
    open(os.path.join(BASE, 'src', 'v19', 'voices19.js'), 'w', encoding='utf-8').write(js)
    print('voices19.js:', len(js) // 1024, 'KB')


if __name__ == '__main__':
    main()
