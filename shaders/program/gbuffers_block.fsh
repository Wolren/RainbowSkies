
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,1,2,5 */

uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform float alphaTestRef = 0.1;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;
#ifdef END_PORTAL_PRIDE
uniform int blockEntityId;
#endif
#ifdef PBR_ACTIVE
uniform sampler2D normals;
uniform sampler2D specular;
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
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef) {
        discard;
    }
#if !defined(BLOCK_TRANSLUCENT_PASS)
    color.a = (color.a > 0.5) ? 1.0 : color.a;
#endif
    #ifdef END_PORTAL_PRIDE
    // Portals tint flag over vanilla (3,3,3), scaled by vertex colour.
    if (blockEntityId == 10070) {
#if DIM_OVERWORLD
        vec3 flag = flagFieldColor(pal, worldPos, 3.0);
#else
        vec3 flag = flagFieldColorStatic(pal, worldPos, 3.0);
#endif

        float mottle = 0.68 + 0.64 * fbmH(worldPos.xz * 0.30 + worldPos.y * 0.15);
        vec3 col = max(flag, vec3(0.28)) * (0.80 * END_PORTAL_STRENGTH * mottle);

        vec2 slide = vec2(frameTimeCounter * 0.004, frameTimeCounter * 0.0016);
        vec3 starTint = max(mix(vec3(1.0), flag, 0.6), vec3(0.55));
        float stars = 0.0;
        for (int i = 0; i < 3; i++) {
            float fi = float(i);
            vec3 s = texture(gtexture, (texcoord + slide) * (1.0 + fi) + fi * 0.37).rgb;
            float lum = max(s.r, max(s.g, s.b));
            stars += smoothstep(0.08, 0.42, lum);
        }
        col += starTint * (stars * 0.9 * END_PORTAL_STRENGTH);
        color.rgb = col;

        lightData = vec4(1.0);
        mask = vec4(0.0);
        normalData = vec4(normalize(normal), 6.0);
        return;
    }
    #endif

    vec3 lmap = lmapSmooth(lightmap, lmcoord, pal);
    color.rgb *= lmap;

    float twilight = pow(clamp(1.0 - abs(sunY * 3.0), 0.0, 1.0), 2.0);
    float night = 1.0 - smoothstep(-0.12, 0.0, sunY);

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


    lightData = vec4(pow(max(lmap, vec3(0.0)), vec3(2.2)), pbrRough);
    mask = vec4(0.0, 0.0, pbrRefl, decodeLightmap(lmcoord).y);
    if (pbrEmissive) {
        lightData = vec4(1.0);
        mask = vec4(0.0, 0.0, 0.0, 0.0);
    }
    normalData = vec4(shadeNormal, 4.0);
}
