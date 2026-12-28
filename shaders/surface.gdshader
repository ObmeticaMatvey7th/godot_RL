shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Универсальный материал реквизита: трипланарные текстуры + карты нормалей/шероховатости/AO,
// мох и кровь сверху, кромочный износ, растворение перед камерой.
uniform sampler2D a_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D a_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D a_orm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D b_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D b_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D b_orm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float scale_a = 0.5;
uniform float scale_b = 0.6;
uniform vec3 tint_a : source_color = vec3(1.0);
uniform vec3 tint_b : source_color = vec3(1.0);
uniform vec3 top_col : source_color = vec3(0.22, 0.27, 0.07);
uniform float top_amt = 0.0;
uniform vec3 stain_col : source_color = vec3(0.16, 0.01, 0.01);
uniform float stain_amt = 0.0;
uniform float wet = 0.0;
uniform bool fade_near = true;
global uniform vec3 player_pos;
global uniform vec4 gfx_a; // normal, roughness, ao, sss
global uniform vec4 gfx_b; // noise, -, -, -
instance uniform vec4 emi : source_color = vec4(0.0);
instance uniform float flash = 0.0;
varying vec3 op; varying vec3 on; varying vec3 wp; varying vec3 wn;
void vertex(){ mat3 m = mat3(MODEL_MATRIX); vec3 s = vec3(length(m[0]),length(m[1]),length(m[2])); op = VERTEX*s; on = NORMAL; wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn = normalize(m*(NORMAL/ (s*s))); op += fract(MODEL_MATRIX[3].xyz*0.37)*3.0; }
void tri(sampler2D al, sampler2D nr, sampler2D om, vec3 p, vec3 n, vec3 w, float sc, out vec4 c, out vec3 pn, out vec3 o){
	vec2 x = vec2(p.z*sign(n.x),-p.y)*sc, y = p.xz*sc, z = vec2(-p.x*sign(n.z),-p.y)*sc;
	c = texture(al,x)*w.x + texture(al,y)*w.y + texture(al,z)*w.z;
	o = texture(om,x).rgb*w.x + texture(om,y).rgb*w.y + texture(om,z).rgb*w.z;
	vec3 tx = texture(nr,x).xyz*2.0-1.0, ty = texture(nr,y).xyz*2.0-1.0, tz = texture(nr,z).xyz*2.0-1.0;
	pn = normalize(vec3(0.0,-tx.y,tx.x*sign(n.x))*w.x + vec3(ty.x,0.0,ty.y)*w.y + vec3(-tz.x*sign(n.z),-tz.y,0.0)*w.z + n*1.15);
}
void fragment(){
	if(fade_near){ // круглое окно к герою, если объект заслоняет его
		vec3 cam = CAMERA_POSITION_WORLD; vec3 pp = player_pos+vec3(0.0,0.9,0.0); vec3 ab = pp-cam; float L = length(ab); vec3 d = ab/L; float t = dot(wp-cam,d);
		if(t < L-1.1 && wp.y > player_pos.y+0.5){ float r = length(wp-cam-d*t); float k = smoothstep(1.3,3.0,r); float bay = fract(52.9829189*fract(dot(floor(FRAGCOORD.xy),vec2(0.06711056,0.00583715)))); if(k < bay+0.02) discard; }
	}
	vec3 n = normalize(on); vec3 w = pow(abs(n),vec3(5.0)); w /= (w.x+w.y+w.z);
	vec4 c; vec3 pn, o; tri(a_alb,a_nrm,a_orm,op,n,w,scale_a,c,pn,o); c.rgb *= tint_a;
	if(UV2.x > 0.02){ vec4 c2; vec3 p2,o2; tri(b_alb,b_nrm,b_orm,op,n,w,scale_b,c2,p2,o2); float k = smoothstep(0.35,0.65,UV2.x); c = mix(c,vec4(c2.rgb*tint_b,c2.a),k); pn = normalize(mix(pn,p2,k)); o = mix(o,o2,k); }
	vec3 vt = COLOR.rgb; c.rgb *= vt;
	float nz = texture(noise_tex, wp.xz*0.11+wp.y*0.07).r; float nz2 = texture(noise_tex, wp.xz*0.43+wp.yy*0.31).r;
	nz = mix(0.5,nz,gfx_b.x); nz2 = mix(0.5,nz2,gfx_b.x);
	float ao = COLOR.a*mix(1.0,o.r,gfx_a.z);
	c.rgb *= mix(0.72,1.25,nz)*(0.90+0.2*nz2);
	float edge = smoothstep(0.82,1.0,COLOR.a)*smoothstep(0.45,0.8,c.a); c.rgb *= 1.0+edge*0.22; // светлые грани
	vec3 n2 = normalize(mix(n, pn, gfx_a.x));
	vec3 nw = normalize(mat3(MODEL_MATRIX)*n2);
	float ro = mix(0.8, o.g, gfx_a.y);
	float tp = smoothstep(0.35,0.85,nw.y+(nz2-0.5)*0.9+(nz-0.5)*0.7)*top_amt; c.rgb = mix(c.rgb, top_col*(0.45+0.9*nz2)*mix(0.6,1.3,c.a), tp); ro = mix(ro,0.95,tp);
	float st = smoothstep(0.60,0.72,nz*0.6+nz2*0.5+0.18*(1.0-smoothstep(0.0,1.6,wp.y-player_pos.y)))*stain_amt; c.rgb = mix(c.rgb,stain_col*(0.6+0.8*c.a),st); ro = mix(ro,0.3,st*gfx_a.y);
	ro = mix(ro, ro*0.35, wet*smoothstep(0.2,0.9,nw.y)*nz*gfx_a.y);
	float gnd = smoothstep(0.0,0.5,op.y); c.rgb *= mix(0.78,1.0,gnd);
	ALBEDO = c.rgb*mix(0.45,1.0,ao) + vec3(flash*0.6);
	NORMAL = normalize((VIEW_MATRIX*vec4(nw,0.0)).xyz);
	ROUGHNESS = clamp(ro,0.05,1.0); METALLIC = max(o.b*UV.x, UV.x*step(0.9,UV.x)*o.b);
	AO = mix(1.0,ao,gfx_a.z); AO_LIGHT_AFFECT = 0.35;
	float e = max(UV2.y,0.0); EMISSION = vt*e*3.0 + emi.rgb*emi.a*max(e, step(0.5,emi.a)*0.12);
	if(UV2.y < -0.01){ SSS_STRENGTH = -UV2.y*0.8*gfx_a.w; BACKLIGHT = vt*0.45*gfx_a.w; EMISSION += vt*vec3(0.55,0.30,0.10)*smoothstep(0.0,0.35,op.y)*0.25*gfx_a.w; }
}
