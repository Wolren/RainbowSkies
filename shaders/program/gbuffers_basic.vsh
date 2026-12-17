
const float sunPathRotation = -40.0; // [-180 -170 -160 -150 -140 -130 -120 -110 -100 -90 -80 -70 -60 -50 -40 -30 -20 -10 0 10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180] Sun path rotation in degrees
const int shadowMapResolution = 1024; // [512 1024 2048 4096 8192] Shadow map resolution in texels. One value pack-wide.
// Pack-wide constant shared by composite.fsh and shadow.vsh.
const float shadowDistance = 96.0; // [64.0 72.0 80.0 88.0 96.0 104.0 112.0 120.0 128.0 136.0 144.0 152.0 160.0 176.0 192.0 208.0 224.0 240.0 256.0 272.0 288.0 304.0 320.0] Shadow reach, blocks. Lower = sharper.
const int noiseTextureResolution = 64;

#include "/lib/common.glsl"
#include "/lib/taa.glsl"
uniform float viewWidth;
uniform float viewHeight;

out vec2 lmcoord;
out vec2 texcoord;
out vec4 glcolor;
out vec3 normal;

void main() {
    gl_Position = taaApply(ftransform(), vec2(viewWidth, viewHeight));
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    normal = normalize(gl_NormalMatrix * gl_Normal);
}
