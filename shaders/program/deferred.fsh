
#include "/lib/common.glsl"

/* RENDERTARGETS: 12 */

uniform sampler2D colortex5;
uniform sampler2D depthtex0;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;

in vec2 texcoord;

#if MC_VERSION < 11802
#define aoOut gl_FragData[0]
#else
layout (location = 0) out vec4 aoOut;
#endif

vec3 screenToView(vec2 uv, float depth) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    return v.xyz / v.w;
}

vec3 aoKernel(int i) {
    float t = (float(i) + 0.5) / float(SSAO_SAMPLES);
    float r = 0.12 + 0.88 * t * t;
    float phi = 2.399963 * float(i);
    return vec3(r * cos(phi), r * sin(phi), sqrt(max(1.0 - r * r, 0.0)));
}

void main() {
    float ao = 1.0;
#ifdef SSAO
    float depth = texture(depthtex0, texcoord).r;
    vec4 normData = texture(colortex5, texcoord);
    if (depth < 0.9999 && dot(normData.xyz, normData.xyz) > 0.5) {
        vec3 viewPos = screenToView(texcoord, depth);
        vec3 n = normalize(normData.xyz);

        float ang = texture(noisetex, gl_FragCoord.xy / 64.0).r * 6.2831853;
        vec3 rvec = vec3(cos(ang), sin(ang), 0.0);
        vec3 tangent = normalize(rvec - n * dot(rvec, n));
        mat3 tbn = mat3(tangent, cross(n, tangent), n);

        float occ = 0.0;
        for (int i = 0; i < SSAO_SAMPLES; i++) {
            vec3 samplePos = viewPos + (tbn * aoKernel(i)) * SSAO_RADIUS;
            vec4 clip = gbufferProjection * vec4(samplePos, 1.0);
            vec2 suv = clip.xy / clip.w * 0.5 + 0.5;
            if (suv.x < 0.0 || suv.x > 1.0 || suv.y < 0.0 || suv.y > 1.0) continue;
            float sampleDepth = texture(depthtex0, suv).r;
            if (sampleDepth >= 0.9999) continue;
            vec3 sampleView = screenToView(suv, sampleDepth);
            float occluded = (sampleView.z >= samplePos.z + 0.03) ? 1.0 : 0.0;
            float range = smoothstep(0.0, 1.0, SSAO_RADIUS / max(abs(viewPos.z - sampleView.z), 0.0001));
            occ += occluded * range;
        }
        ao = clamp(1.0 - occ / float(SSAO_SAMPLES), 0.0, 1.0);
    }
#endif
    aoOut = vec4(ao, ao, ao, 1.0);
}
