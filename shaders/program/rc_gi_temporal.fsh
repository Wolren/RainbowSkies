// deferred8: history.a holds mean per-channel variance of history.rgb.
/*
const int colortex19Format = RGBA16F;
const int colortex20Format = RGBA16F;
*/
const bool colortex19Clear = false;

#if MC_VERSION < 11802
#define outIndirect gl_FragData[0]
#else
layout (location = 0) out vec4 outIndirect;
#endif

uniform sampler2D depthtex0;
uniform sampler2D colortex5;
uniform sampler2D colortex19;

uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferPreviousProjection;
uniform mat4 gbufferPreviousModelView;
uniform vec3 cameraPosition;
uniform vec3 previousCameraPosition;
uniform int frameCounter;

in vec2 texcoord;

#include "/lib/common.glsl"
#include "/lib/rc_gi.glsl"
#include "/lib/rc_svgf.glsl"

vec3 rcScreenToView(vec2 uv, float depth) {
    vec4 v = gbufferProjectionInverse * vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    return v.xyz / v.w;
}

void main() {
    outIndirect = vec4(0.0);

#if defined(RC_GI) && defined(RC_SVGF)
    float depth = texture(depthtex0, texcoord).r;
    if (depth >= 0.9999) return;

    vec4 normalData = texture(colortex5, texcoord);
    if (normalData.a >= 5.5) return;

    vec3 viewPos = rcScreenToView(texcoord, depth);
    float viewDist = length(viewPos);
    vec3 nWorld = normalize((gbufferModelViewInverse * vec4(normalData.xyz, 0.0)).xyz);

    vec3 raw = rcIndirectAt(texcoord, nWorld);

    vec3 worldAbs = (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz + cameraPosition;
    vec2 prevUv;
    bool useHistory;
    if (normalData.a > 2.5 && normalData.a < 3.5) {
        prevUv = texcoord;
        useHistory = true;
    } else {
        useHistory = rcReprojectUv(gbufferPreviousProjection, gbufferPreviousModelView,
                                   previousCameraPosition, worldAbs, prevUv);
    }

    vec4 history = vec4(0.0);
    if (useHistory) {
        history = texture(colortex19, prevUv);

        float prevDepth = texture(depthtex0, prevUv).r;
        float prevDist = (prevDepth >= 0.9999) ? 1e9 : rcViewDistance(gbufferProjectionInverse, prevUv, prevDepth);
        if (abs(prevDist - viewDist) > max(0.35, viewDist * 0.03)) useHistory = false;

        if (useHistory) {
            vec3 prevNormal = normalize((gbufferModelViewInverse * vec4(texture(colortex5, prevUv).xyz, 0.0)).xyz);
            if (dot(prevNormal, nWorld) < 0.9) useHistory = false;
        }

        if (frameCounter < 3) useHistory = false;
    }

    float alpha = RC_GI_TEMPORAL_ALPHA;
    if (!useHistory) {
        alpha = 1.0;
        history = vec4(raw, 0.0);
    } else {
        float diff = abs(dot(raw - history.rgb, vec3(1.0 / 3.0)));
        float tol = sqrt(max(history.a, 0.0)) * RC_GI_TEMPORAL_TOL + RC_GI_TEMPORAL_FLOOR;
        alpha = mix(alpha, 1.0, smoothstep(tol, tol * 3.0, diff));
        if (normalData.a > 2.5 && normalData.a < 3.5 && diff > 0.20) alpha = 1.0;
    }

    vec3 mean = mix(history.rgb, raw, alpha);
    vec3 m2 = mix(history.a + history.rgb * history.rgb, raw * raw, alpha);
    float variance = max(dot(m2 - mean * mean, vec3(1.0 / 3.0)), 0.0);

    outIndirect = vec4(mean, variance);
#endif
}
