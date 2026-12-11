// main_menu_anim.gdshader
// Region-aware animation for the Main Menu illustration:
//   - Trees & palms (top-left & top-right): gentle wind sway on foliage
//   - Suku Bajo diver & spear (right-center): subtle human breathing & boat-balance sway
//   - Sea surface & underwater (bottom half): water ripples, underwater rays & rising bubbles
//   - Sky: soft sunlit glow without water distortion

shader_type canvas_item;

uniform float time_scale   : hint_range(0.1, 3.0)  = 1.0;
uniform float ray_count    : hint_range(2.0, 12.0)  = 6.0;
uniform float ray_alpha    : hint_range(0.0, 0.6)   = 0.12;
uniform float ripple_amp   : hint_range(0.0, 0.015) = 0.0045;
uniform float ripple_freq  : hint_range(1.0, 20.0)  = 7.0;
uniform float ripple_speed : hint_range(0.1, 4.0)   = 1.1;
uniform float bubble_count : hint_range(0.0, 32.0)  = 12.0;
uniform float bubble_alpha : hint_range(0.0, 0.5)   = 0.18;
uniform float vignette     : hint_range(0.0, 2.0)   = 0.30;

float hash11(float n) { return fract(sin(n) * 43758.5453); }

float rect_mask(vec2 uv, vec2 min_uv, vec2 max_uv, float feather) {
	vec2 low = smoothstep(min_uv - feather, min_uv + feather, uv);
	vec2 high = 1.0 - smoothstep(max_uv - feather, max_uv + feather, uv);
	return low.x * low.y * high.x * high.y;
}

float godray(vec2 uv, float t) {
	float acc = 0.0;
	for (float i = 0.0; i < 12.0; i++) {
		if (i >= ray_count) break;
		float seed  = hash11(i * 7.3 + 1.3);
		float xbase = hash11(i * 3.7) * 1.4 - 0.2;
		float speed = 0.008 + seed * 0.006;
		float xpos  = mod(xbase + t * speed, 1.4) - 0.2;
		float width = 0.020 + seed * 0.030;
		float fade  = pow(1.0 - uv.y, 0.8);
		float ray   = max(0.0, 1.0 - abs(uv.x - xpos) / width);
		ray = pow(ray, 2.2) * fade * (0.65 + 0.35 * sin(t * (0.35 + seed * 0.25) + i));
		acc += ray;
	}
	return clamp(acc, 0.0, 1.0);
}

float bubble(vec2 uv, float t) {
	float acc = 0.0;
	for (float i = 0.0; i < 32.0; i++) {
		if (i >= bubble_count) break;
		float seed  = hash11(i * 5.1 + 2.9);
		float seed2 = hash11(i * 9.3 + 0.7);
		float seed3 = hash11(i * 3.3 + 7.1);
		float r     = 0.0035 + seed * 0.0065;
		float speed = 0.030 + seed2 * 0.040;
		float xoff  = 0.003 * sin(t * (0.5 + seed) + i * 2.1);
		float bx    = seed2;
		// Keep bubbles strictly in the underwater region (y from 0.62 to 1.02)
		float by    = 0.62 + mod(0.40 - (seed3 * 0.40 + t * speed), 0.40);
		vec2  bc    = vec2(bx + xoff, by);
		float d     = length(uv - bc) / r;
		float ring  = smoothstep(1.0, 0.85, d) - smoothstep(0.85, 0.65, d);
		acc += ring * (0.5 + 0.5 * sin(t * 1.1 + i));
	}
	return clamp(acc, 0.0, 1.0);
}

void fragment() {
	float t = TIME * time_scale;

	// 1. Spatial masks matching main_menu_bg.jpg composition
	// Human diver & spear standing on the boat (right side)
	float human_mask = rect_mask(UV, vec2(0.56, 0.07), vec2(0.95, 0.63), 0.045);

	// Left palm/forest & right palm trees (upper half, excluding human)
	float left_trees  = rect_mask(UV, vec2(0.00, 0.00), vec2(0.42, 0.48), 0.05);
	float right_trees = rect_mask(UV, vec2(0.86, 0.12), vec2(1.00, 0.48), 0.04) * (1.0 - human_mask);
	float tree_mask   = clamp(left_trees + right_trees, 0.0, 1.0);

	// Sea surface & underwater region (bottom half, excluding upper boat/human)
	float water_mask      = smoothstep(0.50, 0.58, UV.y) * (1.0 - human_mask * 0.92);
	float underwater_mask = smoothstep(0.60, 0.68, UV.y);

	// 2. Per-region natural motion
	vec2 anim_uv = UV;

	// Trees: gentle wind sway strongest near canopy top
	float canopy_weight = 1.0 - smoothstep(0.02, 0.46, UV.y);
	float wind_sway = (sin(t * 1.25 + UV.x * 3.8 + UV.y * 2.2) * 0.0034
		+ sin(t * 2.4 + UV.x * 7.0) * 0.0010) * canopy_weight * tree_mask;
	anim_uv.x += wind_sway;
	anim_uv.y += abs(wind_sway) * 0.25;

	// Human: subtle breathing + boat balance pivot around feet (y ≈ 0.58)
	float upper_body = clamp((0.58 - UV.y) / 0.50, 0.0, 1.0);
	float body_sway_x = sin(t * 1.15) * 0.0020 * upper_body * human_mask;
	float body_breath_y = sin(t * 2.3) * 0.0014 * upper_body * human_mask;
	// Subtle bandana flutter near head
	float bandana_mask = rect_mask(UV, vec2(0.73, 0.13), vec2(0.81, 0.21), 0.02);
	float bandana_flutter = sin(t * 4.5 + UV.x * 20.0) * 0.0018 * bandana_mask;
	anim_uv.x += body_sway_x + bandana_flutter;
	anim_uv.y += body_breath_y;

	// Water: horizontal & vertical wave ripples strictly inside water_mask
	float rip_x = sin(UV.y * ripple_freq * TAU + t * ripple_speed) * ripple_amp;
	float rip_y = sin(UV.x * ripple_freq * 0.5 * TAU + t * ripple_speed * 0.7) * ripple_amp * 0.35;
	anim_uv += vec2(rip_x, rip_y) * water_mask;

	anim_uv = clamp(anim_uv, vec2(0.001), vec2(0.999));
	vec4 base = texture(TEXTURE, anim_uv);

	// 3. Soft sunlit rays (warm above, subtle caustics below)
	float rays = godray(UV, t);
	base.rgb += rays * ray_alpha * mix(0.45, 0.95, underwater_mask) * vec3(1.0, 0.95, 0.80);

	// 4. Bubbles strictly underwater
	float bub = bubble(UV, t) * underwater_mask;
	base.rgb += bub * bubble_alpha * vec3(0.95, 0.98, 1.0);

	// 5. Gentle vignette
	vec2 vc = UV * 2.0 - 1.0;
	float vig = 1.0 - vignette * dot(vc, vc);
	base.rgb *= clamp(vig, 0.0, 1.0);

	COLOR = base;
}
