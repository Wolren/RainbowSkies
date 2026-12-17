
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
#if DIM_RAIN == 0
    discard;
#endif
    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);
    float t = fract(worldPos.y / 8.0);
    vec3 tint = flagGradient(pal, t);

    color = vec4(glcolor.rgb * tint, glcolor.a);
}
