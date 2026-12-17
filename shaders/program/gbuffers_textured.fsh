
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,2,5 */

uniform sampler2D gtexture;
uniform float alphaTestRef = 0.1;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;
uniform int renderStage;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 normal;
in vec3 worldPos;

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

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    if (color.a < alphaTestRef) {
        discard;
    }
#ifdef WORLD_BORDER_PRIDE
    if (renderStage == MC_RENDER_STAGE_WORLD_BORDER) {
        float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
        int pal = activeFlagPalette(sunY);
        // 0.9 keeps 10% vanilla forcefield colour.
        #if DIM_OVERWORLD
        color.rgb = flagTintLuma(color.rgb, pal, worldPos, 1.0, flagTintAmount(0.9));
        #else
        color.rgb = flagTintLumaStatic(color.rgb, pal, worldPos, 1.0, flagTintAmount(0.9));
        #endif
    }
#endif
    mask = vec4(0.0, 0.0, 0.0, decodeLightmap(lmcoord).y);
    normalData = vec4(normalize(normal), 0.0);
}
