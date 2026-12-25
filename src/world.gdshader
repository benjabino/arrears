shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "engrave.gdshaderinc"
varying vec4 edge; varying vec3 lamp; varying vec3 wp; varying float dist; varying vec3 wn;
void vertex(){
	lamp=CUSTOM0.rgb; edge=CUSTOM1;
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
	dist=length((VIEW_MATRIX*vec4(wp,1.)).xyz);
}
float ros(vec2 p,float n,float amp){ // guilloche rosette
	float r=length(p); float a=atan(p.y,p.x);
	float s=0.; for(int i=0;i<3;i++){ float q=float(i); s=max(s,1.-smoothstep(.0,.16,abs(fract(r*(1.1+q*.13)+amp*sin(a*n+q*2.1))-.5))); }
	return s;
}
void fragment(){
	int pat=int(COLOR.a*31.+.5);
	vec3 base=lin(COLOR.rgb);
	float sun=UV2.x, ao=UV2.y;
	float tone=clamp(sun*mix(.42,.62,day)+ao*mix(.60,.50,day)+.04,0.,1.);
	vec2 uv=UV; float far=smoothstep(45.,120.,dist);
	vec3 glow=vec3(0.); vec3 K=ink();
	float zx=smoothstep(50.,70.,abs(wp.x)), zz=smoothstep(50.,70.,abs(wp.z)); vec3 zi=vec3(1.); // each district is printed in its own ink
	if(zx*zz>.0) zi=mix(vec3(1.),wp.x>0.?(wp.z>0.?vec3(.5,5.,.5):vec3(.4,4.2,1.0)):(wp.z>0.?vec3(4.6,1.6,.25):vec3(4.2,.6,1.0)),zx*zz);
	else if(zz>zx) zi=mix(vec3(1.),wp.z>0.?vec3(.2,4.5,1.6):vec3(2.6,3.0,.5),zz); else zi=mix(vec3(1.),wp.x>0.?vec3(1.2,.8,2.1):vec3(3.4,.8,.4),zx);
	K*=mix(zi,vec3(1.),day*.6);
	float top=smoothstep(.55,.8,wn.y);
	float mark=0.; // solid ink from the pattern
	float lit=1.-day;
	if(pat==1||pat==8||pat==9||pat==10){ // windows, eyes, doors, teeth
		vec2 cs=pat==8?vec2(5.,4.):pat==9?vec2(2.6,4.):pat==10?vec2(3.,5.):vec2(2.8,3.6);
		vec2 id=floor(uv/cs); vec2 q=(fract(uv/cs)-.5)*cs; float r=h21(id+floor(COLOR.rg*37.+vec2(.31,.27)));
		float a=.02+dist*.0016;
		if(pat==1){
			vec2 b=abs(q)-vec2(.78,1.15); float d=max(b.x,b.y);
			float arch=length(vec2(q.x,max(q.y-.45,0.)))-.78; d=max(d,arch);
			float fr=smoothstep(.22+a,.22,d)-smoothstep(a,0.,d);
			float in_=smoothstep(a,0.,d);
			vec3 wc=r>.62?mix(vec3(1.,.55,.06),vec3(.15,1.,.62),step(.86,r)):vec3(.02,.0,.09);
			float bars=max(smoothstep(.06+a,.06,abs(q.x)),smoothstep(.06+a,.06,abs(q.y+.2)));
			vec3 dw=mix(vec3(.10,.02,.10),vec3(.95,.75,.45),smoothstep(-.2,.1,sin((q.x+q.y)*5.+r*9.)));
			base=mix(base,base*1.5+.05,fr);
			base=mix(base,mix(wc*(.6+.4*step(.3,r)),dw,day),in_); mark=in_*bars*.9;
			glow=wc*in_*lit*step(.62,r)*(1.-bars); tone=mix(tone,.95,in_*.7);
		} else if(pat==8){
			float bl=step(.04,fract(TIME*.13+r*7.)); float open=mix(.1,1.,bl)*(.75+.25*r);
			float lid=1.05*open*(1.-pow(abs(q.x)/2.05,2.)); float d=abs(q.y)-lid; float in_=smoothstep(a,0.,d)*step(abs(q.x),2.05);
			vec2 look=vec2(sin(TIME*.23+r*20.),sin(TIME*.31+r*9.)*.4)*.5;
			float ir=length(q-look); 
			vec3 e=mix(vec3(1.,.93,.72),mix(vec3(.0,.62,.42),vec3(.9,.08,.35),step(.5,r)),smoothstep(.78+a,.78,ir));
			float rays=step(.5,fract(atan(q.y-look.y,q.x-look.x)*3.5))*smoothstep(.78,.7,ir);
			e*=1.-.55*rays; e=mix(e,vec3(.01),smoothstep(.34+a,.34,ir));
			base=mix(base,e,in_*(1.-noface)); mark=(smoothstep(.2+a,.2,abs(d))*step(abs(q.x),2.2))*(1.-noface*.6);
			glow=e*in_*.45*lit*(1.-noface);
		} else if(pat==9){
			vec2 b=abs(q+vec2(0.,.25))-vec2(.85,1.55); float d=max(b.x,b.y); float in_=smoothstep(a,0.,d);
			vec3 dc=r>.75?vec3(.95,.12,.25):r>.5?vec3(.02,.6,.5):r>.25?vec3(1.,.7,.1):vec3(.35,.1,.7);
			base=mix(base,mix(dc,vec3(.012,.004,.05),nodoor),in_); mark=smoothstep(.1+a,.1,abs(d));
			vec2 pn=abs(abs(q+vec2(0.,.25))-vec2(.42,.72))-vec2(.26,.5); mark=max(mark,smoothstep(.05+a,.05,abs(max(pn.x,pn.y)))*in_*.8*(1.-nodoor));
			mark=max(mark,smoothstep(.12+a,.12,length(q-vec2(.62,-.3)))*(1.-nodoor));
		} else {
			float d=length(max(abs(q)-vec2(.85,1.7),0.))-.5; float in_=smoothstep(a,0.,d);
			base=mix(base*.45,vec3(1.,.93,.75),in_); mark=smoothstep(.1+a,.1,abs(d));
		}
		mark*=1.-far*.5;
	} else if(pat==2){
		float g=ros(uv,12.,.55); float g2=ros(uv*.45,7.,.9);
		base=mix(base,mix(vec3(.95,.12,.35),vec3(.0,.42,.48),step(.5,fract(length(uv)*.09))),g*.45); mark=0.;
	} else if(pat==3){
		float row=floor(uv.y/1.1); vec2 q=vec2(uv.x/2.2+mod(row,2.)*.5,uv.y/1.1); float r=h21(floor(q)); vec2 f=abs(fract(q)-.5);
		base*=.78+.4*r; mark=max(smoothstep(.47,.49,f.x),smoothstep(.44,.48,f.y))*.8*(1.-far);
	} else if(pat==4){
		vec2 q=uv/3.; vec2 id=floor(q); float r=h21(id); vec2 f=fract(q)-.5; float m=max(abs(f.x),abs(f.y));
		base*=.86+.22*r; mark=smoothstep(.478,.49,m)*.75*(1.-far);
	} else if(pat==5){
		float s=sin(uv.x*1.1+2.2*sin(uv.y*.42)); float s2=sin(uv.x*1.1-2.2*sin(uv.y*.42+1.));
		base=mix(base,base.gbr*1.1+.03,smoothstep(.1,.2,s*s2));
		mark=0.;
	} else if(pat==6){
		float d=step(.5,fract((uv.x+uv.y)*.42)); base=mix(base,K,d*.85);
	} else if(pat==7){
		vec2 q=uv/vec2(1.5,1.1); q.x+=mod(floor(q.y),2.)*.5; vec2 f=fract(q)-vec2(.5,1.); float d=length(f*vec2(1.,1.1));
		base*=.75+.5*smoothstep(.2,.6,d); mark=smoothstep(.06,.03,abs(d-.52))*.8*(1.-far);
	} else if(pat==11){
		float s=fract(uv.y*.5+.25*abs(fract(uv.x*.4)-.5)*4.); base=mix(base,base*vec3(1.5,1.35,.5)+.02,smoothstep(.45,.5,abs(s-.5)*2.));
	} else if(pat==12){ // climbable rope
		float s=fract(uv.x*1.2+uv.y*1.1); base=mix(vec3(1.,.62,.02),vec3(.02,.55,.45),step(.5,s)); mark=smoothstep(.42,.48,abs(s-.5))+smoothstep(.09,.04,abs(s-.5));
	} else if(pat==13){ // cracked, slam me
		vec2 q=uv*.8; float r=1.; for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){ vec2 g=vec2(float(i),float(j)); vec2 o=vec2(h21(floor(q)+g),h21(floor(q)+g+7.7)); float d=length(g+o-fract(q)); r=min(r,d);} 
		mark=smoothstep(.55,.7,r); base=mix(base,vec3(1.,.95,.8),step(.93,fract(r*5.))*.5);
	} else if(pat==14){ // lamp panel, always bright
		glow=base*1.1; tone=1.;
	} else if(pat==15){ // wood / shelves of files
		float r=h21(floor(vec2(uv.x*2.6,uv.y/1.4))); base=mix(base,vec3(r,.35+.4*fract(r*7.),fract(r*13.)*.8),step(.12,fract(uv.y/1.4))*.75); mark=max(smoothstep(.4,.49,abs(fract(uv.x*2.6)-.5)),step(fract(uv.y/1.4),.12))*.8*(1.-far);
	}
	// walls sit back so that what you can use comes forward
	if(abs(wn.y)<.5&&(pat==0||pat==1||pat==3||pat==5||pat==8||pat==9||pat==10||pat==15)&&base.r<max(base.g,base.b)*6.) base=mix(vec3(dot(base,vec3(.3,.55,.15))),base,.86)*.66;
	// ink
	float dark=clamp((1.02-tone*1.12)*.86,0.,.70);
	vec2 cutuv=uv; float side=wp.x*wp.z; // and cut in its own direction
	if(zx*zz>.5) cutuv=side>0.?(wp.x>0.?vec2(uv.x-uv.y,uv.x+uv.y)*.71:uv.yx):(wp.x>0.?uv:vec2(uv.x+uv.y,uv.y-uv.x)*.71);
	float ln=plate(cutuv,dark,dist)*(1.-top*.75);
	vec3 shade=mix(base*mix(.50,.52,day)+K*.7,base,smoothstep(.1,.8,tone));
	vec3 c=mix(shade,K,ln*.80);
	c=mix(c,K,clamp(mark,0.,1.)*.9);
	c+=lamp*lamp*(base*.8+.12)*2.4*mix(1.,.10,day)*(1.-ln*.55);
	c=max(c,glow);
	float em=min(min(edge.x,edge.y),min(edge.z,edge.w)); float ew=.035+dist*.0011; float ea=dist*.0016+.004;
	c=mix(c,K,(1.-smoothstep(ew-ea,ew+ea,em))*.95*(1.-smoothstep(120.,230.,dist)));
	float lip=top*smoothstep(ew+.16+dist*.004,ew+.10+dist*.003,em)*(1.-smoothstep(60.,120.,dist)); // anything you can stand on has a bright edge
	c=mix(c,max(base*1.7+vec3(.22,.20,.14),vec3(.45,.38,.22)),lip*smoothstep(ew-ea,ew+ea,em)*.85);
	float fog=1.-exp(-pow(max(dist-40.,0.)*.0042,1.4)); fog=min(fog,.80)*smoothstep(90.,0.,wp.y-60.)*.92;
	c=mix(c,hazec()*(.8+.2*step(.5,fract(wp.y*.25+.1*sin(wp.x*.1)))),fog);
	float pd=length(wp.xz)*.006+h21(floor(wp.xz*.4))*.12+wp.y*.002;
	c=mix(c,mix(vec3(.93,.88,.76),K,ln*.25+(1.-smoothstep(ew-ea,ew+ea,em))*.35),smoothstep(pd-.04,pd+.02,paper*1.35));
	ALBEDO=unred(c);
}
