
#include "/lib/common.glsl"

/* RENDERTARGETS: 9 */

uniform sampler2D colortex8;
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
    vec2 src = vec2(2.0 / viewWidth, 2.0 / viewHeight);
    vec3 a = texture(colortex8, texcoord + vec2(-2.0,  2.0) * src).rgb;
    vec3 b = texture(colortex8, texcoord + vec2( 0.0,  2.0) * src).rgb;
    vec3 c = texture(colortex8, texcoord + vec2( 2.0,  2.0) * src).rgb;
    vec3 d = texture(colortex8, texcoord + vec2(-2.0,  0.0) * src).rgb;
    vec3 e = texture(colortex8, texcoord).rgb;
    vec3 f = texture(colortex8, texcoord + vec2( 2.0,  0.0) * src).rgb;
    vec3 g = texture(colortex8, texcoord + vec2(-2.0, -2.0) * src).rgb;
    vec3 h = texture(colortex8, texcoord + vec2( 0.0, -2.0) * src).rgb;
    vec3 i = texture(colortex8, texcoord + vec2( 2.0, -2.0) * src).rgb;
    vec3 jt = texture(colortex8, texcoord + vec2(-1.0,  1.0) * src).rgb;
    vec3 kt = texture(colortex8, texcoord + vec2( 1.0,  1.0) * src).rgb;
    vec3 lt = texture(colortex8, texcoord + vec2(-1.0, -1.0) * src).rgb;
    vec3 mt = texture(colortex8, texcoord + vec2( 1.0, -1.0) * src).rgb;
    vec3 peak = max(max(a, b), max(c, d));
    peak = max(peak, max(max(e, f), max(g, h)));
    peak = max(peak, max(max(i, jt), max(kt, lt)));
    peak = max(peak, mt);
    float peakLum = max(peak.r, max(peak.g, peak.b));
    vec3 down = e * 0.125 + (a + c + g + i) * 0.03125
              + (b + d + f + h) * 0.0625 + (jt + kt + lt + mt) * 0.125;
    color = vec4(down * emitterHaloGate(peakLum, EMITTER_HALO_QUARTER_LO, EMITTER_HALO_QUARTER_HI), 1.0);
#else
    color = vec4(0.0, 0.0, 0.0, 1.0);
#endif
}
