shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Трава: ветер, раздвигается под персонажами, срезается по карте мира (R = срез, G = кровь, B = гарь/лёд)
uniform sampler2D world_mask : filter_linear, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float world_size = 200.0;
uniform vec3 root_col : source_color = vec3(0.05,0.09,0.02);
uniform vec3 mid_col : source_color = vec3(0.20,0.32,0.06);
uniform vec3 tip_col : source_color = vec3(0.55,0.62,0.18);
uniform vec3 dry_col : source_color = vec3(0.68,0.52,0.18);
uniform float dry = 0.35;
uniform vec4 pushers[16];
global uniform vec4 gfx_a;
varying float hh; varying float tone; varying float dr; varying float bl;
void vertex(){
	vec3 o=(MODEL_MATRIX*vec4(UV2.x,0.0,UV2.y,1.0)).xyz; vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; float t=UV.y;
	vec4 m=textureLod(world_mask,o.xz/world_size+0.5,0.0); float cut=smoothstep(0.25,0.7,m.r); bl=m.g;
	float big=textureLod(noise_tex,o.xz*0.021,0.0).r; float g=textureLod(noise_tex,o.xz*0.022+vec2(TIME*0.05,TIME*0.022),0.0).r; float g2=textureLod(noise_tex,o.xz*0.09+vec2(TIME*0.11,TIME*0.03),0.0).r;
	float hs=mix(1.0,0.16,cut)*mix(0.75,1.25,big); float base_y=o.y; w.y=base_y+(w.y-base_y)*hs; w.xz=o.xz+(w.xz-o.xz)*mix(1.0,0.6,cut);
	float h=max(w.y-base_y,0.0); vec2 d=vec2(0.85,0.52)*((g-0.42)*1.5+(g2-0.5)*0.5)*t*t*0.75;
	for(int i=0;i<16;i++){ if(pushers[i].w<=0.0) continue; vec2 pd=o.xz-pushers[i].xz; float l=length(pd); float k=smoothstep(pushers[i].w,pushers[i].w*0.2,l); d+=pd/max(l,0.03)*k*0.55*t; h*=1.0-k*0.65; }
	d*=mix(1.0,0.1,cut); w.xz+=d; w.y=base_y+h-dot(d,d)*0.35;
	VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.0)).xyz; hh=t*mix(1.0,0.45,cut); tone=COLOR.r; dr=smoothstep(0.5,0.72,big+tone*0.18-0.1)*dry;
	NORMAL=normalize(mix(NORMAL,vec3(d.x,1.0,d.y),0.7));
}
void fragment(){
	vec3 c=mix(root_col,mid_col,smoothstep(0.0,0.55,hh)); c=mix(c,tip_col,smoothstep(0.5,1.0,hh)*(0.45+0.55*tone)); c=mix(c,dry_col*(0.35+0.75*hh),dr*smoothstep(0.15,0.8,hh)); c*=0.75+0.5*tone;
	c=mix(c,vec3(0.22,0.012,0.01),smoothstep(0.35,0.8,bl)*0.85);
	ALBEDO=c; ROUGHNESS=mix(0.85,0.5,gfx_a.y*smoothstep(0.3,1.0,hh)); SPECULAR=0.35; if(!FRONT_FACING) NORMAL=-NORMAL; NORMAL=normalize(mix(NORMAL,(VIEW_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz,0.55));
	BACKLIGHT=c*vec3(1.2,1.1,0.4)*gfx_a.w; AO=mix(1.0,mix(0.25,1.0,hh),gfx_a.z); AO_LIGHT_AFFECT=0.6;
}
