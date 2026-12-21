// Generated wrapper sets RENDERTARGETS for this level.
/*
const int colortex16Format = RGBA16F;
const int colortex17Format = RGBA16F;
*/

#if MC_VERSION < 11802
#define outCascade gl_FragData[0]
#else
layout (location = 0) out vec4 outCascade;
#endif

uniform sampler2D depthtex0;
uniform sampler2D colortex16;
uniform sampler2D colortex17;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform vec3 sunPosition;
uniform vec3 fogColor;

in vec2 texcoord;

#include "/lib/common.glsl"
#include "/lib/rc_voxel.glsl"
#include "/lib/rc_cascade.glsl"

#if RC_GI_WRITE_A
    #define RC_TARGET colortex16
#else
    #define RC_TARGET colortex17
#endif

#if RC_GI_SRC_A
    #define RC_SRC colortex16
#else
    #define RC_SRC colortex17
#endif

vec3 rcScreenToView(vec2 uv, float depth) {
    vec4 v = gbufferProjectionInverse * vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    return v.xyz / v.w;
}

void main() {
    outCascade = vec4(0.0);

#ifdef RC_GI
    ivec2 pixel = ivec2(gl_FragCoord.xy);

    ivec2 res = textureSize(RC_TARGET, 0);
    int raysPerDim = rcRaysPerDim(RC_LEVEL);
    ivec2 probeGridSize = rcProbeGridSize(res, RC_LEVEL);
    if (probeGridSize.x < 1 || probeGridSize.y < 1) return;

    ivec2 probeIndex = pixel % probeGridSize;
    ivec2 rayIndex = pixel / probeGridSize;

    vec2 probeUV = (vec2(probeIndex) + 0.5) / vec2(probeGridSize);
    float probeDepth = texture(depthtex0, probeUV).r;
    vec3 probePos = (gbufferModelViewInverse
                     * vec4(rcScreenToView(probeUV, probeDepth), 1.0)).xyz;

    vec2 rayUV = (vec2(rayIndex) + 0.5) / float(raysPerDim);
    vec3 rayDir = rcOctDecode(rayUV);

    float rcSunY = sunElevation(gbufferModelViewInverse, sunPosition);
    vec3 rcSunDir = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);
    int rcPal = activeFlagPalette(rcSunY);

    vec2 interval = rcIntervalRange(RC_LEVEL);

    vec3 hitPos, hitNormal;
    vec4 hitVoxel;
    bool hit = rcRayMarchVoxels(probePos, rayDir, interval.y,
                               hitPos, hitNormal, hitVoxel);

    vec3 radiance = vec3(0.0);

    if (hit) {
        radiance = hitVoxel.rgb;
    }
#if RC_LEVEL == RC_GI_CASCADE_COUNT - 1
    else {
        radiance = rcEnvColor(rayDir, rcSunDir, rcSunY, rcPal, fogColor);
    }
#else
    else {
        ivec2 upperProbeGridSize = rcProbeGridSize(res, RC_LEVEL + 1);

        vec2 dirCoord = rayUV * float(raysPerDim);
        vec2 dirFrac = fract(dirCoord);
        ivec2 dirBase = ivec2(floor(dirCoord));
        vec4 dirWeights = rcBilinearWeights(dirFrac);

        // 3D weights: wall-blocked probes carry zero weight.
        vec2 upperProbeCoord = probeUV * vec2(upperProbeGridSize) - 0.5;
        ivec2 upperProbeBase = ivec2(floor(upperProbeCoord));
        vec2 upperProbeFrac = fract(upperProbeCoord);

        ivec2 pc[4];
        for (int i = 0; i < 4; i++) {
            pc[i] = clamp(upperProbeBase + rcBilinearOffset(i),
                          ivec2(0), upperProbeGridSize - 1);
        }

        vec4 probeWeights;
        vec3 ppos[4];
        for (int i = 0; i < 4; i++) {
            vec2 uUV = (vec2(pc[i]) + 0.5) / vec2(upperProbeGridSize);
            ppos[i] = (gbufferModelViewInverse
                       * vec4(rcScreenToView(uUV, texture(depthtex0, uUV).r), 1.0)).xyz;
        }
        probeWeights = rcBilinearWeights(
            rcBilinear3dRatio(ppos, probePos, upperProbeFrac, 4));

        for (int p = 0; p < 4; p++) {
            for (int d = 0; d < 4; d++) {
                ivec2 upperRay = dirBase * 2 + rcBilinearOffset(d);
                ivec2 texel = clamp(upperRay * upperProbeGridSize + pc[p], ivec2(0), res - 1);
                radiance += texelFetch(RC_SRC, texel, 0).rgb
                          * dirWeights[d] * probeWeights[p];
            }
        }
    }
#endif

    outCascade = vec4(radiance, 1.0);
#endif
}
