
#include "/lib/common.glsl"
#include "/lib/cloud_pass.glsl"

/* RENDERTARGETS: 0,2,5 */

uniform sampler2D depthtex0;
uniform vec3 sunPosition;
uniform mat4 gbufferModelViewInverse;
#ifdef CLOUD_SILVER_LINING
uniform mat4 gbufferProjectionInverse;
#endif
uniform float viewWidth;
uniform float viewHeight;
uniform float rainStrength;

in vec3 worldPos;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif
#if MC_VERSION < 11802
#define maskOut gl_FragData[1]
#else
layout (location = 1) out vec4 maskOut;
#endif
#if MC_VERSION < 11802
#define normalData gl_FragData[2]
#else
layout (location = 2) out vec4 normalData;
#endif

void main() {
#if DIM_CLOUDS == 0
    discard;
#endif

    stampCloudPass();

#ifdef VOLUMETRIC_CLOUDS
    discard;
#else
    // 1.21.10+ CloudRenderer supplies depth only.
    vec2 screenUv = gl_FragCoord.xy * vec2(1.0 / viewWidth, 1.0 / viewHeight);
    float surfaceDepth = texture(depthtex0, screenUv).r;
    if (surfaceDepth < gl_FragCoord.z - 0.001) {
        discard;
    }

    float n = fbmH(worldPos.xz * 0.08) + 0.36;
    float coverage = smoothstep(0.34, 0.60, n);
    if (coverage < 0.05) {
        discard;
    }

    color = vec4(vec3(1.0), coverage);

    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);
    float twilight = skyTwilightAmount(sunY);
    float night = skyNightAmount(sunY);
    float rainAmt = smoothstep(0.05, 0.80, rainStrength);

    color.rgb *= 1.0 - night * vec3(0.70, 0.70, 0.55);

    maskOut = vec4(0.0, 1.0, 0.0, 1.0);
    normalData = vec4(0.0, 1.0, 0.0, 8.0);

    float h = fract((worldPos.x * 0.03 + worldPos.z * 0.015 + frameTimeCounter * 0.012) * 0.5);
    color.rgb = mix(color.rgb, color.rgb * flagGradient(pal, h * flagArcScale(pal)), flagTintAmount(0.08 * twilight * smoothstep(0.15, 0.5, color.r)));
    float cloudLum = dot(color.rgb, vec3(0.2126, 0.7152, 0.0722));
    vec3 rainyCloud = mix(vec3(cloudLum), color.rgb, 0.30) * vec3(0.84, 0.90, 1.04) * 0.68;
    color.rgb = mix(color.rgb, rainyCloud, rainAmt * 0.85);

#ifdef CLOUD_SILVER_LINING
    const float silverE = 3.0;
    float silverBase = n - 0.36;
    float silverGx = (fbmH((worldPos.xz + vec2(silverE, 0.0)) * 0.08) - silverBase) / silverE;
    float silverGz = (fbmH((worldPos.xz + vec2(0.0, silverE)) * 0.08) - silverBase) / silverE;
    vec3 silverN = normalize(vec3(-silverGx, 0.12, -silverGz));
    vec3 sunDirWorld = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);
    float sunFace = clamp(dot(silverN, sunDirWorld), 0.0, 1.0);

    vec4 silverNdc = vec4(screenUv * 2.0 - 1.0, 1.0, 1.0);
    vec4 silverVp = gbufferProjectionInverse * silverNdc;
    float cosA = clamp(dot(normalize(silverVp.xyz / silverVp.w), normalize(sunPosition)), 0.0, 1.0);
    float phase = cosA * cosA;
    phase = phase * phase * phase;

    float rampT = clamp((n - 0.34) / 0.26, 0.0, 1.0);
    float edgeBand = 4.0 * rampT * (1.0 - rampT);
    float rim = phase * edgeBand * sunFace * CLOUD_SILVER_STRENGTH * (1.0 - night);

    #ifdef CLOUD_PALETTE
    vec3 rimTint = mix(vec3(1.0), flagGradient(pal, h * flagArcScale(pal)), CLOUD_PALETTE_STRENGTH);
    #else
    vec3 rimTint = vec3(1.0);
    #endif
    color.rgb += rimTint * (rim * 0.45);
#endif
#endif
}
