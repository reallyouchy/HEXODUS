shader_type spatial;
render_mode diffuse_burley;
void fragment(){
 vec3 col=COLOR.rgb;
 float x=abs(UV.x),y=UV.y-1.62;
 float grain=fract(sin(dot(floor(UV*730.),vec2(27.31,61.73)))*4432.);
 vec3 bone=vec3(.98,.88,.68)*(.86+.14*grain);
 vec3 soot=vec3(.024,.012,.026);
 if(UV2.x>.024 && y>-.089 && y<.212 && x<.157 && col.r>col.g*1.34 && col.g<.38){
  float a=y+.0015*(grain-.5);
  vec3 paint=bone;
  float socket=length(vec2((x-.062)/.058,(a-.103-.33*(x-.062))/.046));
  paint=mix(soot,bone,smoothstep(.94,1.08,socket));
  if(a>.024 && a<.084 && x<.026-(a-.024)*.36 && a>.024+max(.0,.012-x))paint=soot;
  if(a<.052 && a>-.065 && x>.051+.48*abs(a-.006) && a<.64*x-.022)paint=soot;
  if(x<.084 && abs(a-.07*x)<.023+.08*x){
   float line=abs(a-.07*x);
   paint=(line<.003 || abs(fract(x*53.)-.5)<.082 || line>.021-.05*x)?soot:bone;
  }
  if(x>.068 && abs(a+.31*x-.083)<.005)paint=vec3(.78,.025,.009);
  if(x>.099 && a>.04 && a<.17 && fract((x-a*.3)*100.)<.28)paint=soot;
  col=mix(col,paint,smoothstep(.024,.065,UV2.x)*smoothstep(-.089,-.066,y));
 }
 if(y>.079 && y<.137 && x>.027 && x<.09 && UV2.x>.124 && col.r<.16 && col.g<.15){
  float iris=length(vec2(x-.054,y-.109));
  EMISSION=vec3(1.,.24,.015)*smoothstep(.004,.008,iris)*(1.-smoothstep(.011,.015,iris))*1.5;
 }
 ALBEDO=col;
 ROUGHNESS=.77;
}
