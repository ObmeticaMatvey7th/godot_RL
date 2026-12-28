shader_type canvas_item;
// Виньетка, боль, зерно — поверх кадра
uniform float hurt=0.0; uniform float low=0.0; uniform float vig=0.55; uniform vec3 vcol : source_color=vec3(0.02,0.02,0.03); uniform float fade=0.0;
void fragment(){
	vec2 p=(UV-0.5)*vec2(1.0,0.86); float r=dot(p,p)*2.6; float v=smoothstep(0.25,1.25,r)*vig; float h=smoothstep(0.12,0.9,r)*(hurt*0.8+low*(0.35+0.15*sin(TIME*5.0)));
	float g=fract(sin(dot(floor(FRAGCOORD.xy)+fract(TIME)*91.7,vec2(12.9898,78.233)))*43758.5453); vec3 c=mix(vcol,vec3(0.35,0.0,0.0),clamp(h/(v+h+0.001),0.0,1.0)); float a=clamp(v+h+(g-0.5)*0.022,0.0,1.0);
	COLOR=vec4(mix(c,vec3(0.0),fade),mix(a,1.0,fade));
}
