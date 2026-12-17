
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,1,2,5 */


uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform float alphaTestRef = 0.1;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;
uniform vec4 entityColor;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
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
    vec3 lmapB = lmapSmooth(lightmap, lmcoord, pal);

    color = texture(gtexture, texcoord) * glcolor;
    color.rgb *= lmapB;
    color.rgb = mix(color.rgb, entityColor.rgb, entityColor.a);
    if (color.a < alphaTestRef) {
        discard;
    }
    lightData = vec4(pow(max(lmapB, vec3(0.0)), vec3(2.2)), 1.0);
    mask = vec4(0.0, 0.0, 0.0, decodeLightmap(lmcoord).y);
    normalData = vec4(normalize(normal), 0.0);
}
