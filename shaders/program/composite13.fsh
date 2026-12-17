
#include "/lib/common.glsl"
#include "/lib/smaa.glsl"

/* RENDERTARGETS: 14 */

uniform sampler2D colortex13;
uniform sampler2D colortex5;
uniform sampler2D AreaTex;
uniform sampler2D SearchTex;
uniform float viewWidth;
uniform float viewHeight;

in vec2 texcoord;

#if MC_VERSION < 11802
#define weightsOut gl_FragData[0]
#else
layout (location = 0) out vec4 weightsOut;
#endif

void main() {
    float handID = texture(colortex5, texcoord).a;
    if (handID > 2.5 && handID < 3.5) {
        weightsOut = vec4(0.0);
        return;
    }
    weightsOut = smaaBlendingWeights(colortex13, AreaTex, SearchTex, texcoord,
                                     vec4(1.0 / viewWidth, 1.0 / viewHeight, viewWidth, viewHeight));
}
