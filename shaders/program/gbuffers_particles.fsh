
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,1,2,5 */

uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform float alphaTestRef = 0.1;
uniform vec3 sunPosition;
uniform vec3 cameraPosition;
uniform int isEyeInWater;
uniform mat4 gbufferModelViewInverse;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 worldPos;
in vec3 normal;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif
#if MC_VERSION < 11802
#define lightData gl_FragData[1]
#else
layout (location = 1) out vec4 lightData;
#endif
#if MC_VERSION < 11802
#define mask gl_FragData[2]
#else
layout (location = 2) out vec4 mask;
#endif
#if MC_VERSION < 11802
#define normalData gl_FragData[3]
#else
layout (location = 3) out vec4 normalData;
#endif

void main() {
    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);
    vec3 lmap = lmapSmooth(lightmap, lmcoord, pal);

    color = texture(gtexture, texcoord) * glcolor;
    color.rgb *= lmap;
    if (color.a < alphaTestRef) {
        discard;
    }

#ifdef PALETTE_PARTICLES
    float fieldScale = max(PARTICLE_GRADIENT_SCALE, 0.05);
    #if DIM_END
    vec3 pcol = flagReadableColor(pal, flagFieldAtStatic(worldPos, fieldScale), 0.22);
    float endLum = clamp(lightmapLuminance(color.rgb) * 1.70, 0.72, 2.4);
    color.rgb = pcol * endLum;
    #else
    #if DIM_OVERWORLD
    float field = flagFieldAt(worldPos, fieldScale);
    #else
    float field = flagFieldAtStatic(worldPos, fieldScale);
    #endif
    vec3 pcol = flagGradient(pal, field);
    pcol = max(pcol, vec3(0.08));
    float plum = lightmapLuminance(color.rgb);
    float litGain = clamp(plum / max(lightmapLuminance(pcol), 0.05), 0.25, 2.5);
    if (isEyeInWater == 1) {
        litGain = 1.0;
    }
    pcol *= litGain;
    color.rgb = pcol;
    #endif
#else
    // Off keeps the Nether tint steady.
    #if DIM_NETHER == 0
    float twilight = skyTwilightAmount(sunY);
    float night = skyNightAmount(sunY);
    color.rgb *= 1.0 + twilight * vec3(0.06, 0.02, -0.05);
    color.rgb *= 1.0 - night * vec3(0.08, 0.06, -0.08);
    #endif
#endif

#if DIM_NETHER
    float blockLight = decodeLightmap(lmcoord).x;
    float litBy = smoothstep(0.35, 1.0, blockLight);
    color.rgb *= 1.0 + litBy * 0.80;
    color.rgb *= mix(vec3(1.0), vec3(1.08, 0.90, 0.74), litBy * 0.55);
#endif

    lightData = vec4(pow(max(lmap, vec3(0.0)), vec3(2.2)), length(worldPos - cameraPosition));
    mask = vec4(0.0, 0.0, 0.0, decodeLightmap(lmcoord).y);
    // composite.fsh exempts particles from that tint.
    normalData = vec4(normalize(normal), 7.0);
}
