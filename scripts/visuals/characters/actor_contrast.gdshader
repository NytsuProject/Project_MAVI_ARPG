shader_type canvas_item;
// Contraste de actor (docs/23 VIS-01): contorno oscuro fino generado
// por los texeles vecinos, rim de luz superior suave y subida leve de
// contraste/saturacion. COLOR inicial = textura * modulate, por lo
// que el resultado se aplica como factor multiplicativo y el fade de
// muerte / destellos por modulate se conservan. Sin gameplay: solo
// cambia como se ve el sprite.

uniform vec4 outline_color : source_color = vec4(0.02, 0.04, 0.05, 1.0);
uniform float outline_px = 6.0;
uniform vec4 rim_color : source_color = vec4(1.0, 0.9, 0.72, 1.0);
uniform float rim_strength = 0.3;
uniform float contrast = 1.12;
uniform float saturation = 1.12;
uniform float brightness = 1.04;


void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * outline_px;
	float edge = 0.0;
	edge = max(edge, texture(TEXTURE, UV + vec2(px.x, 0.0)).a);
	edge = max(edge, texture(TEXTURE, UV - vec2(px.x, 0.0)).a);
	edge = max(edge, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
	edge = max(edge, texture(TEXTURE, UV - vec2(0.0, px.y)).a);
	edge = max(edge, texture(TEXTURE, UV + px).a);
	edge = max(edge, texture(TEXTURE, UV - px).a);
	edge = max(edge, texture(TEXTURE, UV + vec2(px.x, -px.y)).a);
	edge = max(edge, texture(TEXTURE, UV + vec2(-px.x, px.y)).a);
	if (tex.a < 0.08 && edge > 0.45) {
		float mod_a = clamp(COLOR.a / max(tex.a, 0.004), 0.0, 1.0);
		if (tex.a < 0.004) {
			mod_a = 1.0;
		}
		COLOR = vec4(outline_color.rgb, edge * mod_a);
	} else {
	vec3 c = tex.rgb;
	float lum = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(lum), c, saturation);
	c = (c - 0.5) * contrast + 0.5 + (brightness - 1.0);
	float above = texture(TEXTURE, UV + vec2(0.0, -px.y)).a;
	float rim = clamp(tex.a - above, 0.0, 1.0);
	c += rim_color.rgb * rim * rim_strength;
	vec3 factor = c / max(tex.rgb, vec3(0.02));
	COLOR.rgb *= clamp(factor, vec3(0.0), vec3(3.5));
	}
}
