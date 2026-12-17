
#include "/lib/common.glsl"
#include "/lib/taa.glsl"
uniform float viewWidth;
uniform float viewHeight;

uniform vec3 cameraPosition;

out vec2 lmcoord;
out vec2 texcoord;
out vec4 glcolor;
out vec3 normal;
out vec3 worldPos;

void main() {
	gl_Position = taaApply(ftransform(), vec2(viewWidth, viewHeight));
	texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
	glcolor = gl_Color;
	normal = normalize(gl_NormalMatrix * gl_Normal);
	worldPos = gl_Vertex.xyz + cameraPosition;
}
