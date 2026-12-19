shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled;
uniform sampler2D depth_map : hint_depth_texture, repeat_disable, filter_nearest;
void vertex(){
	POSITION = vec4(VERTEX.xy,1.0,1.0);
}
void fragment(){
	vec2 px = 1.0 / VIEWPORT_SIZE;
	float d = texture(depth_map,SCREEN_UV).r;
	float edge = 0.0;
	for(int i=0; i<4; i++){
		vec2 offset = vec2(i==0?1.0:i==1?-1.0:0.0,i==2?1.0:i==3?-1.0:0.0);
		edge=max(edge,texture(depth_map,SCREEN_UV+offset*px).r-d);
	}
	ALBEDO=vec3(0.022,0.015,0.085);
	ALPHA=smoothstep(0.003,0.006,edge)*0.86;
}
