// underwater_anim.gdshader
// Layered underwater atmosphere shader:
//   1. Caustic light rays (god rays) sweeping from above
//   2. Soft vignette darkening edges
//   3. Colour-tint pulse (breathing)
//   4. Bubble particles rising upward
//   5. Horizontal ripple distortion on the base texture

shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

uniform float time_scale  : hint_range(0.1, 3.0) = 1.0;
uniform float ray_count   : hint_range(2.0, 12.0) = 6.0;
uniform float ray_alpha   : hint_range(0.0, 0.5)  = 0.13;
uniform float ripple_amp  : hint_range(0.0, 0.015)= 0.006;
uniform float ripple_freq : hint_range(1.0, 20.0) = 8.0;
uniform float ripple_speed: hint_range(0.1, 4.0)  = 1.2;
uniform float bubble_count: hint_range(0.0, 32.0) = 14.0;
uniform float bubble_alpha: hint_range(0.0, 0.6)  = 0.22;
uniform float vignette    : hint_range(0.0, 2.0)  = 0.55;
uniform vec3  tint_color  : source_color           = vec3(0.18, 0.55, 0.78);
uniform float tint_strength: hint_range(0.0, 0.3) = 0.08;

// ── helpers ──────────────────────────────────────────────────────────────────
float hash11(float n) { return fract(sin(n) * 43758.5453); }
float hash12(vec2 p)  { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

// ── caustic god-ray layer ─────────────────────────────────────────────────────
float godray(vec2 uv, float t) {
	float acc = 0.0;
	for (float i = 0.0; i < 12.0; i++) {
		if (i >= ray_count) break;
		float seed  = hash11(i * 7.3 + 1.3);
		float xbase = hash11(i * 3.7) * 1.4 - 0.2;         // spawn x (can be off-screen)
		float speed = 0.012 + seed * 0.008;
		float xpos  = mod(xbase + t * speed, 1.4) - 0.2;   // looping
		float width = 0.015 + seed * 0.025;
		float fade  = 1.0 - uv.y;                           // brighter at top
		float ray   = max(0.0, 1.0 - abs(uv.x - xpos) / width);
		ray = pow(ray, 2.5) * fade * (0.6 + 0.4 * sin(t * (0.4 + seed * 0.3) + i));
		acc += ray;
	}
	return clamp(acc, 0.0, 1.0);
}

// ── bubble SDF ───────────────────────────────────────────────────────────────
float bubble(vec2 uv, float t) {
	float acc = 0.0;
	for (float i = 0.0; i < 32.0; i++) {
		if (i >= bubble_count) break;
		float seed  = hash11(i * 5.1 + 2.9);
		float seed2 = hash11(i * 9.3 + 0.7);
		float seed3 = hash11(i * 3.3 + 7.1);
		float r     = 0.004 + seed * 0.009;
		float speed = 0.04 + seed2 * 0.06;
		float xoff  = 0.0035 * sin(t * (0.5 + seed * 1.0) + i * 2.1); // wobble
		float bx    = seed2;
		float by    = mod(0.95 - (seed3 + t * speed), 1.05);           // rise & wrap
		vec2  bc    = vec2(bx + xoff, by);
		float d     = length(uv - bc) / r;
		// ring outline
		float ring  = smoothstep(1.0, 0.85, d) - smoothstep(0.85, 0.65, d);
		acc += ring * (0.5 + 0.5 * sin(t * 1.2 + i));
	}
	return clamp(acc, 0.0, 1.0);
}

// ─────────────────────────────────────────────────────────────────────────────
void fragment() {
	float t = TIME * time_scale;

	// 1. ripple distortion on base colour
	vec2 rip_uv = UV;
	rip_uv.x += sin(UV.y * ripple_freq * TAU + t * ripple_speed) * ripple_amp;
	rip_uv.y += sin(UV.x * ripple_freq * 0.5 * TAU + t * ripple_speed * 0.7) * ripple_amp * 0.4;
	vec4 base = texture(TEXTURE, rip_uv);

	// 2. tint breathing pulse
	float pulse = 0.5 + 0.5 * sin(t * 0.4);
	base.rgb = mix(base.rgb, tint_color, tint_strength * pulse);

	// 3. caustic god rays
	float rays = godray(UV, t);
	base.rgb += rays * ray_alpha * vec3(0.85, 0.95, 1.0);

	// 4. bubbles
	float bub = bubble(UV, t);
	base.rgb += bub * bubble_alpha * vec3(0.9, 0.97, 1.0);

	// 5. vignette
	vec2 vc = UV * 2.0 - 1.0;
	float vig = 1.0 - vignette * dot(vc, vc);
	base.rgb *= clamp(vig, 0.0, 1.0);

	COLOR = base;
}
