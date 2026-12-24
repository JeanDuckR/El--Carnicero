class_name Synth
## Sonidos sintetizados, como los del juego original (diente de sierra, ruido filtrado, cuerdas).

const RATE := 22050

## Los que tardan en calcularse (de 40 a 800 milésimas de segundo): se hacen una sola vez, en otro hilo, y quedan guardados.
const LARGOS := ["trueno", "olas", "ukelele", "gaviota0", "gaviota1", "gaviota2"]
static var _hechos: Dictionary = {}
static var _llave := Mutex.new()

static func prepara() -> void:
	for k in LARGOS:
		largo(k)

static func largo(k: String) -> AudioStreamWAV:
	_llave.lock()
	var w: AudioStreamWAV = _hechos.get(k)
	_llave.unlock()
	if w == null:
		w = thunder(0.6) if k == "trueno" else (waves() if k == "olas" else (ukulele() if k == "ukelele" else gull()))
		_llave.lock()
		_hechos[k] = w
		_llave.unlock()
	return w

static func _wav(data: PackedByteArray, loop: bool = false) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = data.size() / 2
	return w

static func _put(d: PackedByteArray, i: int, v: float) -> void:
	d.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32000.0))

# snd() del original: diente de sierra que se apaga
static func saw(f: float, dur: float, vol: float) -> AudioStreamWAV:
	var n: int = int(RATE * dur)
	var d := PackedByteArray()
	d.resize(n * 2)
	var a: float = minf(0.9, vol * 6.0)
	for i in range(n):
		var t: float = float(i) / RATE
		_put(d, i, (fposmod(t * f, 1.0) * 2.0 - 1.0) * a * pow(0.01, t / dur))
	return _wav(d)

static func thunder(v: float) -> AudioStreamWAV:
	var n: int = int(RATE * 3.0)
	var d := PackedByteArray()
	d.resize(n * 2)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / RATE
		var env: float = t / 0.15 if t < 0.15 else pow(0.001, (t - 0.15) / 2.65)
		lp += (randf_range(-1.0, 1.0) - lp) * 0.045
		_put(d, i, lp * env * v * 5.0)
	return _wav(d)

# olas y viento de la playa (un ciclo completo de la marea)
static func waves() -> AudioStreamWAV:
	var dur: float = 1.0 / 0.11
	var n: int = int(RATE * dur)
	var d := PackedByteArray()
	d.resize(n * 2)
	var lp: float = 0.0
	for i in range(n):
		var t: float = float(i) / RATE
		var x: float = randf_range(-1.0, 1.0)
		lp += (x - lp) * 0.18
		_put(d, i, lp * (0.45 + 0.38 * sin(TAU * 0.11 * t)) + x * 0.012)
	return _wav(d, true)

# melodía suave de ukelele (4 compases)
static func ukulele() -> AudioStreamWAV:
	var chords := [[60, 64, 67, 72], [55, 59, 62, 67], [57, 60, 64, 69], [53, 57, 60, 65]]
	var pat := [0, 2, 1, 3, 0, 2, 1, 2]
	var step: float = 0.24
	var n: int = int(RATE * step * 32)
	var mix := PackedFloat32Array()
	mix.resize(n)
	for s in range(32):
		var ch: Array = chords[s / 8]
		var st: int = s % 8
		var notes: Array = [[ch[pat[st]], 0.32 if st == 0 else 0.2]]
		if st == 0:
			notes.append([ch[0] - 12, 0.26])
		for note in notes:
			var f: float = 440.0 * pow(2.0, (float(note[0]) - 69.0) / 12.0)
			var at: int = int(s * step * RATE)
			for i in range(int(RATE * 1.1)):
				var t: float = float(i) / RATE
				var tri: float = absf(fposmod(t * f, 1.0) * 4.0 - 2.0) - 1.0
				var env: float = minf(1.0, t / 0.008) * pow(0.01, t / 1.1)
				var j: int = (at + i) % n
				mix[j] += (tri + sin(TAU * f * 2.0 * t) * 0.35) * env * float(note[1])
	var d := PackedByteArray()
	d.resize(n * 2)
	for i in range(n):
		_put(d, i, mix[i])
	return _wav(d, true)

static func gull() -> AudioStreamWAV:
	var n: int = int(RATE * 0.66)
	var d := PackedByteArray()
	d.resize(n * 2)
	var f0: float = randf_range(1700.0, 2300.0)
	var ph: float = 0.0
	for i in range(n):
		var t: float = float(i) / RATE
		var f: float = f0 * pow(0.62, t / 0.28) if t < 0.34 else f0 * 0.95 * pow(0.63, (t - 0.34) / 0.26)
		ph += f / RATE
		var env: float = sin(PI * clampf(t / 0.3, 0.0, 1.0)) if t < 0.34 else sin(PI * clampf((t - 0.34) / 0.31, 0.0, 1.0))
		_put(d, i, (absf(fposmod(ph, 1.0) * 4.0 - 2.0) - 1.0) * env * 0.25)
	return _wav(d)

# campanitas de los logros (o el trombón triste)
static func chime(midis: Array, step: float, sad: bool = false) -> AudioStreamWAV:
	var n: int = int(RATE * (step * midis.size() + 1.4))
	var mix := PackedFloat32Array()
	mix.resize(n)
	for k in range(midis.size()):
		var f: float = 440.0 * pow(2.0, (float(midis[k]) - 69.0) / 12.0)
		var dur: float = (1.3 if k == midis.size() - 1 else 0.4) if sad else 1.3
		var at: int = int(k * step * RATE)
		var ph: float = 0.0
		for i in range(int(RATE * dur)):
			if at + i >= n:
				break
			var t: float = float(i) / RATE
			ph += f * (1.0 + (0.012 * sin(TAU * 6.0 * t) if sad else 0.0)) / RATE
			if sad:
				mix[at + i] += (fposmod(ph, 1.0) * 2.0 - 1.0) * 0.22 * minf(1.0, t / 0.05) * minf(1.0, (dur - t) / 0.1)
			else:
				mix[at + i] += sin(TAU * ph) * 0.22 * minf(1.0, t / 0.008) * pow(0.001, t / 1.3)
	var d := PackedByteArray()
	d.resize(n * 2)
	for i in range(n):
		_put(d, i, mix[i])
	return _wav(d)
