
#include "/lib/common.glsl"
#include "/lib/cloud_pass.glsl"
#include "/lib/rc_gi.glsl"
#include "/lib/shadow_distort.glsl"

/* RENDERTARGETS: 0,4 */

const bool colortex0MipmapEnabled = true;
const bool colortex4Clear = false;

uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D colortex4;
uniform sampler2D colortex5;
uniform sampler2D colortex12;
#ifdef RC_GI
uniform sampler2D colortex19;
#endif
uniform sampler2D depthtex0;
#ifdef DISTANT_HORIZONS
uniform sampler2D dhDepthTex0;
uniform mat4 dhProjectionInverse;
#endif
uniform sampler2D depthtex1;
uniform sampler2D shadowtex0;
uniform sampler2DShadow shadowtex1;
uniform sampler2D shadowcolor0;

uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform vec3 cameraPosition;
uniform vec3 fogColor;
uniform float viewWidth;
uniform float viewHeight;
uniform float rainStrength;
uniform int isEyeInWater;
uniform int frameCounter;
#if DIM_SKY_PLAIN
uniform vec3 skyColor;
#endif
uniform vec4 lightningBoltPosition;

const float sunPathRotation = -40.0; // [-180 -170 -160 -150 -140 -130 -120 -110 -100 -90 -80 -70 -60 -50 -40 -30 -20 -10 0 10 20 30 40 50 60 70 80 90 100 110 120 130 140 150 160 170 180] Sun path rotation in degrees
const int shadowMapResolution = 1024; // [512 1024 2048 4096 8192] Shadow map resolution in texels. One value pack-wide.
const float shadowDistance = 96.0; // [64.0 72.0 80.0 88.0 96.0 104.0 112.0 120.0 128.0 136.0 144.0 152.0 160.0 176.0 192.0 208.0 224.0 240.0 256.0 272.0 288.0 304.0 320.0] Shadow reach, blocks. Lower = sharper.
const int noiseTextureResolution = 64;
#if SHADOW_SAMPLES == 0
const int SHADOW_PCF_TAPS = 12;
#elif SHADOW_SAMPLES == 1
const int SHADOW_PCF_TAPS = 24;
#else
const int SHADOW_PCF_TAPS = 48;
#endif

in vec2 texcoord;

vec3 screenToView(vec2 uv, float depth) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    return v.xyz / v.w;
}

vec3 smoothLightField(vec2 uv, float centerDepth, vec3 centerPos, vec3 centerNormal, vec3 centerLight) {
    if (centerDepth >= 0.9999) return vec3(1.0);
    if (lightmapLuminance(centerLight) <= 0.0001) return vec3(1.0);

    vec2 px = vec2(1.0 / viewWidth, 1.0 / viewHeight);
    float blockPixels = abs(gbufferProjection[1][1]) * viewHeight * 0.5 / max(abs(centerPos.z), 0.5);
    float radiusPixels = clamp(blockPixels * 0.85, 1.25, 18.0);
    px *= radiusPixels;
    const vec2 OFFSETS[16] = vec2[16](
        vec2(1.0, 0.0), vec2(-1.0, 0.0), vec2(0.0, 1.0), vec2(0.0, -1.0),
        vec2(1.0, 1.0), vec2(-1.0, 1.0), vec2(1.0, -1.0), vec2(-1.0, -1.0),
        vec2(1.5, 0.0), vec2(-1.5, 0.0), vec2(0.0, 1.5), vec2(0.0, -1.5),
        vec2(1.5, 1.5), vec2(-1.5, 1.5), vec2(1.5, -1.5), vec2(-1.5, -1.5)
    );
    const float WEIGHTS[16] = float[16](2.0, 2.0, 2.0, 2.0, 1.0, 1.0, 1.0, 1.0,
                                        0.5, 0.5, 0.5, 0.5, 0.25, 0.25, 0.25, 0.25);

    vec3 sum = centerLight * 4.0;
    float weightSum = 4.0;
    float depthScale = max(abs(centerPos.z), 1.0);
    for (int i = 0; i < 16; i++) {
        vec2 tapUv = uv + OFFSETS[i] * px;
        if (tapUv.x <= 0.001 || tapUv.x >= 0.999 || tapUv.y <= 0.001 || tapUv.y >= 0.999) continue;
        float tapDepth = texture(depthtex0, tapUv).r;
        if (tapDepth >= 0.9999) continue;

        float tapZ = -linDepthInv(tapDepth, gbufferProjectionInverse);
        float depthDelta = abs(tapZ - centerPos.z);
        float depthGate = 1.0 - smoothstep(depthScale * 0.008, depthScale * 0.035, depthDelta);
        if (depthGate <= 0.001) continue;

        vec3 tapNormal = normalize(texture(colortex5, tapUv).xyz);
        float normalGate = smoothstep(0.82, 0.98, dot(centerNormal, tapNormal));
        float w = WEIGHTS[i] * depthGate * normalGate;
        sum += texture(colortex1, tapUv).rgb * w;
        weightSum += w;
    }
    return sum / max(weightSum, 0.001);
}




#ifdef CONTACT_SHADOWS
float contactShadow(vec3 viewPos, float rawDepth) {
    if (rawDepth >= 0.9999 || rawDepth < 0.56) return 1.0;
    if (length(viewPos) > 14.0) return 1.0;
    vec3 sunDir = normalize(sunPosition);
    if (sunDir.z > -0.05) return 1.0;

    float n = gbufferProjection[3][2] / (gbufferProjection[2][2] - 1.0);
    float f = gbufferProjection[3][2] / (gbufferProjection[2][2] + 1.0);
    float linA = 2.0 * n * f;
    float linB = f + n;
    float linC = f - n;

    float dither = vnoise(gl_FragCoord.xy / 512.0);
    float occ = 0.0;

    const int steps = 12;
    float stride = min(2.5, length(viewPos) * 0.25) / float(steps);
    float bias = 0.02 * stride;
    float thickness = 0.35;

    for (int i = 0; i < steps; i++) {
        vec3 p = viewPos + sunDir * ((float(i) + dither) * stride);
        vec4 clip = gbufferProjection * vec4(p, 1.0);
        if (clip.w <= 0.0) break;
        vec2 uv = clip.xy / clip.w * 0.5 + 0.5;
        if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) break;

        float hitRaw = texture(depthtex0, uv).r;
        if (hitRaw >= 0.9999) continue;
        float rayZ = linA / (linB - (clip.z / clip.w * 0.5 + 0.5) * linC);
        float hitZ = linA / (linB - hitRaw * linC);
        float gap = rayZ - hitZ;
        if (gap > bias && gap < thickness) {
            occ = max(occ, 1.0 - smoothstep(thickness * 0.6, thickness, gap));
        }
    }
    return 1.0 - occ;
}
#endif

float shadowRawDepth(sampler2D map, vec2 uv) {
    ivec2 t = ivec2(clamp(uv, vec2(0.0), vec2(1.0)) * float(shadowMapResolution));
    return texelFetch(map, min(t, ivec2(shadowMapResolution - 1)), 0).r;
}

vec2 shadowTapUV(vec2 clipXY, vec2 offset) {
    vec2 p = clipXY + offset;
    return p / shadowDistortFactor(p) * 0.5 + 0.5;
}

#ifdef SHADOW_LEGACY
float shadowFactorSample(sampler2D shadowMap, vec3 sc, float bias, float radius, float blur, int n, float ang) {

    float c = cos(ang), s = sin(ang);
    mat2 rot = mat2(c, -s, s, c);
    float vis = 0.0;
    for (int i = 0; i < 48; i++) {
        if (i >= n) break;
        float fi = float(i);
        float r = sqrt((fi + 0.5) / float(n));
        float a = fi * 2.39996323;
        vec2 g = vec2(cos(a), sin(a)) * r;
        float texDepth = shadowRawDepth(shadowMap, sc.xy + rot * g * radius);
        vis += smoothstep(sc.z - bias - blur, sc.z - bias + blur, texDepth);
    }
    return vis / float(n);
}

float shadowBlockerDepth(sampler2D shadowMap, vec3 sc, float bias, float searchRadius, float ang) {
    const int n = 16;
    float c = cos(ang), s = sin(ang);
    mat2 rot = mat2(c, -s, s, c);
    float sum = 0.0;
    float hits = 0.0;
    for (int i = 0; i < 16; i++) {
        float fi = float(i);
        float r = sqrt((fi + 0.5) / float(n));
        float a = fi * 2.39996323;
        vec2 g = vec2(cos(a), sin(a)) * r;
        float d = shadowRawDepth(shadowMap, sc.xy + rot * g * searchRadius);
        if (d < sc.z - bias) {
            sum += d;
            hits += 1.0;
        }
    }
    return (hits > 0.0) ? sum / hits : -1.0;
}

vec3 shadowVisibilityDir(vec3 worldPos, vec3 worldNormal, vec3 lightDirWorld) {
    float texelWorld = 2.0 * shadowDistance / float(shadowMapResolution);
    vec3 samplePos = worldPos + worldNormal * (SHADOW_OFFSET * texelWorld);
    vec4 shadowSpace = shadowProjection * shadowModelView * vec4(samplePos, 1.0);
    vec3 sc = shadowSpace.xyz * 0.5 + 0.5;
    if (sc.x < 0.0 || sc.x > 1.0 || sc.y < 0.0 || sc.y > 1.0 || sc.z < 0.0 || sc.z > 1.0) {
        return vec3(1.0);
    }
    float bias = 0.0006;
    float ang = hash01(gl_FragCoord.x * 0.317 + gl_FragCoord.y * 0.619) * 6.2831853;
    float texel = 1.0 / float(shadowMapResolution);
    float radius = 1.5 * texel;
    float blur = 0.0030;

    #if SHADOW_SAMPLES == 0
    float dAll = shadowRawDepth(shadowtex0, sc.xy);
    if (sc.z - bias <= dAll) return vec3(1.0);
    if (texture(shadowtex1, vec3(sc.xy, sc.z - bias)) < 0.5) return vec3(0.0);
    return texture(shadowcolor0, sc.xy).rgb;
    #else
    // Legacy path reads shadowtex0 raw.
    float cAll = shadowRawDepth(shadowtex0, sc.xy);
    if (!(sc.z - bias > cAll)) return vec3(1.0);
    if (texture(shadowtex1, vec3(sc.xy, sc.z - bias)) < 0.5) {
        if (texture(shadowtex1, vec3(sc.xy, sc.z - bias - 0.015)) < 0.5) {
            return vec3(0.0);
        }
        #if SHADOW_SAMPLES == 2
        float blocker = -1.0;
        if (SHADOW_SOFTNESS > 0.0) {
            blocker = shadowBlockerDepth(shadowtex0, sc, bias, 8.0 * texel, ang);
        }
        if (blocker > 0.0) {
            float penumbra = (sc.z - bias - blocker) * 0.0046 * SHADOW_SOFTNESS;
            radius = clamp(penumbra, radius, 24.0 * texel);
        }
        #endif
        return vec3(shadowFactorSample(shadowtex0, sc, bias, radius, blur, (SHADOW_SAMPLES == 1) ? 24 : 48, ang));
    }
    return texture(shadowcolor0, sc.xy).rgb * shadowFactorSample(shadowtex0, sc, bias, radius, blur, (SHADOW_SAMPLES == 1) ? 24 : 48, ang);
    #endif
}

vec3 shadowVisibility(vec3 worldPos, vec3 worldNormal) {
    vec3 lightDirWorld = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);
    return shadowVisibilityDir(worldPos, worldNormal, lightDirWorld);
}
#else
// One texel in undistorted clip units.
float shadowClipPerTexel(float distortFactor) {
    return (2.0 / float(shadowMapResolution)) * distortFactor;
}

float shadowBlocker(vec2 clipXY, float refZ, float searchRadius, float ang) {
    const int n = 16;
    float c = cos(ang), s = sin(ang);
    mat2 rot = mat2(c, -s, s, c);
    float sum = 0.0;
    float hits = 0.0;
    for (int i = 0; i < 16; i++) {
        float fi = float(i);
        float r = sqrt((fi + 0.5) / float(n));
        float a = fi * 2.39996323;
        vec2 g = vec2(cos(a), sin(a)) * r;
        float d = shadowRawDepth(shadowtex0, shadowTapUV(clipXY, rot * g * searchRadius));
        if (d < refZ) {
            sum += d;
            hits += 1.0;
        }
    }
    return (hits > 0.0) ? sum / hits : -1.0;
}

float shadowPcf(sampler2DShadow map, vec2 clipXY, float refZ, float radius, float sharp, int n, float ang) {
    float c = cos(ang), s = sin(ang);
    mat2 rot = mat2(c, -s, s, c);
    float vis = 0.0;
    for (int i = 0; i < 48; i++) {
        if (i >= n) break;
        float fi = float(i);
        float r = sqrt((fi + 0.5) / float(n));
        float a = fi * 2.39996323;
        vec2 g = vec2(cos(a), sin(a)) * r;
        vis += texture(map, vec3(shadowTapUV(clipXY, rot * g * radius), refZ));
        if (i == 3) {
            if (vis > 4.0 - 0.0001) return 1.0;
            if (vis < 0.0001) return 0.0;
        }
    }
    return clamp((vis / float(n) - sharp) / (1.0 - 2.0 * sharp), 0.0, 1.0);
}

float shadowSoftPcf(vec2 clipXY, float refZ, float radius, int n, float ang) {
    float c = cos(ang), s = sin(ang);
    mat2 rot = mat2(c, -s, s, c);
    float vis = 0.0;
    for (int i = 0; i < 48; i++) {
        if (i >= n) break;
        float fi = float(i);
        float r = sqrt((fi + 0.5) / float(n));
        float a = fi * 2.39996323;
        vec2 g = vec2(cos(a), sin(a)) * r;
        float d = shadowRawDepth(shadowtex0, shadowTapUV(clipXY, rot * g * radius));
        vis += smoothstep(refZ - 0.0030, refZ + 0.0030, d);
    }
    return vis / float(n);
}

vec3 shadowVisibilityDir(vec3 worldPos, vec3 worldNormal, vec3 lightDirWorld) {
    float ndlShadow = clamp(dot(worldNormal, lightDirWorld), 0.0, 1.0);
    float tanTheta = sqrt(max(1.0 - ndlShadow * ndlShadow, 0.0001)) / max(ndlShadow, 0.1);

    mat4 shadowMVP = shadowProjection * shadowModelView;
    vec4 shadowSpace0 = shadowMVP * vec4(worldPos, 1.0);
    float distortFactor = shadowDistortFactor(shadowSpace0.xy);
    float clipPerTexel = shadowClipPerTexel(distortFactor);
    float biasTexels = SHADOW_OFFSET * clamp(2.0 * tanTheta / max(ndlShadow, 0.1), 1.0, 4.0);
    vec3 normalOffset = worldNormal * (biasTexels * clipPerTexel * shadowDistance);

    vec4 shadowSpace = shadowMVP * vec4(worldPos + normalOffset, 1.0);
    vec2 clipXY = shadowSpace.xy;
    float refZ = shadowSpace.z * 0.5 + 0.5;
    refZ -= SHADOW_RAMP * clamp(1.0 + tanTheta * 0.5, 1.0, 3.0);
    vec2 uv = clipXY / distortFactor * 0.5 + 0.5;
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0 || refZ < 0.0 || refZ > 1.0) {
        return vec3(1.0);
    }

#if RS_TAA_JITTER == 1
    float ang = hash01(gl_FragCoord.x * 0.317 + gl_FragCoord.y * 0.619 + float(frameCounter % 512) * 0.1731) * 6.2831853;
#else
    // Fixed angle trades jitter noise for visible stripes.
    float ang = 0.7;
#endif

    float grazing = clamp(1.0 + tanTheta * 0.5, 1.0, 3.0);

    float softAmt = SHADOW_SOFTNESS / 20.0;
    float floorClip = clamp(SHADOW_MIN_PENUMBRA * softAmt, 1.0, SHADOW_MAX_PENUMBRA) * clipPerTexel;

    float penumbraClip = 0.0;
    if (SHADOW_SOFTNESS > 0.0) {
        float blockerZ = shadowBlocker(clipXY, refZ, 8.0 * clipPerTexel, ang);
        if (blockerZ > 0.0) {
            float blockerBlocks = max(refZ - blockerZ, 0.0) * 2.0 * shadowDistance;
            penumbraClip = blockerBlocks * SUN_ANGULAR_RADIUS * softAmt / shadowDistance;
        }
    }
    float filterClip = min(max(penumbraClip, floorClip) * grazing, SHADOW_MAX_PENUMBRA * clipPerTexel);
    int taps = SHADOW_PCF_TAPS;
    float sharp = min(0.5 * (1.0 - clipPerTexel / floorClip), 0.4375) * max((floorClip - penumbraClip) / floorClip, 0.0) / grazing;

    float cAll = shadowRawDepth(shadowtex0, uv);
    vec3 result;
    if (refZ > cAll && texture(shadowtex1, vec3(uv, refZ)) > 0.5) {
        result = texture(shadowcolor0, uv).rgb * vec3(shadowSoftPcf(clipXY, refZ, filterClip, taps, ang));
    } else {
#ifdef TAA
        result = vec3(shadowPcf(shadowtex1, clipXY, refZ, filterClip, sharp, taps, ang));
#else
        // shadowSoftPcf handles these spatial taps.
        result = vec3(shadowSoftPcf(clipXY, refZ, filterClip, taps, ang));
#endif
    }
    float border = 1.0 - smoothstep(0.9, 1.0, max(abs(uv.x * 2.0 - 1.0), abs(uv.y * 2.0 - 1.0)));
    return mix(vec3(1.0), result, border);
}

vec3 shadowVisibility(vec3 worldPos, vec3 worldNormal) {
    vec3 lightDirWorld = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);
    return shadowVisibilityDir(worldPos, worldNormal, lightDirWorld);
}
#endif

#if DIM_CLOUDS
#ifdef CLOUD_SHADOWS
float cloudShadowAt(vec3 worldPos) {
    const float cloudPlane = 261.0;
    float eyeY = worldPos.y + cameraPosition.y;
    if (eyeY > cloudPlane - 32.0) return 1.0;

    vec3 sunDir = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);
    vec3 hit = worldPos + cameraPosition + (sunDir / max(abs(sunDir.y), 0.05)) * max(cloudPlane - eyeY, 0.0);

    vec2 uv = hit.xz * 0.00035;
    vec2 wind = vec2(frameTimeCounter * 0.0006, frameTimeCounter * 0.00023);
    float body = texture(noisetex, uv + wind).r;
    float edge = texture(noisetex, uv * 3.0 - wind * 1.7).g;
    float cover = body * 0.7 + edge * 0.3;

    return exp(-1.6 * smoothstep(0.20, 0.90, cover));
}
#endif
#endif // DIM_CLOUDS

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif
#if MC_VERSION < 11802
#define exposureState gl_FragData[1]
#else
layout (location = 1) out vec4 exposureState;
#endif

vec3 heatSourceTap(vec2 uv, vec2 off) {
    vec2 t = uv + off;
    float id = texture(colortex5, t).a; // Tiers 9/10/11 = glowstone+lamps/glim/tinted glow. Bare colortex5.a = 0
    vec3 c = texture(colortex0, t).rgb;
#ifndef NETHER_HEAT_LEGACY
    float peak = max(c.r, max(c.g, c.b));
    float warm = (c.r - c.b) / max(peak, 0.001);
    float src = (1.0 - smoothstep(8.5, 9.0, id))
              * smoothstep(0.30, 0.60, warm)
              * smoothstep(0.25, 0.45, peak);
#else
    float src = 1.0 - smoothstep(8.5, 9.0, id);
#endif
    return c * src;
}


void main() {
    vec4 sceneRaw = texture(colortex0, texcoord);
    vec3 scene = sceneRaw.rgb;
    vec4 maskTex = texture(colortex2, texcoord);
    float waterMask = maskTex.r;
    float cloudMask = maskTex.g;
    float depth = texture(depthtex0, texcoord).r;
#ifdef DISTANT_HORIZONS
    float dhDepth = texture(dhDepthTex0, texcoord).r;
    bool isDH = (depth >= 0.9999 && dhDepth < 1.0);
#else
    bool isDH = false;
#endif

    vec4 normDataAll = texture(colortex5, texcoord);
    float matID = normDataAll.a; // matID: 0=terrain 1=glass 2=entities/lightning 3=hand 4=block-entities 5=water 6=spidereyes/block 7=particles 8=clouds/lava 9-11=emitter tiers. Sniff.
    bool isHand = matID > 2.5 && matID < 3.5;
    bool isParticle = matID > 6.5 && matID < 7.5;
    float particleDist = isParticle ? texture(colortex1, texcoord).a : 0.0;

    float fogDepth = isHand ? 0.0 : depth;
    if (waterMask > 0.25 && isEyeInWater != 1) {
        float wd = texture(depthtex1, texcoord).r;
        fogDepth = (wd < 0.9999) ? wd : 1.0;
    }

    scene = pow(scene, vec3(2.2));

    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);
    float day = skyDayAmount(sunY);
    float twilight = skyTwilightAmount(sunY);
    float night = skyNightAmount(sunY);
    float rainAmt = smoothstep(0.0, 0.85, clamp(rainStrength, 0.0, 1.0));

    vec3 viewDir = normalize(screenToView(texcoord, 1.0));
    vec3 wdir = (gbufferModelViewInverse * vec4(viewDir, 0.0)).xyz;
    vec3 sunDirWorld = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);

    vec3 moonDirView = normalize(moonPosition);
    vec3 moonDirWorld = normalize((gbufferModelViewInverse * vec4(moonDirView, 0.0)).xyz);
    float moonUp = smoothstep(-0.08, 0.06, moonDirWorld.y);
    float moonPhaseTerm = clamp(0.2 + 0.8 * cos(0.125 * 6.2831853 * float(moonPhase)), 0.0, 1.0);

    float nightFogClock = night;
    if (depth < 0.9999 && matID < 4.5 && rainAmt > 0.001) {
        float skyExpose = 0.35 + 0.65 * smoothstep(0.03, 0.50, clamp(maskTex.a, 0.0, 1.0));
        scene *= mix(vec3(1.0), vec3(0.82, 0.89, 0.98), rainAmt * (0.35 + 0.40 * day) * skyExpose);
    }

#if DIM_SKY_PLAIN
    if (depth >= 0.9999 && !isHand && !isParticle && !isDH && max(sceneRaw.r, max(sceneRaw.g, sceneRaw.b)) < 0.25 && cloudMask < 0.5) {
        scene = domeSpace(skyColor);
    }
#elif DIM_SKY_FLAG
    if (depth >= 0.9999 && !isHand && !isParticle && !isDH && max(sceneRaw.r, max(sceneRaw.g, sceneRaw.b)) < 0.25 && cloudMask < 0.5) {
        scene = domeSpace(skyWeather(skyDome(wdir, sunDirWorld, pal, sunY, fogColor), wdir, sunY, rainStrength));
    }
#elif DIM_SKY_HAZE
    if (depth >= 0.9999 && !isHand && !isParticle && !isDH && max(sceneRaw.r, max(sceneRaw.g, sceneRaw.b)) < 0.25 && cloudMask < 0.5) {
        scene = netherSky(wdir, fogColor, cameraPosition + wdir * 160.0, pal);
    }
#elif DIM_SKY_LAVA
    if (depth >= 0.9999 && !isHand && !isParticle && !isDH && cloudMask < 0.5) {
        scene = domeSpace(endAuroraSky(wdir, frameTimeCounter, pal));
    }
#endif

#if RS_CELESTIAL_SUN == 1
    if (depth >= 0.9999 && !isHand && !isParticle && !isDH && cloudMask < 0.5) {
        vec3 cSunW = sunDirWorld;
        vec3 cMoonW = normalize((gbufferModelViewInverse * vec4(normalize(moonPosition), 0.0)).xyz);
        scene += (celestialSun(wdir, cSunW, sunY) + celestialMoon(wdir, cMoonW, pal))
               * (1.0 - smoothstep(0.10, 0.80, rainStrength) * 0.85);
    }
#endif


    if (depth < 0.9999 || isDH) {
        vec3 viewPos = screenToView(texcoord, depth);
#ifdef DISTANT_HORIZONS
        if (isDH) {
            vec4 dhClip = dhProjectionInverse * vec4(texcoord * 2.0 - 1.0, dhDepth * 2.0 - 1.0, 1.0);
            viewPos = dhClip.xyz / dhClip.w;
        }
#endif
        float dist = length(viewPos);

        vec4 normData = normDataAll;
        vec3 n = normData.xyz;
        if (dot(n, n) < 0.5) {
            n = normalize(gbufferModelView[1].xyz);
        }
        n = normalize(n);

#ifdef SMOOTH_LIGHT
        if (matID < 0.5 || (matID > 3.5 && matID < 4.5)) {
            vec3 currentLight = texture(colortex1, texcoord).rgb;
            vec3 smoothLight = smoothLightField(texcoord, depth, viewPos, n, currentLight);
            vec3 lightRatio = smoothLight / max(currentLight, vec3(0.001));
            #if defined(NETHER)
            float darkAmt = 1.0;
            #else
            float darkAmt = 1.0 - smoothstep(0.05, 0.25, lightmapLuminance(currentLight));
            #endif
            scene *= mix(vec3(1.0), clamp(lightRatio, vec3(0.5), vec3(1.8)), darkAmt);
        }
#endif

#ifdef SSAO
        if (!isHand && matID < 5.5) {
            vec2 aoPx = 1.0 / (vec2(viewWidth, viewHeight) * POST_SCALE);
            float aoSum = 0.0;
            float aoWeight = 0.0;
            for (int ax = 0; ax < 2; ax++) {
                for (int ay = 0; ay < 2; ay++) {
                    vec2 aoUv = texcoord + (vec2(float(ax), float(ay)) - 0.5) * aoPx;
                    vec3 aoPos = screenToView(aoUv, texture(depthtex1, aoUv).r);
                    float w = 1.0 / (abs(aoPos.z - viewPos.z) * 8.0 + 0.05);
                    aoSum += texture(colortex12, aoUv).r * w;
                    aoWeight += w;
                }
            }
            float aoFactor = mix(1.0, aoSum / max(aoWeight, 0.0001), SSAO_STRENGTH);
            scene *= max(aoFactor, 0.0);
        }
#endif

        float caveAmt = caveAmount(clamp(maskTex.a, 0.0, 1.0));
        float specStr = 0.03;
        float shin = 16.0;
        float lightFactor = 1.0;
        if (matID > 5.5) {
            lightFactor = 0.0;
        } else if (matID > 4.5) {
            lightFactor = 0.0;
        } else if (matID > 3.5) {
            specStr = 0.04;
        } else if (matID > 2.5) {
            specStr = 0.10; shin = 24.0;
        } else if (matID > 1.5) {
            specStr = 0.08; shin = 24.0;
        } else if (matID > 0.5) {
            specStr = 0.60; shin = 48.0;
        }
        float pbrReflectance = maskTex.b;
        float pbrRoughness = clamp(texture(colortex1, texcoord).a, 0.0, 1.0);
        if (pbrReflectance > 0.001) {
            float smoothness = 1.0 - sqrt(pbrRoughness);
            shin = mix(12.0, 64.0, smoothness);
            specStr = clamp(specStr * (0.5 + 1.5 * pbrReflectance), 0.0, 1.2);
        }
        specStr *= SPECULAR_STRENGTH;
        vec3 sunDirView = normalize(sunPosition);
        vec3 viewDirUnit = normalize(viewPos);
        float ndl = clamp(dot(n, sunDirView), 0.0, 1.0);

        float opaqueDepth = texture(depthtex1, texcoord).r;
        bool glassInFront = depth < opaqueDepth - 0.001 && depth < 0.9999;
        float skyGate = smoothstep(0.04, 0.14, maskTex.a);
        vec3 sunVis = vec3(1.0);
        float ndlSoft = 1.0;
        vec3 worldPos = (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz;
        vec3 worldNormal = normalize((gbufferModelViewInverse * vec4(n, 0.0)).xyz);
        bool litPixel = day > 0.001 && skyGate > 0.001 && waterMask < 0.25 && cloudMask < 0.5;
        if (litPixel) {
            if (!glassInFront && !isHand && !isParticle) {
#ifdef SHADOWS
                sunVis = shadowVisibility(worldPos, worldNormal);
                float sunDist = length(worldPos);
                sunVis = mix(vec3(1.0), sunVis, 1.0 - smoothstep(SHADOW_FADE_START * shadowDistance, shadowDistance, sunDist));
#endif
                #ifdef CONTACT_SHADOWS
                float contactVis = mix(1.0, contactShadow(viewPos, depth), 0.6 * CONTACT_SHADOW_STRENGTH * day * (1.0 - rainStrength * 0.7));
                sunVis = min(sunVis, vec3(contactVis));
                #endif
                #if RS_CLOUD_SHADOWS == 1
                if (cloudsDrawn() || RS_VOLUMETRIC_CLOUDS == 1) {
                    sunVis *= mix(1.0, cloudShadowAt(worldPos), CLOUD_SHADOW_STRENGTH * day * (1.0 - rainStrength * 0.85));
                }
                #endif
            }
            sunVis = mix(vec3(1.0), sunVis, skyGate);
            sunVis *= mix(1.0, 0.45, rainAmt);
            if (lightFactor > 0.5) {
                ndlSoft = mix(0.86, 1.0, ndl);
            }
        }
#ifdef SHADOW_LEGACY
        vec3 legacyFactor = 1.0 - SHADOW_STRENGTH * day * (1.0 - sunVis * ndlSoft);
        scene *= legacyFactor;
#else
        vec3 daylitShare = scene * clamp(maskTex.a, 0.0, 1.0);
        vec3 occluded = day * (vec3(1.0) - sunVis * ndlSoft);
        scene = (scene - daylitShare) + daylitShare * (vec3(1.0) - SHADOW_STRENGTH * occluded);
#endif

        float visLum = max(sunVis.r, max(sunVis.g, sunVis.b));
        if (litPixel && lightFactor > 0.5 && visLum > 0.001) {
            vec3 hvRaw = sunDirView - viewDirUnit;
            float hvLen = length(hvRaw);
            if (hvLen > 1e-6) {
                vec3 hv = hvRaw / hvLen;
                float spec = pow(max(dot(n, hv), 0.0), shin) * specStr;
                spec *= day * (1.0 - rainStrength * 0.8) * visLum;
                scene += spec * sunVis * vec3(1.0, 0.95, 0.85);
            }
        }
        float wetMask = clamp(wetness, 0.0, 1.0) * smoothstep(0.15, 0.70, clamp(maskTex.a, 0.0, 1.0))
                      * smoothstep(-0.05, 0.35, worldNormal.y);
        if (matID < 0.5 && wetMask > 0.001) {
            float wetTop = smoothstep(0.10, 0.85, worldNormal.y);
            float wet = wetMask * (0.55 + 0.45 * wetTop);
            scene *= 1.0 - 0.16 * wet;
            vec3 wetView = normalize(viewPos);
            vec3 wetViewRefl = reflect(wetView, n);
            vec3 wetWorldRefl = normalize((gbufferModelViewInverse * vec4(wetViewRefl, 0.0)).xyz);
            vec3 wetSky = skyWeather(flagSkyColor(wetWorldRefl, sunDirWorld, pal, sunY, 1.0, fogColor),
                                     wetWorldRefl, sunY, rainStrength);
            wetSky = pow(max(wetSky, vec3(0.0)), vec3(2.2));
            float wetCos = clamp(dot(n, -wetView), 0.0, 1.0);
            float wetFres = 0.035 + 0.965 * pow(1.0 - wetCos, 5.0);
            scene += wetSky * (wetFres * wet * 0.42);
        }

#if DIM_SUN
        float moonGate = night * moonUp * moonPhaseTerm * (1.0 - rainStrength * 0.8);
        float skyShare = clamp(maskTex.a, 0.0, 1.0) * skyGate;
        if (moonGate > 0.001 && lightFactor > 0.5 && skyShare > 0.001) {
            vec3 moonShadow = vec3(1.0);
            if (!glassInFront && !isHand && !isParticle) {
#ifdef SHADOWS
                moonShadow = shadowVisibilityDir(worldPos, worldNormal, moonDirWorld);
                float moonDist = length(worldPos);
                moonShadow = mix(vec3(1.0), moonShadow, 1.0 - smoothstep(SHADOW_FADE_START * shadowDistance, shadowDistance, moonDist));
                moonShadow = mix(vec3(1.0), moonShadow, 1.0 - smoothstep(-0.08, -0.01, sunY));
#endif
            }
            float moonFace = clamp(dot(worldNormal, moonDirWorld), 0.0, 1.0);
            float moonVis = clamp(dot(moonShadow, vec3(0.2126, 0.7152, 0.0722)), 0.0, 1.0) * moonFace;
            vec3 moonHue = nightAccentTint(pal, 0.45);
            moonHue /= max(lightmapLuminance(moonHue), 0.05);
            vec3 bakedLight = max(texture(colortex1, texcoord).rgb, vec3(0.015));
            vec3 moonAlbedo = clamp(scene / bakedLight, vec3(0.0), vec3(1.2));
            scene *= 1.0 - MOONLIGHT_STRENGTH * 0.45 * moonGate * skyShare * (1.0 - moonVis);
            scene += moonAlbedo * moonHue * (MOONLIGHT_STRENGTH * 0.70 * moonGate * skyShare * moonVis);
            vec3 moonHvRaw = moonDirView - viewDirUnit;
            float moonHvLen = length(moonHvRaw);
            if (moonHvLen > 1e-6) {
                vec3 moonHv = moonHvRaw / moonHvLen;
                float moonSpec = pow(max(dot(n, moonHv), 0.0), shin) * specStr;
                scene += moonHue * (moonSpec * moonGate * skyShare * moonVis * 2.0);
            }
        }
#endif

#ifdef RC_GI
        if ((matID < 5.5 && !isHand) || isParticle)
        {
            vec3 rcLightBuf = texture(colortex1, texcoord).rgb;
            vec3 rcLmap = max(pow(max(rcLightBuf, vec3(0.0)), vec3(1.0 / 2.2)), vec3(0.02));
            vec3 rcAlbedo = clamp(sceneRaw.rgb / rcLmap, vec3(0.0), vec3(1.0));

#ifdef RC_SVGF
            vec3 rcIndirect = texture(colortex19, texcoord).rgb;
#else
            vec3 rcViewNormal = texture(colortex5, texcoord).xyz;
            vec3 rcNormalWorld = normalize((gbufferModelViewInverse * vec4(rcViewNormal, 0.0)).xyz);
            vec3 rcIndirect = rcIndirectAt(texcoord, rcNormalWorld);
#endif

            scene += rcIndirect * rcAlbedo * RC_GI_STRENGTH;
        }
#endif

        #ifdef SSR
        float ssrRough = texture(colortex1, texcoord).a;
        float ssrRefl = texture(colortex2, texcoord).b;
        float ssrWeight = 0.0;
        if (matID > 0.5 && matID < 1.5) {
            ssrWeight = 0.35;                                  // glass, as ever.
        } else if (matID < 0.5 && ssrRefl > 0.05 && ssrRough < 0.45) {
            ssrWeight = ssrRefl;                               // smooth material terrain.
        }
        if (ssrWeight > 0.001) {
            vec3 r = reflect(viewDirUnit, n);
            vec3 pos = viewPos;
            vec3 refl = vec3(0.0);
            float found = 0.0;
            vec2 hitUv = vec2(0.0);
            bool skyRefl = false;
            for (int i = 0; i < SSR_STEPS; i++) {
                pos += r * 0.5;
                vec4 clip = gbufferProjection * vec4(pos, 1.0);
                if (clip.w < 0.001) break;
                vec3 ndc = clip.xyz / clip.w;
                vec2 suv = ndc.xy * 0.5 + 0.5;
                if (suv.x < 0.02 || suv.x > 0.98 || suv.y < 0.02 || suv.y > 0.98) break;
                vec4 hitMask = texture(colortex2, suv);
                float sd = texture(depthtex0, suv).r;
                if (hitMask.g > 0.5 || sd >= 0.9999) {
                    hitUv = suv;
                    skyRefl = true;
                    found = 1.0;
                    break;
                }
                vec3 sPos = screenToView(suv, sd);
                if (sPos.z > pos.z && sPos.z - pos.z < 2.0) {
                    hitUv = suv;
                    refl = texture(colortex0, suv).rgb;
                    found = 1.0;
                    break;
                }
            }
            if (skyRefl) {
                vec3 rWorld = normalize((gbufferModelViewInverse * vec4(r, 0.0)).xyz);
#if DIM_SKY_PLAIN
                refl = domeSpace(skyColor);
#elif DIM_SKY_HAZE
                refl = netherSky(rWorld, fogColor, cameraPosition + rWorld * 160.0, pal);
#elif DIM_SKY_LAVA
                refl = domeSpace(endAuroraSky(rWorld, frameTimeCounter, pal));
#else
                refl = skyWeather(flagSkyColor(rWorld, sunDirWorld, pal, sunY, 1.0, fogColor),
                                  rWorld, sunY, rainStrength);
#endif
#if RS_CELESTIAL_SUN == 1
                vec3 cSunW = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);
                vec3 cMoonW = normalize((gbufferModelViewInverse * vec4(normalize(moonPosition), 0.0)).xyz);
                refl += clamp(pow(celestialSun(rWorld, cSunW, sunY) + celestialMoon(rWorld, cMoonW, pal), vec3(1.0 / 2.2)) * 0.45, vec3(0.0), vec3(1.2))
                      * (1.0 - smoothstep(0.10, 0.80, rainStrength) * 0.85);
#endif
            }
            if (found > 0.5) {
                float fres = 0.04 + 0.96 * pow(1.0 - abs(dot(viewDirUnit, n)), 5.0);
                float edge = smoothstep(0.0, 0.06, hitUv.x) * smoothstep(0.0, 0.06, 1.0 - hitUv.x)
                * smoothstep(0.0, 0.06, hitUv.y) * smoothstep(0.0, 0.06, 1.0 - hitUv.y);
                float strength = fres * edge * ssrWeight * clamp(1.0 - dist * 0.0035, 0.0, 1.0) * SSR_STRENGTH; // ssrWeight caps at 1.0 for mirror-like gear.
                scene = mix(scene, pow(refl, vec3(2.2)) * 1.05, strength);
            }
        }
        #endif

#if DIM_SKY_LAVA
        if (matID < 4.5) {
            float skyAccess = smoothstep(0.03, 0.45, clamp(maskTex.a, 0.0, 1.0));
            if (skyAccess > 0.001) {
                vec3 bakedLight = max(texture(colortex1, texcoord).rgb, vec3(0.03));
                vec3 rawLinear = pow(max(sceneRaw.rgb, vec3(0.0)), vec3(2.2));
                vec3 albedoLinear = clamp(rawLinear / bakedLight, vec3(0.0), vec3(1.25));
                vec3 lightPos = worldPos + cameraPosition;
                float fA = flagFieldRaw(lightPos, 2.6, frameTimeCounter * 0.0034 * FLAG_FIELD_SPEED);
#if CLOUD_QUALITY > 12
                float fB = flagFieldRaw(lightPos + vec3(41.0, 13.0, -29.0), 3.7, -frameTimeCounter * 0.0026 * FLAG_FIELD_SPEED);
#endif
                float palette = clamp(END_SKY_PALETTE, 0.0, 1.0);
                vec3 teal = vec3(0.24, 0.90, 0.72);
                vec3 hueA = mix(teal, flagReadableColor(pal, fA, 0.25), palette);
#if CLOUD_QUALITY > 12
                vec3 hueB = mix(teal, flagReadableColor(pal, fB, 0.25), palette);
                vec3 lightHue = pow(mix(hueA, hueB, 0.40), vec3(2.2));
#else
                vec3 lightHue = pow(hueA, vec3(2.2));
#endif
                lightHue /= max(lightmapLuminance(lightHue), 0.05);
                float face = clamp(worldNormal.y * 0.5 + 0.5, 0.0, 1.0);
                float handScale = isHand ? 0.60 : 1.0;
                float skyPower = clamp(END_SKY_BRIGHTNESS, 0.0, 2.0);
                float lightAmt = skyAccess * mix(0.22, 1.0, face) * handScale
                               * 0.30 * skyPower * (0.65 + 0.35 * palette);
                scene += albedoLinear * lightHue * lightAmt;
            }
        }
#endif



        vec3 fogPos = isParticle ? viewDir * particleDist : screenToView(texcoord, fogDepth);
#ifdef DISTANT_HORIZONS
        if (isDH) fogPos = viewPos;
#endif
        float fogH = length(fogPos.xz);
        vec3 fogWorld = (gbufferModelViewInverse * vec4(fogPos, 1.0)).xyz + cameraPosition;
        float fogNoiseA = texture(noisetex, fogWorld.xz * 0.000055 + vec2(frameTimeCounter * 0.021, -frameTimeCounter * 0.034)).r;
        float fogNoiseB = texture(noisetex, fogWorld.xz * 0.00011 + vec2(-frameTimeCounter * 0.047, frameTimeCounter * 0.058)).g;
        float fogNight = 0.0;
#if DIM_SKY_FLAG
        fogNight = nightFogClock * (1.0 - caveAmt);
#endif
        float dayBase = 64.0 + fogNoiseA * 24.0 + fogNoiseB * 15.0;
        float nightBase = dayBase + (NIGHT_FOG_CEILING - 44.0) * 0.6;
        float fogBase = mix(dayBase, nightBase, fogNight);
        float fogAlt = clamp(exp2(-max(fogWorld.y - fogBase, 0.0) * 0.018), 0.0, 1.0);

#if DIM_SKY_HAZE
        float netherD = 1.0 - exp(-(fogH / (NETHER_FOG_DISTANCE * 1.5)) * 2.2
                                  - pow(fogH / (NETHER_FOG_DISTANCE * 1.5), 2.0) * 2.5);
        netherD = clamp(netherD * NETHER_MURK_AMOUNT, 0.0, 1.0);

        vec3 heatGlow = vec3(0.0);
        float hotAmt = 0.0;
        float farGate = 0.0;
        float heatBody = smoothstep(0.35, 0.70, dot(scene, vec3(0.299, 0.587, 0.114)));
        float heatGate = 0.0;
        if (matID < 8.5) {
            vec2 ptex = vec2(1.0 / viewWidth, 1.0 / viewHeight);
            heatGlow = heatSourceTap(texcoord, vec2(ptex.x * 3.0, 0.0));
            heatGlow += heatSourceTap(texcoord, vec2(-ptex.x * 3.0, 0.0));
            heatGlow += heatSourceTap(texcoord, vec2(0.0, ptex.y * 3.0));
            heatGlow += heatSourceTap(texcoord, vec2(0.0, -ptex.y * 3.0));
            heatGlow += (heatSourceTap(texcoord, vec2(ptex.x * 8.0, 0.0))
                       + heatSourceTap(texcoord, vec2(-ptex.x * 8.0, 0.0))
                       + heatSourceTap(texcoord, vec2(0.0, ptex.y * 8.0))
                       + heatSourceTap(texcoord, vec2(0.0, -ptex.y * 8.0))) * 0.5;
            heatGlow += (heatSourceTap(texcoord, vec2(ptex.x * 16.0, 0.0))
                       + heatSourceTap(texcoord, vec2(-ptex.x * 16.0, 0.0))
                       + heatSourceTap(texcoord, vec2(0.0, ptex.y * 16.0))
                       + heatSourceTap(texcoord, vec2(0.0, -ptex.y * 16.0))) * 0.25;
            heatGlow *= 0.2;
            float glowAmt = dot(heatGlow, vec3(0.299, 0.587, 0.114));
            heatGate = smoothstep(0.22, 0.55, glowAmt);
            hotAmt = heatGate * NETHER_HEAT_STRENGTH;
        }

        if (NETHER_HEAT_STRENGTH > 0.001 && hotAmt < 0.001 && matID < 7.5) {
            vec2 ptex = vec2(1.0 / viewWidth, 1.0 / viewHeight);
            vec3 farSum = (heatSourceTap(texcoord, vec2(ptex.x * 32.0, 0.0))
                         + heatSourceTap(texcoord, vec2(-ptex.x * 32.0, 0.0))
                         + heatSourceTap(texcoord, vec2(0.0, ptex.y * 32.0))
                         + heatSourceTap(texcoord, vec2(0.0, -ptex.y * 32.0))) * 0.5;
            farSum += (heatSourceTap(texcoord, vec2(ptex.x * 64.0, 0.0))
                     + heatSourceTap(texcoord, vec2(-ptex.x * 64.0, 0.0))
                     + heatSourceTap(texcoord, vec2(0.0, ptex.y * 64.0))
                     + heatSourceTap(texcoord, vec2(0.0, -ptex.y * 64.0))) * 0.25;
            farSum *= 0.2;
            float farAmt = dot(farSum, vec3(0.299, 0.587, 0.114));
            farGate = smoothstep(0.10, 0.40, farAmt);
        }

        if (hotAmt > 0.001 && matID < 0.5) {
            float shimAmt = min(hotAmt, 1.4);
            float shimT = frameTimeCounter * 0.35;
            vec2 warpC = vec2(
                vnoiseH(vec2(fogWorld.z, fogWorld.y) * 0.09 + vec2(shimT * 0.6, shimT * 0.4)),
                vnoiseH(vec2(fogWorld.x, fogWorld.y) * 0.09 + vec2(shimT * 0.3, shimT * 0.7)));
            vec2 warp = (warpC - 0.5) * 0.0008 * shimAmt;
            vec3 warped = texture(colortex0, texcoord + warp).rgb;
            warped = pow(max(warped, vec3(0.0)), vec3(2.2));
            scene = mix(scene, warped, shimAmt * 0.25);
        }


        vec3 murk = netherSky(wdir, fogColor, fogWorld, pal);
        const vec2 AIR_PTS[8] = vec2[8](
            vec2(0.25, 0.25), vec2(0.75, 0.25), vec2(0.25, 0.60), vec2(0.75, 0.60),
            vec2(0.50, 0.35), vec2(0.50, 0.75), vec2(0.15, 0.80), vec2(0.85, 0.80));
        float lavaAir = 0.0;
        for (int i = 0; i < 8; i++) {
            float airID = texture(colortex5, AIR_PTS[i]).a;
            lavaAir += smoothstep(7.0, 8.0, airID) * (1.0 - smoothstep(8.0, 8.6, airID));
        }
        lavaAir *= 0.125;
        float airHorizon = 1.0 - smoothstep(0.04, 0.40, abs(wdir.y));
        float airLobe = 1.0 - smoothstep(-0.20, 0.30, wdir.y);
        murk *= mix(vec3(1.0), vec3(1.10, 0.98, 0.82), lavaAir * airHorizon * 0.55);
        murk *= 1.0 + lavaAir * airLobe * 0.22;
#if NETHER_FOG_MODE == 1
        netherD = 1.0 - exp(-pow(fogH / NETHER_FOG_DISTANCE, 1.7) * 1.10);
        netherD = clamp(netherD * NETHER_MURK_AMOUNT, 0.0, 1.0);
#endif
        vec3 scenePreFog = scene;
        scene = mix(scene, murk, netherD);
        float lavaSelf = smoothstep(7.0, 8.0, matID) * (1.0 - smoothstep(8.0, 8.6, matID));
        float lavaRetain = lavaSelf * 0.55;
        scene = mix(scene, scenePreFog, lavaRetain);

#ifdef NETHER_HEAT_LEGACY
        float heatWorld = 1.0;
        float heatBoost = max(NETHER_HEAT_STRENGTH - 1.0, 0.0);
        scene += heatGlow * vec3(1.05, 0.45, 0.18) * hotAmt * 0.30 * (1.0 - heatBody);
        scene *= 1.0 + vec3(1.05, 0.60, 0.30) * (0.30 * heatGate * heatBody * heatBoost);
        scene *= 1.0 + farGate * 0.25 * heatBoost;
#else
        float heatWorld = (matID > 1.5 && matID < 3.5) ? 0.0 : 1.0;

        float bleed = min(0.30 * hotAmt, 0.90);
        scene *= 1.0 + heatGlow * bleed * (1.0 - heatBody) * heatWorld;

        float airlight = min(hotAmt, 3.0) * 0.18 * NETHER_HEAT_GLOW;
        scene += heatGlow * airlight * (1.0 - heatBody) * heatWorld;

        float heatBoost = min(max(NETHER_HEAT_STRENGTH - 1.0, 0.0), 4.0);
        scene *= 1.0 + vec3(1.05, 0.60, 0.30) * (0.30 * heatGate * lavaSelf * heatBoost * heatWorld);
        scene *= 1.0 + farGate * 0.25 * heatBoost * heatWorld;
#endif
#else
        float fogK = FOG_DENSITY;
#if DIM_SKY_LAVA
        fogK = FOG_DENSITY * 2.0;
#endif
        float fogRamp = max(0.304 * fogH + 2.694 * sqrt(fogH) - 2.373 * pow(fogH, 0.25), 0.0);
        float fDay = (1.0 - exp(-fogK * fogRamp)) * fogAlt;
        float f = fDay * (1.0 - fogNight);
        f *= 1.0 + rainStrength * RAIN_FOG_BOOST;
        f = clamp(f, 0.0, 1.0);
        f *= 1.0 - cloudMask;
        if (matID > 7.5) {
            f = 0.0;
        }
        vec3 fog;
#if DIM_SKY_PLAIN
        fog = fogColor;
#elif DIM_SKY_LAVA
        fog = vec3(0.008, 0.012, 0.024);
#else
        // Biome hue tints horizon.
        vec3 fogDirWorld = normalize(vec3(wdir.x, 0.02, wdir.z));
        fog = biomeFogTint(fogColor, flagSkyColor(fogDirWorld, sunDirWorld, pal, sunY, 1.0, fogColor), sunY);
        fog = skyWeather(fog, fogDirWorld, sunY, rainStrength);

#endif
#if DIM_SKY_FLAG
        vec3 caveFog = mix(vec3(0.02, 0.025, 0.03), fog, 0.15);
        fog = mix(fog, caveFog, caveAmt * 0.8);
        f *= mix(1.0, 0.5, caveAmt * 0.8);
#endif
        scene = mix(scene, fog, f);
#endif
    }

    if (isEyeInWater == 1) {
        float dist = isHand ? 0.4 : (isParticle ? particleDist : length(screenToView(texcoord, depth)));
        float caustic = fbmH(texcoord * 6.0 + vec2(frameTimeCounter * 0.4));

        float h = clamp(viewDir.y * 0.9 + 0.1, 0.0, 1.0);
        vec3 pride = flagGradient(pal, h * flagArcScale(pal));
        vec3 water = mix(vec3(0.04, 0.30, 0.36), pride, flagTintAmount(0.30));
        water = mix(water, vec3(0.02, 0.12, 0.18), smoothstep(12.0, 48.0, dist));

        vec3 causticCol = mix(vec3(1.0), flagGradient(pal, fract(caustic * 1.7 + frameTimeCounter * 0.05)), flagTintAmount(0.8));
        float fogAmt = 0.9 * (1.0 - exp(-dist * 0.07 * UNDERWATER_FOG_STRENGTH));
        #ifdef WATER_CAUSTICS
        scene = mix(scene, water + caustic * 0.05 * WATER_CAUSTICS_STRENGTH * causticCol, fogAmt);
#else
        scene = mix(scene, water, fogAmt);
#endif
    }

    if (isEyeInWater == 2) {
        float dist = isHand ? 0.4 : (isParticle ? particleDist : length(screenToView(texcoord, depth)));
        float lavaFog = 1.0 - exp(-dist * 0.55 * LAVA_FOG_STRENGTH);
        vec3 lavaCol = mix(vec3(0.85, 0.28, 0.05), vec3(1.0, 0.62, 0.18),
                           fbmH(viewDir.xy * 3.0 + vec2(frameTimeCounter * 0.25)));
        scene = mix(scene, lavaCol, clamp(lavaFog, 0.0, 0.97));
    }

    float pw = 1.0 / viewWidth;
    float ph = 1.0 / viewHeight;
    float prevOpen = texture(colortex4, vec2(pw, ph)).a;

    #ifdef AUTO_EXPOSURE
    if (texcoord.x < 2.0 * pw && texcoord.y < 2.0 * ph) {
    float prevExposure = texture(colortex4, vec2(pw, ph)).r;
    if (prevExposure < 0.05) prevExposure = 0.4;

    vec3 avg = vec3(0.0);
    for (int i = 0; i < 8; i++) {
        vec2 p = i == 0 ? vec2(0.25, 0.25)
               : i == 1 ? vec2(0.75, 0.25)
               : i == 2 ? vec2(0.25, 0.75)
               : i == 3 ? vec2(0.75, 0.75)
               : vec2(0.50, 0.88);
        avg += texture(colortex0, p).rgb;
    }
    avg *= 0.125;
    float avgLum = dot(avg, vec3(0.2126, 0.7152, 0.0722));
    float target = mix(EXPOSURE_MIN, EXPOSURE_MAX, smoothstep(0.02, 0.16, avgLum));

    float state = mix(prevExposure, target, frameCounter < 2 ? 1.0 : EXPOSURE_SPEED);
    exposureState = vec4(state, 0.0, 0.0, prevOpen);
    } else {
        exposureState = vec4(0.0);
    }
    #else
    exposureState = (texcoord.x < 2.0 * pw && texcoord.y < 2.0 * ph)
        ? vec4(0.0, 0.0, 0.0, prevOpen)
        : vec4(0.0);
    #endif

    #ifdef RAINBOW_LIGHTNING
    if (lightningBoltPosition.w > 0.5 && rainStrength > 0.5 && night > 0.4) {
        float boltDist = length(lightningBoltPosition.xyz);
        float falloff = exp(-10.0 * min(boltDist / 300.0, 1.0));
        float cell = floor(lightningBoltPosition.x * 0.1) + floor(lightningBoltPosition.z * 0.1) * 131.0;
        int idx = int(hash01(cell) * float(flagSize(pal)));
        vec3 flashCol = flagColor(pal, idx);
        float t = fract(frameTimeCounter * 3.0);
        float flash = smoothstep(0.0, 0.05, t) * (1.0 - smoothstep(0.05, 0.15, t));
        flash += 0.5 * smoothstep(0.0, 0.05, fract(t + 0.33)) * (1.0 - smoothstep(0.05, 0.15, fract(t + 0.33)));
        scene += flashCol * flash * falloff * rainStrength * 0.7;
    }
    #endif

    color = vec4(scene, 1.0);
}
