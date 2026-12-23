shader_type spatial;
render_mode cull_back, diffuse_lambert;
// Faceted relief surface (look ported from the completed HEXODUS alpha 0.2.0): one mesh holds land,
// sea floor and river channels. UV.x = height above local water, UV.y = heat, UV2.x = river channel
// (negative inside), UV2.y = lava, CUSTOM0.x = cell id for the state and lens textures.
uniform float season;
uniform float night;
uniform float reveal=0.;
uniform sampler2D vapor : repeat_enable, filter_linear;
uniform sampler2D state : filter_nearest;
uniform sampler2D lens_tex : filter_nearest;
uniform vec4 owners[8];
varying vec3 place;
varying flat int cell;
float hash(vec3 q){q=fract(q*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
vec4 cell_data(sampler2D tex,int id){return texelFetch(tex,ivec2(id%64,id/64),0);}
float texture_field(vec3 p){return sin(p.y*2.1+sin(p.x*1.7))*sin(p.x+p.z*2.2+sin(p.y+p.z));}
void vertex(){
	place=VERTEX;
	cell=int(CUSTOM0.x+.5);
}
void fragment(){
	vec3 col=COLOR.rgb;
	float winter=sign(place.y)*sin(season);
	float heat=UV.y+.11*winter;
	float elevation=length(place)-10.;
	vec3 axes=normalize(place);
	vec3 q=place*1.23;
	vec3 layers=vec3(texture(vapor,q.yz).r,texture(vapor,q.xz).r,texture(vapor,q.xy).r);
	float grain=dot(layers,axes*axes)*2.-1.;
	float height=UV.x+.004*grain;
	float channel=UV2.x+.004*grain;
	vec4 st=cell_data(state,cell);
	vec4 lens=cell_data(lens_tex,cell);
	ROUGHNESS=.9;
	bool wet=height<0. || channel<0.;
	if(wet){
		float wave=texture_field(place*12.+vec3(.53,.16,.2)*TIME);
		float chop=texture_field(place*42.+vec3(.17,.86,.33)*TIME);
		float depth=clamp(-height,0.,.58);
		vec3 sea=mix(vec3(.20,.79,.77),vec3(.037,.39,.58),smoothstep(.01,.16,depth));
		sea=mix(sea,vec3(.031,.086,.263),smoothstep(.13,.54,depth));
		float foam=1.-smoothstep(.003,.018,-height+.006*wave);
		sea=mix(sea,vec3(.83,.99,.92),.82*foam);
		float ripple=sin(elevation*135.+TIME*3.5+wave*1.7);
		vec3 stream=mix(vec3(.041,.47,.61),vec3(.28,.84,.81),.4+wave*.11+ripple*.24);
		col=mix(sea,stream,smoothstep(-.05,0.,height)*step(channel,0.));
		col+=.15*smoothstep(.72,1.,chop*.58+wave*.47)+grain*.024;
		float fresnel=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
		col=mix(col,vec3(.55,.81,.98),.48*fresnel);
		col=mix(col,vec3(.79,.93,.96)+.07*grain,1.-smoothstep(.03,.105,heat+.05*grain));
		ROUGHNESS=.28+.11*wave;
	}else{
		float cliff=smoothstep(.19,.56,elevation+grain*.045);
		col=mix(col,vec3(.47,.415,.379),cliff*.77);
		float bank=(1.-smoothstep(.001,.013,channel))*.55;
		float beach=1.-smoothstep(.021,.045,height+.009*grain);
		col=mix(col,vec3(.88,.718,.432),max(bank,beach)*.88);
		col=mix(col,vec3(.86,.5,.16),.29*max(0.,cos(season))*smoothstep(.15,.46,abs(place.y)*.1));
		float snow=1.-smoothstep(.017,.11,heat-.94*max(0.,elevation-.14)+.06*grain);
		col=mix(col,vec3(.735,.818,.91),snow);
		col*=.86+.071*grain;
		float lava=smoothstep(.33,.48,UV2.y+grain*.12);
		col=mix(col,vec3(.16,.096,.071),smoothstep(.11,.24,UV2.y));
		EMISSION=vec3(1.,.19+.11*sin(TIME*3.+grain*5.),.016)*lava;
	}
	// Map lenses, territory tint, unexplored greying and night lights from the cell state.
	col=mix(col,lens.rgb,lens.a*.62);
	int own=int(st.b*255.+.5);
	if(own>0 && !wet)col=mix(col,owners[min(own-1,7)].rgb,.07);
	if(reveal<.5 && st.g<.5){
		float grey=dot(col,vec3(.3,.59,.11));
		col=mix(col,vec3(grey)*.86+vec3(.03,.04,.06),.45);
	}
	ALBEDO=col;
	float wired=own>0?owners[min(own-1,7)].a:0.;
	// Lit streets: small round lamps with soft edges over a warm pool of light. Lamps finer than a couple of
	// pixels melt into the pool, so nothing sparkles from afar.
	float town=wet?0.:st.a*night;
	if(town>.001){
		vec3 g=place*(17.+wired*7.);
		vec3 id=floor(g);
		float pick=hash(id+7.);
		vec3 at=.3+.4*vec3(hash(id+13.),hash(id+29.),hash(id+41.));
		float d=length(fract(g)-at);
		float px=max(length(dFdx(g)),length(dFdy(g)));
		float lamp=smoothstep(.26,.04,d)*step(1.-st.a*.42-wired*.1,pick)*(1.-smoothstep(.1,.3,px));
		lamp*=.85+.15*sin(TIME*(.8+pick)+pick*40.)*(1.-wired);
		float pool=.075+.05*(grain*.5+.5);
		EMISSION+=mix(vec3(1.,.6,.26),vec3(1.,.86,.62),wired)*town*(pool+lamp*(.8+wired*.4));
	}
}
