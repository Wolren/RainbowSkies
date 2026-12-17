
#include "/lib/common.glsl"
#include "/lib/taa.glsl"
uniform float viewWidth;
uniform float viewHeight;


uniform vec3 cameraPosition;

out vec4 glcolor;
out vec3 worldPos;

void main() {
	gl_Position = taaApply(ftransform(), vec2(viewWidth, viewHeight));
	glcolor = gl_Color;
	worldPos = gl_Vertex.xyz + cameraPosition;
}
