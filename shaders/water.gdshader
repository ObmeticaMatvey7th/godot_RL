shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, depth_draw_always;
// Вода и лужи: планарное отражение из зеркальной камеры
uniform sampler2D planar_tex : filter_linear_mipmap, repeat_disable, source_color;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 deep : source_color=vec3(0.02,0.07,0.07); uniform vec3 shallow : source_color=vec3(0.10,0.20,0.15); uniform float murk=1.1; uniform float ripple=0.035;
uniform vec4 rings[8]; // xz, время, сила
global uniform float planar_on;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
float hf(vec2 p){ return texture(noise_tex,p*0.09+vec2(TIME*0.012,TIME*0.008)).r+0.5*texture(noise_tex,p*0.23-vec2(TIME*0.02,-TIME*0.013)).r; }
void fragment(){
	float e=0.12; vec2 g=vec2(hf(wp.xz+vec2(e,0.0))-hf(wp.xz-vec2(e,0.0)),hf(wp.xz+vec2(0.0,e))-hf(wp.xz-vec2(0.0,e)))*0.6;
	for(int i=0;i<8;i++){ if(rings[i].w<=0.0) continue; vec2 d=wp.xz-rings[i].xy; float l=length(d); float a=TIME-rings[i].z; if(a<0.0||a>2.2) continue; float R=a*2.2; g+=d/max(l,0.05)*sin((l-R)*14.0)*exp(-abs(l-R)*3.5)*(1.0-a/2.2)*rings[i].w; }
	vec3 nw=normalize(vec3(-g.x,1.0,-g.y)); NORMAL=normalize((VIEW_MATRIX*vec4(nw,0.0)).xyz);
	float dz=textureLod(depth_tex,SCREEN_UV,0.0).r; vec4 vp=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,dz,1.0); float th=max(-(vp.z/vp.w)+VERTEX.z,0.0);
	float dep=1.0-exp(-th*murk); float shore=smoothstep(0.0,0.22,th);
	float fr=mix(0.30,1.0,pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.2));
	vec2 ruv=vec2(SCREEN_UV.x,1.0-SCREEN_UV.y)+g*ripple*1.8*vec2(1.0,-1.0); vec3 refl=textureLod(planar_tex,clamp(ruv,0.002,0.998),0.0).rgb;
	ALBEDO=mix(shallow,deep,dep)*(1.0-fr*0.6*planar_on); ROUGHNESS=0.12; SPECULAR=0.18; METALLIC=0.0;
	EMISSION=refl/(1.0+max(max(refl.r,refl.g),refl.b)*0.35)*fr*1.15*planar_on; ALPHA=clamp(max(dep*0.92,fr*0.8),0.25,1.0)*shore;
	float foam=smoothstep(0.16,0.03,th+0.06*hf(wp.xz*4.0))*0.18; ALBEDO+=foam;
}
