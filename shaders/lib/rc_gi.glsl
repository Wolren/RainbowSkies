
#ifdef RC_GI

#include "/lib/rc_cascade.glsl"

uniform sampler2D colortex16;
uniform sampler2D colortex17;

// Cascade count lives in lib/common.glsl.
vec3 rcCascadeFetch(ivec2 texel, ivec2 res) {
    texel = clamp(texel, ivec2(0), res - 1);
#if RC_GI_FINAL_A
    return texelFetch(colortex16, texel, 0).rgb;
#else
    return texelFetch(colortex17, texel, 0).rgb;
#endif
}

vec3 rcIndirectAt(vec2 uv, vec3 nWorld) {
    ivec2 res = textureSize(colortex16, 0);
#if RC_GI_FINAL_A == 0
    res = textureSize(colortex17, 0);
#endif
    ivec2 grid = res / RC_GI_PROBE_SPACING;

    vec2 probeCoord = uv * vec2(grid) - 0.5;
    ivec2 probeBase = ivec2(floor(probeCoord));
    vec4 probeWeights = rcBilinearWeights(fract(probeCoord));

    ivec2 pc[4];
    for (int p = 0; p < 4; p++) {
        pc[p] = clamp(probeBase + rcBilinearOffset(p), ivec2(0), grid - 1);
    }

    const int raysPerDim = 4;

    vec3 irradiance = vec3(0.0);
    for (int y = 0; y < raysPerDim; y++) {
        for (int x = 0; x < raysPerDim; x++) {
            ivec2 ray = ivec2(x, y);
            vec3 L = rcOctDecode((vec2(ray) + 0.5) / float(raysPerDim));
            float ndl = max(dot(nWorld, L), 0.0);
            if (ndl <= 0.0) continue;

            vec3 radiance = vec3(0.0);
            for (int p = 0; p < 4; p++) {
                radiance += rcCascadeFetch(ray * grid + pc[p], res) * probeWeights[p];
            }
            irradiance += radiance * ndl;
        }
    }
    return irradiance / float(raysPerDim * raysPerDim);
}

#endif  // RC_GI
