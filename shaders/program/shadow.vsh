
const float sunPathRotation = -40.0; // [-180 -170 -160 -150 -140 -130 -120 -110 -100 -90 -80 -70 -60 -50 -40 -30 -20 -10 0 10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180] Sun path rotation in degrees
const int shadowMapResolution = 1024; // [512 1024 2048 4096 8192] Shadow map resolution in texels. One value pack-wide.
const float shadowDistance = 96.0; // [64.0 72.0 80.0 88.0 96.0 104.0 112.0 120.0 128.0 136.0 144.0 152.0 160.0 176.0 192.0 208.0 224.0 240.0 256.0 272.0 288.0 304.0 320.0] Reach in blocks, one pack-wide value.
const int noiseTextureResolution = 64;

#include "/lib/common.glsl"
#include "/lib/shadow_distort.glsl"

uniform vec3 cameraPosition;

attribute vec4 mc_Entity;
#ifdef WAVING_FOLIAGE
attribute vec4 mc_midTexCoord;
#endif

out vec2 texcoord;
flat out int casterMat;

void main() {
	vec4 pos = gl_Vertex;
	int id = int(mc_Entity.x + 0.5);
	#ifdef WAVING_FOLIAGE
	if (id == 10100) {
		vec3 wpos = gl_Vertex.xyz + cameraPosition;
		if (gl_MultiTexCoord0.t < mc_midTexCoord.t) {
			pos.xyz += foliageWave(id, wpos);
		}
	} else if (id == 10101) {
		vec3 wpos = gl_Vertex.xyz + cameraPosition;
		pos.xyz += foliageWave(id, wpos);
	}
	gl_Position = gl_ModelViewProjectionMatrix * pos;
	#else
	gl_Position = ftransform();
	#endif

	gl_Position = vec4(shadowDistortClip(gl_Position.xyz), gl_Position.w);

	if (id == 10) {
		texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	} else {
		texcoord = vec2(0.0);
	}
	// block.properties 10 glass gets albedo tint in shadow.fsh.
	casterMat = id;
}
