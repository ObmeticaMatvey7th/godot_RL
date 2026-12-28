shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
// Набор эффектов: 0 ударная волна, 1 зона угрозы, 2 пламя (билборд), 3 сфера, 4 столб света, 5 руна, 6 туманная стена
uniform int mode = 0;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
instance uniform vec4 col : source_color = vec4(1.0,0.5,0.2,1.0);
instance uniform float prog = 0.0;
instance uniform float ang = 6.3;
instance uniform float seed = 0.0;
varying vec3 vn;
void vertex(){
	if(mode==2){ vec3 s=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),1.0); vec3 r=INV_VIEW_MATRIX[0].xyz; vec3 u=normalize(vec3(0.0,1.0,0.0)+INV_VIEW_MATRIX[1].xyz*0.35); vec3 w=MODEL_MATRIX[3].xyz+r*VERTEX.x*s.x+u*VERTEX.y*s.y; POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(w,1.0); }
	if(mode==0||mode==1||mode==5){ vec3 v=(MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz; POSITION=PROJECTION_MATRIX*vec4(v*(1.0-0.75/length(v)),1.0); }
	vn=NORMAL;
}
void fragment(){
	vec2 p=UV*2.0-1.0; float r=length(p); float a=0.0; vec3 c=col.rgb; float an=atan(p.x,p.y);
	if(mode==0){ float n=texture(noise_tex,vec2(an*0.6,r*0.7-prog)).r; float R=sqrt(prog); a=smoothstep(R-0.32,R,r)*smoothstep(R+0.03,R-0.02,r)*(1.0-prog)*(0.5+n*1.4); c=mix(c,vec3(1.0),a*0.35); a*=1.6; }
	else if(mode==1){ float in_a=step(abs(atan(p.x,-p.y)),ang*0.5); float edge=smoothstep(0.94,0.975,r)*smoothstep(1.0,0.985,r); float fill=smoothstep(prog,prog-0.06,r)*0.30; float n=texture(noise_tex,p*0.6+vec2(0.0,TIME*0.1)).r; a=step(r,1.0)*in_a*(fill*(0.6+n)+0.10+edge*0.95); }
	else if(mode==2){ vec2 q=vec2(p.x,1.0-UV.y); float n=texture(noise_tex,vec2(q.x*0.35+seed,q.y*0.45-TIME*0.75)).r, n2=texture(noise_tex,vec2(q.x*0.8-seed,q.y*0.9-TIME*1.35)).r; float w=(1.0-q.y)*0.75*smoothstep(0.0,0.18,q.y+0.05); float f=smoothstep(w,w*0.15,abs(q.x+(n-0.5)*0.7*q.y)); f*=smoothstep(q.y*1.15-0.25,q.y*1.15+0.2,n*0.7+n2*0.5); c=mix(col.rgb,mix(vec3(1.0,0.85,0.45),col.rgb,0.35),f*(1.0-q.y)); a=f*1.3; }
	else if(mode==3){ float f=1.0-abs(dot(NORMAL,VIEW)); float n=texture(noise_tex,UV*vec2(2.0,1.0)+vec2(TIME*0.4,-TIME*0.2)).r; a=0.25+pow(f,1.6)*0.9+smoothstep(0.55,0.75,n)*0.6; c=mix(c,vec3(1.0),pow(1.0-f,3.0)*0.6); a*=1.0-prog; }
	else if(mode==4){ float n=texture(noise_tex,vec2(UV.x*2.0+seed,UV.y*0.25+TIME*0.05)).r; a=pow(UV.y,1.6)*(0.25+n*0.9)*0.5*(1.0-prog); }
	else if(mode==5){ float ring=smoothstep(0.02,0.0,abs(r-0.95))+smoothstep(0.012,0.0,abs(r-0.74))+smoothstep(0.012,0.0,abs(r-0.42)); float t=an+TIME*0.25; float gl=step(0.72,fract(t*3.8197))*step(0.78,r)*step(r,0.91)*step(0.35,texture(noise_tex,vec2(floor(t*3.8197)*0.13,r*2.0)).r); vec2 q=mat2(vec2(cos(TIME*-0.2),sin(TIME*-0.2)),vec2(-sin(TIME*-0.2),cos(TIME*-0.2)))*p; float sq=smoothstep(0.015,0.0,abs(max(abs(q.x),abs(q.y))-0.52)); vec2 q2=mat2(vec2(0.7071,0.7071),vec2(-0.7071,0.7071))*q; sq+=smoothstep(0.015,0.0,abs(max(abs(q2.x),abs(q2.y))-0.52)); a=(ring+gl+sq*step(r,0.74))*step(r,1.0)*(1.0-prog)*0.8; }
	else { float n=texture(noise_tex,vec2(UV.x*1.2+TIME*0.03,UV.y*0.6-TIME*0.06)).r, n2=texture(noise_tex,vec2(UV.x*2.4-TIME*0.05,UV.y*1.3-TIME*0.1)).r; a=smoothstep(0.35,0.8,n*0.6+n2*0.5)*(0.25+0.75*UV.y)*(1.0-prog)*0.8; }
	if(mode!=2 && mode!=1 && mode!=5){ float dz=textureLod(depth_tex,SCREEN_UV,0.0).r; vec4 vp=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,dz,1.0); a*=smoothstep(0.0,0.35,-(vp.z/vp.w)+VERTEX.z+0.05); }
	ALBEDO=c*2.2; ALPHA=clamp(a*col.a,0.0,1.0);
}
