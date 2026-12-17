
#include "/lib/common.glsl"
#include "/lib/taa.glsl"

uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 dhProjection;
uniform vec3 cameraPosition;
uniform float viewWidth;
uniform float viewHeight;

flat out int mat;
out vec2 lmcoord;
out vec4 glcolor;
out vec3 worldPos;
out vec3 normal;

void main() {
	vec4 position = gbufferModelViewInverse * gl_ModelViewMatrix * gl_Vertex;
	gl_Position = taaApply(dhProjection * gbufferModelView * position, vec2(viewWidth, viewHeight));

	mat = dhMaterialId;
	lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord2).xy;
	normal = normalize(gl_NormalMatrix * gl_Normal);
	worldPos = position.xyz + cameraPosition;
	glcolor = gl_Color;
}
