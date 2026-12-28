shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Земля: COLOR.r = тропа/мостовая, g = скала на склоне, b = влажность, a = AO
uniform sampler2D g_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D g_n : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D g_r : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D p_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D p_n : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D p_r : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D c_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D c_n : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D c_r : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D world_mask : filter_linear, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float world_size=200.0; uniform vec3 scales=vec3(0.22,0.20,0.16);
uniform vec3 tint_g : source_color=vec3(1.0); uniform vec3 tint_p : source_color=vec3(1.0); uniform vec3 tint_c : source_color=vec3(1.0);
uniform float base_wet=0.0; uniform vec3 blood_col : source_color=vec3(0.20,0.008,0.008); uniform float old_blood=0.0;
uniform vec3 b_col : source_color=vec3(0.03,0.025,0.02);
global uniform vec4 gfx_a; global uniform vec4 gfx_b;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	vec2 u=wp.xz; float n1=mix(0.5,texture(noise_tex,u*0.018).r,gfx_b.x), n2=mix(0.5,texture(noise_tex,u*0.09).r,gfx_b.x), n3=texture(noise_tex,u*0.37).r;
	vec2 wv=(vec2(n2,n1)-0.5)*0.6;
	vec4 ga=texture(g_a,u*scales.x+wv*0.2), pa=texture(p_a,u*scales.y+wv*0.1), ca=texture(c_a,u*scales.z);
	float wp1=COLOR.r+(pa.a-ga.a)*0.35+(n3-0.5)*0.35; float k=smoothstep(0.38,0.62,wp1); float kc=smoothstep(0.35,0.65,COLOR.g+(ca.a-0.5)*0.4);
	vec3 c=mix(ga.rgb*tint_g,pa.rgb*tint_p,k); c=mix(c,ca.rgb*tint_c,kc);
	vec3 r=mix(texture(g_r,u*scales.x+wv*0.2).rgb,texture(p_r,u*scales.y+wv*0.1).rgb,k); r=mix(r,texture(c_r,u*scales.z).rgb,kc);
	vec3 nm=mix(texture(g_n,u*scales.x+wv*0.2).xyz,texture(p_n,u*scales.y+wv*0.1).xyz,k); nm=mix(nm,texture(c_n,u*scales.z).xyz,kc);
	float h=mix(ga.a,pa.a,k);
	c*=mix(0.55,1.4,n1)*mix(0.8,1.2,n2);
	vec4 m=texture(world_mask,u/world_size+0.5);
	float ob=old_blood*smoothstep(0.60,0.70,n1*0.55+n2*0.5+(0.5-h)*0.18);
	float bl=max(smoothstep(0.30,0.55,m.g+(n3-0.5)*0.35+(0.5-h)*0.35*step(0.02,m.g)),ob);
	float burn=smoothstep(0.25,0.75,m.b+(n3-0.5)*0.4*step(0.02,m.b)); c=mix(c,b_col,burn*0.85);
	c=mix(c,blood_col*(0.5+0.6*h),bl*0.92);
	float wet=clamp(COLOR.b*1.3+base_wet*smoothstep(0.45,0.7,n1+(0.5-h)*0.5),0.0,1.0); c*=mix(1.0,0.5,wet);
	float ro=mix(0.85,r.g,gfx_a.y); ro=mix(ro,0.2,max(wet*0.85,bl*0.65)*gfx_a.y);
	ALBEDO=c*mix(0.6,1.0,COLOR.a); ROUGHNESS=ro; SPECULAR=mix(0.35,0.6,max(wet,bl));
	vec3 t=nm*2.0-1.0; t.xy*=mix(1.3,0.3,max(wet*0.8,bl*0.8))*gfx_a.x; vec3 nw=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz); nw=normalize(vec3(nw.x+t.x,nw.y,nw.z+t.y)); NORMAL=normalize((VIEW_MATRIX*vec4(nw,0.0)).xyz);
	AO=mix(1.0,r.r*COLOR.a,gfx_a.z); AO_LIGHT_AFFECT=0.3;
}
