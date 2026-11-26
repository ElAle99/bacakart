shader_type spatial;
varying vec3 wp;
uniform vec4 asphalt: source_color = vec4(0.29,0.33,0.36,1.0);
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	float grain=hash(floor(wp.xz*45.0));
	float patches=sin(wp.x*0.4)*sin(wp.z*0.6)*0.004;
	ALBEDO=asphalt.rgb+(grain-0.5)*0.018+patches;
	ROUGHNESS=0.84;
}
