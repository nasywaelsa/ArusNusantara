shader_type canvas_item;

uniform vec2 box_size = vec2(160.0, 60.0);
uniform float padding = 16.0;
uniform float corner_radius = 20.0;

uniform bool gradient_vertical = true;
uniform vec4 color_start : source_color = vec4(0.588, 0.918, 0.957, 1.0);
uniform vec4 color_mid : source_color = vec4(0.271, 0.749, 0.890, 1.0);
uniform vec4 color_end : source_color = vec4(0.086, 0.498, 0.686, 1.0);
uniform float mid_stop = 0.35;

uniform float border_width = 3.0;
uniform vec4 border_color : source_color = vec4(1.0, 0.980, 0.871, 1.0);

uniform vec2 shadow_offset = vec2(0.0, 7.0);
uniform float shadow_blur = 3.0;
uniform vec4 shadow_color : source_color = vec4(0.024, 0.235, 0.255, 0.5);

uniform float inner_top_offset = 3.0;
uniform float inner_top_blur = 3.0;
uniform vec4 inner_top_color : source_color = vec4(1.0, 1.0, 1.0, 0.65);

uniform float inner_bottom_offset = 7.0;
uniform float inner_bottom_blur = 4.0;
uniform vec4 inner_bottom_color : source_color = vec4(0.090, 0.243, 0.153, 0.38);

uniform float brightness_boost = 1.0;

float sd_rounded_box(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + vec2(r);
	return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

void fragment() {
	vec2 safe_size = max(box_size, vec2(1.0));
	vec2 half_size = safe_size * 0.5;
	float r = min(corner_radius, min(half_size.x, half_size.y));

	vec2 total_size = safe_size + vec2(padding * 2.0);
	vec2 pos = (UV - vec2(0.5)) * total_size;

	float d = sd_rounded_box(pos, half_size, r);

	float t = gradient_vertical
		? clamp((pos.y + half_size.y) / safe_size.y, 0.0, 1.0)
		: clamp((pos.x + half_size.x) / safe_size.x, 0.0, 1.0);

	vec4 fill_col;
	if (t < mid_stop) {
		fill_col = mix(color_start, color_mid, t / max(mid_stop, 0.0001));
	} else {
		fill_col = mix(color_mid, color_end, (t - mid_stop) / max(1.0 - mid_stop, 0.0001));
	}

	fill_col.rgb *= brightness_boost;

	// Inner highlights and shadows clipped inside the fill area.
	if (inner_top_color.a > 0.001) {
		float d_top = sd_rounded_box(pos - vec2(0.0, inner_top_offset), half_size, r);
		float top_factor = smoothstep(-max(inner_top_blur, 0.5), max(inner_top_blur, 0.5), d_top);
		fill_col.rgb = mix(fill_col.rgb, inner_top_color.rgb, top_factor * inner_top_color.a);
	}

	if (inner_bottom_color.a > 0.001) {
		float d_bot = sd_rounded_box(pos + vec2(0.0, inner_bottom_offset), half_size, r);
		float bot_factor = smoothstep(-max(inner_bottom_blur, 0.5), max(inner_bottom_blur, 0.5), d_bot);
		fill_col.rgb = mix(fill_col.rgb, inner_bottom_color.rgb, bot_factor * inner_bottom_color.a);
	}

	vec4 box_col = fill_col;
	if (border_width > 0.001 && border_color.a > 0.001) {
		float inner_mask = 1.0 - smoothstep(-border_width - 0.75, -border_width + 0.75, d);
		box_col = mix(border_color, fill_col, inner_mask);
	}

	float box_alpha = (1.0 - smoothstep(-0.75, 0.75, d)) * box_col.a;

	float shad_alpha = 0.0;
	if (shadow_color.a > 0.001) {
		float d_shad = sd_rounded_box(pos - shadow_offset, half_size, r);
		float blur_r = max(shadow_blur, 0.5);
		shad_alpha = (1.0 - smoothstep(-blur_r * 0.5, blur_r * 0.9 + 0.5, d_shad)) * shadow_color.a;
	}

	float out_alpha = box_alpha + shad_alpha * (1.0 - box_alpha);
	vec3 out_rgb = vec3(0.0);
	if (out_alpha > 0.0001) {
		out_rgb = (box_col.rgb * box_alpha + shadow_color.rgb * shad_alpha * (1.0 - box_alpha)) / out_alpha;
	}

	COLOR = vec4(out_rgb, out_alpha);
}
