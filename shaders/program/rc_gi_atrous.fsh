// Runs as deferred9 through deferred11.

#if MC_VERSION < 11802
#define outFiltered gl_FragData[0]
#else
layout (location = 0) out vec4 outFiltered;
#endif

uniform sampler2D depthtex0;
uniform sampler2D colortex5;
uniform sampler2D colortex19;
uniform sampler2D colortex20;

uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;

in vec2 texcoord;

#include "/lib/common.glsl"
#include "/lib/rc_svgf.glsl"

#if RC_ATROUS_SRC_A
    #define RC_SRC colortex19
#else
    #define RC_SRC colortex20
#endif

void main() {
    outFiltered = vec4(0.0);

#if defined(RC_GI) && defined(RC_SVGF)
    float depth = texture(depthtex0, texcoord).r;
    if (depth >= 0.9999) return;
    vec4 normalData = texture(colortex5, texcoord);
    if (normalData.a >= 5.5) return;

    float distCentre = rcViewDistance(gbufferProjectionInverse, texcoord, depth);
    vec3 nCentre = normalize((gbufferModelViewInverse * vec4(normalData.xyz, 0.0)).xyz);
    vec4 centre = texelFetch(RC_SRC, ivec2(gl_FragCoord.xy), 0);

    ivec2 size = textureSize(RC_SRC, 0);
    vec2 px = 1.0 / vec2(size);

    vec3 sum = vec3(0.0);
    float sum2 = 0.0;
    float wsum = 0.0;
    for (int y = 0; y < 5; y++) {
        for (int x = 0; x < 5; x++) {
            vec2 uvTap = texcoord + vec2(float(x - 2), float(y - 2)) * float(RC_ATROUS_STEP) * px;
            if (uvTap.x < 0.0 || uvTap.x > 1.0 || uvTap.y < 0.0 || uvTap.y > 1.0) continue;

            float tapDepth = texture(depthtex0, uvTap).r;
            if (tapDepth >= 0.9999) continue;
            vec4 tapNormalData = texture(colortex5, uvTap);
            if (tapNormalData.a >= 5.5) continue;

            vec3 tapValue = texture(RC_SRC, uvTap).rgb;
            float distTap = rcViewDistance(gbufferProjectionInverse, uvTap, tapDepth);
            vec3 nTap = normalize((gbufferModelViewInverse * vec4(tapNormalData.xyz, 0.0)).xyz);

            float w = rcAtrousKernel(x) * rcAtrousKernel(y)
                    * rcDepthWeight(distCentre, distTap)
                    * rcNormalWeight(nCentre, nTap)
                    * rcLuminanceWeight(centre.rgb, tapValue, centre.a);
            sum += tapValue * w;
            sum2 += dot(tapValue, tapValue) * w;
            wsum += w;
        }
    }

    vec3 filtered = (wsum > 1e-5) ? sum / wsum : centre.rgb;
    float filteredVar = (wsum > 1e-5)
        ? max((sum2 / wsum - dot(filtered, filtered)) / 3.0, 0.0)
        : centre.a;
    outFiltered = vec4(filtered, filteredVar);
#endif
}
