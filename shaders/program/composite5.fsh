
#include "/lib/common.glsl"

/* RENDERTARGETS: 8 */

uniform sampler2D colortex0;
uniform sampler2D colortex2;
uniform sampler2D colortex5;

in vec2 texcoord;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

void main() {
#ifdef EMITTER_BLOOM
    vec3 scene = texture(colortex0, texcoord).rgb;
    float matID = texture(colortex5, texcoord).a;
    float emit = smoothstep(7.0, 8.0, matID);
    // Clouds carry matID 8 too.
    emit *= 1.0 - texture(colortex2, texcoord).g;
    float lum = max(scene.r, max(scene.g, scene.b));
#if DIM_NETHER
    float lavaOnly = emit * (1.0 - smoothstep(8.0, 8.6, matID));
    float knee = smoothstep(0.28, 0.85, lum) * emit;
    vec3 core = vec3(1.0, 0.45, 0.18) * 0.30 + scene * 0.70;
    vec3 lavaPart = core * (0.45 + 0.55 * smoothstep(0.06, 0.45, lum)) * NETHER_LAVA_HALO;
    color = vec4(mix(scene * knee, lavaPart, lavaOnly), 1.0);
#else
    float knee = smoothstep(0.28, 0.85, lum) * emit;
    color = vec4(scene * knee, 1.0);
#endif
#else
    color = vec4(0.0, 0.0, 0.0, 1.0);
#endif
}
