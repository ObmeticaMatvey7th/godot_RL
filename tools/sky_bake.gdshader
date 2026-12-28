shader_type canvas_item;
render_mode blend_disabled, unshaded;
// Равнопромежуточная HDR-панорама неба для каждой локации (0 роща, 1 город, 2 некрополь)
uniform int biome = 0;
float h3(vec3 p){ p=fract(p*0.3183099+vec3(0.1,0.17,0.13)); p*=17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float n3(vec3 x){ vec3 i=floor(x),f=fract(x); f=f*f*(3.0-2.0*f);
	return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z); }
float fb(vec3 p){ float s=0.0,a=0.5; for(int i=0;i<7;i++){ s+=a*n3(p); p=p*2.03+vec3(1.7,9.2,3.1); a*=0.5; } return s; }
void fragment(){
	float th=(1.0-UV.y)*PI, ph=UV.x*TAU-PI;
	vec3 d=vec3(sin(ph)*sin(th),-cos(th),-cos(ph)*sin(th));
	vec3 sun; vec3 zen,hor,gnd,sc,cl,cd; float cov, sunp;
	if(biome==0){ sun=normalize(vec3(-0.55,0.62,-0.45)); zen=vec3(0.16,0.30,0.42); hor=vec3(1.05,0.86,0.50); gnd=vec3(0.18,0.17,0.08); sc=vec3(1.0,0.78,0.42); cl=vec3(1.6,1.32,0.86); cd=vec3(0.34,0.37,0.30); cov=0.46; sunp=60.0; }
	else if(biome==1){ sun=normalize(vec3(0.75,0.30,-0.45)); zen=vec3(0.10,0.075,0.09); hor=vec3(1.35,0.46,0.13); gnd=vec3(0.10,0.05,0.03); sc=vec3(1.0,0.42,0.12); cl=vec3(1.5,0.55,0.20); cd=vec3(0.10,0.065,0.06); cov=0.36; sunp=45.0; }
	else { sun=normalize(vec3(-0.35,0.70,0.45)); zen=vec3(0.018,0.030,0.055); hor=vec3(0.07,0.13,0.17); gnd=vec3(0.01,0.015,0.02); sc=vec3(0.55,0.78,1.0); cl=vec3(0.20,0.30,0.40); cd=vec3(0.018,0.026,0.038); cov=0.40; sunp=8.0; }
	float y=d.y; vec3 c=mix(hor,zen,pow(clamp(y,0.0,1.0),0.55)); float sd=max(dot(d,sun),0.0);
	c+=sc*(pow(sd,6.0)*0.35+pow(sd,40.0)*0.9);
	vec3 disc=sc*sunp*smoothstep(0.9990,0.9996,sd);
	if(biome==2) c+=vec3(0.8,0.9,1.0)*step(0.9975,h3(floor(d*260.0)))*smoothstep(0.1,0.5,y)*0.9;
	if(y>0.0){
		vec3 p=vec3(d.x,0.0,d.z)/(y+0.16)*1.35; vec3 q=p+vec3(fb(p*0.9),0.0,fb(p*0.9+7.0))*1.4;
		float n=fb(q*vec3(1.0,1.0,1.7)), nl=fb((q+sun*0.22)*vec3(1.0,1.0,1.7));
		float m=smoothstep(cov,cov+0.26,n)*smoothstep(0.0,0.16,y); float lit=clamp(0.5+(n-nl)*3.2,0.0,1.0);
		vec3 cc=mix(cd,cl,lit*(0.45+0.75*pow(sd,3.0)))+sc*pow(sd,14.0)*1.6*(1.0-m*0.6);
		c=mix(c,cc,m*0.95); disc*=(1.0-m*0.92);
	}
	c+=disc; c=mix(c,mix(hor*0.75,gnd,smoothstep(0.0,-0.35,y)),smoothstep(0.02,-0.04,y));
	COLOR=vec4(c,1.0);
}
