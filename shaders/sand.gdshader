shader_type spatial;
varying vec3 wp;
uniform vec4 sand_color: source_color = vec4(0.88,0.75,0.53,1.0);
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	float grain=fract(sin(dot(floor(wp.xz*30.0),vec2(12.9898,78.233)))*43758.5453);
	float ripple=sin(wp.x*3.0+sin(wp.z))*0.004;
	ALBEDO=sand_color.rgb+grain*0.012+ripple;
	ROUGHNESS=0.95;
}
