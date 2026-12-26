shader_type spatial;
render_mode unshaded, cull_disabled;
// A band of country round a star, or a smaller one round a world. UV.x runs along the ring and UV.y across it. UV2.x tells
// what is drawn: 0 the land on the inside, 1 the rim walls, 2 the hull at the back.
uniform float built = 1.;
uniform vec4 tone : source_color = vec4(.6, .8, 1., 1.);
// How far out the land lies, so that a small ring has as many coasts and hills as a large one.
uniform float far = 5.0;
// The size of the world inside, 0 if a star stands there. Round a star the land is lit from straight above. Round a world
// the light comes from afar, and the world throws its shadow over a part of the ring.
uniform float globe = 0.0;
uniform float nights = 7.0;
varying vec3 at;
varying vec3 world;
varying vec3 facing;
varying flat float part;
float h(vec3 p){ p = fract(p * .3183099 + .1); p *= 17.; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 x){
	vec3 i = floor(x), f = fract(x); f = f * f * (3. - 2. * f);
	return mix(mix(mix(h(i), h(i + vec3(1,0,0)), f.x), mix(h(i + vec3(0,1,0)), h(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h(i + vec3(0,0,1)), h(i + vec3(1,0,1)), f.x), mix(h(i + vec3(0,1,1)), h(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p, int k){ float s = 0., a = .5; for (int i = 0; i < k; i++) { s += a * n3(p); p = p * 2.03 + 7.1; a *= .5; } return s; }
float ground(vec3 p){ return fbm(p + 1.3 * vec3(fbm(p + 3., 3), fbm(p + 8., 3), fbm(p + 5., 3)), 7); }
void vertex(){
	at = VERTEX / far; part = UV2.x;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	facing = normalize((MODEL_MATRIX * vec4(NORMAL, 0.)).xyz);
}
void fragment(){
	float edge = built - UV.x;
	if (edge < 0.) discard;
	// The last panels laid are still hot from the welding.
	vec3 fresh = built < .999 ? vec3(1., .55, .2) * exp(-edge * 90.) * 2.2 : vec3(0.);
	vec3 col;
	vec3 l = normalize(-world);
	float open = 1.;
	if (globe > 0.) {
		vec3 to = NODE_POSITION_WORLD - world;
		float along = dot(to, l);
		if (along > 0.) open = smoothstep(globe * .97, globe * 1.06, length(to - l * along));
	}
	if (part < .5) {
		vec3 p = at * 6.4;
		vec3 fwd = normalize(vec3(-at.z, 0., at.x));
		float e = ground(p);
		// How the ground slopes along the ring and across it. The light stands a little to one side, so that hills have form.
		float s = .035;
		float ea = ground(p + fwd * s), eb = ground(p + vec3(0., s, 0.));
		vec2 g = vec2(ea - e, eb - e) / s;
		float shore = .485;
		float wet = fbm(p * 1.1 + 31., 5);
		float cold = smoothstep(.28, .5, abs(UV.y - .5)) * .06;
		vec3 sea = mix(vec3(.008, .05, .13), vec3(.03, .17, .27), smoothstep(shore - .16, shore - .02, e));
		sea = mix(sea, vec3(.1, .42, .44), smoothstep(shore - .03, shore, e));
		vec3 land = mix(vec3(.46, .36, .17), vec3(.27, .32, .1), smoothstep(.36, .46, wet));
		land = mix(land, vec3(.06, .19, .05), smoothstep(.44, .56, wet + .12 * (fbm(p * 5., 3) - .5)));
		land *= .82 + .36 * fbm(p * 11., 3);
		land = mix(vec3(.62, .53, .35), land, smoothstep(shore + .004, shore + .02, e));
		land = mix(land, vec3(.27, .23, .2), smoothstep(shore + .11, shore + .17, e + .03 * length(g)));
		land = mix(land, vec3(.88, .91, .95), smoothstep(shore + .19 - cold, shore + .23 - cold, e));
		float river = smoothstep(.022, .008, abs(fbm(p * 1.7 + 60., 4) - .47)) * smoothstep(shore + .13, shore + .03, e);
		land = mix(land, vec3(.04, .2, .28), river * .8);
		land *= clamp(1. + dot(g, vec2(.3, .22)), .35, 1.7);
		float dry = smoothstep(shore - .003, shore + .003, e);
		col = mix(sea, land, dry);
		// Foothills run up to the walls on both sides.
		float rim = smoothstep(.44, .5, abs(UV.y - .5) + .02 * (fbm(p * 6., 3) - .5));
		col = mix(col, mix(vec3(.24, .22, .2), vec3(.5, .52, .55), smoothstep(.75, 1., rim)) * (.7 + .6 * n3(p * 9.)), rim);
		vec3 drift = vec3(0., TIME * .006, 60.);
		float cl = smoothstep(.5, .74, fbm(p * .9 + 1.4 * vec3(fbm(p * .8 + drift, 4)) + drift, 6));
		float under = smoothstep(.5, .74, fbm((p + fwd * .06) * .9 + 1.4 * vec3(fbm((p + fwd * .06) * .8 + drift, 4)) + drift, 4));
		float day;
		if (globe > 0.) day = smoothstep(-.12, .3, dot(facing, l)) * open;
		else {
			// Great plates nearer the star throw a night over each stretch of land in turn, with a long dawn on both sides.
			float turn = abs(fract(UV.x * nights - TIME * .006) - .5) * 2.;
			day = smoothstep(.16, .5, turn);
		}
		vec3 lit = mix(vec3(1.25, .62, .34), vec3(1.42, 1.38, 1.3), smoothstep(.0, .75, day)) * day;
		// Towns gather on the coasts and along the rivers.
		vec3 cell = p * 13., ci = floor(cell);
		float town = 0.;
		for (int x = 0; x < 2; x++) for (int y = 0; y < 2; y++) for (int z = 0; z < 2; z++) {
			vec3 c = ci + vec3(float(x), float(y), float(z));
			vec3 o = vec3(h(c), h(c + 7.), h(c + 13.)) * .8;
			town += step(.55, h(c + 29.)) * exp(-dot(c + o - cell, c + o - cell) * 13.);
		}
		town *= dry * smoothstep(shore + .16, shore + .01, e) * (.4 + 1.2 * fbm(p * 40., 2)) * (1. - rim);
		col = mix(col * (1. - .45 * under * (1. - cl)), vec3(.86, .89, .93), cl * .88) * max(lit, vec3(.022, .03, .05));
		col += vec3(1., .66, .3) * town * 1.5 * (1. - day) * (1. - cl * .8);
		float slant = 1. - abs(dot(normalize(CAMERA_POSITION_WORLD - world), facing));
		col = mix(col, vec3(.3, .52, .86) * (.06 + day), pow(slant, 2.6) * .6);
	} else {
		// Hull plates, ribs, rows of windows and a lit seam in the colour of its builders.
		vec2 q = vec2(UV.x * (globe > 0. ? 360. : 900.), UV.y * (part < 1.5 ? 4. : 26.));
		vec2 f = abs(fract(q) - .5);
		float px = clamp(fwidth(q.x) * .9, 0., 1.);
		float seam = max(smoothstep(.44, .49, f.x), smoothstep(.44, .49, f.y)) * (1. - px);
		float plate = h(vec3(floor(q), 2.));
		float rib = smoothstep(.36, .4, abs(fract(UV.x * (globe > 0. ? 48. : 96.)) - .5));
		col = mix(vec3(.13, .145, .16), vec3(.2, .215, .23), plate) * (1. - .5 * seam) * (1. + .7 * rib);
		if (part < 1.5) col *= 2.1;
		else {
			vec3 v = normalize(CAMERA_POSITION_WORLD - world);
			col *= .35 + .75 * pow(abs(dot(v, facing)), .8);
			col += vec3(.1, .13, .19) * pow(1. - abs(v.y), 2.) * .3;
		}
		if (globe > 0.) col *= .14 + 1.9 * open * max(0., .25 + .75 * dot(facing, l));
		float win = step(globe > 0. ? .9 : .84, h(vec3(floor(q * vec2(3., 4.)), 9.))) * step(.5, fract(floor(q.y) * .5 + .1)) * step(f.x, .4);
		col += vec3(1., .82, .55) * win * .9 * (1. - px);
		float line = smoothstep(.012, .004, abs(UV.y - .5)) + smoothstep(.01, .004, abs(UV.y - .06)) + smoothstep(.01, .004, abs(UV.y - .94));
		if (part > 1.5) col += tone.rgb * line * (.6 + 1.4 * step(.6, fract(UV.x * 90. - TIME * .25)));
	}
	ALBEDO = col + fresh;
}
