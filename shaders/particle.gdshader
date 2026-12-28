shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
// Мягкая частица: форма 0 — дымка, 1 — искра/капля, 2 — лист/щепка
uniform int shape = 0; uniform float glow = 1.0; uniform float soft = 0.4;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
varying float rnd;
void vertex(){
	rnd=fract(INSTANCE_CUSTOM.y*7.31+float(INSTANCE_ID)*0.137); mat4 m=mat4(normalize(INV_VIEW_MATRIX[0]),normalize(INV_VIEW_MATRIX[1]),normalize(INV_VIEW_MATRIX[2]),MODEL_MATRIX[3]); float a=INSTANCE_CUSTOM.x+rnd*6.28;
	m=m*mat4(vec4(cos(a),-sin(a),0,0),vec4(sin(a),cos(a),0,0),vec4(0,0,1,0),vec4(0,0,0,1)); m=m*mat4(vec4(length(MODEL_MATRIX[0].xyz),0,0,0),vec4(0,length(MODEL_MATRIX[1].xyz),0,0),vec4(0,0,1,0),vec4(0,0,0,1)); MODELVIEW_MATRIX=VIEW_MATRIX*m;
}
void fragment(){
	vec2 p=UV*2.0-1.0; float r=length(p); float a;
	if(shape==0){ float n=texture(noise_tex,UV*0.45+rnd*5.0+vec2(TIME*0.02)).r; a=smoothstep(1.0,0.1,r)*smoothstep(0.25,0.75,n+0.25*(1.0-r)); }
	else if(shape==1) a=smoothstep(1.0,0.0,r)*smoothstep(1.0,0.0,r)*1.6;
	else a=step(abs(p.x)*1.9+abs(p.y),0.95);
	float dz=textureLod(depth_tex,SCREEN_UV,0.0).r; vec4 vp=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.0-1.0,dz,1.0); a*=smoothstep(0.0,soft,-(vp.z/vp.w)+VERTEX.z);
	ALBEDO=COLOR.rgb*glow; ALPHA=clamp(a*COLOR.a,0.0,1.0);
}
