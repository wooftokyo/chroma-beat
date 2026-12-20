extends Node

# === SFX Manager ===
# プログラム生成のサウンドエフェクト

const POOL_SIZE: int = 12
var _pool: Array[AudioStreamPlayer] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i: int in POOL_SIZE:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_pool.append(p)

func cleanup() -> void:
	for p: AudioStreamPlayer in _pool:
		p.stop()
		p.stream = null
		p.queue_free()
	_pool.clear()

func _get_player() -> AudioStreamPlayer:
	if _pool.is_empty():
		var new_player: AudioStreamPlayer = AudioStreamPlayer.new()
		new_player.bus = "Master"
		add_child(new_player)
		_pool.append(new_player)
	# 空いてるプレイヤーを探す、なければ一番古いのを上書き
	for p: AudioStreamPlayer in _pool:
		if not p.playing:
			return p
	return _pool[0]

func _se_db(base_db: float) -> float:
	if GameData.se_volume <= 0.0:
		return -80.0
	return base_db + linear_to_db(GameData.se_volume)

func play_button() -> void:
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_confirm_se()
	p.volume_db = _se_db(-6.0)
	p.play()

func play_launch() -> void:
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_launch_se()
	p.volume_db = _se_db(-4.0)
	p.play()

func _is_gameplay_muted() -> bool:
	return get_tree().paused

func play_shoot() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_shoot_se()
	p.volume_db = _se_db(-12.0)
	p.play()

func play_hit() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_hit_se()
	p.volume_db = _se_db(-10.0)
	p.play()

func play_destroy() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_destroy_se()
	p.volume_db = _se_db(-4.0)
	p.play()

func play_boss_destroy() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_boss_destroy_se()
	p.volume_db = _se_db(-2.0)
	p.play()

func play_final_boss_destroy() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_final_boss_destroy_se()
	p.volume_db = _se_db(0.0)
	p.play()

func play_levelup() -> void:
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_levelup_se()
	p.volume_db = _se_db(-3.0)
	p.play()

func play_player_hit() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_player_hit_se()
	p.volume_db = _se_db(-4.0)
	p.play()

func play_coin() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_coin_se()
	p.volume_db = _se_db(-8.0)
	p.play()

func play_game_over() -> void:
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_game_over_se()
	p.volume_db = _se_db(-3.0)
	p.play()

func play_stage_clear() -> void:
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_stage_clear_se()
	p.volume_db = _se_db(-3.0)
	p.play()

func play_bomb() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_bomb_se()
	p.volume_db = _se_db(-4.0)
	p.play()

func play_laser() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_laser_se()
	p.volume_db = _se_db(-6.0)
	p.play()

func play_nuke() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_nuke_se()
	p.volume_db = _se_db(-2.0)
	p.play()

func play_heal() -> void:
	if _is_gameplay_muted():
		return
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_heal_se()
	p.volume_db = _se_db(-6.0)
	p.play()

func play_back() -> void:
	var p: AudioStreamPlayer = _get_player()
	p.stream = _generate_back_se()
	p.volume_db = _se_db(-6.0)
	p.play()

func _generate_confirm_se() -> AudioStreamWAV:
	var sample_rate: int = 22050
	var duration: float = 0.25
	var samples: int = int(sample_rate * duration)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)

	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var progress: float = float(i) / float(samples)
		var freq: float = 500.0 + 700.0 * progress * progress
		var phase: float = t * freq * TAU
		var sample: float = sin(phase) * 0.4
		sample += sin(phase * 1.005) * 0.3
		sample += sin(phase * 2.0) * 0.15
		sample += sin(phase * 0.5) * 0.1
		if progress < 0.1:
			var noise_phase: float = t * 3500.0 * TAU
			sample += sin(noise_phase) * sin(noise_phase * 1.7) * 0.3 * (1.0 - progress / 0.1)
		var envelope: float = 1.0
		if progress < 0.03:
			envelope = progress / 0.03
		elif progress < 0.15:
			envelope = 1.0
		else:
			envelope = pow(1.0 - (progress - 0.15) / 0.85, 1.5)
		sample *= envelope
		var val: int = clampi(int(sample * 22000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF

	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_launch_se() -> AudioStreamWAV:
	# ゲーム開始ジングル：ドラム → アルペジオ上昇 → パワーコード → 余韻
	var sample_rate: int = 22050
	var duration: float = 1.5
	var samples: int = int(sample_rate * duration)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)

	var noise_seed: int = 77777
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var sample: float = 0.0

		# --- ドラムロール (0.0 ~ 0.3s) ---
		if t < 0.3:
			var drum_p: float = t / 0.3
			# キック的な低音パルス 4回
			var kick_interval: float = 0.075
			var kick_idx: float = fmod(t, kick_interval)
			if kick_idx < 0.03:
				var kp: float = kick_idx / 0.03
				var kick_freq: float = 150.0 - 100.0 * kp
				var kick_phase: float = fmod(kick_idx * kick_freq, 1.0)
				var kick: float = 1.0 if kick_phase < 0.5 else -1.0
				kick *= (1.0 - kp) * 0.4 * (0.5 + drum_p * 0.5)
				sample += kick
			# スネアノイズも混ぜる（後半）
			if drum_p > 0.5:
				noise_seed = (noise_seed * 1103515245 + 12345) & 0x7FFFFFFF
				var snr: float = (float(noise_seed % 1000) / 500.0 - 1.0) * 0.15 * (drum_p - 0.5) * 2.0
				sample += snr

		# --- アルペジオ上昇 (0.2 ~ 0.7s) C4→E4→G4→C5→E5→G5 ---
		var arp_notes: Array[float] = [262.0, 330.0, 392.0, 523.0, 659.0, 784.0]
		var arp_start: float = 0.2
		var arp_step: float = 0.07
		for ni: int in 6:
			var note_start: float = arp_start + float(ni) * arp_step
			var nt: float = t - note_start
			if nt >= 0.0 and nt < 0.35:
				var np: float = nt / 0.35
				var nenv: float = 1.0
				if np < 0.01:
					nenv = np / 0.01
				elif np > 0.2:
					nenv = pow(1.0 - (np - 0.2) / 0.8, 2.0)
				var freq: float = arp_notes[ni]
				# 矩形波（8bit感）
				var ph: float = fmod(nt * freq, 1.0)
				var sq: float = 1.0 if ph < 0.5 else -1.0
				sample += sq * 0.15 * nenv
				# オクターブ上の倍音
				sample += sin(nt * freq * 2.0 * TAU) * 0.05 * nenv

		# --- パワーコード (0.65 ~ 1.3s) Cメジャー全開 ---
		var chord_t: float = t - 0.65
		if chord_t >= 0.0 and chord_t < 0.65:
			var cp: float = chord_t / 0.65
			var cenv: float = 1.0
			if cp < 0.02:
				cenv = cp / 0.02
			elif cp > 0.4:
				cenv = pow(1.0 - (cp - 0.4) / 0.6, 1.5)
			# C4+E4+G4+C5+E5+G5+C6 フルコード
			var chord_freqs: Array[float] = [262.0, 330.0, 392.0, 523.0, 659.0, 784.0, 1046.0]
			for fi: int in 7:
				var freq: float = chord_freqs[fi]
				# 矩形波でゲーム感
				var ph: float = fmod(chord_t * freq, 1.0)
				var sq: float = 1.0 if ph < 0.5 else -1.0
				var vol: float = 0.08 if fi < 3 else 0.06
				sample += sq * vol * cenv
				# デチューンコーラス
				sample += sin(chord_t * freq * 1.004 * TAU) * 0.03 * cenv

		# --- シンバル的ノイズバースト (0.65s) ---
		var cymbal_t: float = t - 0.65
		if cymbal_t >= 0.0 and cymbal_t < 0.2:
			noise_seed = (noise_seed * 1103515245 + 12345) & 0x7FFFFFFF
			var cymbal: float = (float(noise_seed % 1000) / 500.0 - 1.0)
			cymbal *= 0.2 * pow(1.0 - cymbal_t / 0.2, 2.0)
			sample += cymbal

		# --- 低音ベース (0.65 ~ 1.2s) ---
		var bass_t: float = t - 0.65
		if bass_t >= 0.0 and bass_t < 0.55:
			var bp: float = bass_t / 0.55
			var benv: float = 1.0
			if bp > 0.3:
				benv = pow(1.0 - (bp - 0.3) / 0.7, 2.0)
			sample += sin(bass_t * 131.0 * TAU) * 0.2 * benv  # C3

		var val: int = clampi(int(sample * 16000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF

	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_shoot_se() -> AudioStreamWAV:
	var sample_rate: int = 22050
	var duration: float = 0.07
	var samples: int = int(sample_rate * duration)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)

	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var progress: float = float(i) / float(samples)
		var freq: float = 1400.0 - 1000.0 * progress
		var phase: float = fmod(t * freq, 1.0)
		var sample: float = 1.0 if phase < 0.25 else -1.0
		sample += sin(t * freq * 3.0 * TAU) * 0.15
		var envelope: float = 1.0 - progress
		sample *= envelope * 0.5
		var val: int = clampi(int(sample * 20000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF

	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_hit_se() -> AudioStreamWAV:
	# 8bitヒット音：短いパチッ + 高周波矩形波
	var sample_rate: int = 22050
	var duration: float = 0.05
	var samples: int = int(sample_rate * duration)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)

	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var progress: float = float(i) / float(samples)
		# 高い矩形波パチッ（2000Hz→800Hz）
		var freq: float = 2000.0 - 1200.0 * progress
		var phase: float = fmod(t * freq, 1.0)
		var sample: float = 1.0 if phase < 0.3 else -1.0
		# ちょいノイズ
		var noise_ph: float = t * 6000.0
		sample += sin(noise_ph) * 0.2
		# 超速ディケイ
		var envelope: float = pow(1.0 - progress, 3.0)
		sample *= envelope * 0.4
		var val: int = clampi(int(sample * 20000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF

	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_destroy_se() -> AudioStreamWAV:
	# ぼーん：丸い低音爆発 + 膨らむ余韻
	var sample_rate: int = 44100
	var duration: float = 0.45
	var samples: int = int(sample_rate * duration)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)

	# 位相を積算で管理（周波数変化に対応）
	var phase: float = 0.0
	var phase2: float = 0.0

	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var progress: float = float(i) / float(samples)
		var sample: float = 0.0
		var dt: float = 1.0 / float(sample_rate)

		# === ぼーんの「ぼ」：下降する丸い正弦波 ===
		# 周波数: 180Hz→35Hz に急降下（爆発の膨らみ感）
		var boom_freq: float = 35.0 + 145.0 * pow(1.0 - progress, 3.0)
		phase += boom_freq * dt
		var boom: float = sin(phase * TAU)
		# 2倍音で少し厚み
		phase2 += boom_freq * 2.0 * dt
		var boom2: float = sin(phase2 * TAU) * 0.3
		# エンベロープ：すぐ立ち上がり、ゆっくり消える
		var boom_env: float = 0.0
		if progress < 0.01:
			boom_env = progress / 0.01
		else:
			boom_env = pow(1.0 - (progress - 0.01) / 0.99, 1.0)
		sample += (boom + boom2) * 0.7 * boom_env

		# === ぼーんの「ーん」：余韻のうなり ===
		# 低めの持続音（50Hz付近）
		var hum: float = sin(t * 50.0 * TAU) * 0.25
		hum += sin(t * 75.0 * TAU) * 0.15
		var hum_env: float = 0.0
		if progress > 0.05 and progress < 0.95:
			var hp: float = (progress - 0.05) / 0.9
			hum_env = sin(hp * PI)  # 膨らんでから消える
		sample += hum * hum_env

		# === 爆風ノイズ（控えめ、丸い音の邪魔にならない程度） ===
		if progress < 0.3:
			var np: float = progress / 0.3
			# サイン波の掛け合わせで擬似ノイズ（丸い質感）
			var soft_noise: float = sin(t * 437.0 * TAU) * sin(t * 619.0 * TAU)
			soft_noise += sin(t * 283.0 * TAU) * sin(t * 811.0 * TAU) * 0.5
			var noise_env: float = pow(1.0 - np, 2.0)
			if np < 0.03:
				noise_env *= np / 0.03
			sample += soft_noise * 0.25 * noise_env

		# ソフトクリップ（荒くならない程度に）
		sample = tanh(sample * 1.2)

		var val: int = clampi(int(sample * 26000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF

	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_back_se() -> AudioStreamWAV:
	var sample_rate: int = 22050
	var duration: float = 0.12
	var samples: int = int(sample_rate * duration)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)

	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var progress: float = float(i) / float(samples)
		var freq: float = 800.0 - 400.0 * progress
		var phase: float = t * freq * TAU
		var sample: float = sin(phase) * 0.6
		sample += sin(phase * 2.0) * 0.2
		sample += sin(phase * 3.0) * 0.1
		var envelope: float = 1.0
		if progress < 0.05:
			envelope = progress / 0.05
		else:
			envelope = pow(1.0 - (progress - 0.05) / 0.95, 2.0)
		sample *= envelope
		var val: int = clampi(int(sample * 24000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF

	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_boss_destroy_se() -> AudioStreamWAV:
	var sample_rate: int = 44100
	var dur: float = 1.5
	var samples: int = int(sample_rate * dur)
	var bdata: PackedByteArray = PackedByteArray()
	bdata.resize(samples * 2)
	var ph_lo: float = 0.0
	var ph_mid: float = 0.0
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var dt: float = 1.0 / float(sample_rate)
		var s: float = 0.0
		if t < 0.6:
			for bi: int in 6:
				var bt: float = t - float(bi) * 0.09
				if bt >= 0.0 and bt < 0.15:
					var bp: float = bt / 0.15
					var bf: float = 120.0 - 80.0 * bp
					var bv: float = (0.3 + float(bi) * 0.12) * pow(1.0 - bp, 1.5)
					s += sin(bt * bf * TAU) * bv
					s += sin(bt * 347.0 * TAU) * sin(bt * 523.0 * TAU) * bv * 0.5
		var mt: float = t - 0.5
		if mt >= 0.0:
			var mp: float = mt / (dur - 0.5)
			var lf: float = 25.0 + 125.0 * pow(1.0 - mp, 4.0)
			ph_lo += lf * dt
			var lo: float = sin(ph_lo * TAU) + sin(ph_lo * 2.0 * TAU) * 0.4 + sin(ph_lo * 3.0 * TAU) * 0.2
			var le: float = pow(1.0 - minf(mp / 0.98, 1.0), 0.8) if mp > 0.02 else mp / 0.02
			s += lo * 0.8 * le
			ph_mid += 80.0 * dt
			var mid: float = sin(ph_mid * TAU) * 0.3 + sin(t * 60.0 * TAU) * 0.2
			if mp > 0.05:
				mid *= sin((mp - 0.05) / 0.95 * PI) * 0.8
			else:
				mid = 0.0
			s += mid
			var n: float = sin(t * 437.0 * TAU) * sin(t * 619.0 * TAU)
			n += sin(t * 283.0 * TAU) * sin(t * 811.0 * TAU) * 0.7
			n += sin(t * 157.0 * TAU) * sin(t * 971.0 * TAU) * 0.5
			var ne: float = pow(maxf(1.0 - mp * 1.5, 0.0), 1.5)
			s += n * 0.4 * ne
			if mp > 0.1 and mp < 0.7:
				var rp: float = (mp - 0.1) / 0.6
				s += (sin(t * 1200.0 * TAU) * 0.08 + sin(t * 1800.0 * TAU) * 0.05) * pow(1.0 - rp, 3.0)
		s = tanh(s * 1.3)
		var sv: int = clampi(int(s * 30000.0), -32768, 32767)
		bdata[i * 2] = sv & 0xFF
		bdata[i * 2 + 1] = (sv >> 8) & 0xFF
	var bs: AudioStreamWAV = AudioStreamWAV.new()
	bs.format = AudioStreamWAV.FORMAT_16_BITS
	bs.mix_rate = sample_rate
	bs.data = bdata
	return bs

func _generate_final_boss_destroy_se() -> AudioStreamWAV:
	var sample_rate: int = 44100
	var dur: float = 3.0
	var samples: int = int(sample_rate * dur)
	var fdata: PackedByteArray = PackedByteArray()
	fdata.resize(samples * 2)
	var ph_boom: float = 0.0
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var dt: float = 1.0 / float(sample_rate)
		var s: float = 0.0
		if t < 1.0:
			var et_arr: Array[float] = [0.0, 0.07, 0.15, 0.2, 0.3, 0.38, 0.48, 0.58, 0.7, 0.85]
			var ef_arr: Array[float] = [140.0, 100.0, 160.0, 90.0, 130.0, 110.0, 80.0, 150.0, 70.0, 120.0]
			for ei: int in 10:
				var et: float = t - et_arr[ei]
				if et >= 0.0 and et < 0.2:
					var ep: float = et / 0.2
					var ef: float = ef_arr[ei] * (1.0 - 0.7 * ep)
					var boom: float = sin(et * ef * TAU) * 0.35 + sin(et * ef * 1.5 * TAU) * 0.15
					boom += sin(et * (300.0 + float(ei) * 50.0) * TAU) * sin(et * (500.0 + float(ei) * 70.0) * TAU) * 0.25
					boom *= pow(1.0 - ep, 1.5) * (0.5 + t * 0.8)
					s += boom
		var wt: float = t - 0.9
		if wt >= 0.0 and wt < 1.3:
			var wp: float = wt / 1.3
			var wf: float = 15.0 + 185.0 * pow(1.0 - wp, 5.0)
			ph_boom += wf * dt
			var w: float = sin(ph_boom * TAU) * 0.9 + sin(ph_boom * 2.0 * TAU) * 0.5
			w += sin(ph_boom * 3.0 * TAU) * 0.3 + sin(ph_boom * 0.5 * TAU) * 0.4
			var we: float = pow(1.0 - (maxf(wp - 0.03, 0.0)) / 0.97, 0.7) if wp > 0.03 else wp / 0.03
			s += w * we
			var wn: float = sin(t * 437.0 * TAU) * sin(t * 619.0 * TAU)
			wn += sin(t * 283.0 * TAU) * sin(t * 811.0 * TAU) * 0.8
			wn += sin(t * 157.0 * TAU) * sin(t * 971.0 * TAU) * 0.6
			wn += sin(t * 733.0 * TAU) * sin(t * 389.0 * TAU) * 0.4
			s += wn * 0.5 * pow(maxf(1.0 - wp * 2.0, 0.0), 1.2)
			s += (sin(t * 40.0 * TAU) * 0.3 + sin(t * 55.0 * TAU) * 0.2) * sin(wp * PI)
		var vt: float = t - 2.0
		if vt >= 0.0:
			var vp: float = vt / 1.0
			var ve: float = 0.0
			if vp < 0.05:
				ve = vp / 0.05
			elif vp < 0.3:
				ve = 1.0
			else:
				ve = pow(1.0 - (vp - 0.3) / 0.7, 1.5)
			var vc: float = sin(vt * 262.0 * TAU) * 0.25 + sin(vt * 330.0 * TAU) * 0.2
			vc += sin(vt * 392.0 * TAU) * 0.2 + sin(vt * 523.0 * TAU) * 0.15
			vc += sin(vt * 262.5 * TAU) * 0.1 + sin(vt * 523.5 * TAU) * 0.08
			s += vc * ve
		s = tanh(s * 1.4)
		var sv: int = clampi(int(s * 30000.0), -32768, 32767)
		fdata[i * 2] = sv & 0xFF
		fdata[i * 2 + 1] = (sv >> 8) & 0xFF
	var fs: AudioStreamWAV = AudioStreamWAV.new()
	fs.format = AudioStreamWAV.FORMAT_16_BITS
	fs.mix_rate = sample_rate
	fs.data = fdata
	return fs

func _generate_coin_se() -> AudioStreamWAV:
	# マリオ風チャリーン：B5→E6の矩形波2音
	var sample_rate: int = 22050
	var duration: float = 0.25
	var samples: int = int(sample_rate * duration)
	var cdata: PackedByteArray = PackedByteArray()
	cdata.resize(samples * 2)
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var s: float = 0.0
		# 1音目: B5 (988Hz) 短く
		if t < 0.06:
			var p: float = t / 0.06
			var ph: float = fmod(t * 988.0, 1.0)
			var sq: float = 1.0 if ph < 0.5 else -1.0
			s += sq * 0.4
		# 2音目: E6 (1318Hz) すぐ続いて長めに伸ばす
		var t2: float = t - 0.06
		if t2 >= 0.0:
			var p2: float = t2 / (duration - 0.06)
			var env2: float = pow(1.0 - p2, 1.2)
			var ph2: float = fmod(t2 * 1318.0, 1.0)
			var sq2: float = 1.0 if ph2 < 0.5 else -1.0
			s += sq2 * 0.4 * env2
		var cv: int = clampi(int(s * 20000.0), -32768, 32767)
		cdata[i * 2] = cv & 0xFF
		cdata[i * 2 + 1] = (cv >> 8) & 0xFF
	var cs: AudioStreamWAV = AudioStreamWAV.new()
	cs.format = AudioStreamWAV.FORMAT_16_BITS
	cs.mix_rate = sample_rate
	cs.data = cdata
	return cs

func _generate_levelup_se() -> AudioStreamWAV:
	# ドラクエ風レベルアップ：タタタタ タッタターー！
	var sample_rate: int = 22050
	var dur: float = 1.2
	var samples: int = int(sample_rate * dur)
	var ldata: PackedByteArray = PackedByteArray()
	ldata.resize(samples * 2)
	# メロディ: 16分音符の駆け上がり → 最後にジャーン
	# C5→E5→G5→C6 (速い) → E6(長く) → C6+E6+G6(和音ジャーン)
	var notes: Array[Dictionary] = [
		{"start": 0.0, "len": 0.08, "freq": 523.0},   # C5
		{"start": 0.08, "len": 0.08, "freq": 659.0},   # E5
		{"start": 0.16, "len": 0.08, "freq": 784.0},   # G5
		{"start": 0.24, "len": 0.08, "freq": 1046.0},  # C6
		{"start": 0.34, "len": 0.12, "freq": 1318.0},  # E6 (少し長め)
		{"start": 0.48, "len": 0.08, "freq": 1568.0},  # G6
	]
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var s: float = 0.0
		# 駆け上がりメロディ（矩形波）
		for nd: Dictionary in notes:
			var nt: float = t - float(nd["start"])
			if nt >= 0.0 and nt < float(nd["len"]):
				var np: float = nt / float(nd["len"])
				var env: float = 1.0
				if np > 0.7:
					env = (1.0 - np) / 0.3
				var ph: float = fmod(nt * float(nd["freq"]), 1.0)
				var sq: float = 1.0 if ph < 0.5 else -1.0
				s += sq * 0.3 * env
		# 最後の和音ジャーン (0.58s〜)
		var ct: float = t - 0.58
		if ct >= 0.0:
			var cp: float = ct / (dur - 0.58)
			var cenv: float = 1.0
			if cp < 0.02:
				cenv = cp / 0.02
			elif cp > 0.3:
				cenv = pow(1.0 - (cp - 0.3) / 0.7, 1.2)
			# C5+E5+G5+C6 矩形波和音
			var c1: float = 1.0 if fmod(ct * 523.0, 1.0) < 0.5 else -1.0
			var c2: float = 1.0 if fmod(ct * 659.0, 1.0) < 0.5 else -1.0
			var c3: float = 1.0 if fmod(ct * 784.0, 1.0) < 0.5 else -1.0
			var c4: float = 1.0 if fmod(ct * 1046.0, 1.0) < 0.5 else -1.0
			s += (c1 * 0.15 + c2 * 0.15 + c3 * 0.12 + c4 * 0.1) * cenv
			# オクターブ上キラキラ
			s += sin(ct * 2093.0 * TAU) * 0.06 * cenv
			s += sin(ct * 2093.5 * TAU) * 0.04 * cenv
		var lv: int = clampi(int(s * 22000.0), -32768, 32767)
		ldata[i * 2] = lv & 0xFF
		ldata[i * 2 + 1] = (lv >> 8) & 0xFF
	var ls: AudioStreamWAV = AudioStreamWAV.new()
	ls.format = AudioStreamWAV.FORMAT_16_BITS
	ls.mix_rate = sample_rate
	ls.data = ldata
	return ls

func _generate_game_over_se() -> AudioStreamWAV:
	# ゲームオーバー：重く沈む下降音 → 不協和音 → 消滅
	var sample_rate: int = 44100
	var dur: float = 2.0
	var samples: int = int(sample_rate * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)
	var ph1: float = 0.0
	var ph2: float = 0.0
	var ph3: float = 0.0
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var dt: float = 1.0 / float(sample_rate)
		var p: float = float(i) / float(samples)
		var s: float = 0.0
		# === 下降する3音の不協和コード ===
		# E4→C3 に沈む
		var f1: float = 330.0 - 200.0 * p * p
		# Bb3→F2 （短2度でぶつかる）
		var f2: float = 233.0 - 150.0 * p * p
		# G3→Db2 （不安感）
		var f3: float = 196.0 - 130.0 * p * p
		ph1 += f1 * dt
		ph2 += f2 * dt
		ph3 += f3 * dt
		# 矩形波で8bit感
		var sq1: float = 1.0 if fmod(ph1, 1.0) < 0.5 else -1.0
		var sq2: float = 1.0 if fmod(ph2, 1.0) < 0.5 else -1.0
		var sq3: float = 1.0 if fmod(ph3, 1.0) < 0.5 else -1.0
		# エンベロープ
		var env: float = 1.0
		if p < 0.02:
			env = p / 0.02
		elif p > 0.5:
			env = pow(1.0 - (p - 0.5) / 0.5, 1.5)
		s += sq1 * 0.2 * env
		s += sq2 * 0.15 * env
		s += sq3 * 0.12 * env
		# === 低音のズーン ===
		if p < 0.7:
			var bass_env: float = pow(1.0 - p / 0.7, 1.2)
			s += sin(t * 55.0 * TAU) * 0.25 * bass_env
		# === ノイズ（崩壊感）後半に増える ===
		if p > 0.3 and p < 0.8:
			var np: float = (p - 0.3) / 0.5
			var noise: float = sin(t * 437.0 * TAU) * sin(t * 619.0 * TAU)
			s += noise * 0.15 * sin(np * PI)
		s = tanh(s * 1.3)
		var val: int = clampi(int(s * 26000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_stage_clear_se() -> AudioStreamWAV:
	# ステージクリア：ファンファーレ！駆け上がり→勝利コード
	var sample_rate: int = 22050
	var dur: float = 1.8
	var samples: int = int(sample_rate * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)
	# メロディ: タタタタ→ターン！→ジャジャジャジャーン！
	var notes: Array[Dictionary] = [
		{"start": 0.0, "len": 0.1, "freq": 523.0},    # C5
		{"start": 0.1, "len": 0.1, "freq": 587.0},    # D5
		{"start": 0.2, "len": 0.1, "freq": 659.0},    # E5
		{"start": 0.3, "len": 0.15, "freq": 784.0},   # G5
		{"start": 0.5, "len": 0.1, "freq": 659.0},    # E5
		{"start": 0.65, "len": 0.25, "freq": 784.0},  # G5（長め）
		{"start": 0.95, "len": 0.35, "freq": 1046.0}, # C6（最高音！）
	]
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var s: float = 0.0
		# メロディ（矩形波）
		for nd: Dictionary in notes:
			var nt: float = t - float(nd["start"])
			if nt >= 0.0 and nt < float(nd["len"]):
				var np: float = nt / float(nd["len"])
				var env: float = 1.0
				if np < 0.03:
					env = np / 0.03
				elif np > 0.7:
					env = (1.0 - np) / 0.3
				var ph: float = fmod(nt * float(nd["freq"]), 1.0)
				var sq: float = 1.0 if ph < 0.5 else -1.0
				s += sq * 0.25 * env
				# オクターブ下でハモリ
				var ph2: float = fmod(nt * float(nd["freq"]) * 0.5, 1.0)
				var sq2: float = 1.0 if ph2 < 0.5 else -1.0
				s += sq2 * 0.1 * env
		# 勝利コード (1.1s〜) C5+E5+G5+C6
		var ct: float = t - 1.1
		if ct >= 0.0:
			var cp: float = ct / (dur - 1.1)
			var cenv: float = 1.0
			if cp < 0.03:
				cenv = cp / 0.03
			elif cp > 0.3:
				cenv = pow(1.0 - (cp - 0.3) / 0.7, 1.2)
			var c1: float = 1.0 if fmod(ct * 523.0, 1.0) < 0.5 else -1.0
			var c2: float = 1.0 if fmod(ct * 659.0, 1.0) < 0.5 else -1.0
			var c3: float = 1.0 if fmod(ct * 784.0, 1.0) < 0.5 else -1.0
			var c4: float = 1.0 if fmod(ct * 1046.0, 1.0) < 0.5 else -1.0
			s += (c1 * 0.12 + c2 * 0.12 + c3 * 0.1 + c4 * 0.1) * cenv
			# キラキラ
			s += sin(ct * 2093.0 * TAU) * 0.05 * cenv
			s += sin(ct * 2093.5 * TAU) * 0.04 * cenv
		var val: int = clampi(int(s * 22000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_bomb_se() -> AudioStreamWAV:
	# ボム：ドン！→広がる衝撃波リング音
	var sample_rate: int = 44100
	var dur: float = 0.6
	var samples: int = int(sample_rate * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)
	var ph_lo: float = 0.0
	var ns: int = 54321
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var dt: float = 1.0 / float(sample_rate)
		var p: float = float(i) / float(samples)
		var s: float = 0.0
		# === ドン！低音インパクト (0~0.2s) ===
		if t < 0.2:
			var bp: float = t / 0.2
			var lo_freq: float = 60.0 + 100.0 * pow(1.0 - bp, 3.0)
			ph_lo += lo_freq * dt
			s += sin(ph_lo * TAU) * 0.7 * pow(1.0 - bp, 1.5)
			s += sin(ph_lo * 2.0 * TAU) * 0.3 * pow(1.0 - bp, 2.0)
		# === リング拡大音：上昇するスイープ (0.02~0.4s) ===
		if t > 0.02 and t < 0.4:
			var rp: float = (t - 0.02) / 0.38
			var sweep_freq: float = 200.0 + 600.0 * rp
			var sq: float = 1.0 if fmod(t * sweep_freq, 1.0) < 0.5 else -1.0
			var renv: float = 0.0
			if rp < 0.1:
				renv = rp / 0.1
			else:
				renv = pow(1.0 - (rp - 0.1) / 0.9, 2.0)
			s += sq * 0.2 * renv
		# === ノイズバースト (0~0.1s) ===
		if t < 0.1:
			var np: float = t / 0.1
			ns = (ns * 1103515245 + 12345) & 0x7FFFFFFF
			var noise: float = float(ns & 0xFFFF) / 32768.0 - 1.0
			s += noise * 0.4 * pow(1.0 - np, 2.0)
		# === 余韻のうなり (0.1~0.55s) ===
		if t > 0.1 and t < 0.55:
			var tp: float = (t - 0.1) / 0.45
			var hum_env: float = sin(tp * PI) * 0.6
			s += sin(t * 55.0 * TAU) * 0.15 * hum_env
			s += sin(t * 82.0 * TAU) * 0.1 * hum_env
		s = tanh(s * 1.3)
		var val: int = clampi(int(s * 26000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_laser_se() -> AudioStreamWAV:
	# レーザー：高周波のビーッ + 低音の振動 + ノイズ
	var sample_rate: int = 44100
	var dur: float = 0.8
	var samples: int = int(sample_rate * dur)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)
	var ph: float = 0.0
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var dt: float = 1.0 / float(sample_rate)
		var p: float = float(i) / float(samples)
		var s: float = 0.0
		# === メインビーム音：高周波矩形波 (800→600Hz) ===
		var freq: float = 800.0 - 200.0 * p
		ph += freq * dt
		var sq: float = 1.0 if fmod(ph, 1.0) < 0.5 else -1.0
		# エンベロープ：すぐ立ち上がって持続→消える
		var env: float = 1.0
		if p < 0.03:
			env = p / 0.03
		elif p > 0.7:
			env = pow(1.0 - (p - 0.7) / 0.3, 2.0)
		s += sq * 0.25 * env
		# === うなり：LFOで振幅変調（ビビビ感）===
		var lfo: float = 0.6 + 0.4 * sin(t * 30.0 * TAU)
		s *= lfo
		# === 低音の振動（ブーン）===
		s += sin(t * 80.0 * TAU) * 0.2 * env
		s += sin(t * 120.0 * TAU) * 0.1 * env
		# === 高周波のキーン ===
		s += sin(t * 2400.0 * TAU) * 0.08 * env
		s += sin(t * 2401.5 * TAU) * 0.06 * env
		# === ノイズ成分（ジリジリ感）===
		var noise: float = sin(t * 1337.0 * TAU) * sin(t * 1871.0 * TAU)
		s += noise * 0.1 * env
		var val: int = clampi(int(s * 24000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_nuke_se() -> AudioStreamWAV:
	# ずしゃああ！：強烈なノイズバースト→低音衝撃波→ノイズ余韻
	var sample_rate: int = 44100
	var dur: float = 1.0
	var samples: int = int(sample_rate * dur)
	var ndata: PackedByteArray = PackedByteArray()
	ndata.resize(samples * 2)
	# ノイズテーブル
	var ntbl: PackedFloat32Array = PackedFloat32Array()
	ntbl.resize(samples)
	var ns: int = 98765
	for j: int in samples:
		ns = (ns * 1103515245 + 12345) & 0x7FFFFFFF
		ntbl[j] = float(ns & 0xFFFF) / 32768.0 - 1.0
	var ph_lo: float = 0.0
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var dt: float = 1.0 / float(sample_rate)
		var p: float = float(i) / float(samples)
		var s: float = 0.0
		# === ずしゃ！初撃ノイズ (0~0.15s) ===
		if t < 0.15:
			var np: float = t / 0.15
			# 生ノイズ全開
			s += ntbl[i] * 0.9 * pow(1.0 - np, 1.5)
			if i > 2:
				s += ntbl[i - 1] * 0.5 * pow(1.0 - np, 1.5)
				s += ntbl[i - 2] * 0.3 * pow(1.0 - np, 1.5)
		# === 低音衝撃波 (0~0.4s) 重いズーン ===
		if t < 0.4:
			var bp: float = t / 0.4
			var lo_freq: float = 40.0 + 80.0 * pow(1.0 - bp, 3.0)
			ph_lo += lo_freq * dt
			s += sin(ph_lo * TAU) * 0.8 * pow(1.0 - bp, 1.2)
			s += sin(ph_lo * 2.0 * TAU) * 0.35 * pow(1.0 - bp, 1.5)
			s += sin(ph_lo * 3.0 * TAU) * 0.15 * pow(1.0 - bp, 2.0)
		# === ああ〜の余韻ノイズ (0.1~0.9s) フィルタードノイズ ===
		if t > 0.1 and t < 0.9:
			var tp: float = (t - 0.1) / 0.8
			# ローパスフィルタ的にぼかす（余韻が広がる感じ）
			var fw: int = 4 + int(tp * 20.0)
			var filt: float = 0.0
			for fi: int in fw:
				var idx: int = clampi(i - fi, 0, samples - 1)
				filt += ntbl[idx]
			filt /= float(fw)
			# ふわっと膨らんで消える
			var tail_env: float = 0.0
			if tp < 0.2:
				tail_env = tp / 0.2
			else:
				tail_env = pow(1.0 - (tp - 0.2) / 0.8, 1.5)
			s += filt * 0.5 * tail_env
		# === 中域のうなり (0.05~0.5s) 破壊感 ===
		if t > 0.05 and t < 0.5:
			var mp: float = (t - 0.05) / 0.45
			var menv: float = pow(1.0 - mp, 2.0)
			if mp < 0.05:
				menv *= mp / 0.05
			s += sin(t * 150.0 * TAU) * sin(t * 213.0 * TAU) * 0.4 * menv
			s += sin(t * 97.0 * TAU) * sin(t * 311.0 * TAU) * 0.3 * menv
		# ハードクリップで攻撃的に
		s = clampf(s * 1.6, -1.0, 1.0)
		var val: int = clampi(int(s * 30000.0), -32768, 32767)
		ndata[i * 2] = val & 0xFF
		ndata[i * 2 + 1] = (val >> 8) & 0xFF
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = ndata
	return stream

func _generate_heal_se() -> AudioStreamWAV:
	# 回復音：柔らかく上昇する正弦波 + キラキラ
	var sample_rate: int = 22050
	var duration: float = 0.5
	var samples: int = int(sample_rate * duration)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * 2)
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var p: float = float(i) / float(samples)
		var s: float = 0.0
		# メイン：上昇する正弦波 C5→G5→C6 (523→784→1046)
		var freq: float = 523.0 + 523.0 * p * p
		s += sin(t * freq * TAU) * 0.35
		# 5度上のハーモニー（温かみ）
		s += sin(t * freq * 1.5 * TAU) * 0.2
		# オクターブ上のキラキラ
		s += sin(t * freq * 2.0 * TAU) * 0.1 * (0.5 + 0.5 * sin(t * 12.0 * TAU))
		# デチューンでコーラス感
		s += sin(t * freq * 1.003 * TAU) * 0.15
		# エンベロープ：ふわっと入ってすーっと消える
		var env: float = 0.0
		if p < 0.08:
			env = p / 0.08
		elif p < 0.4:
			env = 1.0
		else:
			env = pow(1.0 - (p - 0.4) / 0.6, 1.5)
		s *= env
		var val: int = clampi(int(s * 22000.0), -32768, 32767)
		data[i * 2] = val & 0xFF
		data[i * 2 + 1] = (val >> 8) & 0xFF
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.data = data
	return stream

func _generate_player_hit_se() -> AudioStreamWAV:
	# ズシャ！：密度の高いノイズバースト + 重い低音アタック
	var sample_rate: int = 44100
	var dur: float = 0.2
	var samples: int = int(sample_rate * dur)
	var hdata: PackedByteArray = PackedByteArray()
	hdata.resize(samples * 2)
	# ノイズテーブル
	var ntbl: PackedFloat32Array = PackedFloat32Array()
	ntbl.resize(samples)
	var ns: int = 31415
	for j: int in samples:
		ns = (ns * 1103515245 + 12345) & 0x7FFFFFFF
		ntbl[j] = float(ns & 0xFFFF) / 32768.0 - 1.0
	for i: int in samples:
		var t: float = float(i) / float(sample_rate)
		var p: float = float(i) / float(samples)
		var s: float = 0.0
		# ホワイトノイズ主体のズシャ（最初の0.06sに集中）
		if t < 0.06:
			var np: float = t / 0.06
			# 生ノイズそのまま（ザシャッ感）
			s += ntbl[i] * 0.9 * (1.0 - np)
			# 複数サンプル混ぜてさらに荒く
			if i > 2:
				s += ntbl[i - 1] * 0.4 * (1.0 - np)
				s += ntbl[i - 2] * 0.2 * (1.0 - np)
		# 重い低音アタック（ズッの部分）
		if t < 0.12:
			var bp: float = t / 0.12
			s += sin(t * 55.0 * TAU) * 0.7 * pow(1.0 - bp, 1.5)
			s += sin(t * 110.0 * TAU) * 0.3 * pow(1.0 - bp, 2.0)
		# 余韻のフィルタードノイズ（シャーの尾）
		if t > 0.03 and t < 0.15:
			var tp: float = (t - 0.03) / 0.12
			# ローパス的にぼかす
			var fw: int = 3 + int(tp * 12.0)
			var filt: float = 0.0
			for fi: int in fw:
				var idx: int = clampi(i - fi, 0, samples - 1)
				filt += ntbl[idx]
			filt /= float(fw)
			s += filt * 0.4 * pow(1.0 - tp, 2.0)
		# ハードクリップで攻撃的に
		s = clampf(s * 1.8, -1.0, 1.0)
		var hv: int = clampi(int(s * 28000.0), -32768, 32767)
		hdata[i * 2] = hv & 0xFF
		hdata[i * 2 + 1] = (hv >> 8) & 0xFF
	var hs: AudioStreamWAV = AudioStreamWAV.new()
	hs.format = AudioStreamWAV.FORMAT_16_BITS
	hs.mix_rate = sample_rate
	hs.data = hdata
	return hs
