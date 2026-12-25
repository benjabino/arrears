shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "engrave.gdshaderinc"
varying vec3 wp; varying float dist;
void vertex(){ VERTEX.y+=.16*sin(VERTEX.x*.35+TIME*1.1)+.13*sin(VERTEX.z*.5-TIME*.8); wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; dist=length((VIEW_MATRIX*vec4(wp,1.)).xyz); }
void fragment(){
	float x=wp.x,z=wp.z; float w=.9*sin(x*.33+TIME*.5)+.6*sin(x*.12-z*.2+TIME*.3);
	float s1=cut(z*.62+w,.30,.05+dist*.006); float s2=cut(z*.62-w*.8+.4,.22,.05+dist*.006);
	vec3 c=mix(vec3(.0,.16,.24),vec3(.0,.42,.40),.5+.5*sin(w*2.)); c=mix(c,vec3(.45,1.,.75),s1*.75); c=mix(c,vec3(1.,.25,.5),s2*.5);
	float rip=length(wp.xz-glove.xz); c=mix(c,vec3(1.,.95,.8),step(.75,sin(rip*4.-TIME*7.))*smoothstep(4.,0.,rip)*step(abs(glove.y-wp.y),2.));
	ALBEDO=c; ALPHA=.90;
}
