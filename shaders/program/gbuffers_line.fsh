
#include "/lib/common.glsl"

/* RENDERTARGETS: 0 */

uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;

in vec4 glcolor;
in vec3 worldPos;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

void main() {
    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);

    // World-anchored palette sweep every ~4 blocks.
    float t = fract((worldPos.x * 0.25) * flagArcScale(pal) + (worldPos.z * 0.25) * flagArcScale(pal));
    vec3 tint = flagGradient(pal, t);

    tint = mix(tint, vec3(1.0), 0.25);
    color = vec4(tint, glcolor.a);

    if (color.a < 0.05) {
        discard;
    }
}
