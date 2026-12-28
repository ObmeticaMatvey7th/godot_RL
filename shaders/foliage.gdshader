shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec3 tint : source_color = vec3(1.0);
uniform float wind = 0.10;
uniform bool fade_near = true;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
global uniform vec3 player_pos;
global uniform vec4 gfx_a;
varying vec3 wp; varying float tn;
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; vec3 o=MODEL_MATRIX[3].xyz; float t=TIME;
	float g=textureLod(noise_tex, wp.xz*0.025+vec2(t*0.045,t*0.02),0.0).r; float s=UV.y;
	vec3 d=vec3(0.8,0.0,0.45)*(g-0.35)*wind*3.2*s + vec3(sin(t*3.1+wp.x*3.0+wp.y*2.0),sin(t*2.7+wp.z*4.0)*0.5,cos(t*2.9+wp.z*3.0))*0.022*s*(0.6+g);
	vec2 pd=wp.xz-player_pos.xz; float pl=length(pd); float push=smoothstep(1.0,0.2,pl)*step(o.y+0.0,player_pos.y+2.2)*smoothstep(3.0,0.5,VERTEX.y); d.xz+=pd/max(pl,0.05)*push*0.45*smoothstep(0.0,0.6,VERTEX.y); d.y-=push*0.2*VERTEX.y;
	VERTEX+=(inverse(MODEL_MATRIX)*vec4(d,0.0)).xyz; tn=fract(sin(dot(o.xz,vec2(12.9,78.2)))*43758.5);
}
void fragment(){
	if(fade_near){ vec3 cam=CAMERA_POSITION_WORLD; vec3 pp=player_pos+vec3(0.0,0.9,0.0); vec3 ab=pp-cam; float L=length(ab); vec3 d=ab/L; float t=dot(wp-cam,d); if(t<L-1.1&&wp.y>player_pos.y+1.6){ float r=length(wp-cam-d*t); float k=smoothstep(1.6,3.6,r); float b=fract(52.98*fract(dot(floor(FRAGCOORD.xy),vec2(0.0671,0.00583)))); if(k<b+0.02) discard; } }
	vec3 c=pow(COLOR.rgb,vec3(1.5))*tint*mix(0.8,1.2,tn); c*=mix(0.25,1.0,COLOR.a); c*=1.0-0.25*smoothstep(0.12,0.0,abs(UV2.x))*(1.0-UV.x);
	ALBEDO=c; ROUGHNESS=mix(0.8,0.55,gfx_a.y); SPECULAR=0.3; if(!FRONT_FACING) NORMAL=-NORMAL;
	NORMAL=normalize(mix(NORMAL,(VIEW_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz,0.25));
	BACKLIGHT=c*vec3(1.1,1.0,0.5)*1.3*gfx_a.w; SSS_STRENGTH=0.25*gfx_a.w; AO=mix(1.0,COLOR.a,gfx_a.z); AO_LIGHT_AFFECT=0.4;
}
