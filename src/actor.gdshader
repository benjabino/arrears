shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "engrave.gdshaderinc"
uniform vec4 col:source_color=vec4(1.);
uniform vec4 col2:source_color=vec4(1.);
uniform int kind=0;
uniform float flash=0.;
varying vec3 wn; varying vec3 op; varying float dist;
void vertex(){ wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz); op=VERTEX; dist=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz); }
void fragment(){
	vec3 n=normalize(wn); float l=dot(n,normalize(vec3(.45,.8,.4)))*.5+.5;
	vec3 b=col.rgb;
	if(kind==1) b=mix(b,col2.rgb,step(.5,fract(op.y*3.)));
	if(kind==2){ float a=atan(op.z,op.x); b=mix(b,col2.rgb,step(.5,fract(a*2.546))); }
	if(kind==3){ // eye looking down +z
		vec3 p=normalize(op); float r=acos(clamp(p.z,-1.,1.)); float a=atan(p.y,p.x);
		b=mix(b,col2.rgb*(.55+.45*step(.5,fract(a*3.2))),step(r,.62)); b=mix(b,vec3(.01,.0,.03),step(r,.3)); b=mix(b,vec3(1.),step(length(p.xy-vec2(.2,.24)),.1)*step(0.,p.z)); }
	if(kind==4){ float r=length(op.xy); float a=atan(op.y,op.x); b=mix(b,col2.rgb,1.-smoothstep(.03,.1,abs(fract(r*5.+.35*sin(a*9.))-.5))); }
	if(kind==5){ b*=.75+.35*sin(op.x*.9+3.*sin(op.y*.7+op.z*.4))*sin(op.z*.8+2.*sin(op.y*.5)); }
	if(kind==6) l=l*.6+.4;
	float dark=clamp(1.-l*1.25,0.,.8); float ln=plate(vec2(op.x+op.z,op.y)*2.,dark,dist*.7)*(kind==6?0.:1.);
	vec3 c=mix(mix(b*.45+ink()*.6,b,smoothstep(.2,.62,l)),ink(),ln*.75);
	c+=pow(max(1.-abs(dot(NORMAL,VIEW)),0.),3.)*mix(vec3(.35,.03,.4),vec3(.3,.2,.05),day);
	c=mix(c,vec3(1.,.95,.8),flash);
	ALBEDO=unred(c);
}
