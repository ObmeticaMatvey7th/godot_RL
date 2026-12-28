shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Персонажи: цвет/металл/шероховатость из вершин, деталь — процедурные карты; SSS на коже; контровой свет
uniform sampler2D cloth_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cloth_a : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D metal_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D metal_a : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D metal_r : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray mat_a : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2DArray mat_n : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2DArray mat_r : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool pbr = false; uniform vec4 mmean[21]; uniform vec4 mpar[21]; // mpar: масштаб, доля своего цвета, рельеф
uniform float rim_power = 3.2;
uniform float ghost = 0.0;
global uniform vec4 gfx_a;
global uniform vec4 gfx_b;
global uniform vec3 rim_col;
instance uniform vec4 emi : source_color = vec4(1.0, 0.7, 0.3, 1.0);
instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform vec4 status : source_color = vec4(0.0); // цвет эффекта + сила
instance uniform float flash = 0.0;
instance uniform float dissolve = 0.0;
varying vec3 op; varying vec3 on; varying vec3 wp;
varying flat int mid;
void vertex(){ mid=int(UV2.x+0.5); op = VERTEX; on = NORMAL; wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; if(ghost>0.0) VERTEX += NORMAL*sin(TIME*3.0+wp.y*7.0)*0.008; }
vec3 trin(sampler2D t, vec3 p, vec3 n, vec3 w){ vec3 a=texture(t,p.zy).xyz*2.0-1.0,b=texture(t,p.xz).xyz*2.0-1.0,c=texture(t,p.xy).xyz*2.0-1.0; return normalize(vec3(0.0,a.y,a.x)*w.x+vec3(b.x,0.0,b.y)*w.y+vec3(c.x,c.y,0.0)*w.z+n*1.3); }
#define tric(t,p,w) (texture(t,(p).zy)*(w).x+texture(t,(p).xz)*(w).y+texture(t,(p).xy)*(w).z)
vec4 arr3(sampler2DArray t, vec3 p, vec3 w, float l){ return texture(t,vec3(p.zy,l))*w.x+texture(t,vec3(p.xz,l))*w.y+texture(t,vec3(p.xy,l))*w.z; }
void fragment(){
	vec3 n=normalize(on); vec3 w=pow(abs(n),vec3(4.0)); w/=(w.x+w.y+w.z);
	float nz = tric(noise_tex, op*1.7, w).r;
	if(dissolve>0.0){ float k=nz*0.75+0.2; if(k<dissolve) discard; EMISSION = vec3(1.0,0.45,0.12)*smoothstep(0.07,0.0,k-dissolve)*4.0; }
	vec3 base = pow(COLOR.rgb,vec3(2.2))*tint.rgb; float me=UV.x; float mt=smoothstep(0.4,0.8,me);
	vec3 pn=n, mr=vec3(1.0,0.5,1.0); float g = mix(0.5,nz,gfx_b.x), rk=0.0, mao=1.0;
	if(pbr){ base *= mix(0.86,1.14,g); if(mid>0){ // слой массива по номеру материала
		float la=float(mid-1); vec4 pr=mpar[mid], mm=mmean[mid]; vec3 p=op*pr.x; vec4 a=arr3(mat_a,p,w,la); vec3 lin=pow(a.rgb,vec3(2.2)); mr=arr3(mat_r,p,w,la).rgb;
		vec3 nx=texture(mat_n,vec3(p.zy,la)).xyz*2.0-1.0, ny=texture(mat_n,vec3(p.xz,la)).xyz*2.0-1.0, nq=texture(mat_n,vec3(p.xy,la)).xyz*2.0-1.0;
		pn=normalize(n+(vec3(0.0,nx.y,nx.x)*w.x+vec3(ny.x,0.0,ny.y)*w.y+vec3(nq.x,nq.y,0.0)*w.z)*pr.z*1.4);
		vec3 rt=clamp(lin/max(mm.rgb,vec3(0.01)),vec3(0.0),vec3(2.6)); rt=mix(vec3(dot(rt,vec3(0.3,0.59,0.11))),rt,0.35+pr.y); base=mix(base*rt,lin*tint.rgb,pr.y); rk=(mr.g-mm.a)*1.1; mao=mix(1.0,mr.r,0.8*gfx_a.z); } }
	else { vec3 p=op*2.2; vec4 ca=tric(cloth_a,p,w), ma=tric(metal_a,p*0.6,w); mr=tric(metal_r,p*0.6,w).rgb;
	pn = mix(trin(cloth_n,p,n,w), trin(metal_n,p*0.6,n,w), mt); base *= mix(0.62+0.75*ca.a, 0.65+0.6*ma.g, mt)*mix(0.8,1.2,g); }
	float ao=COLOR.a; float ed=smoothstep(0.80,1.0,ao); base*=1.0+ed*mix(0.12,0.35,mt);
	base = mix(base, vec3(0.05,0.035,0.025), smoothstep(0.45,0.1,ao)*0.55);
	vec3 n2=normalize(mix(n,pn,gfx_a.x));
	NORMAL = normalize((VIEW_MATRIX*vec4(normalize(mat3(MODEL_MATRIX)*n2),0.0)).xyz);
	float ro = mix(0.75, pbr ? UV.y+rk : mix(UV.y, UV.y*0.55+mr.g*0.5, mt), gfx_a.y);
	float fr = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0), rim_power);
	ALBEDO = mix(base*mao*mix(0.35,1.0,ao), vec3(1.0), flash*0.85); METALLIC = me*(pbr ? mix(0.25,1.0,mr.b) : mix(0.75,1.0,mr.b))*(1.0-flash); ROUGHNESS = clamp(ro,0.08,1.0);
	AO = mix(1.0,ao,gfx_a.z); AO_LIGHT_AFFECT = 0.3;
	float e=max(UV2.y,0.0); if(UV2.y<-0.01){ SSS_STRENGTH=-UV2.y*0.55*gfx_a.w; BACKLIGHT=vec3(0.35,0.10,0.06)*gfx_a.w; }
	vec3 up = (VIEW_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz;
	EMISSION += COLOR.rgb*emi.rgb*e*3.5*emi.a + rim_col*fr*(0.35+0.65*clamp(dot(NORMAL,up),0.0,1.0))*ao + status.rgb*status.a*(0.18+fr*1.6+0.5*smoothstep(0.45,0.7,(texture(noise_tex,op.xy*0.22+TIME*0.05).r))) + vec3(flash)*0.9;
	if(ghost>0.0){ float b=fract(52.98*fract(dot(floor(FRAGCOORD.xy),vec2(0.0671,0.00583)))); if(b>0.35+fr+e) discard; EMISSION+=tint.rgb*(0.12+fr*0.8); }
}
