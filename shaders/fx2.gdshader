shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
// Эффекты владык: 0 светящиеся трещины, 1 стена огня, 2 луч, 3 воронка, 4 конус света, 5 цветущая розетта, 6 угроза (круг/кольцо/полоса), 7 лента следа оружия
uniform int mode = 0;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
instance uniform vec4 col : source_color = vec4(1.0,0.5,0.2,1.0);
instance uniform vec4 col2 : source_color = vec4(1.0,0.9,0.6,1.0);
instance uniform float prog = 0.0;
instance uniform float fade = 1.0;
instance uniform float seed = 0.0;
instance uniform vec4 par = vec4(0.0); // 6: внутренний радиус, 1 = полоса, длина, ширина
// Плоская разметка чуть приближена к камере вдоль луча взгляда: не тонет в неровностях земли
void vertex(){ if(mode==0||mode==3||mode==5||mode==6){ vec3 v=(MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz; POSITION=PROJECTION_MATRIX*vec4(v*(1.0-0.75/length(v)),1.0); } }
void fragment(){
	vec2 p=UV*2.0-1.0; float r=length(p); float an=atan(p.x,p.y); float a=0.0; vec3 c=col.rgb;
	if(mode==0){ vec2 q=p*0.42+seed; float n=texture(noise_tex,q).r+0.35*(texture(noise_tex,q*2.7).r-0.5); float ridge=1.0-abs(n-0.5)*9.0; float n2=texture(noise_tex,q*1.9+3.1).r; float r2=1.0-abs(n2-0.5)*13.0; float w=1.0-r*0.75; float k=max(smoothstep(1.0-w,1.0,ridge),0.6*smoothstep(1.0-w*0.8,1.0,r2)); a=k*smoothstep(prog,prog-0.12,r)*smoothstep(1.0,0.75,r); c=mix(col.rgb,col2.rgb,pow(k,3.0)); a*=1.5; }
	else if(mode==1){ float x=UV.x*par.x, y=1.0-UV.y; float n=texture(noise_tex,vec2(x*0.45+seed,y*0.35-TIME*0.8)).r, n2=texture(noise_tex,vec2(x*1.1-seed,y*0.8-TIME*1.5)).r; float f=smoothstep(y*1.05-0.12,y*1.05+0.24,n*0.75+n2*0.42-0.05); f*=smoothstep(0.0,0.04,UV.x)*smoothstep(1.0,0.96,UV.x)*step(UV.x,prog); c=mix(col.rgb,col2.rgb,f*(1.0-y)*0.9); a=f*(1.15-y*0.5); }
	else if(mode==2){ float f=abs(dot(NORMAL,VIEW)); float n=texture(noise_tex,vec2(UV.x*2.0+seed,UV.y*par.x*0.15-TIME*2.2)).r; a=pow(f,2.2)*(0.55+n)+pow(f,9.0)*1.4; c=mix(col.rgb,col2.rgb,pow(f,4.0)); }
	else if(mode==3){ float s=sin(an*3.0+log(r+0.02)*7.0-TIME*10.0); float n=texture(noise_tex,vec2(an*0.32+TIME*0.4,log(r+0.03)*0.5+TIME*0.7)).r; a=smoothstep(0.1,0.95,s*0.5+n*0.8)*smoothstep(1.0,0.55,r)*smoothstep(0.02,0.18,r); c=mix(col.rgb,col2.rgb,smoothstep(0.5,0.05,r)); }
	else if(mode==4){ float f=abs(dot(NORMAL,VIEW)); float n=texture(noise_tex,UV*vec2(1.6,0.4)+vec2(TIME*0.03,TIME*0.06)).r; a=pow(f,1.3)*(0.10+0.16*n)*(0.35+0.65*UV.y); }
	else if(mode==5){ float k=0.0; for(int i=0;i<3;i++){ float fi=float(i); float pt=abs(sin(an*(3.0+fi)+TIME*(0.5-fi*0.35)+seed)); float R=prog*(1.0-fi*0.24)*(0.62+0.38*pt); k+=smoothstep(0.035,0.0,abs(r-R))*(1.0-fi*0.2)+smoothstep(R,R-0.35,r)*0.10*step(r,R); } a=k*step(r,1.0); c=mix(col.rgb,col2.rgb,smoothstep(0.6,0.0,r)); }
	else if(mode==6){ float n=texture(noise_tex,p*0.6+vec2(0.0,TIME*0.1)).r; if(par.y>0.5){ vec2 s=vec2(par.w,par.z); vec2 d=(1.0-abs(p))*s*0.5; float e=min(d.x,d.y); float edge=smoothstep(0.0,0.02,e)*smoothstep(0.11,0.04,e); float fw=1.0-UV.y; float fill=smoothstep(prog+0.02,prog-0.03,fw)*0.30; float ch=step(0.62,fract(fw*par.z*0.55-abs(p.x)*0.45-TIME*1.4))*0.13; a=edge*0.95+fill*(0.6+n)+0.08+ch; }
		else { float in_r=par.x; float edge=(smoothstep(0.945,0.975,r)*smoothstep(1.0,0.988,r))+(in_r>0.01?smoothstep(in_r-0.005,in_r+0.01,r)*smoothstep(in_r+0.05,in_r+0.02,r):0.0); float R=mix(in_r,1.0,prog); float fill=smoothstep(R,R-0.05,r)*0.32; a=step(r,1.0)*step(in_r,r)*(fill*(0.6+n)+0.10+edge*0.95); } }
	else { float n=texture(noise_tex,vec2(UV.x*0.9-TIME*0.6,UV.y*0.7)).r; float e=smoothstep(0.0,0.7,UV.y); a=UV.x*UV.x*(e*smoothstep(0.25,0.7,n*0.7+UV.y*0.35)+smoothstep(0.86,0.98,UV.y)*0.9); c=mix(col.rgb,col2.rgb,smoothstep(0.75,1.0,UV.y)*UV.x); }
	ALBEDO=c*2.4; ALPHA=clamp(a*col.a*fade,0.0,1.0);
}
