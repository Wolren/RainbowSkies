
#include "/lib/common.glsl"

/* RENDERTARGETS: 0 */

uniform sampler2D gtexture;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;

in vec2 texcoord;
in vec4 glcolor;
in vec3 worldPos;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

void main() {
    color = texture(gtexture, texcoord) * glcolor;
#ifdef PRIDE_GLINT
    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);
#if DIM_OVERWORLD
    vec3 tint = flagFieldColor(pal, worldPos, 8.0);
#else
    vec3 tint = flagFieldColorStatic(pal, worldPos, 8.0);
#endif
    tint /= max(max(tint.r, max(tint.g, tint.b)), 0.05);
    color.rgb *= mix(vec3(1.0), tint, 0.75) * PRIDE_GLINT_STRENGTH;
#endif
}
