
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,1,2,5 */

uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform float alphaTestRef = 0.1;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;
uniform vec4 entityColor;
uniform int entityId;
#ifdef PBR_ACTIVE
uniform sampler2D normals;
uniform sampler2D specular;
#endif

#ifdef CREEPER_CHARGE_PRIDE
#define ENTITY_CREEPER 6
#endif
#ifdef PRIDE_ENTITY_FLAME
// Iris hardcodes minecraft:entity_flame, mapped to entity.20 in entity.properties.
#define ENTITY_FLAME 20
#endif
#ifdef EMISSIVE_MOBS
#define ENTITY_GLOW_BODY 30
#define ENTITY_GLOW_CORE 31
#endif
#ifdef PRIDE_TRIMS
uniform int currentRenderedItemId;
#endif

#define ENTITY_DRAGON 32
#define ENTITY_SHULKER_BULLET 33

#if defined(CREEPER_CHARGE_PRIDE) || defined(PRIDE_ENTITY_FLAME) || defined(EMISSIVE_MOBS) || defined(PRIDE_TRIMS)
#define ENTITY_FIELD_SCALE 8.0

vec3 prideEntityTint(vec3 albedo, int pal, vec3 worldPos, float amount) {
    vec3 c = max(albedo, vec3(0.0));
    #if DIM_OVERWORLD
    vec3 tint = flagFieldColor(pal, worldPos, ENTITY_FIELD_SCALE);
    #else
    vec3 tint = flagFieldColorStatic(pal, worldPos, ENTITY_FIELD_SCALE);
    #endif
    tint /= max(lightmapLuminance(tint), 0.05);
    vec3 tinted = c * tint;
    tinted *= lightmapLuminance(c) / max(lightmapLuminance(tinted), 0.001);
    return mix(c, tinted, clamp(amount, 0.0, 1.0));
}
#endif

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 worldPos;
in vec3 viewPos;
in vec3 normal;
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

void main() {
    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);
    vec3 lmapH = lmapSmooth(lightmap, lmcoord, pal);
    bool emissiveBody = false;
#ifdef EMISSIVE_MOBS
    if (entityId == ENTITY_GLOW_BODY || entityId == ENTITY_GLOW_CORE) {
        lmapH = vec3(1.0);
        emissiveBody = true;
    }
#endif

    vec4 texel = texture(gtexture, texcoord);
    color = texel * glcolor;
#ifdef PRIDE_TRIMS
    if (currentRenderedItemId >= ITEM_TRIM_FIRST && currentRenderedItemId <= ITEM_TRIM_LAST) {
        color.rgb = prideEntityTint(color.rgb, pal, worldPos, 0.55 * PRIDE_TRIMS_STRENGTH);
    }
#endif
#ifdef CREEPER_CHARGE_PRIDE
    if (entityId == ENTITY_CREEPER) {
        if (texel.b > texel.r * 1.25 && texel.b >= texel.g * 1.02 && texel.b > 0.05) {
            color.rgb = prideEntityTint(color.rgb, pal, worldPos, 0.8 * CREEPER_CHARGE_STRENGTH);
        }
    }
#endif
#ifdef PRIDE_ENTITY_FLAME
    if (entityId == ENTITY_FLAME) {
        color.rgb = prideEntityTint(color.rgb, pal, worldPos, 0.8 * PRIDE_ENTITY_FLAME_STRENGTH);
    }
#endif
    if (emissiveBody) {
        color.rgb = prideEntityTint(color.rgb, pal, worldPos, 0.35 * EMISSIVE_MOBS_STRENGTH) * 1.35;
    }
    color.rgb *= lmapH;
#if DIM_END
    if (entityId == ENTITY_SHULKER_BULLET) {
        color.rgb = flagReadableColor(pal, flagFieldAtStatic(worldPos, 8.0), 0.25) * 1.35;
    }
    if (entityId == ENTITY_DRAGON) {
        vec3 worldNormal = normalize((gbufferModelViewInverse * vec4(normalize(normal), 0.0)).xyz);
        float wing = smoothstep(0.05, 0.65, abs(worldNormal.y));
        vec3 viewDir = normalize(-viewPos);
        float graze = pow(1.0 - clamp(abs(dot(normalize(normal), viewDir)), 0.0, 1.0), 1.7);
        float sheen = (0.07 + 0.20 * graze) * mix(0.22, 1.0, wing);
        vec3 wingHue = flagReadableColor(pal, flagFieldAt(worldPos, 12.0), 0.25);
        color.rgb += wingHue * sheen;
    }
#endif
    color.rgb = mix(color.rgb, entityColor.rgb, entityColor.a);
#if defined(ENTITY_TRANSLUCENT_PASS)
    color.a = texel.a * glcolor.a;
    if (color.a < 0.004) {
        discard;
    }
#else
    if (texel.a < 0.01) {
        discard;
    }
    color.a = (texel.a > 0.5) ? 1.0 : texel.a;
#endif

    float twilight = skyTwilightAmount(sunY);
    float night = skyNightAmount(sunY);

    color.rgb *= 1.0 + twilight * vec3(0.06, 0.02, -0.05);
    color.rgb *= 1.0 - night * vec3(0.08, 0.06, -0.08);

    vec3 shadeNormal = normalize(normal);
    bool pbrEmissive = false;
    float pbrRough = 1.0;
    float pbrRefl = 0.0;
    #ifdef PBR_ACTIVE
    {
        float emission;
        pbrApply(texture(normals, texcoord), texture(specular, texcoord), tangent,
                 shadeNormal, color.rgb, pbrRough, pbrRefl, emission, wetness);
        if (emission > 0.001) {
            color.rgb += color.rgb * emission * 1.6;
            pbrEmissive = true;
        }
    }
    #endif

    #ifdef IRIDESCENT_SHEEN
    vec3 v = normalize(-viewPos);
    float ndv = clamp(dot(normalize(cross(dFdx(worldPos), dFdy(worldPos))), v), 0.0, 1.0);
    float graze = pow(1.0 - ndv, 2.5);
    float dm = max(max(abs(color.r), abs(color.g)), abs(color.b));
    if (graze * SHEEN_STRENGTH * dm >= 2.5e-6) {
        float film = 0.30 + 0.35 * fbmH(viewPos.xz * 0.05 + vec2(frameTimeCounter * 0.03));
        vec3 sheen = filmIridescence(ndv, film) * lightmapLuminance(color.rgb);
        color.rgb = mix(color.rgb, sheen, graze * SHEEN_STRENGTH);
    }
    #endif
    lightData = vec4(pow(max(lmapH, vec3(0.0)), vec3(2.2)), pbrRough);
    mask = vec4(0.0, 0.0, pbrRefl, decodeLightmap(lmcoord).y);
    if (pbrEmissive || emissiveBody) {
        lightData = vec4(1.0);
        mask = vec4(0.0, 0.0, 0.0, 0.0);
    }
    normalData = vec4(shadeNormal, 2.0);
}
