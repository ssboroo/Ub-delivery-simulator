shader_type spatial;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool sidewalk=false;
uniform vec4 headlamp=vec4(0.0);
uniform float rain=0.0;
uniform float darkness=0.0;
varying vec3 world;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
float seam(float x,float w){
	return 1.0-smoothstep(w,w+max(fwidth(x),0.002),abs(fract(x+0.5)-0.5));
}
void fragment(){
	vec2 p=world.xz;
	float grain=texture(grit,p/8.0).r;
	float variation=texture(grit,p/110.0).r;
	float stains=texture(grit,p/35.0).r;
	vec2 block=abs(mod(p+50.0,100.0)-50.0);
	float edge=min(block.x,block.y);
	float near=1.0-smoothstep(15.0,52.0,length(VERTEX));
	if(sidewalk){
		vec2 q=p*vec2(1.5,2.2);
		q.x+=0.5*mod(floor(q.y),2.0);
		vec2 coord=abs(fract(q)-vec2(0.5));
		float line=smoothstep(0.45,0.498,max(coord.x,coord.y));
		float tile=textureLod(grit,floor(q)/384.0,0.0).r;
		float shade=0.425+0.1*grain+0.085*tile+0.055*variation-0.064*near*line;
		vec3 base=vec3(shade,shade*0.989,shade*0.967);
		ALBEDO=base;
		ROUGHNESS=0.93-0.37*rain;
		SPECULAR=0.15;
	}else{
		float track=abs(mod(edge,4.5)-2.25);
		float wear=smoothstep(0.0,0.48,abs(track-0.84));
		float curb=1.0-0.38*smoothstep(8.48,9.34,edge);
		float damp=rain*smoothstep(0.17,0.66,stains*0.72+variation*0.4);
		float value=0.205+grain*0.099+variation*0.052+stains*0.032+0.025*wear;
		value-=0.06*near*min(1.0,seam(p.x/10.6+0.024*variation,0.001)+seam(p.y/13.5+0.014*stains,0.001));
		ALBEDO=value*vec3(0.872,0.934,1.0)*curb*(1.0-0.43*damp);
		ROUGHNESS=mix(0.81+grain*0.12,0.115,damp);
		SPECULAR=0.27+0.65*damp;
		vec2 lamp=vec2(edge-7.3,mod(max(block.x,block.y),44.0)-28.0);
		float pool=exp(-dot(lamp,lamp)*0.055);
		vec2 rel=p-headlamp.xy;
		vec2 dir=headlamp.zw;
		float ahead=dot(rel,dir);
		float across=abs(dot(rel,vec2(-dir.y,dir.x)));
		float width=max(0.5,0.18*ahead+0.6);
		float beam=exp(-pow(abs(across-0.8)/width,2.0));
		beam*=smoothstep(0.3,5.0,ahead)*(1.0-smoothstep(7.0,24.0,ahead));
		EMISSION=vec3(0.32,0.209,0.097)*pool*darkness+vec3(0.427,0.393,0.318)*beam*darkness*(0.54+0.61*grain);
	}
}
