shader_type canvas_item;
render_mode blend_disabled, unshaded;
// Процедурные бесшовные материалы. out_mode: 0 = albedo+height, 1 = normal, 2 = AO/roughness/metal
uniform int kind = 0;
uniform int out_mode = 0;

uint h_u(uvec2 q){ q = q * uvec2(1597334673u, 3812015801u); uint n = (q.x ^ q.y) * 1597334673u; n ^= n >> 15u; n *= 2246822519u; n ^= n >> 13u; return n; }
float h1(vec2 p){ return float(h_u(uvec2(ivec2(p) + ivec2(7000)))) / 4294967295.0; }
vec2 h2(vec2 p){ return vec2(h1(p), h1(p + vec2(311.0, 173.0))); }
vec2 pm(vec2 p, vec2 per){ return mod(p, per); }
float vn(vec2 p, vec2 per){
	vec2 i = floor(p), f = fract(p); f = f*f*f*(f*(f*6.0-15.0)+10.0);
	float a = h1(pm(i,per)), b = h1(pm(i+vec2(1,0),per)), c = h1(pm(i+vec2(0,1),per)), d = h1(pm(i+vec2(1,1),per));
	return mix(mix(a,b,f.x),mix(c,d,f.x),f.y);
}
float fbm(vec2 uv, vec2 freq, int oct){
	float s = 0.0, a = 0.5, n = 0.0;
	for(int i=0;i<oct;i++){ s += a*vn(uv*freq + float(i)*vec2(0.0), freq); n += a; a *= 0.5; freq *= 2.0; }
	return s/n;
}
float ridge(vec2 uv, vec2 freq, int oct){
	float s=0.0,a=0.5,n=0.0;
	for(int i=0;i<oct;i++){ s += a*(1.0-abs(2.0*vn(uv*freq,freq)-1.0)); n+=a; a*=0.5; freq*=2.0; }
	return s/n;
}
// x = F1, y = расстояние до границы, zw = id
vec4 voro(vec2 p, vec2 per, float jit){
	vec2 n = floor(p), f = fract(p); vec2 mr = vec2(0.0), mg = vec2(0.0); float md = 8.0;
	for(int j=-1;j<=1;j++) for(int i=-1;i<=1;i++){ vec2 g=vec2(float(i),float(j)); vec2 o=mix(vec2(0.5),h2(pm(n+g,per)),jit); vec2 r=g+o-f; float d=dot(r,r); if(d<md){md=d;mr=r;mg=g;} }
	float me = 8.0;
	for(int j=-2;j<=2;j++) for(int i=-2;i<=2;i++){ vec2 g=mg+vec2(float(i),float(j)); vec2 o=mix(vec2(0.5),h2(pm(n+g,per)),jit); vec2 r=g+o-f; if(dot(mr-r,mr-r)>0.00001) me=min(me,dot(0.5*(mr+r),normalize(r-mr))); }
	return vec4(sqrt(md), me, pm(n+mg,per));
}
vec3 pal(vec3 a, vec3 b, vec3 c, float t){ return t<0.5 ? mix(a,b,smoothstep(0.0,0.5,t)) : mix(b,c,smoothstep(0.5,1.0,t)); }

void mat(vec2 uv, out float h, out vec3 col, out float ro, out float me){
	me = 0.0; ro = 0.9; h = 0.5; col = vec3(0.5);
	vec2 w = vec2(fbm(uv,vec2(5.0),4), fbm(uv+vec2(0.37,0.71),vec2(5.0),4)) - 0.5;
	float grain = fbm(uv, vec2(96.0), 3);
	// мазок кисти: анизотропный шум, искривлённый крупным шумом
	float stroke = fbm(uv + w*0.10, vec2(9.0, 48.0), 3);
	if(kind==0){ // травяная почва
		float a = fbm(uv+w*0.12, vec2(7.0), 5), b = ridge(uv+w*0.06, vec2(18.0), 4);
		h = a*0.55 + b*0.3 + grain*0.15;
		col = pal(vec3(0.075,0.085,0.03), vec3(0.15,0.19,0.055), vec3(0.28,0.33,0.10), clamp(h*1.5-0.3 + (stroke-0.5)*0.5,0.0,1.0));
		ro = 0.95 - 0.1*b;
	} else if(kind==1){ // песчаная тропа с камешками
		float a = fbm(uv+w*0.10, vec2(4.0), 5); vec4 v = voro(uv*22.0+w*1.5, vec2(22.0), 1.0);
		float peb = smoothstep(0.34,0.10,v.x)*step(0.80,h1(v.zw+5.0));
		float ripple = ridge(uv+w*0.16, vec2(6.0,11.0), 3);
		h = a*0.5 + ripple*0.18 + peb*0.35 + grain*0.08;
		col = pal(vec3(0.27,0.17,0.085), vec3(0.50,0.35,0.19), vec3(0.72,0.55,0.33), clamp(a*1.3-0.2+(stroke-0.5)*0.7,0.0,1.0));
		col = mix(col, vec3(0.44,0.40,0.34)*(0.7+0.6*h1(v.zw)), peb*0.8);
		ro = 0.88 - peb*0.25;
	} else if(kind==2){ // скала
		vec4 v = voro(uv*5.0+w*2.2, vec2(5.0), 1.0), v2 = voro(uv*13.0+w*2.0, vec2(13.0), 1.0);
		float cr = smoothstep(0.0,0.09,v.y), cr2 = smoothstep(0.0,0.07,v2.y);
		float a = fbm(uv+w*0.15, vec2(6.0), 6);
		h = a*0.55 + 0.25*cr + 0.10*cr2 + 0.12*h1(v.zw);
		col = pal(vec3(0.13,0.125,0.12), vec3(0.33,0.31,0.285), vec3(0.62,0.59,0.53), clamp(h*1.25-0.25+(stroke-0.5)*0.7,0.0,1.0));
		col *= mix(0.55,1.0,cr)*mix(0.8,1.0,cr2);
		ro = 0.80 + 0.15*(1.0-a);
	} else if(kind==3){ // булыжник
		vec4 v = voro(uv*9.0+w*0.5, vec2(9.0), 0.75); float e = smoothstep(0.03,0.26,v.y); float dome = 1.0-pow(1.0-e,2.5);
		float a = fbm(uv, vec2(24.0), 4); float id = h1(v.zw+3.0);
		h = dome*0.72 + a*0.16 + id*0.12*dome;
		col = pal(vec3(0.19,0.17,0.155), vec3(0.34,0.31,0.28), vec3(0.50,0.45,0.39), clamp(id*0.75+a*0.45-0.1+(stroke-0.5)*0.5,0.0,1.0));
		col = mix(vec3(0.075,0.06,0.045), col, smoothstep(0.05,0.35,dome));
		ro = mix(0.95, 0.52+0.25*a, dome);
	} else if(kind==4){ // каменная кладка
		vec2 g = vec2(4.0,8.0); vec2 p = uv*g + w*0.10; float row = floor(p.y); p.x += 0.5*mod(row,2.0) + (h1(vec2(mod(row,8.0),9.0))-0.5)*0.4;
		vec2 c = floor(p), f = fract(p); vec2 id2 = vec2(mod(c.x,4.0), mod(c.y,8.0)); float id = h1(id2+vec2(17.0));
		vec2 d = min(f,1.0-f)*vec2(1.0,0.5)*2.0; float e = min(d.x*1.0,d.y*1.0); e += (fbm(uv,vec2(28.0),3)-0.5)*0.10;
		float s = smoothstep(0.03,0.17,e); float a = fbm(uv+id*0.3, vec2(16.0), 5);
		h = s*0.68 + a*0.2 + id*0.12*s;
		col = pal(vec3(0.21,0.195,0.18), vec3(0.37,0.34,0.30), vec3(0.55,0.50,0.43), clamp(id*0.6+a*0.6-0.12+(stroke-0.5)*0.5,0.0,1.0));
		col = mix(vec3(0.13,0.115,0.10), col, s); ro = 0.9-0.15*a*s;
	} else if(kind==5){ // плиты
		vec4 v = voro(uv*4.0+w*0.35, vec2(4.0), 0.55); float s = smoothstep(0.012,0.06,v.y+(grain-0.5)*0.02); float a = fbm(uv+w*0.08, vec2(9.0), 6);
		vec4 v2 = voro(uv*7.0+w*2.5, vec2(7.0), 1.0); float cr = mix(1.0, smoothstep(0.0,0.03,v2.y), step(0.62,h1(v.zw+8.0)));
		float id = h1(v.zw+1.0);
		h = s*0.6*mix(0.85,1.0,cr) + a*0.22 + id*0.18*s;
		col = pal(vec3(0.15,0.16,0.17), vec3(0.28,0.29,0.295), vec3(0.45,0.45,0.43), clamp(id*0.45+a*0.7-0.1+(stroke-0.5)*0.6,0.0,1.0));
		col = mix(vec3(0.055,0.05,0.045), col, s)*mix(0.65,1.0,cr); ro = mix(0.95,0.42+0.38*a,s);
	} else if(kind==6){ // доски
		float n = 6.0; float px = uv.x*n; float id = floor(px); float f = fract(px); float r = h1(vec2(id,2.0));
		vec2 q = vec2(uv.x + (vn(vec2(uv.x*6.0,uv.y*3.0+floor(r*9.0)),vec2(6.0,3.0))-0.5)*0.05, uv.y);
		float gr = fbm(q+vec2(0.0,floor(r*8.0)/8.0), vec2(70.0,4.0), 3); float ln = ridge(q+vec2(0.0,floor(r*8.0)/8.0), vec2(26.0,2.0), 2);
		float s = smoothstep(0.0,0.07,min(f,1.0-f));
		h = s*0.55 + gr*0.25 + ln*0.2;
		col = pal(vec3(0.13,0.075,0.04), vec3(0.31,0.195,0.11), vec3(0.52,0.36,0.22), clamp(gr*0.8+r*0.45-0.15,0.0,1.0))*mix(0.35,1.0,s)*mix(0.75,1.0,ln);
		ro = 0.72+0.2*gr;
	} else if(kind==7){ // кора
		vec2 q = uv + vec2(w.x*0.10, 0.0); float r1 = ridge(q, vec2(11.0,3.0), 4); float a = fbm(uv, vec2(24.0,10.0), 4);
		h = pow(r1,1.6)*0.75 + a*0.25;
		col = pal(vec3(0.07,0.05,0.035), vec3(0.22,0.16,0.11), vec3(0.42,0.34,0.25), clamp(h*1.3-0.2,0.0,1.0));
		ro = 0.93;
	} else if(kind==8){ // металл
		float sc = ridge(uv+w*0.02, vec2(6.0,90.0), 2); float sc2 = ridge(uv.yx+w*0.03, vec2(4.0,64.0), 2); float a = fbm(uv+w*0.1, vec2(8.0), 6);
		float rust = smoothstep(0.56,0.74,a);
		h = 0.6 + 0.12*sc*sc2 + 0.12*a - rust*0.12; col = mix(vec3(0.62,0.61,0.60)*(0.75+0.4*sc*sc2), vec3(0.30,0.16,0.08), rust*0.75);
		ro = mix(0.26+0.28*a+0.10*sc, 0.9, rust); me = 1.0-rust*0.85;
	} else if(kind==9){ // ткань
		vec2 q = uv*90.0; float wx = sin(q.x*6.28318)*0.5+0.5, wy = sin(q.y*6.28318)*0.5+0.5; float ck = mod(floor(q.x*2.0)+floor(q.y*2.0),2.0);
		float a = fbm(uv+w*0.15, vec2(6.0), 5); float fold = ridge(uv+w*0.10, vec2(4.0,2.0), 2);
		h = mix(wx,wy,ck)*0.22 + a*0.4 + fold*0.38; col = vec3(0.62)*(0.55+0.65*a)*(0.8+0.2*mix(wx,wy,ck)); ro = 0.94;
	} else if(kind==10){ // штукатурка с выбоинами
		float a = fbm(uv+w*0.12, vec2(5.0), 6); float hole = smoothstep(0.60,0.65,fbm(uv+w*0.05+vec2(0.31), vec2(4.0), 5)); vec4 v = voro(uv*4.0+w*3.0, vec2(4.0), 1.0); float cr = smoothstep(0.0,0.025,v.y);
		h = mix(0.68+a*0.2, 0.30+grain*0.2, hole)*mix(0.86,1.0,cr);
		col = mix(pal(vec3(0.36,0.31,0.25),vec3(0.55,0.49,0.40),vec3(0.70,0.64,0.54),clamp(a+(stroke-0.5)*0.6,0.0,1.0)), vec3(0.29,0.20,0.15)*(0.6+0.8*grain), hole)*mix(0.6,1.0,cr); ro = 0.93;
	} else { // черепица
		vec2 p = uv*vec2(8.0,8.0); float row = floor(p.y); p.x += 0.5*mod(row,2.0); vec2 c=floor(p), f=fract(p); float id=h1(vec2(mod(c.x,8.0),mod(row,8.0))+vec2(41.0));
		float dx = abs(f.x-0.5)*2.0; float s = smoothstep(1.0,0.85,dx); float a=fbm(uv,vec2(20.0),4);
		h = (1.0-f.y)*0.6*s + 0.25*sqrt(max(0.0,1.0-dx*dx))*s + a*0.15;
		col = pal(vec3(0.15,0.075,0.055),vec3(0.30,0.15,0.10),vec3(0.44,0.26,0.17),clamp(id*0.8+a*0.4-0.1,0.0,1.0))*mix(0.35,1.0,s)*mix(0.5,1.0,smoothstep(1.0,0.8,f.y)); ro = 0.85;
	}
}
void fragment(){
	float h,ro,me; vec3 col; mat(UV,h,col,ro,me);
	if(out_mode==0) COLOR = vec4(pow(max(col,0.0),vec3(1.0/2.2)), clamp(h,0.0,1.0));
	else {
		float e = 1.0/1024.0; float hx,hy,hl,hd,t,m2; vec3 c2;
		mat(UV+vec2(e,0.0),hx,c2,t,m2); mat(UV+vec2(0.0,e),hy,c2,t,m2); mat(UV-vec2(e,0.0),hl,c2,t,m2); mat(UV-vec2(0.0,e),hd,c2,t,m2);
		if(out_mode==1){ vec3 n = normalize(vec3((hl-hx)*24.0,(hy-hd)*24.0,1.0)); COLOR = vec4(n*0.5+0.5,1.0); }
		else { float ao = 0.0; for(int i=0;i<8;i++){ float an=float(i)*0.785398; float hh; mat(UV+vec2(cos(an),sin(an))*0.012,hh,c2,t,m2); ao += clamp((hh-h)*1.8,0.0,1.0);} COLOR = vec4(clamp(1.0-ao/8.0*1.6,0.0,1.0), clamp(ro,0.0,1.0), me, 1.0); }
	}
}
