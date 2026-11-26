shader_type spatial;
render_mode cull_disabled;
varying vec3 world_pos;
void vertex() {
	world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	NORMAL=normalize(vec3(cos(world_pos.x*0.8+TIME)*0.045,1.0,sin(world_pos.z*0.9-TIME*0.8)*0.045));
}
void fragment() {
	float waves=sin(world_pos.x*0.9+world_pos.z*0.35+TIME)*0.65+sin(world_pos.z*1.6-world_pos.x*0.22-TIME*0.8)*0.35;
	float bands=sin(world_pos.x*0.013+world_pos.z*0.009)*0.5+0.5;
	float glints=smoothstep(0.86,0.99,waves)*0.12;
	ALBEDO=mix(vec3(0.008,0.29,0.38),vec3(0.035,0.61,0.51),bands)+glints;
	ROUGHNESS=0.24;
	SPECULAR=0.65;
}
