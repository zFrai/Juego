shader_type canvas_item;
// Cambia el color de cada zona del jugador y conserva las luces y sombras del dibujo.
uniform sampler2D mascara : filter_nearest;
uniform vec4 piel : source_color = vec4(0.0);
uniform vec4 pelo : source_color = vec4(0.0);
uniform vec4 abrigo : source_color = vec4(0.0);
uniform vec4 bufanda : source_color = vec4(0.0);

varying vec4 tinte;

void vertex() {
	tinte = COLOR;
}

vec3 tenir(vec3 original, vec4 color, float media) {
	float luz = dot(original, vec3(0.299, 0.587, 0.114)) / media;
	vec3 nuevo = color.rgb * min(luz, 1.0) + (vec3(1.0) - color.rgb) * clamp(luz - 1.0, 0.0, 1.0) * 0.35;
	return mix(original, nuevo, color.a);
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec4 m = texture(mascara, UV);
	if (m.a > 0.5) {
		if (m.r > 0.5 && m.b > 0.5) c.rgb = tenir(c.rgb, bufanda, 0.27);
		else if (m.r > 0.5) c.rgb = tenir(c.rgb, piel, 0.66);
		else if (m.g > 0.5) c.rgb = tenir(c.rgb, pelo, 0.24);
		else c.rgb = tenir(c.rgb, abrigo, 0.20);
	}
	COLOR = c * tinte;
}
