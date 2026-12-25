shader_type spatial;
render_mode unshaded,cull_front,shadows_disabled,depth_draw_never;
#include "engrave.gdshaderinc"
float gl(float x,float w){ float d=abs(fract(x)-.5); float a=fwidth(x)*1.2+.002; return 1.-smoothstep(w,w+a,d); }
varying vec3 dir;
void vertex(){ dir=VERTEX; }
void fragment(){
	vec3 e=normalize(dir); float y=max(e.y,0.); float a=atan(e.x,-e.z); float r=acos(clamp(e.y,-1.,1.));
	vec3 nt=mix(vec3(.30,.03,.30),vec3(.035,.006,.17),smoothstep(0.,.45,y)); nt=mix(vec3(1.,.22,.16),nt,smoothstep(-.02,.13,e.y));
	vec3 dy=mix(vec3(.98,.70,.22),vec3(.92,.42,.09),smoothstep(0.,.8,y));
	vec3 c=mix(nt,dy,day);
	float t=TIME*.012;
	float g=0.; for(int i=0;i<4;i++){ float q=float(i); g=max(g,gl(r*(5.+q*.35)+.45*sin(a*(8.+q*4.)+q+t*(q+1.)*3.)+t,.035)); }
	float g2=0.; vec3 m=normalize(vec3(0.,.62,-.78)); float mr=acos(clamp(dot(e,m),-1.,1.)); vec3 u=normalize(cross(m,vec3(0.,1.,0.))); vec3 v=cross(u,m); float ma=atan(dot(e,v),dot(e,u));
	for(int i=0;i<4;i++){ float q=float(i); g2=max(g2,gl(mr*(9.+q)+.6*sin(ma*(12.+q*6.)-t*9.+q),.05)); }
	float band=smoothstep(.02,.2,y);
	c=mix(c,mix(vec3(.10,.85,.62),vec3(.55,.10,.02),day),g*band*.42);
	c=mix(c,mix(vec3(1.,.72,.25),vec3(1.,.95,.75),day),g2*smoothstep(.75,.2,mr)*.55);
	vec2 sp=vec2(a*24.,r*30.); vec2 id=floor(sp); float h=h21(id); vec2 f=fract(sp)-.5; float st=smoothstep(.10,.03,length(f)*(1.2+sin(TIME+h*40.)*.3))*step(.93,h)*band;
	c+=vec3(1.,.85,.6)*st*(1.-day);
	c=mix(c,vec3(.93,.88,.76),clamp(paper*1.3,0.,1.));
	ALBEDO=unred(c);
}
