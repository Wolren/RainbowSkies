
#include "/lib/common.glsl"

/* RENDERTARGETS: 0 */
uniform sampler2D gtexture;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;

in vec2 texcoord;
in vec4 glcolor;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

void main() {
    vec4 beam = texture(gtexture, texcoord);
    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);

    float flow = fract(texcoord.y + frameTimeCounter * 0.05);
    float n = float(flagSize(pal));
    float s = clamp(flow, 0.0, 0.9999) * n * 0.5;
    vec3 pride = vec3(0.0);
    float wsum = 0.0;
    int base = int(floor(s));
    for (int k = -1; k <= 2; k++) {
        int idx = clamp(base + k, 0, flagSize(pal) - 1);
        float d = s - float(base + k);
        float w = exp(-d * d * 1.8);
        pride += flagColor(pal, idx) * w;
        wsum += w;
    }
    pride /= max(wsum, 1e-4);

    // Alpha blends, capped at 0.94.
    color = vec4(pride * beam.rgb * 1.5, min(beam.a * glcolor.a, 0.94));
}
