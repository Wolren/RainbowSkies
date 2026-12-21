
#include "/lib/common.glsl"
#include "/lib/lava.glsl"

/*
const int colortex0Format = RGBA16F;
const int colortex1Format = RGBA16F;
const int colortex2Format = RGBA16F;
const int colortex3Format = RGBA16F;
const int colortex4Format = RGBA32F;
const int colortex5Format = RGBA16F;
const int colortex6Format = RGBA16F;
const int colortex7Format = RGBA16F;
const int colortex8Format = RGBA16F;
const int colortex9Format = RGBA16F;
const int colortex10Format = RGBA16F;
const int colortex11Format = RGBA16F;
const int colortex12Format = RGBA16F;
*/



/* RENDERTARGETS: 0,1,2,5 */

uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform float alphaTestRef = 0.1;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;
#ifdef PBR_ACTIVE
uniform sampler2D normals;
uniform sampler2D specular;
#endif

in vec2 lmcoord;
in vec2 texcoord;
in float localV;
in vec4 glcolor;
in vec3 worldPos;
in vec3 viewPos;
in vec3 normal;
flat in int mat;
#ifdef PBR_ACTIVE
in vec4 tangent;
#endif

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

float soulTexelAmt(vec3 albedo) {
    float mx = max(max(albedo.r, albedo.g), albedo.b);
    float mn = min(min(albedo.r, albedo.g), albedo.b);
    float dominance = smoothstep(0.0, 0.05, albedo.b - albedo.r * 1.15);
    float saturation = smoothstep(0.20, 0.35, mx - mn);
    float cyan = 1.0 - smoothstep(0.06, 0.20, abs(albedo.g - albedo.b));
    float bright = smoothstep(0.45, 0.62, lightmapLuminance(albedo));
    return dominance * saturation * cyan * bright * SOUL_PRIDE_STRENGTH;
}

float soulFieldCoord(float field) {
    return 0.55 + 0.45 * field;
}

#ifdef POM
#ifdef PBR_ACTIVE
#define POM_ACTIVE 1
#endif
#endif
#ifdef POM_ACTIVE

vec2 pomDisplaceUV(vec2 atlasUV, float localV, vec2 dTexX, vec2 dTexY) {
    vec3 T = normalize(tangent.xyz);
    vec3 N = normalize(normal);
    vec3 B = cross(T, N) * sign(tangent.w);
    vec3 V = normalize(-viewPos);
    vec3 Vt = vec3(dot(V, T), dot(V, B), dot(V, N));

    vec2 footprint = abs(dTexX) + abs(dTexY);
    vec2 heightTexel = 1.0 / vec2(textureSize(normals, 0));
    float spriteScale = footprint.y / max(fwidth(localV), 1e-5);
    if (!(spriteScale > 0.0) || spriteScale > 0.5) return atlasUV;
    if (!(Vt.z > 1e-4)) return atlasUV;

    float baseHeight = textureGrad(normals, atlasUV, dTexX, dTexY).a;
    if (baseHeight >= 1.0 - 1.0 / 255.0) return atlasUV;

    vec2 atlasOffset = -(Vt.xy / Vt.z) * (POM_DEPTH * spriteScale);
    vec2 reach = abs(atlasOffset) / max(heightTexel, footprint);
    if (max(reach.x, reach.y) < 0.5) return atlasUV;

    vec2 spriteLo = vec2(atlasUV.x - spriteScale, atlasUV.y - localV * spriteScale);
    vec2 spriteHi = spriteLo + vec2(spriteScale * 2.0, spriteScale);

    float stepH = 1.0 / float(POM_STEPS);
    vec2 stepUV = atlasOffset * stepH;
    vec2 uv = atlasUV;
    vec2 prevUV = atlasUV;
    float prevHeight = baseHeight;
    float prevRay = 1.0;
    for (int i = 1; i <= POM_STEPS; i++) {
        vec2 probe = clamp(atlasUV + stepUV * float(i), spriteLo, spriteHi);
        float height = textureGrad(normals, probe, dTexX, dTexY).a;
        float ray = 1.0 - stepH * float(i);
        if (height >= ray) {
            float below = prevRay - prevHeight;
            float span = height - prevHeight + stepH;
            return mix(prevUV, probe, clamp(below / max(span, 1e-5), 0.0, 1.0));
        }
        uv = probe;
        prevUV = probe;
        prevHeight = height;
        prevRay = ray;
    }
    return uv;
}
#endif

void main() {
    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);

    // Lava IDs 10068/10056 come from block.properties.
#if DIM_NETHER
    float lavaTag = (mat == 10068 || mat == 10056) ? 8.0 : 0.0;
#else
    float lavaTag = 0.0;
#endif
#ifdef CUSTOM_LAVA
    if (mat == 10068 || mat == 10056) {
        vec3 wNu = (gbufferModelViewInverse * vec4(normal, 0.0)).xyz;
        vec3 wN = (dot(wNu, wNu) < 0.001) ? vec3(0.0, 1.0, 0.0) : normalize(wNu);
        color.rgb = clamp(lavaSurface(worldPos, wN, frameTimeCounter, pal), 0.0, 3.0);

        lightData = vec4(1.0);
        mask = vec4(0.0, 0.0, 0.0, 1.0);
        normalData = vec4(0.0, 1.0, 0.0, 8.0);
        return;
    }
#endif

    #if DIM_SKY_LAVA == 0
    if (mat == 9) {
        vec4 etex = texture(gtexture, texcoord);
        if (etex.a * glcolor.a < alphaTestRef) {
            discard;
        }
        vec3 emit = etex.rgb * glcolor.rgb;
        float emitLum = lightmapLuminance(emit);
#ifdef SOUL_PRIDE
        float soulAmt = soulTexelAmt(emit);
        if (soulAmt > 0.001) {
    #if DIM_NETHER
            vec3 soul = avgFlagColor(pal);
    #else
            vec3 soul = max(flagGradient(pal, soulFieldCoord(flagFieldAt(worldPos, PARTICLE_GRADIENT_SCALE))), vec3(0.08));
    #endif
            emit *= mix(vec3(1.0), soul / max(lightmapLuminance(soul), 0.05), soulAmt);
        }
#endif
        color.rgb = emit * (1.15 + 1.35 * smoothstep(0.25, 0.85, emitLum)) * EMITTER_BRIGHTNESS;

        lightData = vec4(1.0);
        mask = vec4(0.0, 0.0, 0.0, 0.0);
        normalData = vec4(normalize(normal), 9.0);
        return;
    }

    if (mat == 10071) {
        vec4 ftex = texture(gtexture, texcoord);
        if (ftex.a * glcolor.a < alphaTestRef) {
            discard;
        }
        vec3 flame = ftex.rgb * glcolor.rgb;
        float flameLum = lightmapLuminance(flame);
    #ifdef FIRE_PRIDE
        #if DIM_NETHER
        float phase = flagFieldAtStatic(worldPos, PARTICLE_GRADIENT_SCALE);
        #else
        float phase = flagFieldAt(worldPos, PARTICLE_GRADIENT_SCALE);
        #endif
        vec3 fireHue = max(flagGradient(pal, fract(localV * 0.85 + phase)), vec3(0.10));
        float flameAmt = smoothstep(0.40, 0.70, flameLum);
        flame *= mix(vec3(1.0), fireHue / max(lightmapLuminance(fireHue), 0.05), FIRE_PRIDE_STRENGTH * flameAmt);
    #endif
        color.rgb = flame * (1.15 + 1.35 * smoothstep(0.25, 0.85, flameLum)) * EMITTER_BRIGHTNESS;

        lightData = vec4(1.0);
        mask = vec4(0.0, 0.0, 0.0, 0.0);
        normalData = vec4(normalize(normal), 9.0);
        return;
    }
    #endif

    #if DIM_SKY_LAVA == 0
    if (mat == 10) {
        vec4 gtex = texture(gtexture, texcoord);
        if (gtex.a * glcolor.a < alphaTestRef) {
            discard; // cutout
        }
        vec3 emit = gtex.rgb * glcolor.rgb;
        float emitLum = lightmapLuminance(emit);
        color.rgb = clamp(emit * (0.55 + 0.50 * smoothstep(0.15, 0.75, emitLum)), vec3(0.0), vec3(1.0));

        lightData = vec4(1.0);
        mask = vec4(0.0, 0.0, 0.0, 0.0);
        normalData = vec4(normalize(normal), 10.0);
        return;
    }
    #endif

    #if DIM_SKY_LAVA == 0
    if (mat == 11) {
        vec4 gtex = texture(gtexture, texcoord);
        if (gtex.a * glcolor.a < alphaTestRef) {
            discard; // cutout
        }
        vec3 emit = gtex.rgb * glcolor.rgb;
        float emitLum = lightmapLuminance(emit);
        vec3 lift = emit * (0.85 + 0.75 * smoothstep(0.25, 0.85, emitLum));

#if DIM_NETHER == 1
        vec3 acc = avgFlagColor(pal);
#else
#ifdef PRIDE_LIGHTS
        vec3 acc;
#else
        vec3 acc = avgFlagColor(pal);
#endif
#endif
        float amount = PRIDE_LIGHTS_STRENGTH;
#if DIM_NETHER
        #ifdef SOUL_PRIDE
        amount = mix(amount, 0.85, soulTexelAmt(emit));
        #endif
#else
        #ifdef PRIDE_LIGHTS
        acc = max(flagGradient(pal, flagFieldAt(worldPos, PARTICLE_GRADIENT_SCALE)), vec3(0.08));
        #endif
        #ifdef SOUL_PRIDE
        float soulAmt = soulTexelAmt(emit);
        if (soulAmt > 0.001) {
            float field = flagFieldAt(worldPos, PARTICLE_GRADIENT_SCALE);
            vec3 soulAcc = max(flagGradient(pal, soulFieldCoord(field)), vec3(0.08));
            acc = mix(acc, soulAcc, soulAmt);
            amount = mix(amount, 0.85, soulAmt);
        }
        #endif
#endif
        vec3 tintN = acc * emitLum / max(lightmapLuminance(acc), 0.05);
        color.rgb = mix(clamp(lift, vec3(0.0), vec3(1.6)), tintN, amount);

        lightData = vec4(1.0);
        mask = vec4(0.0, 0.0, 0.0, 0.0);
        normalData = vec4(normalize(normal), 11.0);
        return;
    }
    #endif

    vec2 texUV = texcoord;
    #ifdef POM_ACTIVE
    vec2 pomDx = dFdx(texcoord);
    vec2 pomDy = dFdy(texcoord);
    texUV = pomDisplaceUV(texcoord, localV, pomDx, pomDy);
    vec4 texel0 = textureGrad(gtexture, texUV, pomDx, pomDy);
    #else
    vec4 texel0 = texture(gtexture, texUV);
    #endif
    color = texel0 * glcolor;
    vec3 lmap = lmapSmooth(lightmap, lmcoord, pal);
    color.rgb *= lmap;

#if DIM_END
    if (mat == 10102) {
        color.rgb = flagTintLuma(color.rgb, pal, worldPos, 1.35, flagTintAmount(0.38));
    }
    if (mat == 10103) {
        vec3 worldNormal = normalize((gbufferModelViewInverse * vec4(normalize(normal), 0.0)).xyz);
        vec3 eyeDir = normalize((gbufferModelViewInverse * vec4(-viewPos, 0.0)).xyz);
        float rim = pow(1.0 - clamp(abs(dot(worldNormal, eyeDir)), 0.0, 1.0), 2.4);
        vec3 rimHue = flagReadableColor(pal, flagFieldAt(worldPos, 1.15), 0.30);
        color.rgb += rimHue * (0.030 + rim * 0.50);
    }
#endif

#ifdef REDSTONE_PRIDE
    if (mat == 10069) {
        float wirePow = clamp((glcolor.r - 0.4) / 0.6, 0.0, 1.0);
        vec3 wireHue = max(flagGradient(pal, wirePow), vec3(0.10));
        vec3 wireLit = color.rgb;
        color.rgb = wireHue * (lightmapLuminance(wireLit) / max(lightmapLuminance(wireHue), 0.05));
        color.rgb = mix(wireLit, color.rgb, REDSTONE_PRIDE_STRENGTH);
    }
#endif

    #if DIM_NETHER
    if (mat == 10005) {
        vec3 stemTex = texel0.rgb * glcolor.rgb;
        float stemLum = lightmapLuminance(stemTex);
        color.rgb = min(color.rgb * (1.0 + 0.40 * smoothstep(0.30, 0.80, stemLum)), vec3(1.10));
    }
    #endif

    float texAlpha = textureLod(gtexture, texUV, 0.0).a;
    bool isGlass = (texAlpha > 0.01 && texAlpha < 0.9);

    if (color.a < alphaTestRef && !isGlass) {
        discard;
    }

    #if DIM_OVERWORLD
    float twilight = skyTwilightAmount(sunY);
    float night = skyNightAmount(sunY);

    color.rgb *= 1.0 + twilight * vec3(0.06, 0.02, -0.05);
    color.rgb *= 1.0 - night * vec3(0.08, 0.06, -0.08);
    #endif

    vec3 shadeNormal = normalize(normal);
    bool pbrEmissive = false;
    float pbrRough = 1.0;
    float pbrRefl = 0.0;
    #ifdef PBR_ACTIVE
    {
        #ifdef POM_ACTIVE
        vec4 nrmTex = textureGrad(normals, texUV, pomDx, pomDy);
        vec4 spcTex = textureGrad(specular, texUV, pomDx, pomDy);
        #else
        vec4 nrmTex = texture(normals, texcoord);
        vec4 spcTex = texture(specular, texcoord);
        #endif
        float emission;
        pbrApply(nrmTex, spcTex, tangent,
                 shadeNormal, color.rgb, pbrRough, pbrRefl, emission, wetness);
        if (emission > 0.001) {
            color.rgb += color.rgb * emission * 1.6;
            pbrEmissive = true;
        }
        #ifdef PBR_SSS
        float sss = pbrSubsurface(spcTex);
        if (sss > 0.01) {
            float back = max(-dot(normalize(sunPosition), shadeNormal), 0.0);
            float sky = decodeLightmap(lmcoord).y;
            color.rgb += color.rgb * (sss * back * sky * 0.9 * PBR_SSS_STRENGTH);
        }
        #endif
    }
    #endif


    if (isGlass) {
        if (length(viewPos) < 32.0) {
            color.a = max(color.a, 0.35);
            float gx = fract(worldPos.x / 6.0);
            float gz = fract(worldPos.z / 6.0);
            vec3 glass = flagGradient(pal, fract(gx * 0.5 + gz * 0.5));
            color.rgb = mix(color.rgb, glass, 0.55);
        }
    }
    lightData = vec4(pow(max(lmap, vec3(0.0)), vec3(2.2)), pbrRough);
    mask = vec4(0.0, 0.0, pbrRefl, decodeLightmap(lmcoord).y);
    if (pbrEmissive) {
        lightData = vec4(1.0);
        mask = vec4(0.0, 0.0, 0.0, 0.0);
    }
    normalData = vec4(shadeNormal, isGlass ? 1.0 : lavaTag);
}
