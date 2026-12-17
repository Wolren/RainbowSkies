
#if MC_VERSION < 11802
#define outCascade gl_FragData[0]
#else
layout (location = 0) out vec4 outCascade;
#endif

uniform sampler2D colortex16;
uniform sampler2D colortex17;

in vec2 texcoord;

#include "/lib/common.glsl"

#if RC_GI_FINAL_A
    #define RC_TARGET colortex16
#else
    #define RC_TARGET colortex17
#endif

void main() {
    outCascade = vec4(0.0);

#ifdef RC_GI
    ivec2 texel = ivec2(gl_FragCoord.xy);
    ivec2 res = textureSize(RC_TARGET, 0);
    ivec2 grid = res / RC_GI_PROBE_SPACING;

    ivec2 ray = texel / grid;
    ivec2 probe = texel % grid;

    vec3 sum = vec3(0.0);
    for (int dy = -2; dy <= 2; dy++) {
        for (int dx = -2; dx <= 2; dx++) {
            ivec2 np = clamp(probe + ivec2(dx, dy), ivec2(0), grid - 1);
            sum += texelFetch(RC_TARGET, ray * grid + np, 0).rgb;
        }
    }
    // Iris flips RC_TARGET between reads and writes.
    outCascade = vec4(sum / 25.0, 1.0);
#endif
}
