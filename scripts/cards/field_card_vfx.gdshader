shader_type canvas_item;
render_mode unshaded;

varying float silver;
varying float opacity;

void vertex() {
	silver = 1.0 - COLOR.r;
	opacity = COLOR.a;
}

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	float luminance = dot(pixel.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 silver_rgb = vec3(luminance) * vec3(0.87, 0.94, 1.06);
	COLOR = vec4(mix(pixel.rgb, silver_rgb, silver), pixel.a * opacity);
}
