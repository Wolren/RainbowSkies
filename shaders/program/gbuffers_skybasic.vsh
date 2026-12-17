
#include "/lib/common.glsl"
#include "/lib/taa.glsl"
uniform float viewWidth;
uniform float viewHeight;

out vec4 glcolor;

// Stars are 1px GL_POINTS.
out float vStarId;

uniform mat4 gbufferModelViewInverse;

void main() {
    gl_Position = taaApply(ftransform(), vec2(viewWidth, viewHeight));
    glcolor = gl_Color;
    vec3 starDir = normalize((gbufferModelViewInverse * vec4(gl_Vertex.xyz, 0.0)).xyz);
    vStarId = hash01(starDir.x * 0.13 + starDir.y * 0.71 + starDir.z * 0.37);
    gl_PointSize = 2.5 + 2.5 * vStarId;
}
