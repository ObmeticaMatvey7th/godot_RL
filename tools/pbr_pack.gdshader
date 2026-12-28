shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Упаковка карт Poly Haven: 0 — цвет+высота, 1 — нормали (OpenGL -> ось V игры), 2 — AO/шероховатость/металл
uniform sampler2D src : filter_linear; uniform sampler2D hgt : filter_linear;
uniform int mode = 0; uniform float gain = 1.0; uniform vec2 hr = vec2(0.0, 1.0);
void fragment(){
	vec4 c = textureLod(src, UV, 0.0);
	if(mode==0){ vec3 l = pow(c.rgb, vec3(2.2))*gain; l = l/(1.0+max(l-0.7,0.0)); COLOR = vec4(pow(l, vec3(1.0/2.2)), clamp((textureLod(hgt,UV,0.0).r-hr.x)/max(hr.y-hr.x,0.01),0.02,1.0)); }
	else if(mode==1) COLOR = vec4(c.r, 1.0-c.g, c.b, 1.0);
	else COLOR = vec4(c.rgb, 1.0);
}
