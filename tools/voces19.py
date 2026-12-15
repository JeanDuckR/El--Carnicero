"""v19/v22: procesa las grabaciones de voz y genera src/v19/voices19.js

Uso:  python tools/voces19.py
Lee audio/v19/voces19.json, que dice qué grabación va en qué nota:
  {"clips": [{"src": "archivo.ogg" o ["parte1.ogg", "parte2.ogg"],   (en audio/v19/originales)
              "nota": 0, "N1" o "b2",    (índice de NOTES del juego base, clave de NOTES18, o "b2" = hoja del ático)
              "linea": "jefe_intro",     (en vez de "nota": frase hablada dentro del juego: jefe_intro, jefe_muere,
                                         jefe_nadie, jefe_muchachos, lider_llega, lider_50, lider_kimey, lider_muere)
              "port": "capataz",         (retrato que aparece de fondo)
              "keep": [[ini, fin], ...]  (opcional: tramos en segundos que se usan; lo demás se descarta)
              "preset": "cinta",         (opcional: cinta (notas), jefe (capataz) o lider (Gaspar en el ático))
              "fx": {...}                (opcional: cambia los parámetros del efecto)}]}
Por cada clip (v22): junta las partes, quita silencios del principio y del final, acorta las pausas,
limpia ruido de fondo y retumbe, ecualiza (cuerpo en graves, menos "caja", presencia en 3 kHz),
comprime dos veces, satura en paralelo (da "potencia"), agrega los efectos del preset (cinta: vaivén
y soplido muy bajos; jefe: capa una octava abajo, eco y sala; lider: capa grave suave y sala de madera),
deja el volumen en LUFS fijos con limitador y lo guarda como MP3 en audio/v19/salida (para escucharlo)
y en base64 dentro de src/v19/voices19.js. Las voces viejas de v14.js (Kimey, Gaspar, Valentino)
también salen de aquí: build.py quita las copias viejas cuando voices19.js las trae.
Necesita ffmpeg, numpy, pedalboard y pyloudnorm.
"""
import json, os, subprocess, base64, sys
import numpy as np
from pedalboard import (Pedalboard, HighpassFilter, LowpassFilter, LowShelfFilter, HighShelfFilter, PeakFilter,
                        Compressor, Limiter, Reverb, Delay, PitchShift, Distortion)
import pyloudnorm as pyln

BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
AUD = os.path.join(BASE, 'audio', 'v19')
SR = 44100

FX = {
    'nr': 10,                                   # reducción de ruido de fondo (dB, afftdn de ffmpeg)
    'hp': 85, 'lp': 7400,                       # banda útil
    'low': (165, 3.0), 'mud': (340, -3.0), 'pres': (3000, 4.5), 'air': (5600, 1.5),   # (Hz, dB)
    'comp1': (-28, 3.5, 6, 120),                # nivelador: umbral dB, relación, ataque ms, relajación ms
    'drive': 3.0, 'sat': .35,                   # saturación en paralelo (cuánto se mezcla)
    'comp2': (-13, 6, 1.5, 60),                 # compresor rápido de picos
    'sub': None,                                # capa una octava abajo: (semitonos, dB respecto de la voz)
    'echo': None,                               # (segundos, realimentación, mezcla)
    'verb': None,                               # (tamaño de sala, nivel)
    'wow': .025, 'flutter': .008,               # vaivén de cinta (vibrato de ffmpeg, profundidad 0..1)
    'hiss_db': -54, 'hum': .0008,               # soplido respecto del pico y zumbido de 50 Hz
    'lufs': -14.0, 'peak_db': -1.3,             # volumen final (sonoridad integrada) y techo
    'gap': .08, 'min_gap': .12, 'th_db': 27,    # pausas entre frases
    'bitrate': '40k',
}
PRESETS = {
    'cinta': {},
    # capataz dentro del juego: voz enorme, capa grave, eco de patio
    'jefe': {'low': (140, 4.0), 'pres': (2600, 4.0), 'drive': 3.5, 'sat': .45, 'sub': (-12, -11), 'echo': (.12, .16, .14),
             'verb': (.5, .16), 'wow': 0, 'flutter': 0, 'hiss_db': None, 'hum': 0, 'lufs': -13.0, 'bitrate': '48k'},
    # Gaspar en el ático: cansado y furioso, capa grave suave, sala de madera
    'lider': {'low': (150, 3.5), 'drive': 3.2, 'sat': .4, 'sub': (-12, -17), 'verb': (.34, .2), 'wow': 0, 'flutter': 0,
              'hiss_db': None, 'hum': 0, 'lufs': -13.5, 'bitrate': '48k'},
}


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


def board(y, *fx):
    return Pedalboard(list(fx))(y[None, :].astype(np.float32), SR)[0].astype(np.float64)


def procesar(x, fx, seed):
    rng = np.random.default_rng(seed)
    # 1) limpieza: retumbe y ruido de fondo parejo
    x = ffilter(x, f"highpass=f=60:p=2,afftdn=nr={fx['nr']}:nf=-45:tn=1")
    x = x / (np.max(np.abs(x)) + 1e-9) * .5
    # 2) ecualización: cuerpo, menos caja, presencia y aire
    y = board(x, HighpassFilter(fx['hp']), LowShelfFilter(fx['low'][0], fx['low'][1]),
              PeakFilter(fx['mud'][0], fx['mud'][1], .9), PeakFilter(fx['pres'][0], fx['pres'][1], .8),
              HighShelfFilter(fx['air'][0], fx['air'][1]), LowpassFilter(fx['lp']))
    # 3) compresión que empareja sílabas y saturación en paralelo
    y = board(y, Compressor(*fx['comp1']))
    y = y / (np.max(np.abs(y)) + 1e-9) * .7
    k = fx['drive']
    y = (1 - fx['sat']) * y + fx['sat'] * np.tanh(k * y) / np.tanh(k)
    y = board(y, Compressor(*fx['comp2']))
    # 4) efectos del preset
    if fx.get('sub'):
        st, db = fx['sub']
        s = board(y, PitchShift(semitones=st), LowpassFilter(1100), Distortion(drive_db=8), LowpassFilter(1500))
        y = y + s * 10 ** (db / 20) * np.max(np.abs(y)) / (np.max(np.abs(s)) + 1e-9)
    if fx.get('echo') or fx.get('verb'):
        y = np.concatenate([y, np.zeros(int(SR * .7))])
        if fx.get('echo'):
            d, fb, mix = fx['echo']; y = board(y, Delay(d, fb, mix))
        if fx.get('verb'):
            room, wet = fx['verb']; y = board(y, Reverb(room_size=room, damping=.55, wet_level=wet, dry_level=1, width=0))
    if fx.get('wow') or fx.get('flutter'):
        y = ffilter(y, f"vibrato=f=0.6:d={max(fx['wow'], .001)},vibrato=f=6.5:d={max(fx['flutter'], .001)}")
    # 5) volumen: sonoridad integrada fija y limitador
    y = np.concatenate([np.zeros(int(SR * .05)), y, np.zeros(int(SR * .05))])
    meter, lim = pyln.Meter(SR), 10 ** (fx['peak_db'] / 20)
    for _ in range(3):   # el limitador de JUCE sube un poco la ganancia: se repite hasta que quede parejo
        y *= 10 ** ((fx['lufs'] - meter.integrated_loudness(y)) / 20)
        y = board(y, Limiter(threshold_db=fx['peak_db'] - 1, release_ms=80))
        y *= min(1.0, lim / (np.max(np.abs(y)) + 1e-9))
    y *= min(10 ** ((fx['lufs'] - meter.integrated_loudness(y)) / 20), lim / (np.max(np.abs(y)) + 1e-9))
    # 6) cinta: soplido y zumbido muy bajos (nunca hay silencio total)
    if fx.get('hiss_db') is not None:
        hiss = ffilter(rng.standard_normal(len(y)) * .3, f"highpass=f=1800:p=2,lowpass=f={fx['lp']}:p=2")
        hiss *= 10 ** (fx['hiss_db'] / 20) * lim / (np.sqrt(np.mean(hiss ** 2)) + 1e-9)
        y = y + hiss[:len(y)] + fx.get('hum', 0) * np.sin(2 * np.pi * 50 * np.arange(len(y)) / SR)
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
        fx = dict(FX, **PRESETS[c.get('preset', 'cinta')], **c.get('fx', {}))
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
        y = procesar(x, fx, n + 7)
        to_mp3(y, out, fx['bitrate'])
        b64 = 'data:audio/mpeg;base64,' + base64.b64encode(open(out, 'rb').read()).decode()
        if c.get('linea'): lines[key] = b64
        else: voices[key] = b64; ports[key] = c['port']
        print(f"{key:>11} ({c.get('port', 'en el juego')}): {d0:5.1f}s -> {len(y)/SR:5.1f}s  {os.path.getsize(out)//1024} KB  "
              f"{pyln.Meter(SR).integrated_loudness(y):5.1f} LUFS")
    js = ('/* ===== v19/v22: voces (generado por tools/voces19.py; no editar a mano) ===== */\n'
          '/*VOZ22: trae tambien las voces viejas de v14.js*/\n'
          '{const V19=' + json.dumps(voices) + ',P19=' + json.dumps(ports) + ';\n'
          " const idx=k=>k[0]=='N'?NI18[k]:isNaN(+k)?k:+k;\n"
          ' for(const k in V19){const i=idx(k);if(i==null)continue;VOICE_SRC[i]=V19[k];NOTE_PORT[i]=P19[k]}}\n'
          '/* frases habladas dentro del juego */\n'
          'const VL19=' + json.dumps(lines) + ';\n'
          'function vl19(k){const s=VL19[k];if(!s)return null;try{const a=new Audio(s);a.volume=voiceVol();a.play().catch(()=>{});return a}catch(e){return null}}\n'
          '/* el capataz al aparecer en el patio y al morir (una sola vez por partida) */\n'
          'const _bi19=bossIntro;bossIntro=function(e){const first=!e.intro;_bi19(e);if(first)vl19(\'jefe_intro\')};\n'
          'const _die19=die;die=function(e){const j=e&&e.t==\'jefe\'&&!e.vl19;_die19(e);if(j){e.vl19=1;vl19(\'jefe_muere\')}};\n'
          '/* Gaspar en el ático: sus frases y la hoja clavada con un cuchillo */\n'
          'const _b2s22=b2Say;b2Say=function(t){_b2s22(t);const k=/Llegaste, cerdo/.test(t)?\'lider_llega\':/Te abrimos la puerta/.test(t)?\'lider_50\':'
          '/no, no, no/.test(t)?\'lider_kimey\':/morimos con nombre/.test(t)?\'lider_muere\':\'\';if(k)vl19(k)};\n'
          'const _b2n22=b2Note;b2Note=function(){_b2n22();try{vcrStart(\'b2\')}catch(e){console.warn(e)}};\n'
          '/* el capataz: "Nadie sale de aqui sin mi permiso" (cinematica) y "Muchachos!" al llamar refuerzos (como mucho cada 20 s) */\n'
          'const VLT22={};const _say22v=say;say=function(t,d){const r=_say22v.apply(this,arguments);try{if(typeof t==\'string\'){const k=/Nadie sale de aqu/.test(t)?\'jefe_nadie\':/Muchachos!/.test(t)?\'jefe_muchachos\':\'\';const n=performance.now();if(k&&!(VLT22[k]>n)){VLT22[k]=n+20000;vl19(k)}}}catch(e){console.warn(e)}return r};\n')
    open(os.path.join(BASE, 'src', 'v19', 'voices19.js'), 'w', encoding='utf-8').write(js)
    print('voices19.js:', len(js) // 1024, 'KB')


if __name__ == '__main__':
    main()
