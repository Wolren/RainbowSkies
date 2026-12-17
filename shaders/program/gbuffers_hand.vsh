
#include "/lib/common.glsl"
#include "/lib/taa.glsl"
uniform float viewWidth;
uniform float viewHeight;

// Varyings missing like gbuffers_entities.vsh.

uniform vec3 cameraPosition;

#ifdef PBR
attribute vec4 at_tangent;
#endif

out vec2 lmcoord;
out vec2 texcoord;
out vec4 glcolor;
out vec3 worldPos;
out vec3 viewPos;
out vec3 normal;
#ifdef PBR
out vec4 tangent;
#endif

void main() {
    gl_Position = taaApply(ftransform(), vec2(viewWidth, viewHeight));
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    worldPos = gl_Vertex.xyz + cameraPosition;
    viewPos = (gl_ModelViewMatrix * vec4(gl_Vertex.xyz, 1.0)).xyz;
    normal = normalize(gl_NormalMatrix * gl_Normal);
    #ifdef PBR
    tangent = vec4(normalize(gl_NormalMatrix * at_tangent.xyz), at_tangent.w);
    #endif
}
