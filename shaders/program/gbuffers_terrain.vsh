
#include "/lib/common.glsl"
#include "/lib/taa.glsl"
uniform float viewWidth;
uniform float viewHeight;

uniform vec3 cameraPosition;

attribute vec4 mc_Entity;
#ifdef PBR
attribute vec4 at_tangent;
#endif
#ifdef WAVING_FOLIAGE
attribute vec4 mc_midTexCoord;
#endif

out vec2 lmcoord;
out vec2 texcoord;
out float localV;
out vec4 glcolor;
out vec3 worldPos;
out vec3 viewPos;
out vec3 normal;
flat out int mat;
#ifdef PBR
out vec4 tangent;
#endif

void main() {
	worldPos = gl_Vertex.xyz + cameraPosition;

	vec4 pos = gl_Vertex;
	#ifdef WAVING_FOLIAGE
	int waveId = int(mc_Entity.x + 0.5);
	if (waveId == 10100) {
		if (gl_MultiTexCoord0.t < mc_midTexCoord.t) {
			pos.xyz += foliageWave(waveId, worldPos);
		}
	} else if (waveId == 10101) {
		pos.xyz += foliageWave(waveId, worldPos);
	}
	#endif

	#ifdef WAVING_FOLIAGE
	gl_Position = taaApply(gl_ProjectionMatrix * (gl_ModelViewMatrix * pos), vec2(viewWidth, viewHeight));
	#else
	gl_Position = taaApply(ftransform(), vec2(viewWidth, viewHeight));
	#endif

	texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	localV = gl_MultiTexCoord0.t;
	lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
	glcolor = gl_Color;
	viewPos = (gl_ModelViewMatrix * vec4(gl_Vertex.xyz, 1.0)).xyz;
	normal = normalize(gl_NormalMatrix * gl_Normal);
	#ifdef PBR
	tangent = vec4(normalize(gl_NormalMatrix * at_tangent.xyz), at_tangent.w);
	#endif

	mat = int(mc_Entity.x + 0.5);
	// Block IDs: 10001/10002 hot, 10003 glim, 10004 tinted-glow, 10071 unmapped.
	if (mat == 10001 || mat == 10002) {
		mat = 9;
	} else if (mat == 10003) {
		mat = 10;
	} else if (mat == 10004) {
		mat = 11;
	}
}
