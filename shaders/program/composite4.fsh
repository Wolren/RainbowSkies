
#include "/lib/common.glsl"

/* RENDERTARGETS: 3 */

uniform sampler2D depthtex0;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform float rainStrength;
uniform int isEyeInWater;

in vec2 texcoord;

vec3 screenToView(vec2 uv, float depth) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    return v.xyz / v.w;
}

float cheapHash(float x) {
    x = fract(x * 0.1031);
    x *= x + 33.33;
    x *= x + 33.33;
    x *= x + 33.33;
    return fract(x);
}

vec3 motePath(vec3 center, vec3 dirA, vec3 dirB, float spd, float ph, float time) {
    float tA = time * spd * 6.2831 + ph;
    float tB = time * spd * 0.61 * 6.2831 + ph * 1.7;
    return center + dirA * 0.35 * sin(tA) + dirB * 0.22 * sin(tB);
}

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

void main() {
#if RS_FIREFLIES == 1
    float depth = texture(depthtex0, texcoord).r;
    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);

    float nightAmt = 1.0 - smoothstep(-0.02, 0.12, sunY);

    vec3 acc = vec3(0.0);
    if (isEyeInWater == 0 && nightAmt > 0.02) {
        vec3 viewDir = normalize(screenToView(texcoord, 1.0));
        vec2 ndc = texcoord * 2.0 - 1.0;
        vec2 nScale = vec2(gbufferProjection[0][0], gbufferProjection[1][1]);
        vec2 nndc = ndc / nScale;
        vec3 wDir = normalize((gbufferModelViewInverse * vec4(viewDir, 0.0)).xyz);

        float dither = vnoise(gl_FragCoord.xy * 0.07);

        float sceneDist = (depth >= 0.9999) ? 1e9 : length(screenToView(texcoord, depth));

        float cellScale = 1.5;
        float gate = 0.98 + (1.0 - FIREFLIES_DENSITY) * 0.02;

        float seenSeed[24] = float[24](0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
        int seenCount = 0;

        const vec3 NEIGHBORS[7] = vec3[7](vec3(0.0), vec3(1.0, 0.0, 0.0), vec3(-1.0, 0.0, 0.0), vec3(0.0, 1.0, 0.0), vec3(0.0, -1.0, 0.0), vec3(0.0, 0.0, 1.0), vec3(0.0, 0.0, -1.0));

        float tEnd = 24.0;
        if (wDir.y > 0.001) tEnd = min(tEnd, 3.2 / wDir.y);
        else if (wDir.y < -0.001) tEnd = min(tEnd, -3.0 / wDir.y);

        const int N = 40;
        for (int i = 0; i < N; i++) {
            float dist = 0.6 * (float(i) + dither);
            if (dist > tEnd) break;
            if (dist > sceneDist) break;

            vec3 viewPos = viewDir * dist;
            vec3 wpos = (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz;

            float ffBand = smoothstep(-2.4, -1.2, wpos.y) * (1.0 - smoothstep(1.0, 2.6, wpos.y));
            if (ffBand * nightAmt < 0.001) continue;

            vec3 absPos = wpos + cameraPosition;
            vec3 cellBase = floor(absPos * cellScale);

            for (int j = 0; j < 7; j++) {
                vec3 cell = cellBase + NEIGHBORS[j];
                float seed = cell.x * 31.7 + cell.y * 17.3 + cell.z * 9.1;
                float h = cheapHash(seed + 5.11);
                if (h < gate) continue;

                bool seen = false;
                for (int k = 0; k < 24; k++) {
                    if (k >= seenCount) break;
                    if (seenSeed[k] == seed) { seen = true; break; }
                }
                if (seen) continue;
                seenSeed[seenCount % 24] = seed;
                seenCount++;

                vec3 center = (cell + 0.5 + vec3(hash01(seed + 6.1), hash01(seed + 6.3), hash01(seed + 6.5)) * 0.3 - 0.15) / cellScale;
                float a1 = hash01(seed + 3.1) * 6.2831;
                float b1 = (hash01(seed + 3.3) - 0.5) * 3.0;
                vec3 dirA = vec3(cos(a1), sin(b1), sin(a1));
                float a2 = hash01(seed + 4.1) * 6.2831;
                float b2 = (hash01(seed + 4.3) - 0.5) * 3.0;
                vec3 dirB = vec3(cos(a2), sin(b2), sin(a2));
                float spd = 0.15 + 0.20 * hash01(seed + 11.3);
                float ph = hash01(seed + 7.7) * 6.2831;
                vec3 motePos = motePath(center, dirA, dirB, spd, ph, frameTimeCounter);
                vec3 moteCam = motePos - cameraPosition;

                vec4 vp = gbufferModelView * vec4(moteCam, 1.0);
                vec4 clip = gbufferProjection * vp;
                if (clip.w <= 0.0) continue;
                vec2 moteNdc = clip.xy / clip.w;
                float viewDist = length(vp.xyz);

                vec2 moteN = moteNdc / nScale;
                float sigmaN = 0.045 / viewDist;

                vec2 dn = nndc - moteN;
                float glow = exp(-0.5 * dot(dn, dn) / (sigmaN * sigmaN));
                if (glow < 0.01) continue;

                float att = (1.0 / (1.0 + viewDist * viewDist * 0.0035)) * (1.0 - smoothstep(18.0, 24.0, viewDist));

                float freq = 0.25 + 0.45 * hash01(seed + 9.9);
                float tw = 0.65 + 0.35 * sin(frameTimeCounter * 6.2831 * freq + ph * 6.2831);

                float colorHash = hash01(seed + 17.7);
                vec3 ffCol = flagColor(pal, int(fract(colorHash * 3.7) * float(flagSize(pal))));
                float lum = dot(ffCol, vec3(0.2126, 0.7152, 0.0722));
                ffCol = mix(vec3(lum), ffCol, 1.6);

                float moteBand = smoothstep(-2.4, -1.2, moteCam.y) * (1.0 - smoothstep(1.0, 2.6, moteCam.y));

                acc += ffCol * glow * tw * att * moteBand * nightAmt * 1.8;
            }
        }
    }

    acc *= 1.0 - rainStrength * 0.85;

    color = vec4(acc, 1.0);
#else
    color = vec4(0.0, 0.0, 0.0, 1.0);
#endif
}
