
#if MC_VERSION < 11802
#define outScratch gl_FragData[0]
#else
layout (location = 0) out vec4 outScratch;
#endif

uniform sampler2D depthtex0;
uniform sampler2D colortex0;   // albedo x lmap, emission, SSS go in here.
uniform sampler2D colortex5;   // view normal in rgb. Material id in a.
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;

in vec2 texcoord;

#include "/lib/common.glsl"
#include "/lib/rc_voxel.glsl"

// Matches reconstruction in composite.fsh and deferred.fsh.
vec3 rcScreenToView(vec2 uv, float depth) {
    vec4 v = gbufferProjectionInverse * vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    return v.xyz / v.w;
}

void main() {
    outScratch = vec4(0.0);

#ifdef RC_GI
    float depth = texture(depthtex0, texcoord).r;

    if (depth >= 0.9999) return;

    vec3 viewPos = rcScreenToView(texcoord, depth);
    vec3 rel = (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz;

    vec4 normalData = texture(colortex5, texcoord);
    vec3 nView = normalData.xyz;
    float matID = normalData.a;

    if (matID > 5.5 && matID < 7.5) return;

    vec3 nWorldU = (gbufferModelViewInverse * vec4(nView, 0.0)).xyz;
    if (dot(nWorldU, nWorldU) < 0.5) return;
    vec3 nWorld = normalize(nWorldU);

    vec3 surface = rel - nWorld * (0.5 * RC_VX_VOXEL_SIZE);

    vec3 sceneColour = texture(colortex0, texcoord).rgb;
    float isEmitter = smoothstep(7.0, 8.0, matID);
    vec3 emission = max(sceneColour, vec3(0.0)) * isEmitter * RC_GI_EMIT_BOOST;

    for (int d = 0; d < RC_GI_EMIT_DEPTH; d++) {
        if (d >= RC_GI_SHELL_THICKNESS && isEmitter < 0.5) break;
        ivec3 vi = rcVoxelIndex(surface - nWorld * (float(d) * RC_VX_VOXEL_SIZE));
        if (rcVoxelInBounds(vi)) {
            vec4 prior = rcVoxelLoad(vi);
            vec3 merged = max(prior.rgb, emission);
            rcVoxelStore(vi, vec4(merged, 1.0));
        }
    }
#endif
}
