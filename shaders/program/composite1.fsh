
#include "/lib/common.glsl"

/* RENDERTARGETS: 4 */

uniform sampler2D colortex2;
uniform sampler2D colortex4;
uniform sampler2D depthtex0;
uniform float viewWidth;
uniform float viewHeight;
uniform int frameCounter;

in vec2 texcoord;

#if MC_VERSION < 11802
#define exposureCopy gl_FragData[0]
#else
layout (location = 0) out vec4 exposureCopy;
#endif


void main() {
    float pw = 1.0 / viewWidth;
    float ph = 1.0 / viewHeight;

    // Frame openness samples a 4x4 colortex2.a grid.
    float sky = 1.0;
#if DIM_SKY_FLAG
    if (texcoord.x < 4.0 * pw && texcoord.y < 4.0 * ph) {
    sky = 0.0;
    for (int i = 0; i < 4; i++) {
        for (int j = 0; j < 4; j++) {
            vec2 tuv = (vec2(float(i), float(j)) + 0.5) * 0.25;
            sky += (texture(depthtex0, tuv).r >= 0.9999) ? 1.0 : texture(colortex2, tuv).a;
        }
    }
    sky *= 0.0625;
    sky = mix(texture(colortex4, vec2(pw, ph)).a, sky, frameCounter < 2 ? 1.0 : 0.06);
    }
#endif

    if (texcoord.x < 4.0 * pw && texcoord.y < 4.0 * ph) {
#ifdef AUTO_EXPOSURE
        exposureCopy = vec4(texture(colortex4, vec2(pw, ph)).r, 0.0, 0.0, sky);
#else
        exposureCopy = vec4(0.0, 0.0, 0.0, sky);
#endif
    } else {
        exposureCopy = vec4(0.0);
    }

}
