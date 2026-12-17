
#include "/lib/common.glsl"
#include "/lib/taa.glsl"
uniform float viewWidth;
uniform float viewHeight;


uniform vec3 cameraPosition;
uniform vec3 sunPosition;

out vec2 lmcoord;
out vec2 texcoord;
out vec4 glcolor;
out vec3 worldPos;
out vec3 viewPos;
out vec3 sunVec;

void main() {
    vec3 pos = gl_Vertex.xyz;

    gl_Position = taaApply(gl_ModelViewProjectionMatrix * vec4(pos, 1.0), vec2(viewWidth, viewHeight));
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    worldPos = pos + cameraPosition;
    viewPos = (gl_ModelViewMatrix * vec4(pos, 1.0)).xyz;

    sunVec = normalize(sunPosition);
}
