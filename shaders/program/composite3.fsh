
#include "/lib/common.glsl"

/* RENDERTARGETS: 7 */

uniform sampler2D depthtex0;
uniform sampler2D colortex2;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 fogColor;
uniform float rainStrength;
uniform int isEyeInWater;

in vec2 texcoord;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

vec3 screenToView(vec2 uv, float depth) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    return v.xyz / v.w;
}

void main() {
#if RS_VOLUMETRIC_CLOUDS == 1
    if (isEyeInWater != 0) {
        color = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }
    float cloudMask = texture(colortex2, texcoord).g;
    if (cloudMask > 0.5) {
        color = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    vec3 viewDir = normalize(screenToView(texcoord, 1.0));
    vec3 wdir = normalize((gbufferModelViewInverse * vec4(viewDir, 0.0)).xyz);
    float midRel = CLOUD_MID - cameraPosition.y;
    float depth = texture(depthtex0, texcoord).r;
    float sceneDist = (depth >= 0.9999) ? 1e9 : length(screenToView(texcoord, depth));

    float slabT0, slabT1;
    if (!cloudSlabSpan(wdir, sceneDist, midRel, slabT0, slabT1)) {
        color = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);
    vec3 sunDirWorld = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);
    vec3 moonDirWorld = normalize((gbufferModelViewInverse * vec4(normalize(moonPosition), 0.0)).xyz);
    vec3 moonLight = cloudMoonLight(pal, sunY, moonDirWorld, rainStrength);

    color = cloudSlab(wdir, sceneDist, cameraPosition.y, sunY, pal, fogColor,
                      sunDirWorld, moonDirWorld, moonLight, rainStrength, cloudDither(gl_FragCoord.xy));
#else
    color = vec4(0.0, 0.0, 0.0, 1.0);
#endif
}
