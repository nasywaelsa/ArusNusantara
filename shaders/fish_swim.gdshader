// fish_swim.gdshader
// Subtle tail & body undulation for AtlasTexture fish sprites (head on left, tail on right).
shader_type canvas_item;

uniform vec2 region_uv_min = vec2(0.0, 0.0);
uniform vec2 region_uv_size = vec2(1.0, 1.0);
uniform float swim_freq = 7.0;
uniform float phase_offset = 0.0;
uniform float tail_amp = 0.012;

void fragment() {
	float local_u = clamp((UV.x - region_uv_min.x) / max(region_uv_size.x, 0.0001), 0.0, 1.0);
	float tail_mask = smoothstep(0.22, 1.0, local_u);
	float wave = sin(TIME * swim_freq + phase_offset - local_u * 4.8);

	vec2 warped_uv = UV;
	warped_uv.y += wave * tail_amp * tail_mask * region_uv_size.y;

	// Clamp inside the atlas region so neighboring fish never bleed in.
	vec2 uv_max = region_uv_min + region_uv_size;
	warped_uv = clamp(warped_uv, region_uv_min, uv_max);

	COLOR = texture(TEXTURE, warped_uv) * COLOR;
}
