shader_type sky;
// A quiet night behind whoever gives an audience: stars, and a band of haze in the colour of their people.
uniform vec3 tone : source_color = vec3(0.5, 0.7, 1.0);
float hash(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float noise(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void sky() {
	vec3 d = normalize(EYEDIR);
	float haze = noise(d * 3.0) * 0.55 + noise(d * 7.0) * 0.3 + noise(d * 15.0) * 0.15;
	float band = exp(-pow((d.y - 0.1 - d.x * 0.25) * 2.6, 2.0));
	vec3 c = vec3(0.012, 0.018, 0.04) + tone * 0.22 * band * smoothstep(0.3, 0.85, haze);
	vec3 g = d * 190.0;
	float s = hash(floor(g));
	c += step(0.9965, s) * smoothstep(0.55, 0.05, length(fract(g) - 0.5)) * mix(vec3(1.0), tone + 0.3, 0.3);
	COLOR = c;
}
