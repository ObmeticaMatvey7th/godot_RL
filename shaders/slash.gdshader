shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
// Дуга удара: UV.x вдоль дуги, UV.y от внутреннего к внешнему краю
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
instance uniform vec4 col : source_color = vec4(1.0);
instance uniform float prog = 0.0;
instance uniform float heavy = 0.0;
void fragment(){
	float head=prog*1.5; float x=UV.x; float tail=smoothstep(head-0.75,head-0.02,x)*step(x,head); float fade=1.0-smoothstep(0.55,1.0,prog);
	float n=texture(noise_tex,vec2(x*1.3-prog*0.6,UV.y*0.55)).r; float s=texture(noise_tex,vec2(x*0.35,UV.y*3.2)).r;
	float edge=smoothstep(0.0,0.75,UV.y)*smoothstep(1.0,0.965,UV.y); float rim=smoothstep(0.80,0.95,UV.y)*smoothstep(1.0,0.97,UV.y);
	float a=tail*fade*(edge*smoothstep(0.32,0.68,n*0.6+s*0.5)*0.8+rim*1.5); vec3 c=mix(col.rgb,vec3(1.0),rim*0.7+0.15);
	ALBEDO=c*(1.5+heavy*1.4); ALPHA=clamp(a*col.a,0.0,1.0);
}
