shader_type spatial;
render_mode unshaded, depth_draw_never;
void fragment(){
	vec2 p=abs(UV*2.0-1.0);
	ALBEDO=vec3(0.009,0.013,0.024);
	ALPHA=0.76*(1.0-smoothstep(0.04,1.0,dot(p,p)));
}
