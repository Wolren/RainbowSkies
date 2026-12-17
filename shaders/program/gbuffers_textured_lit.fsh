
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,1,2,5 */

uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform float alphaTestRef = 0.1;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;
#ifdef PBR_ACTIVE
// LabPBR atlases feed lib/pbr.glsl from here.
uniform sampler2D normals;
uniform sampler2D specular;
#endif

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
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
    vec3 lmap = lmapSmooth(lightmap, lmcoord, pal);

    color = texture(gtexture, texcoord) * glcolor;
    color.rgb *= lmap;
    if (color.a < alphaTestRef) {
        discard;
    }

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

    lightData = vec4(pow(max(lmap, vec3(0.0)), vec3(2.2)), pbrRough);
    mask = vec4(0.0, 0.0, pbrRefl, decodeLightmap(lmcoord).y);
    if (pbrEmissive) {
        lightData = vec4(1.0);
        mask = vec4(0.0, 0.0, 0.0, 0.0);
    }
    normalData = vec4(shadeNormal, 0.0);
}
