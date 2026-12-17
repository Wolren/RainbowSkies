
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,2,5 */

uniform sampler2D lightmap;
uniform sampler2D depthtex0;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;
uniform float viewWidth;
uniform float viewHeight;

in vec2 lmcoord;
in vec4 glcolor;
in vec3 worldPos;
in vec3 normal;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif
#if MC_VERSION < 11802
#define mask gl_FragData[1]
#else
layout (location = 1) out vec4 mask;
#endif
#if MC_VERSION < 11802
#define normalData gl_FragData[2]
#else
layout (location = 2) out vec4 normalData;
#endif

void main() {
	if (texture(depthtex0, gl_FragCoord.xy / vec2(viewWidth, viewHeight)).r < 1.0) discard;

	float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
	int pal = activeFlagPalette(sunY);

	vec3 lmap = (lmcoord.x <= 0.001 && lmcoord.y <= 0.001) ? vec3(1.0) : lmapSmooth(lightmap, lmcoord, pal);
	color = vec4(glcolor.rgb * (lmap * 1.15 + 0.10), 1.0);
	mask = vec4(1.0, 0.0, 0.3, 1.0);
	normalData = vec4(normalize(normal), 5.0);
}
