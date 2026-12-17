
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,1,2,5 */

uniform sampler2D lightmap;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;

in vec2 lmcoord;
in vec4 glcolor;
in vec3 worldPos;
in vec3 normal;
flat in int mat;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif
#if MC_VERSION < 11802
#define lightData gl_FragData[1]
#else
layout (location = 1) out vec4 lightData;
#endif
#if MC_VERSION < 11802
#define mask gl_FragData[2]
#else
layout (location = 2) out vec4 mask;
#endif
#if MC_VERSION < 11802
#define normalData gl_FragData[3]
#else
layout (location = 3) out vec4 normalData;
#endif

void main() {
	float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
	int pal = activeFlagPalette(sunY);

	vec3 albedo = glcolor.rgb;
#ifdef DISTANT_HORIZONS_TEXTURES
	if (dh_hasTexture()) {
		albedo = dh_sampleTexture().rgb;
	}
#endif

	vec3 lmap = (lmcoord.x <= 0.001 && lmcoord.y <= 0.001) ? vec3(1.0) : lmapSmooth(lightmap, lmcoord, pal);
	color = vec4(albedo * lmap, 1.0);

#ifdef VOLUMETRIC_CLOUDS
	if (mat == DH_BLOCK_UNKNOWN && worldPos.y >= 180.0) discard;
#endif

#if DIM_OVERWORLD
	float twilight = pow(clamp(1.0 - abs(sunY * 3.0), 0.0, 1.0), 2.0);
	float night = 1.0 - smoothstep(-0.12, 0.0, sunY);

	color.rgb *= 1.0 + twilight * vec3(0.06, 0.02, -0.05);
	color.rgb *= 1.0 - night * vec3(0.08, 0.06, -0.08);
#endif

	if (mat == DH_BLOCK_ILLUMINATED || mat == DH_BLOCK_LAVA) {
		color.rgb *= 2.5;
		lightData = vec4(1.0);
		mask = vec4(0.0, 0.0, 0.0, 0.0);
		normalData = vec4(normalize(normal), 9.0);
		return;
	}

	lightData = vec4(pow(max(lmap, vec3(0.0)), vec3(2.2)), 1.0);
	mask = vec4(0.0, 0.0, 0.0, decodeLightmap(lmcoord).y);
	normalData = vec4(normalize(normal), 0.0);
}
