shader_type canvas_item;

uniform sampler2D noise_texture : repeat_enable;

uniform float dist_threshold : hint_range(0,128) = 8;
uniform float dist_threshold_side : hint_range(0,256) = 32;

uniform float uv_tiling : hint_range(1,50) = 15;
uniform float tex_size : hint_range(128, 2048, 64) = 512;

uniform float levels : hint_range(2,16,1) = 4;
uniform float contrast : hint_range(0.0, 2.0, 0.05) = 0.1;

varying vec3 color;

void fragment()
{
	vec2 uv_deriv = fwidth(UV);
	vec2 corrected_uv = UV / uv_deriv;
	vec2 tiled_uv = SCREEN_UV/ (SCREEN_PIXEL_SIZE * vec2(tex_size));
	// edge distance for rough outlines
	float edge_dist = min(
		min(corrected_uv.x, (1.0 - UV.x) / uv_deriv.x),
		min(corrected_uv.y, (1.0 - UV.y) / uv_deriv.y)
	);
	// edge distance for the button sides
	float edge_dist_side = min(corrected_uv.x, (1.0 - UV.x) / uv_deriv.x);
	
	float edge = clamp(edge_dist / dist_threshold, 0.0, 1.0);
	float edge_side = clamp(edge_dist_side / dist_threshold_side, 0.0, 1.0);
	
	// sample the noise
	float noise = texture(noise_texture, tiled_uv * vec2(uv_tiling)).r;
	float noise_side = texture(noise_texture, tiled_uv * vec2(0.1, 1.0) * vec2(uv_tiling)).r;
	float noise_value = texture(noise_texture, tiled_uv * vec2(0.1,1.0) * vec2(uv_tiling) * vec2(0.2)).r;
	
	float rough_edge = edge + (noise - 0.5) * 0.5;
	float rough_edge_side = edge_side + (noise_side - 0.25) * 0.75;
	
	float alpha_value = rough_edge > 0.5 ? 1.0 : 0.0;
	float alpha_value_side = rough_edge_side > 0.5 ? 1.0 : 0.0;
	
	// combine alpha value
	alpha_value *= alpha_value_side;
	
	color = mix(COLOR.rgb, vec3(floor(noise_value * levels) / levels), contrast);
	COLOR = vec4(color, alpha_value);
	
}