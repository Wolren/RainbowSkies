
#include "/lib/common.glsl"
#include "/lib/smaa.glsl"

/* RENDERTARGETS: 13 */

uniform sampler2D colortex0;
uniform float viewWidth;
uniform float viewHeight;

in vec2 texcoord;

#if MC_VERSION < 11802
#define edgesOut gl_FragData[0]
#else
layout (location = 0) out vec4 edgesOut;
#endif

void main() {
    vec2 edges = smaaEdgeDetection(colortex0, texcoord, vec4(1.0 / viewWidth, 1.0 / viewHeight, viewWidth, viewHeight));
    edgesOut = vec4(edges, 0.0, 1.0);
}
