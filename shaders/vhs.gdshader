shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform bool enabled = true;

// VHS parameters
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.35;
uniform float noise_strength : hint_range(0.0, 1.0) = 0.05;
uniform float aberration_amount : hint_range(0.0, 10.0) = 3.0;
uniform float distortion_strength : hint_range(0.0, 0.05) = 0.008;
uniform float tracking_speed : hint_range(0.0, 5.0) = 1.5;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.4;
uniform float flicker_strength : hint_range(0.0, 0.1) = 0.04;
uniform float color_bleed : hint_range(0.0, 5.0) = 2.0;

float rand(vec2 co) {
	return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float a = rand(i);
	float b = rand(i + vec2(1.0, 0.0));
	float c = rand(i + vec2(0.0, 1.0));
	float d = rand(i + vec2(1.0, 1.0));
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(a, b, u.x) + (c - a) * u.y * (1.0 - u.x) + (d - b) * u.x * u.y;
}

void fragment() {
	vec2 uv = SCREEN_UV;

	if (!enabled) {
		COLOR = texture(screen_texture, uv);
	} else {
		float time = TIME;

		// === VHS Tracking distortion (波打ち歪み) ===
		float tracking_line = fract(uv.y * 0.5 - time * tracking_speed * 0.1);
		float tracking_wave = smoothstep(0.0, 0.05, tracking_line) * smoothstep(0.1, 0.05, tracking_line);
		uv.x += tracking_wave * distortion_strength * 3.0;

		// 全体的な水平歪み
		float wave = sin(uv.y * 50.0 + time * 2.0) * distortion_strength * 0.3;
		wave += sin(uv.y * 130.0 + time * 5.0) * distortion_strength * 0.15;
		uv.x += wave;

		// たまに来る大きなグリッチ
		float glitch_trigger = step(0.97, rand(vec2(floor(time * 3.0), 0.0)));
		float glitch_line = step(0.95, rand(vec2(floor(uv.y * 20.0), floor(time * 8.0))));
		uv.x += glitch_trigger * glitch_line * (rand(vec2(uv.y, time)) - 0.5) * 0.06;

		// === Chromatic Aberration (色収差 RGB分離) ===
		vec2 pixel_size = vec2(1.0) / vec2(textureSize(screen_texture, 0));
		float ab = aberration_amount + sin(time * 1.5) * 1.0;
		ab += tracking_wave * 8.0;

		float r = texture(screen_texture, uv + vec2(ab * pixel_size.x, 0.0)).r;
		float g = texture(screen_texture, uv).g;
		float b = texture(screen_texture, uv - vec2(ab * pixel_size.x, 0.0)).b;

		// === Color bleed (色にじみ) ===
		float bleed_px = color_bleed * pixel_size.x;
		r = mix(r, texture(screen_texture, uv + vec2(bleed_px * 2.0, 0.0)).r, 0.3);
		b = mix(b, texture(screen_texture, uv - vec2(bleed_px * 2.0, 0.0)).b, 0.3);

		vec3 col = vec3(r, g, b);

		// === Scanlines (走査線) ===
		float scanline = sin(uv.y * vec2(textureSize(screen_texture, 0)).y * PI) * 0.5 + 0.5;
		scanline = pow(scanline, 1.5);
		col *= 1.0 - scanline_strength * (1.0 - scanline);

		// === VHS Static Noise (ノイズ) ===
		float n = rand(uv * vec2(textureSize(screen_texture, 0)) + vec2(time * 100.0, 0.0));
		col += (n - 0.5) * noise_strength;

		// 横方向のノイズライン
		float line_noise = rand(vec2(floor(uv.y * 400.0), floor(time * 30.0)));
		col += step(0.993, line_noise) * 0.08;

		// === Tracking bar (トラッキングバー) ===
		float bar_pos = fract(time * 0.08);
		float bar = smoothstep(bar_pos - 0.02, bar_pos, uv.y) * smoothstep(bar_pos + 0.06, bar_pos + 0.04, uv.y);
		col += bar * 0.1;
		col.r += bar * 0.05;
		col.b -= bar * 0.03;

		// === Brightness flicker (明滅) ===
		float flicker = 1.0 + (rand(vec2(floor(time * 15.0), 1.0)) - 0.5) * flicker_strength;
		col *= flicker;

		// === Vignette (周辺減光) ===
		vec2 vig_uv = uv * (1.0 - uv);
		float vignette = vig_uv.x * vig_uv.y * 15.0;
		vignette = pow(vignette, vignette_strength);
		col *= vignette;

		// === 微妙な緑っぽい色味（VHSテープ特有） ===
		col.g += 0.008;

		COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
	}
}
