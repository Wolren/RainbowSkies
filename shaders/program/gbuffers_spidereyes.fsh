
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,5 */

uniform sampler2D gtexture;
uniform float alphaTestRef = 0.1;
#ifdef PRIDE_EYES
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;
#endif

in vec2 texcoord;
in vec4 glcolor;
in vec3 normal;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif
#if MC_VERSION < 11802
#define normalData gl_FragData[1]
#else
layout (location = 1) out vec4 normalData;
#endif

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef) {
        discard;
    }
#ifdef PRIDE_EYES
    {
        int pal = activeFlagPalette(sunElevation(gbufferModelViewInverse, sunPosition));
        vec3 tint = max(flagGradient(pal, fract(texcoord.x * 0.5 + texcoord.y * 0.5 + frameTimeCounter * 0.02)), vec3(0.08));
        tint /= max(lightmapLuminance(tint), 0.05);
        color.rgb = mix(color.rgb, color.rgb * tint, 0.6 * PRIDE_EYES_STRENGTH);
    }
#endif
    normalData = vec4(normalize(normal), 6.0);
}
