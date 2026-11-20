class_name Sombreadores
extends RefCounted
## Materiales hechos con código: piedra caliza de Galilea, tierra y ropa de la época.

static var _piedra: Shader
static var _tierra: Shader
static var _ropa: Shader


## Muro de bloques de piedra: el patrón sale de la posición en el mundo, así no se estira.
static func piedra(base: Color) -> ShaderMaterial:
	if _piedra == null:
		_piedra = Shader.new()
		_piedra.code = """
shader_type spatial;
uniform vec4 base : source_color = vec4(0.75, 0.68, 0.53, 1.0);
varying vec3 wp;
varying vec3 wn;

float h(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 uv = vec2(wp.x + wp.z, wp.y);
	if (abs(wn.y) > 0.7) {
		uv = wp.xz;
	}
	vec2 g = uv * vec2(1.4, 2.8);
	float fila = floor(g.y);
	g.x += fila * 0.5;
	vec2 id = floor(g);
	float r = h(id);
	vec2 f = fract(g);
	float junta = clamp(step(f.x, 0.07) + step(f.y, 0.12), 0.0, 1.0);
	vec3 c = base.rgb * (0.84 + 0.28 * r);
	c = mix(c, base.rgb * 0.45, junta * 0.8);
	ALBEDO = c;
	ROUGHNESS = 0.95;
}
"""
	var m := ShaderMaterial.new()
	m.shader = _piedra
	m.set_shader_parameter("base", base)
	return m


static func tierra() -> ShaderMaterial:
	if _tierra == null:
		_tierra = Shader.new()
		_tierra.code = """
shader_type spatial;
varying vec3 wp;

float h(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float n(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float a = n(wp.xz * 0.3) * 0.55 + n(wp.xz * 1.7) * 0.3 + n(wp.xz * 7.0) * 0.15;
	vec3 c = mix(vec3(0.68, 0.57, 0.4), vec3(0.5, 0.4, 0.27), a);
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
"""
	var m := ShaderMaterial.new()
	m.shader = _tierra
	return m


## Túnica larga con faja, manto sobre los hombros y sandalias. Se pinta según la altura del cuerpo.
## largo: altura donde termina la túnica (0.12 = hasta el tobillo, 0.45 = bajo la rodilla).
static func ropa(tunica: Color, faja: Color, manto: Color, piel: Color, manga: float, largo: float, textura: Texture2D = null, brillo: float = 0.0) -> ShaderMaterial:
	if _ropa == null:
		_ropa = Shader.new()
		_ropa.code = """
shader_type spatial;
uniform vec4 tunica : source_color = vec4(0.8, 0.75, 0.62, 1.0);
uniform vec4 faja : source_color = vec4(0.4, 0.2, 0.1, 1.0);
uniform vec4 manto : source_color = vec4(0.2, 0.3, 0.5, 1.0);
uniform vec4 piel : source_color = vec4(0.72, 0.52, 0.4, 1.0);
uniform float manga = 0.62;
uniform float largo = 0.12;
uniform float usa_manto = 0.0;
uniform float brillo = 0.0;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform float usa_tex = 0.0;
varying vec3 lp;
varying vec2 uvv;

void vertex() {
	lp = VERTEX;
	uvv = UV;
}

void fragment() {
	float y = lp.y;
	vec3 c = piel.rgb;
	float tel = 1.0;
	if (usa_tex > 0.5) {
		vec3 t = texture(tex, uvv).rgb;
		c = t;
		tel = mix(1.0, dot(t, vec3(0.3, 0.59, 0.11)) * 1.6 + 0.2, 0.3);
	}
	// pliegues de la tela
	float pli = 0.92 + 0.08 * sin(lp.x * 38.0 + lp.z * 21.0 + y * 6.0);
	if (y < 0.07) {
		c = vec3(0.32, 0.2, 0.1);
	} else if (y < 1.5) {
		bool cuerpo = abs(lp.x) < 0.3 || y > 0.93;
		if (y < 0.93 && abs(lp.x) < 0.3 && y > largo) {
			c = tunica.rgb * tel * pli;
		} else if (y >= 0.93 && abs(lp.x) < manga) {
			c = tunica.rgb * tel * pli;
		}
		if (y > 0.9 && y < 1.0 && abs(lp.x) < 0.3) {
			c = faja.rgb;
		}
		if (usa_manto > 0.5 && y > 1.28 && abs(lp.x) < 0.34) {
			c = manto.rgb * pli;
		}
	}
	ALBEDO = c;
	EMISSION = c * brillo;
	ROUGHNESS = 0.9;
}
"""
	var m := ShaderMaterial.new()
	m.shader = _ropa
	m.set_shader_parameter("tunica", tunica)
	m.set_shader_parameter("faja", faja)
	m.set_shader_parameter("manto", manto)
	m.set_shader_parameter("usa_manto", 1.0 if manto.a > 0.5 else 0.0)
	m.set_shader_parameter("piel", piel)
	m.set_shader_parameter("manga", manga)
	m.set_shader_parameter("largo", largo)
	m.set_shader_parameter("brillo", brillo)
	if textura != null:
		m.set_shader_parameter("tex", textura)
		m.set_shader_parameter("usa_tex", 1.0)
	return m
