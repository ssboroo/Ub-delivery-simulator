shader_type spatial;
uniform float darkness=0.0;
varying vec3 world;
varying vec3 facing;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	facing=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);
}
float hash(vec2 p){
	vec3 v=fract(p.xyx*vec3(0.1031,0.1030,0.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment(){
	vec2 q=vec2(abs(facing.x)>0.5?world.z:world.x,world.y);
	vec2 pane=q/vec2(1.92,3.3)+vec2(0.0,-0.21);
	float seed=hash(floor(pane)+floor(world.xz/30.0));
	float f=abs(fract(pane.x)-0.5);
	float border=smoothstep(0.469,0.486,f);
	float inner=1.0-smoothstep(0.008,0.018,f);
	float frame=max(border,0.68*inner);
	float shade=step(seed*0.85+0.22,fract(pane.y));
	float far=smoothstep(40.0,115.0,length(VERTEX));
	vec3 reflected=reflect(normalize(world-CAMERA_POSITION_WORLD),facing);
	float h=reflected.y+0.022*seed;
	float skyline=hash(floor(reflected.xz*15.0))*0.19+0.08;
	float light=smoothstep(skyline-0.13,skyline+0.12,h);
	vec3 glass=mix(vec3(0.092,0.149,0.185),vec3(0.343,0.513,0.625),light);
	glass+=vec3(0.098,0.093,0.085)*(shade+seed);
	glass=mix(glass,vec3(0.52,0.56,0.569),frame*(1.0-far*0.82));
	ALBEDO=glass;
	ROUGHNESS=0.39+frame*0.26;
	METALLIC=0.09;
	SPECULAR=0.12;
	vec3 light_color=mix(vec3(0.95,0.53,0.23),vec3(1.0,0.91,0.72),seed);
	EMISSION=light_color*(1.0-frame)*darkness*(1.0-shade*0.65)*step(0.67,seed);
}
