
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,2,5 */

uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform sampler2D depthtex0;
uniform float alphaTestRef = 0.1;
uniform vec3 sunPosition;
uniform vec3 fogColor;
uniform float rainStrength;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 worldPos;
in vec3 viewPos;
in vec3 sunVec;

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
#if MC_VERSION < 11802
#define normalData gl_FragData[2]
#else
layout (location = 2) out vec4 normalData;
#endif

float viewDist(vec2 uv, float depth) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    return length(v.xyz / v.w);
}

float waterHeight(vec2 wpos, vec2 offset) {
    vec2 wind = vec2(frameTimeCounter) * 0.5 * WATER_WAVE_SPEED;
    offset /= 256.0;
    float noiseA = vnoiseH((wpos - wind) / 256.0 + offset);
    float noiseB = vnoiseH((wpos + wind) / 48.0 + offset);
    return mix(noiseA, noiseB, 0.5);
}

vec3 waterNormalWorld(vec3 wpos, float strength) {
    vec2 off = vec2(1.0, 0.0);
    float h0 = waterHeight(wpos.xz, off);
    float h1 = waterHeight(wpos.xz, -off);
    float h2 = waterHeight(wpos.xz, off.yx);
    float h3 = waterHeight(wpos.xz, -off.yx);

    float xDelta = (h1 - h0) * strength;
    float yDelta = (h3 - h2) * strength;
    return normalize(vec3(-xDelta, 1.0, -yDelta));
}

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef) {
        discard;
    }


    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    float day = skyDayAmount(sunY);
    float skyBlendW = smoothstep(0.02, 0.20, decodeLightmap(lmcoord).y);
    float sunYW = mix(0.35, sunY, skyBlendW);
    float dayW = mix(1.0, day, skyBlendW);
    int pal = activeFlagPalette(sunYW);

    vec3 nViewPos = normalize(viewPos);                 // camera gives fragment
    vec3 upVec = normalize(gbufferModelView[1].xyz);    // world up in view space

    vec3 n = normalize(mat3(gbufferModelView) * waterNormalWorld(worldPos, WATER_WAVE_STRENGTH));

    float upDot = dot(upVec, nViewPos);
    float fres = clamp(1.0 + upDot, 0.0, 1.0);
    fres = fres * fres;
    fres = fres * fres;
    fres = fres * 0.95 + 0.05;
    fres = max(fres, 0.30);

    fres *= 1.0 - smoothstep(0.0, 0.35, upDot);

    float surfDist = length(viewPos);
    float reflFade = 1.0 - smoothstep(128.0, 384.0, surfDist);
    float reflAmt = fres * reflFade;
    if (pal == 34) reflAmt = max(reflAmt, 0.65 * reflFade);
    vec3 skyRefl;
#if DIM_WATER
    skyRefl = vec3(0.0);
    if (reflAmt > 0.0) {
        vec3 r = reflect(nViewPos, n);
        vec3 rWorld = normalize((gbufferModelViewInverse * vec4(r, 0.0)).xyz);
        vec3 sunDirWorld = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);
        skyRefl = flagSkyColor(rWorld, sunDirWorld, pal, sunYW, 1.7 * WATER_REFLECTION_STRENGTH, fogColor);
        skyRefl = skyWeather(skyRefl, rWorld, sunYW, rainStrength);
    }
#else
    // Water in other dimensions reflects its own sky.
    skyRefl = mix(vec3(0.02, 0.03, 0.06), vec3(0.35, 0.40, 0.45), day) * 0.6;
#endif

    float waterDepth = clamp((surfDist - 6.0) / 90.0, 0.0, 1.0);
    vec3 base = mix(vec3(0.16, 0.48, 0.52), vec3(0.02, 0.12, 0.18), waterDepth * 0.5);

    vec3 lmap = lmapSmooth(lightmap, lmcoord, pal);
    color.rgb = mix(base, skyRefl, reflAmt) * (lmap * 1.15 + 0.10);

    vec3 hv = normalize(sunVec - nViewPos);
    float ndh = max(dot(n, hv), 0.0);
    if (ndh > 0.30) {
        float iri = waterHeight(worldPos.xz, vec2(0.0));
        float spec = pow(ndh, 96.0);
        vec3 glintCol = flagGradient(pal, fract(iri * 2.7 + 0.13));
        color.rgb += spec * glintCol * 0.5 * dayW * (0.3 + fres);
    }

    #ifdef WATER_IRIDESCENCE
    float cosA = clamp(-dot(nViewPos, n), 0.0, 1.0);
    float film = 0.35 + 0.45 * pow(1.0 - cosA, 3.0);
    vec3 sheen = filmIridescence(cosA, film);
    color.rgb += sheen * (0.05 + 0.14 * fres * fres) * (dayW * 0.65 + 0.25) * WATER_IRIDESCENCE_STRENGTH;
    #endif

    float shoreDist = viewDist(texcoord, texture(depthtex0, texcoord).r) - surfDist;
    float rim = 1.0 - smoothstep(0.048, 0.192, shoreDist);
    if (rim > 0.0) {
        float foam = rim * smoothstep(0.35, 0.65, waterHeight(worldPos.xz * 0.15, vec2(0.0)));
        color.rgb = mix(color.rgb, vec3(1.0), foam * 0.30 * WATER_FOAM_STRENGTH);
    }

    // .g holds composite3 cloud mask, .r stays 1.0 water flag.
    mask = vec4(1.0, 0.0, 1.0, 1.0);
#if RS_WATER_REFL == 1
#define WATER_MIRROR_WORLD 1
#endif
#if defined(WATER_MIRROR_WORLD)
    mask.b = clamp(reflAmt, 0.0, 1.0);
#endif
    normalData = vec4(normalize(gbufferModelView[1].xyz), 5.0);
}
