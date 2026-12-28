shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Слои материалов персонажей: 0 — цвет+высота, 1 — нормали, 2 — AO/шероховатость/металл. derive: рельеф и блеск из яркости цвета
uniform sampler2D col : filter_linear_mipmap, repeat_enable; uniform sampler2D nrm : filter_linear, repeat_enable; uniform sampler2D hgt : filter_linear, repeat_enable;
uniform sampler2D ao_t : filter_linear, repeat_enable; uniform sampler2D ro_t : filter_linear, repeat_enable; uniform sampler2D me_t : filter_linear, repeat_enable;
uniform int mode = 0; uniform bool derive = false; uniform bool arm = false; uniform bool has_ao = false; uniform bool has_me = false; uniform vec2 hr = vec2(0.0,1.0); uniform vec2 dro = vec2(0.7,-0.2);
float lum(vec2 u, float l){ return dot(textureLod(col,u,l).rgb, vec3(0.3,0.59,0.11)); }
float hh(vec2 u){ return lum(u,1.0)*0.55+lum(u,2.5)*0.45; }
void fragment(){
	if(mode==0){ float h = derive ? lum(UV,0.5) : textureLod(hgt,UV,0.0).r; COLOR=vec4(textureLod(col,UV,0.0).rgb, clamp((h-hr.x)/max(hr.y-hr.x,0.01),0.02,1.0)); }
	else if(mode==1){ vec3 n; if(derive){ float e=1.5/1024.0; n=normalize(vec3(hh(UV-vec2(e,0.0))-hh(UV+vec2(e,0.0)), hh(UV-vec2(0.0,e))-hh(UV+vec2(0.0,e)), 0.16))*0.5+0.5; } else { n=textureLod(nrm,UV,0.0).rgb; n.g=1.0-n.g; } COLOR=vec4(n,1.0); }
	else { float a=1.0, r, m=0.0; if(derive){ a=clamp(1.0+(lum(UV,0.5)-lum(UV,4.0))*2.2,0.35,1.0); r=clamp(dro.x+dro.y*(lum(UV,0.5)-hr.x)/max(hr.y-hr.x,0.01),0.05,1.0); } else if(arm){ vec3 q=textureLod(ro_t,UV,0.0).rgb; a=q.r; r=q.g; m=q.b; } else { r=textureLod(ro_t,UV,0.0).r; if(has_ao) a=textureLod(ao_t,UV,0.0).r; if(has_me) m=textureLod(me_t,UV,0.0).r; } COLOR=vec4(a,r,m,1.0); }
}
