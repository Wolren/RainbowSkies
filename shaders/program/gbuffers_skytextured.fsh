
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,2 */

uniform sampler2D gtexture;
uniform float alphaTestRef = 0.1;
uniform int renderStage;
uniform vec3 sunPosition;
uniform float viewWidth;
uniform float viewHeight;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform float rainStrength;

in vec2 texcoord;
in vec4 glcolor;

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

#if DIM_SKY_LAVA
vec3 skytexScreenToView(vec2 uv) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    return v.xyz / v.w;
}
#endif

void main() {
#if DIM_SKY_LAVA
    vec2 uv = gl_FragCoord.xy / vec2(viewWidth, viewHeight);
    vec3 wdir = normalize((gbufferModelViewInverse * vec4(normalize(skytexScreenToView(uv)), 0.0)).xyz);
    int pal = activeFlagPalette(sunElevation(gbufferModelViewInverse, sunPosition));
    vec3 chamber = endAuroraSky(wdir, frameTimeCounter, pal);
    color = vec4(chamber, 1.0);
    mask = vec4(0.0);
#else
#ifdef CELESTIAL_DISCS
    // Sun and moon come from lib/celestial.glsl.
    discard;
#endif
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef || max(color.r, max(color.g, color.b)) < 0.02) {
        discard;
    }

    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    float twilight = skyTwilightAmount(sunY);

    if (renderStage == MC_RENDER_STAGE_SUN) {
        color.rgb *= vec3(1.12, 0.94, 0.78);
        color.rgb *= 1.0 + twilight * vec3(0.25, 0.05, -0.10);
    } else if (renderStage == MC_RENDER_STAGE_MOON) {
        color.rgb *= vec3(0.86, 0.92, 1.05);
    }
    color.rgb *= 1.0 - smoothstep(0.10, 0.80, rainStrength) * 0.88;
    mask = vec4(0.0);
#endif
}
