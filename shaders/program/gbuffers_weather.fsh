
#include "/lib/common.glsl"

/* RENDERTARGETS: 0 */

uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform float alphaTestRef = 0.1;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

void main() {
#if DIM_RAIN == 0
    color = texture(gtexture, texcoord) * glcolor;
    color.rgb *= lmapSmooth(lightmap, lmcoord, activeFlagPalette(sunElevation(gbufferModelViewInverse, sunPosition)));
    if (color.a < alphaTestRef) {
        discard;
    }
    return;
#endif
    color = texture(gtexture, texcoord) * glcolor;
    color.rgb *= lmapSmooth(lightmap, lmcoord, activeFlagPalette(sunElevation(gbufferModelViewInverse, sunPosition)));
    if (color.a < alphaTestRef) {
        discard;
    }
    // 1.21.11 rain streaks bake blue.
    float blueOver = color.b - max(color.r, color.g);
    float rainFlag = clamp(blueOver * 2.5, 0.0, 1.0);
    float grey = (color.r + color.g + color.b) * 0.333;
    color.rgb = mix(color.rgb, vec3(grey), rainFlag);

    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);
    float hue = fract(texcoord.y * 3.0 + texcoord.x);
    vec3 pride = flagGradient(pal, hue) * 1.15;
    color.rgb = mix(color.rgb, pride, rainFlag * 0.65);
}
