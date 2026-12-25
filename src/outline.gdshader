shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
#include "engrave.gdshaderinc"
uniform float w=.05;
uniform vec4 col:source_color=vec4(0.);
void vertex(){ float d=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz); float s=length(MODEL_MATRIX[1].xyz); VERTEX+=normalize(NORMAL)*w*clamp(d*.07,.5,2.6)/max(s,.001); }
void fragment(){ ALBEDO=mix(ink()*.6,col.rgb,col.a); }
