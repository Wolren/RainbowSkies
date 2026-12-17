
#include "/lib/common.glsl"
#include "/lib/shadow_distort.glsl"

/* RENDERTARGETS: 6 */

uniform sampler2D depthtex0;
uniform sampler2D shadowtex0;
uniform sampler2D colortex2;

uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 cameraPosition;
uniform vec3 fogColor;
uniform float rainStrength;
uniform int isEyeInWater;
uniform int frameCounter;

in vec2 texcoord;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

vec3 screenToView(vec2 uv, float depth) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    return v.xyz / v.w;
}

float mistPuff(vec3 p) {
    float yIdx = p.y * 0.09;
    float n0 = texture(noisetex, p.xz * 0.0011 + floor(yIdx) * 0.173).r;
    float n1 = texture(noisetex, p.xz * 0.0011 + (floor(yIdx) + 1.0) * 0.173).r;
    float fine = max(mix(n0, n1, fract(yIdx)) - 0.44, 0.0);
    float coarse = max(texture(noisetex, p.xz * 0.00027 + floor(p.y * 0.012) * 0.311).g - 0.40, 0.0);
    return (fine * fine * 12.0 + coarse * coarse * 8.0) * 0.65;
}

vec2 nightDeckProfile(float uRaw) {
    float uH = clamp(uRaw, 0.0, 1.0);
    float hgt = (0.75 + 0.45 * smoothstep(0.0, 0.55, uH)) * (1.0 - 0.60 * smoothstep(0.75, 1.0, uH));
    hgt *= 1.0 - smoothstep(1.0, 1.6, uRaw);
    return vec2(hgt, uH);
}

// Mist deck rides 24 blocks at eye level.
void nightFog(vec3 viewDir, float worldDist, float openness, float sunY, int pal,
              inout vec3 scattered, inout float transmittance) {
    float nightAmt = 1.0 - smoothstep(-0.02, 0.15, sunY);
    float hazePresence = smoothstep(0.0, 0.02, NIGHT_HAZE);
    if (nightAmt < 0.01 || NIGHT_FOG_STRENGTH < 0.001 || hazePresence < 0.001) return;

    float sigma = NIGHT_FOG_STRENGTH * 3.2 / max(float(NIGHT_FOG_DISTANCE), 1.0) * hazePresence;
    float limit = min(worldDist, NIGHT_FOG_DISTANCE * 2.0);
    if (limit < 1.0) return;

    vec3 wdir = (gbufferModelViewInverse * vec4(viewDir, 0.0)).xyz;
    float fogSun = min(sunY, -0.30);
    vec3 fogDir = normalize(vec3(wdir.x, clamp(wdir.y, 0.0, 1.0) * 0.35 + 0.05, wdir.z));
    vec3 airBase = pow(max(flagSkyColor(fogDir, pal, fogSun, 1.0, fogColor), vec3(0.0)), vec3(2.2));
    float airLevel = pow(max(dot(airBase, vec3(0.2126, 0.7152, 0.0722)), 0.0), 0.55) * (9.0 * NIGHT_HAZE) * (0.35 + 0.65 * NIGHT_FOG_STRENGTH);
    airLevel = min(airLevel, 1.2);
    float az = (abs(wdir.x) + abs(wdir.z) > 1e-4) ? atan(wdir.z, wdir.x) * 0.15915494 : 0.0;
    float azC = 0.5 + 0.5 * cos(az * 6.2831853);
    float azS = 0.5 + 0.5 * sin(az * 6.2831853);
    float hueWalk = (azC * 0.55 + azS * 0.30) * (1.0 - 0.35 * NIGHT_PALETTE);
    vec3 hueLow = mix(vec3(1.0), max(flagGradient(pal, min(0.08 + hueWalk, 0.9999)), vec3(0.03)), NIGHT_PALETTE);
    vec3 hueHigh = mix(vec3(1.0), max(flagGradient(pal, min(0.38 + hueWalk * 0.95, 0.9999)), vec3(0.03)), NIGHT_PALETTE);
    hueLow /= max(dot(hueLow, vec3(0.2126, 0.7152, 0.0722)), 1e-3);
    hueHigh /= max(dot(hueHigh, vec3(0.2126, 0.7152, 0.0722)), 1e-3);
    float moonUp = smoothstep(-0.05, 0.12, (gbufferModelViewInverse * vec4(normalize(moonPosition), 0.0)).y);
    float phase = 1.0 + 1.6 * pow(clamp(dot(viewDir, normalize(moonPosition)), 0.0, 1.0), 6.0) * moonUp;

    vec3 accentAdj = flagNightHue(pal, min(0.17 + hueWalk * 1.25, 0.9999));
    vec3 hueLowA = mix(hueLow, accentAdj, NIGHT_PALETTE * 0.45);
    vec3 hueHighA = mix(hueHigh, accentAdj, NIGHT_PALETTE * 0.45);
    const int NIGHT_STEPS = 12;
    float tau = 0.0;
    float heightSum = 0.0;
    float heightUSum = 0.0;
    float wind = frameTimeCounter * 0.02;
    for (int i = 0; i < NIGHT_STEPS; i++) {
        float f = (float(i) + 0.5) / float(NIGHT_STEPS);
        float t = limit * f * f;
        float dt = limit * 2.0 * f / float(NIGHT_STEPS);
        vec3 wp = cameraPosition + wdir * t;
        vec2 deck = nightDeckProfile((wp.y - (cameraPosition.y - 6.0)) / max(NIGHT_FOG_CEILING + 6.0, 1.0));
        float puff = mistPuff(wp + vec3(wind, wind * 0.15, -wind * 0.7));
        float bank = smoothstep(0.32, 0.72, texture(noisetex, (wp.xz + vec2(wind, -wind * 0.7)) * 0.012).g);
        float dens = 0.30 + (pow(puff, 1.5) * 2.0 + puff * 0.5) * (0.45 + 0.55 * bank);
        tau += sigma * deck.x * dens * dt;
        heightSum += deck.x * dt;
        heightUSum += deck.x * deck.y * dt;
    }

    float uAvg = heightSum > 1e-4 ? heightUSum / heightSum : 0.5;
    float fogAmt = 1.0 - exp(-tau);
    vec3 hue = mix(hueLowA, hueHighA, uAvg);
    hue *= vec3(0.92, 0.96, 1.06);
    scattered += hue * (airLevel * phase) * fogAmt * transmittance * nightAmt * openness;
    transmittance *= exp(-tau);
}

void main() {
    #if DIM_SUN == 0
    color = vec4(0.0, 0.0, 0.0, 1.0);
    return;
    #endif

    vec4 maskTex = texture(colortex2, texcoord);
    float waterMask = maskTex.r;
    float cloudMask = maskTex.g;
    float z0 = texture(depthtex0, texcoord).r;

    vec3 scattered = vec3(0.0);
    float transmittance = 1.0;

    if (isEyeInWater != 1 && waterMask <= 0.25 && cloudMask <= 0.5) {
        vec3 viewDir = normalize(screenToView(texcoord, 1.0));
        float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
        int pal = activeFlagPalette(sunY);

        bool isSky = z0 >= 0.9999;
        float worldDist = isSky ? NIGHT_FOG_DISTANCE * 2.0 : length(screenToView(texcoord, z0));
        float openness = isSky ? 1.0 : smoothstep(0.03, 0.16, maskTex.a);
        nightFog(viewDir, worldDist, openness, sunY, pal, scattered, transmittance);

        #ifdef VOLUMETRICS
        {
            vec3 sunDirView = normalize(sunPosition);
            float voL = clamp(dot(viewDir, sunDirView), 0.0, 1.0);
            if (voL >= 0.02) {
                float voLGate = pow(voL, 1.2);
                float day = smoothstep(-0.02, 0.15, sunY);
                float twilight = pow(clamp(1.0 - abs(sunY * 3.5), 0.0, 1.0), 1.8);
                float night = 1.0 - day;

                vec3 shaftCol = vec3(1.0, 0.95, 0.88);
                shaftCol = mix(shaftCol, flagGradient(pal, 0.85) * 0.55 + vec3(0.45), flagTintAmount(twilight * 0.45));
                shaftCol = mix(shaftCol, vec3(0.35, 0.45, 0.75) * 0.35, night * 0.8);

                float vlAmount = (day + twilight * 0.5 + night * 0.12) * (1.0 - rainStrength * 0.85);

                float sceneDist = (z0 >= 0.9999) ? 128.0 : length(screenToView(texcoord, z0));

                float jitter = hash01(gl_FragCoord.x * 0.317 + gl_FragCoord.y * 0.619);
                const int N = VOLUMETRIC_STEPS;
                float acc = 0.0;

                mat4 shadowMVP = shadowProjection * shadowModelView;

                float stepLen = 1.0;
                float t = jitter * stepLen * 0.5;
                vec3 rayWDir = (gbufferModelViewInverse * vec4(viewDir, 0.0)).xyz;
                vec3 worldPos = (gbufferModelViewInverse * vec4(viewDir * t, 1.0)).xyz;
                vec4 shadowSpace = shadowMVP * vec4(worldPos, 1.0);
                vec4 shStep = shadowMVP * vec4(rayWDir, 0.0);

                for (int i = 0; i < N; i++) {
                    if (t > sceneDist) break;
                    vec2 clipXY = shadowSpace.xy;
                    vec2 uv = clipXY / shadowDistortFactor(clipXY) * 0.5 + 0.5;
                    float refZ = shadowSpace.z * 0.5 + 0.5;
                    float vis = 1.0;
                    if (uv.x >= 0.0 && uv.x <= 1.0 && uv.y >= 0.0 && uv.y <= 1.0 && refZ >= 0.0 && refZ <= 1.0) {
#ifdef SHADOWS
                        float s = texture(shadowtex0, uv).r;
                        vis = smoothstep(refZ - 0.0012, refZ - 0.0004, s);
#endif
                    }

                    float alt = worldPos.y + cameraPosition.y;
                    float density = exp(-max(alt, 0.0) * 0.02);

                    acc += vis * density / float(N);

                    stepLen *= 1.35;
                    t += stepLen;
                    worldPos += rayWDir * stepLen;
                    shadowSpace += shStep * stepLen;
                }

                float vl = acc * voLGate * 0.15 * vlAmount * VOLUMETRIC_STRENGTH;
                scattered += shaftCol * vl;
            }
        }
        #endif
    }

    color = vec4(scattered, transmittance);
}
