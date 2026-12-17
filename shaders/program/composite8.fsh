
#include "/lib/common.glsl"

/* RENDERTARGETS: 9 */

uniform sampler2D colortex9;
uniform sampler2D colortex10;
uniform float viewWidth;
uniform float viewHeight;

in vec2 texcoord;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

void main() {
#ifdef EMITTER_BLOOM
    vec2 src = vec2(8.0 / viewWidth, 8.0 / viewHeight);
    vec3 a = texture(colortex10, texcoord + vec2(-1.0,  1.0) * src).rgb;
    vec3 b = texture(colortex10, texcoord + vec2( 0.0,  1.0) * src).rgb;
    vec3 c = texture(colortex10, texcoord + vec2( 1.0,  1.0) * src).rgb;
    vec3 d = texture(colortex10, texcoord + vec2(-1.0,  0.0) * src).rgb;
    vec3 e = texture(colortex10, texcoord).rgb;
    vec3 f = texture(colortex10, texcoord + vec2( 1.0,  0.0) * src).rgb;
    vec3 g = texture(colortex10, texcoord + vec2(-1.0, -1.0) * src).rgb;
    vec3 h = texture(colortex10, texcoord + vec2( 0.0, -1.0) * src).rgb;
    vec3 i = texture(colortex10, texcoord + vec2( 1.0, -1.0) * src).rgb;
    vec3 tent = (e * 4.0 + (b + d + f + h) * 2.0 + (a + c + g + i)) * 0.0625;
    color = vec4(texture(colortex9, texcoord).rgb + tent, 1.0);
#else
    color = vec4(0.0, 0.0, 0.0, 1.0);
#endif
}
