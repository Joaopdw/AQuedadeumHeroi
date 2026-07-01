shader_type canvas_item;

// --- Flash de cor sólida ---
uniform vec4  flash_color    : source_color = vec4(1.0, 0.2, 0.1, 1.0);
uniform float flash_strength : hint_range(0.0, 1.0) = 0.0;

// --- Faixa de brilho varrendo o sprite ---
uniform vec4  sweep_color    : source_color = vec4(0.3, 1.0, 0.4, 1.0);
uniform float sweep_progress : hint_range(0.0, 1.0) = 0.0;
uniform float sweep_width    : hint_range(0.01, 1.0) = 0.25;
uniform bool  sweep_active    = false;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 col = tex.rgb;

	// Flash: mistura a cor sólida conforme a intensidade
	col = mix(col, flash_color.rgb, flash_strength);

	// Sweep: faixa que desce de fora (1.2) até fora (-0.2) conforme o progresso
	if (sweep_active) {
		float center = mix(1.2, -0.2, sweep_progress);
		float band = smoothstep(sweep_width, 0.0, abs(UV.y - center));
		col = mix(col, sweep_color.rgb, band);
	}

	// Mantém o alpha original (não pinta áreas transparentes)
	COLOR = vec4(col, tex.a);
}
