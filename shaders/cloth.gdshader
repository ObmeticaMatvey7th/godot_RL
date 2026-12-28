shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Плащи, юбки, знамёна, навесы: UV.y 0 — крепление, 1 — свободный край
uniform sampler2D cloth_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cloth_a : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray mat_a : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2DArray mat_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool pbr = false; uniform float layer = 8.0; uniform vec4 lmean = vec4(0.5);
uniform float ragged = 0.18;
uniform float wind = 0.05;
uniform float stripes = 0.0;
uniform vec2 rep = vec2(1.0);
uniform vec3 col2 : source_color = vec3(0.8,0.75,0.6);
global uniform vec4 gfx_a;
global uniform vec3 rim_col;
instance uniform vec4 tint : source_color = vec4(0.4,0.1,0.1,1.0);
instance uniform vec3 swing = vec3(0.0);
instance uniform float flash = 0.0;
instance uniform float dissolve = 0.0;
instance uniform vec4 status : source_color = vec4(0.0);
varying float fold;
void vertex(){
	float k=UV.y*UV.y; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float ph=dot(w.xz,vec2(1.3,0.9));
	float a=sin(TIME*2.3+ph+UV.x*7.0)*0.6+sin(TIME*4.1+UV.x*13.0+UV.y*4.0)*0.4;
	VERTEX += NORMAL*a*wind*k*(1.0+length(swing)*2.0); VERTEX += swing*k; VERTEX.y += length(swing)*k*0.35;
	fold = sin(UV.x*31.0+UV.y*2.0)*0.5+0.5;
}
void fragment(){
	vec2 uv=UV*rep; float nz=texture(noise_tex,UV*vec2(1.7,0.35)).r, n2=texture(noise_tex,UV*2.3).r;
	if(UV.y>1.0-ragged*nz*1.6) discard; if(dissolve>0.0 && n2*0.75+0.2<dissolve) discard;
	vec3 c=tint.rgb; if(stripes>0.0) c=mix(c,col2,step(0.5,fract(UV.x*stripes)));
	c*= (pbr ? clamp(dot(pow(texture(mat_a,vec3(uv*2.0,layer)).rgb,vec3(2.2)),vec3(0.3,0.59,0.11))/max(dot(lmean.rgb,vec3(0.3,0.59,0.11)),0.01),0.2,2.0)*0.52 : 0.45+0.9*texture(cloth_a,uv*1.5).r)*mix(0.55,1.15,fold)*mix(1.0,0.6,UV.y*n2);
	ALBEDO=mix(c,vec3(1.0),flash*0.8); ROUGHNESS=0.95; vec3 nm=pbr ? texture(mat_n,vec3(uv*2.0,layer)).xyz : texture(cloth_n,uv*1.5).xyz; if(pbr) nm.y=1.0-nm.y; NORMAL_MAP=nm; NORMAL_MAP_DEPTH=gfx_a.x*1.2;
	BACKLIGHT=c*0.5*gfx_a.w; if(!FRONT_FACING) NORMAL=-NORMAL;
	float fr=pow(1.0-abs(dot(NORMAL,VIEW)),3.0); EMISSION=rim_col*fr*0.35+status.rgb*status.a*(0.15+fr);
}
