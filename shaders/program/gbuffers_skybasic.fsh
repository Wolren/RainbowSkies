
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,2 */
#if DIM_MODDED
const vec4 colortex0ClearColor = vec4(0.02, 0.02, 0.03, 1.0);
#elif DIM_SKY_FLAG
const vec4 colortex0ClearColor = vec4(0.03, 0.045, 0.10, 1.0);
#elif DIM_SKY_HAZE
const vec4 colortex0ClearColor = vec4(0.008, 0.006, 0.004, 1.0);
#else // DIM_SKY_LAVA
const vec4 colortex0ClearColor = vec4(0.008, 0.010, 0.020, 1.0);
#endif

uniform int renderStage;
uniform float viewWidth;
uniform float viewHeight;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform vec3 fogColor;
uniform vec3 skyColor;
uniform vec3 sunPosition;
uniform vec3 cameraPosition;
uniform float rainStrength;

in vec4 glcolor;
in float vStarId;

vec3 screenToView(vec2 uv) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    return v.xyz / v.w;
}

#ifdef ICE_HALO

    const float HALO_ANG = 22.1;
const float HALO_HALF = 1.15;
const float HALO_BRIGHT = 0.12;

float cirrusVeil(vec3 wdir) {
    float t = frameTimeCounter * 0.005;
    vec2 p = vec2(wdir.x + wdir.z, wdir.y - wdir.z * 0.6) * 5.0 + vec2(t, t * 0.55);
    return smoothstep(0.46, 0.62, fbmH(p));
}

float parhelionAt(vec3 vdir, vec3 pd, vec3 eH, vec3 eV, float side, out float oh) {
    vec3 rel = vdir - pd * dot(vdir, pd);
    oh = dot(rel, eH) * side;
    float ov = dot(rel, eV);
    // Raised cosine over a 3.0 by 1.6 degree ellipse.
    float r = length(vec2(oh / 0.0524, ov / 0.0279));
    float lobe = (r < 1.0) ? 0.5 + 0.5 * cos(3.1415927 * r) : 0.0;
    float tn = oh / 0.1047;
    float tail = 0.0;
    if (tn > 0.0 && tn < 1.0) {
        float vn = ov / 0.0558;
        tail = (0.5 - 0.5 * cos(6.2831853 * tn))
             * ((abs(vn) < 1.0) ? 0.5 + 0.5 * cos(3.1415927 * vn) : 0.0);
    }
    return lobe + tail * 0.45;
}

vec3 iceHalo(vec3 wdir, int pal) {
    vec3 sunDirW = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);
    float cosAng = dot(wdir, sunDirW);
    if (cosAng < 0.82 || cosAng > 0.97 || wdir.y < 0.0) return vec3(0.0);
    float sunFade = smoothstep(-0.03, 0.12, sunDirW.y) * (1.0 - smoothstep(0.55, 0.74, sunDirW.y));
    float dry = 1.0 - rainStrength;
    if (sunFade * dry < 0.004) return vec3(0.0);
    float veil = cirrusVeil(wdir);
    if (veil < 0.004) return vec3(0.0);
    float ang = degrees(acos(clamp(cosAng, -1.0, 1.0)));

    vec3 halo = vec3(0.0);
    float dRing = ang - HALO_ANG;
    if (abs(dRing) < HALO_HALF) {
        float ring = 0.5 + 0.5 * cos(3.1415927 * dRing / HALO_HALF);
        float u = clamp((ang - (HALO_ANG - HALO_HALF)) / (2.0 * HALO_HALF), 0.0, 1.0);
        halo += max(flagGradient(pal, u), vec3(0.10)) * ring;
    }

    vec3 hAxis = vec3(sunDirW.z, 0.0, -sunDirW.x);
    float hLen = length(hAxis);
    float dogFade = 1.0 - smoothstep(0.60, 0.72, sunDirW.y);
    if (hLen > 0.2 && dogFade > 0.004) {
        vec3 eH = hAxis / hLen;
        float c22 = 0.927184;
        float s22 = 0.374607;
        vec3 pdPlus = vec3(c22 * sunDirW.x + s22 * sunDirW.z, sunDirW.y, -s22 * sunDirW.x + c22 * sunDirW.z);
        vec3 pdMinus = vec3(c22 * sunDirW.x - s22 * sunDirW.z, sunDirW.y, s22 * sunDirW.x + c22 * sunDirW.z);
        vec3 eV = normalize(cross(eH, pdPlus));
        float ohP;
        float ohM;
        float lobeP = parhelionAt(wdir, pdPlus, eH, eV, 1.0, ohP);
        float lobeM = parhelionAt(wdir, pdMinus, eH, eV, -1.0, ohM);
        float dogAmt = lobeP + lobeM;
        if (dogAmt > 0.004) {
            float ohUse = (lobeP >= lobeM) ? ohP : ohM;
            vec3 dogCol = max(flagGradient(pal, clamp(0.5 + 0.5 * ohUse / 0.0698, 0.0, 1.0)), vec3(0.10));
            float lowSun = 0.55 + 0.45 * (1.0 - smoothstep(0.10, 0.55, sunDirW.y));
            halo += dogCol * dogAmt * dogFade * lowSun;
        }
    }
    return halo * (veil * sunFade * dry * HALO_BRIGHT * ICE_HALO_STRENGTH);
}

#endif

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif
#if MC_VERSION < 11802
#define mask gl_FragData[1]
#else
layout (location = 1) out vec4 mask;
#endif

void main() {
    if (renderStage == MC_RENDER_STAGE_STARS) {
        vec2 pc = gl_PointCoord - vec2(0.5);
        float d2 = dot(pc, pc);
        if (d2 > 0.25) {
            discard;
        }
        float core = 1.0 - smoothstep(0.02, 0.25, d2);
#if DIM_MODDED
        color = vec4(glcolor.rgb * core * (1.0 - rainStrength * 0.92), 1.0);
#else
        vec3 starCol = mix(vec3(1.0, 0.98, 0.92), vec3(0.75, 0.82, 1.0), vStarId);
        starCol *= glcolor.rgb;
        float twinkle = 0.80 + 0.20 * hash01(vStarId * 7.31 + frameTimeCounter * 0.35);
        color = vec4(starCol * core * twinkle * (1.0 - rainStrength * 0.92), 1.0);
#endif
        mask = vec4(0.0);
        return;
    }

    vec2 uv = gl_FragCoord.xy / vec2(viewWidth, viewHeight);
    vec3 dir = normalize(screenToView(uv));

    vec3 wdir = normalize((gbufferModelViewInverse * vec4(dir, 0.0)).xyz);

#if DIM_SKY_PLAIN
    vec3 sky = skyColor;
#elif DIM_SKY_LAVA
    int pal = activeFlagPalette(sunElevation(gbufferModelViewInverse, sunPosition));
    vec3 sky = endAuroraSky(wdir, frameTimeCounter, pal);
#elif DIM_SKY_HAZE
    int pal = activeFlagPalette(sunElevation(gbufferModelViewInverse, sunPosition));
    vec3 sky = pow(netherSky(wdir, fogColor, cameraPosition + wdir * 160.0, pal), vec3(1.0 / 2.2));
#else
    float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
    int pal = activeFlagPalette(sunY);
    vec3 sunDirW = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);

    vec3 sky = skyDome(wdir, sunDirW, pal, sunY, fogColor);
    sky = skyWeather(sky, wdir, sunY, rainStrength);

#ifdef ICE_HALO
    sky += iceHalo(wdir, pal);
#endif
#endif

    color = vec4(sky, 1.0);
    mask = vec4(0.0);
}
