shader_type spatial;
render_mode unshaded, cull_disabled;
// A band of country round a star. UV.x runs along the ring and UV.y across it. UV2.x tells what is drawn: 0 the land on
// the inside, 1 the rim walls, 2 the hull at the back. The star stands in the middle, so the land is lit from straight above.
uniform float built = 1.;
uniform vec4 tone : source_color = vec4(.6, .8, 1., 1.);
varying vec3 at;
varying vec3 world;
varying flat float part;
float h(vec3 p){ p = fract(p * .3183099 + .1); p *= 17.; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x){
	vec3 i = floor(x), f = fract(x); f = f * f * (3. - 2. * f);
	return mix(mix(mix(h(i), h(i + vec3(1,0,0)), f.x), mix(h(i + vec3(0,1,0)), h(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h(i + vec3(0,0,1)), h(i + vec3(1,0,1)), f.x), mix(h(i + vec3(0,1,1)), h(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p, int k){ float s = 0., a = .5; for (int i = 0; i < k; i++) { s += a * n3(p); p = p * 2.03 + 7.1; a *= .5; } return s; }
void vertex(){ at = VERTEX; part = UV2.x; world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment(){
	float edge = built - UV.x;
	if (edge < 0.) discard;
	// The last panels laid are still hot from the welding.
	vec3 fresh = built < .999 ? vec3(1., .55, .2) * exp(-edge * 90.) * 2.2 : vec3(0.);
	vec3 col;
	if (part < .5) {
		vec3 p = at * 1.35;
		float e = fbm(p + 1.6 * vec3(fbm(p + 3., 3), fbm(p + 8., 3), fbm(p + 5., 3)), 6);
		float e2 = fbm(p + .06 + 1.6 * vec3(fbm(p + 3., 3), fbm(p + 8., 3), fbm(p + 5., 3)), 4);
		float shore = .5;
		float wet = fbm(p * 1.4 + 31., 4);
		vec3 sea = mix(vec3(.012, .06, .13), vec3(.05, .26, .32), smoothstep(shore - .16, shore, e));
		vec3 land = mix(vec3(.36, .3, .13), vec3(.08, .22, .05), smoothstep(.36, .56, wet));
		land = mix(vec3(.5, .42, .26), land, smoothstep(shore, shore + .035, e));
		land = mix(land, vec3(.25, .21, .18), smoothstep(shore + .12, shore + .2, e));
		land = mix(land, vec3(.85, .88, .92), smoothstep(shore + .2, shore + .27, e));
		land *= 1. + clamp((e - e2) * 5., -.4, .4);
		col = mix(sea, land, smoothstep(shore - .004, shore + .004, e));
		float dry = smoothstep(shore, shore + .02, e);
		// Hills run up to the foot of the walls on both sides.
		float rim = smoothstep(.43, .5, abs(UV.y - .5));
		col = mix(col, vec3(.3, .28, .27) * (.7 + .6 * n3(at * 22.)), rim);
		float cl = smoothstep(.52, .78, fbm(at * vec3(1.9, 2.6, 1.9) + vec3(0., TIME * .012, 60.), 5));
		// Great plates nearer the star throw a band of night over each stretch of land in turn.
		float turn = abs(fract(UV.x * 20. - TIME * .012) - .5) * 2.;
		float day = smoothstep(.2, .36, turn);
		float town = step(.9, h(floor(at * 26.) + 4.)) * dry * smoothstep(.34, .5, wet) * (1. - rim);
		float roads = dry * smoothstep(.035, .0, abs(n3(at * 5.) - .5)) * .35;
		col = mix(col, vec3(.8, .84, .88), cl * .85) * mix(.04, 1.5, day);
		col += (vec3(1., .72, .36) * town * 1.3 + vec3(1., .6, .28) * roads * .35) * (1. - day) * (1. - cl * .7);
		float slant = 1. - abs(dot(normalize(CAMERA_POSITION_WORLD - world), normalize(vec3(world.x - NODE_POSITION_WORLD.x, 0., world.z - NODE_POSITION_WORLD.z))));
		col = mix(col, vec3(.26, .46, .75) * mix(.1, 1., day), pow(slant, 3.) * .55);
	} else {
		// Hull plates, ribs, rows of windows and a lit seam in the colour of its builders.
		vec2 q = vec2(UV.x * 1440., UV.y * (part < 1.5 ? 6. : 34.));
		vec2 f = abs(fract(q) - .5);
		float px = clamp(fwidth(q.x) * .9, 0., 1.);
		float seam = max(smoothstep(.44, .49, f.x), smoothstep(.44, .49, f.y)) * (1. - px);
		float plate = h(vec3(floor(q), 2.));
		float rib = smoothstep(.36, .4, abs(fract(UV.x * 120.) - .5));
		col = mix(vec3(.13, .145, .16), vec3(.2, .215, .23), plate) * (1. - .5 * seam) * (1. + .7 * rib);
		if (part < 1.5) col *= 2.1;
		else {
			vec3 v = normalize(CAMERA_POSITION_WORLD - world);
			col *= .35 + .75 * pow(abs(dot(v, normalize(vec3(at.x, 0., at.z)))), .8);
			col += vec3(.1, .13, .19) * pow(1. - abs(v.y), 2.) * .3;
		}
		float win = step(.82, h(vec3(floor(q * vec2(3., 4.)), 9.))) * step(.5, fract(floor(q.y) * .5 + .1)) * step(f.x, .4);
		col += vec3(1., .82, .55) * win * .9 * (1. - px);
		float line = smoothstep(.012, .004, abs(UV.y - .5)) + smoothstep(.01, .004, abs(UV.y - .06)) + smoothstep(.01, .004, abs(UV.y - .94));
		if (part > 1.5) col += tone.rgb * line * (.6 + 1.4 * step(.6, fract(UV.x * 90. - TIME * .25)));
	}
	ALBEDO = col + fresh;
}
