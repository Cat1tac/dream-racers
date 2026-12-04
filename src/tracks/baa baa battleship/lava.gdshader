shader_type spatial;
render_mode unshaded;

uniform sampler2D noise_tex;
uniform sampler2D color;
uniform float scale = 1.0;
uniform float displacement = 1.0;
uniform vec2 speed;


void vertex() {
	vec3 pos = VERTEX;
	vec4 noise = texture(noise_tex, (UV * scale) + -sin(TIME * speed));
	pos.y += noise.r * displacement; 
	VERTEX = pos;
}

void fragment() {
	vec4 noise = texture(noise_tex, (UV * scale) + -sin(TIME * speed));
	vec4 gradient = texture(color, noise.xy);
	ALBEDO = gradient.rgb;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
