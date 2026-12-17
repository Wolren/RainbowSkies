
#include "/lib/common.glsl"
#include "/lib/taa.glsl"
uniform float viewWidth;
uniform float viewHeight;
out vec2 texcoord;
out vec4 glcolor;

void main() {
    gl_Position = taaApply(ftransform(), vec2(viewWidth, viewHeight));
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    glcolor = gl_Color;
}
