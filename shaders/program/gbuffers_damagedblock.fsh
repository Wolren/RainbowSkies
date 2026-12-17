
#include "/lib/common.glsl"

/* RENDERTARGETS: 0 */

uniform sampler2D gtexture;
uniform sampler2D lightmap;
uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    color.rgb *= texture(lightmap, lmcoord).rgb;
    if (color.a < alphaTestRef) {
        discard;
    }
}
