shader_type sky;
uniform vec3 zenith : source_color;
uniform vec3 horizon : source_color;
uniform float darkness=0.0;
uniform float coverage=0.55;
float hash(vec2 p){
	vec3 v=fract(p.xyx*vec3(0.1031,0.1030,0.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 p) {
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.0),f.x),f.y);
}
float terrain(vec2 p){
	float n=0.0;
	float a=0.5;
	for(int i=0;i<6;i++){
		n+=noise(p)*a;
		p=mat2(vec2(1.7,1.21),vec2(-1.21,1.7))*p+4.3;
		a*=0.5;
	}
	return n;
}
void sky(){
	vec3 v=EYEDIR;
	float height=max(v.y,0.0);
	vec3 col=mix(horizon,zenith,1.0-exp(-height*3.38));
	if(v.y>0.015){
		float n=terrain(v.xz/(height+0.041)*1.55);
		float cloud=smoothstep(coverage-0.15,coverage+0.19,n)*smoothstep(0.014,0.22,height);
		col=mix(col,mix(horizon,vec3(1.0,0.984,0.96),0.62)*(1.14-0.21*n),cloud*(0.92-0.87*darkness));
		if(LIGHT0_ENABLED){
			float d=max(dot(v,LIGHT0_DIRECTION),0.0);
			col+=LIGHT0_COLOR*(0.42*pow(d,11.0)+0.8*pow(d,280.0)+1.8*smoothstep(0.99983,0.99991,d))*(1.0-darkness);
		}
	}
	if(v.y<0.21){
		for(int j=0;j<3;j++){
			float k=float(j);
			float ridge=terrain(v.xz*(4.7+k*1.8)+k*11.2);
			float peak=ridge*0.205+0.033-0.036*k;
			vec3 rock=mix(horizon,vec3(0.153,0.242,0.323)*(1.0-darkness*0.91),0.43+0.19*k);
			rock+=0.098*smoothstep(0.122,0.171,peak)*smoothstep(peak-0.028,peak,height)*(1.0-darkness);
			col=mix(col,rock,1.0-smoothstep(peak-0.001,peak+0.001,v.y));
		}
	}
	if(v.y<0.0)col=mix(col,vec3(0.1,0.11,0.14),smoothstep(0.0,0.16,-v.y));
	COLOR=col;
}
