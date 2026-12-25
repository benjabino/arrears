global uniform float day;
global uniform float noface;
global uniform float paper;
global uniform float nodoor;
global uniform float nored;
global uniform vec3 glove;
vec3 lin(vec3 c){ return c*c*(c*.3+.7); }
float h21(vec2 p){ p=fract(p*vec2(.1031,.1030)); p+=dot(p,p.yx+33.33); return fract((p.x+p.y)*p.x*7.13); }
vec3 ink(){ return mix(vec3(.022,.004,.085),vec3(.13,.012,.03),day); }
vec3 hazec(){ return mix(vec3(.30,.03,.30),vec3(.95,.62,.16),day); }
// engraved line at a coordinate, w = how black
float cut(float x,float w,float px){ float d=abs(fract(x)-.5)*2.; return smoothstep(1.-w-px,1.-w+px,d); }
// lines whose spacing follows distance, so the plate always looks freshly cut
float plate(vec2 uv,float dark,float dist){
	float l=log2(max(dist,2.)*.21); float k=floor(l); float f=fract(l);
	float a=6.5*exp2(-k);
	float bend=0.;
	float y=uv.y+bend;
	float px=.0042*dist*a*2.2+.05;
	float c1=cut(y*a,dark,px); float c2=cut(y*a*.5,dark,px*.5);
	return mix(dark*.35,mix(c1,c2,smoothstep(.55,1.,f)),smoothstep(.30,.55,dark)*.75);
}
vec3 unred(vec3 c){ // what the city looks like once red has been collected
	float k=smoothstep(.0,.16,c.r-max(c.g*2.1,c.b*1.25))*nored; float l=dot(c,vec3(.34,.5,.16));
	return mix(c,vec3(l*1.05,l*1.02,l*1.1)*1.25+.01,k);
}
