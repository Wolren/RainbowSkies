
#include "/lib/common.glsl"


uniform sampler2D gtexture;
uniform float alphaTestRef = 0.1;

in vec2 texcoord;
flat in int casterMat;

void main() {
    if (casterMat == 10) {
        vec4 tex = texture(gtexture, texcoord);
        if (tex.a < alphaTestRef) {
            discard;
        }
        gl_FragData[0] = vec4(tex.rgb, 1.0);
    } else {
        gl_FragData[0] = vec4(1.0);
    }
}
