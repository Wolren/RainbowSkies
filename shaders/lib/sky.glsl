float skyDayAmount(float sunY) {
    return smoothstep(-0.08, 0.15, sunY);
}

float skyNightAmount(float sunY) {
    return 1.0 - skyDayAmount(sunY);
}

float skyTwilightAmount(float sunY) {
    return pow(clamp(1.0 - abs(sunY) * 3.5, 0.0, 1.0), 1.8);
}

float skyGoldAmount(float sunY) {
    return smoothstep(-0.16, 0.02, sunY) * (1.0 - smoothstep(0.10, 0.30, sunY));
}

float skyBlueHourAmount(float sunY) {
    return smoothstep(-0.26, -0.12, sunY) * (1.0 - smoothstep(-0.02, 0.10, sunY));
}

float skyStarAmount(float sunY) {
    return 1.0 - smoothstep(-0.19, 0.015, sunY);
}

vec3 skyWeather(vec3 sky, vec3 dir, float sunY, float rain) {
    float wet = smoothstep(0.05, 0.85, clamp(rain, 0.0, 1.0));
    if (wet < 0.001) return sky;
    float lum = max(dot(sky, vec3(0.2126, 0.7152, 0.0722)), 0.0);
    vec3 cool = vec3(0.84, 0.90, 1.04);
    cool /= dot(cool, vec3(0.2126, 0.7152, 0.0722));
    float day = skyDayAmount(sunY);
    float horizon = exp(-max(dir.y, 0.0) * 4.5);
    vec3 overcast = mix(vec3(lum), sky, 0.34) * cool;
    overcast *= mix(0.86, 0.80, day) * (0.90 + 0.14 * horizon);
    return mix(sky, overcast, wet);
}

vec3 biomeFogTint(vec3 fogCol, vec3 baseFog, float sunY) {
    float chroma = max(fogCol.r, max(fogCol.g, fogCol.b)) - min(fogCol.r, min(fogCol.g, fogCol.b));
    vec3 hue = max(fogCol, vec3(1e-4));
    vec3 hueN = hue / max(max(hue.r, max(hue.g, hue.b)), 1e-4);
    float day = skyDayAmount(sunY);
    float amt = clamp(chroma * 3.0, 0.0, 1.0) * (0.3 + 0.7 * day);
    if (amt <= 0.001) {
        return baseFog;
    }
    return mix(baseFog, baseFog * hueN, amt);
}

vec3 flagPastel(int pal, float t, float level) {
    vec3 c = max(flagGradient(pal, t), vec3(0.08));
    vec3 p = mix(c, vec3(1.0), 0.45);
    return p / max(lightmapLuminance(p), 0.05) * level;
}

vec3 flagAccentVivid(int pal) {
    int size = flagSize(pal);
    vec3 best = flagColor(pal, 0);
    float bestChroma = -1.0;
    for (int i = 0; i < 16; i++) {
        if (i >= size) break;
        vec3 c = flagColor(pal, i);
        float chroma = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
        if (chroma > bestChroma) {
            bestChroma = chroma;
            best = c;
        }
    }
    vec3 p = mix(max(best, vec3(0.08)), vec3(1.0), 0.25);
    return p / max(lightmapLuminance(p), 0.05);
}

vec3 flagSkyColor(vec3 dir, vec3 sunDir, int pal, float sunY, float strength, vec3 fogCol) {
    float h = clamp(dir.y * 0.9 + 0.1, 0.0, 1.0);
    float day = skyDayAmount(sunY);
    float twilight = skyTwilightAmount(sunY);
    float gold = skyGoldAmount(sunY);
    float blueHour = skyBlueHourAmount(sunY);
    float arcScale = flagArcScale(pal);
    float arcT = max(arcScale - 1.5 / float(flagSize(pal)), 0.0);

    float az = (abs(dir.x) + abs(dir.z) > 1e-4) ? atan(dir.z, dir.x) * 0.15915494 : 0.0;
    float azC = 0.5 + 0.5 * cos(az * 6.2831853);
    float azS = 0.5 + 0.5 * sin(az * 6.2831853);
    float nightDome = (1.0 - day) * (0.50 * azC + 0.30 * azS);

    float nightMix = 1.0 - day;
    float zenT = mix(min(0.92 * arcScale, arcT), min(nightDome * 1.05, 0.9999), nightMix);
    float horT = mix(0.10 * arcScale, min(0.06 + nightDome * 1.15, 0.9999), nightMix);
    vec3 nightZen = flagPastel(pal, zenT, 0.055);
    vec3 nightHor = flagPastel(pal, horT, 0.075);
    vec3 zenith = mix(mix(vec3(0.03, 0.045, 0.10), nightZen, NIGHT_PALETTE), vec3(0.29, 0.52, 0.90), day);
    zenith = mix(zenith, vec3(0.30, 0.19, 0.38), twilight * 0.60);
    zenith = mix(zenith, vec3(0.050, 0.080, 0.20), blueHour * 0.38);
    vec3 horizon = mix(mix(vec3(0.04, 0.05, 0.11), nightHor, NIGHT_PALETTE), fogCol, (day * 0.85 + 0.15) * 0.45);
    vec2 dirH = dir.xz;
    vec2 sunH = sunDir.xz;
    float dirHLen = length(dirH);
    float sunHLen = length(sunH);
    float sunSide = (dirHLen > 1e-4 && sunHLen > 1e-4) ? dot(dirH / dirHLen, sunH / sunHLen) : 0.0;
    float sunFace = 0.5 + 0.5 * sunSide;
    vec3 warmLow = vec3(1.0, 0.52, 0.30);
    vec3 coolDusk = vec3(0.20, 0.24, 0.45);
    horizon = mix(horizon, warmLow, twilight * (0.42 + 0.45 * sunFace));
    horizon = mix(horizon, coolDusk, twilight * (1.0 - sunFace) * 0.12);
    horizon = mix(horizon, vec3(0.14, 0.22, 0.46), blueHour * 0.30);

    vec3 sky = mix(horizon, zenith, pow(h, 0.75));
    float horizonMask = exp(-max(dir.y, 0.0) * 5.5) * smoothstep(-0.12, 0.015, dir.y);
    float horizonPalT = min((0.14 + 0.72 * sunFace) * arcScale, arcT);
    vec3 horizonPal = flagPastel(pal, horizonPalT, 0.32);
    float horizonPalAmt = gold * horizonMask * (0.12 + 0.28 * sunFace) * strength * clamp(FLAG_TINT_STRENGTH, 0.0, 1.0);
    sky = mix(sky, horizonPal, clamp(horizonPalAmt, 0.0, 0.32));

    float nightFade = smoothstep(-0.20, -0.02, sunY);
    float nightWashAmount = (0.25 + 0.45 * NIGHT_PALETTE) * (1.0 - 0.55 * clamp(NIGHT_DARKNESS, 0.0, 1.0));
    float rainbowAmount = ((0.60 + 0.40 * twilight) * nightFade + nightWashAmount * (1.0 - nightFade)) * strength * FLAG_TINT_STRENGTH;
    float bodyH = clamp(abs(sunY) * 0.9 + 0.1, 0.0, 1.0);
    float zenithFade = 1.0 - 0.55 * smoothstep(0.45, 0.75, h);
    float nightWash = 1.0 - smoothstep(bodyH - 0.08, bodyH + 0.20, h);
    float washFade = mix(nightWash, zenithFade, nightFade);
    if (pal == 34) washFade = max(washFade, 0.75);
    float washT = min(h * arcScale, arcT);
    washT = mix(washT, min(h * arcScale + nightDome * 1.2, 0.9999), (1.0 - day) * 0.60 * clamp(NIGHT_PALETTE, 0.0, 1.0));
    vec3 washGrad = flagGradient(pal, washT);
    vec3 dayWash = washGrad * 1.2;
    vec3 washPastel = mix(max(washGrad, vec3(0.08)), vec3(1.0), 0.45);
    washPastel = washPastel / max(lightmapLuminance(washPastel), 0.05) * 0.10;
    vec3 washCol = mix(mix(dayWash, washPastel, NIGHT_PALETTE), dayWash, nightFade);
    float washAmt = clamp(rainbowAmount, 0.0, 1.0) * washFade;
    if (pal == 34) washAmt = max(washAmt, 0.9 * smoothstep(0.45, 0.9, washT));
    sky = mix(sky, washCol, washAmt);

    return sky;
}

vec3 skyDome(vec3 dir, vec3 sunDir, int pal, float sunY, vec3 fogCol) {
    vec3 sky = flagSkyColor(dir, sunDir, pal, sunY, 1.0, fogCol);
    return sky;
}

vec3 starLayer(vec2 uv, float face, float scale, float fill, float seed, float t, vec3 flagTint,
               float sizeMin, float sizeMax, float brightMin, float brightMax,
               float glowAmt, float glintAmt, float tintMin, float tintMax) {
    vec2 q = uv * scale + vec2(seed * 31.7, seed * 17.3);
    vec2 id = floor(q);
    vec2 f = fract(q) - 0.5;
    float cell = dot(id, vec2(127.1, 311.7)) + face * 7.13 + seed * 19.19;
    if (hash01(cell) > fill) {
        return vec3(0.0);
    }

    float rBright = hash01(cell + 3.1);
    float bright = mix(brightMin, brightMax, rBright * rBright);
    vec2 off = (vec2(hash01(cell + 1.3), hash01(cell + 5.7)) - 0.5) * 0.24;
    vec2 d = f - off;
    float d2 = dot(d, d);
    float rSize = hash01(cell + 7.7);
    float size = mix(sizeMin, sizeMax, mix(rSize, rSize * rSize, 0.55));
    float inv = 1.0 / max(size * size, 1e-4);
    float core = exp(-d2 * inv);
    float halo = exp(-d2 * 30.0) * glowAmt;
    float bloom = exp(-d2 * 5.0) * glowAmt * 0.35;
    float window = 1.0 - smoothstep(0.28, 0.48, length(d));
    float shape = (core + halo + bloom) * window;
    float da = (d.x + d.y) * 0.70710678;
    float db = (d.x - d.y) * 0.70710678;
    float spikeFall = 1.7 / max(size, 0.06);
    float spike = exp(-db * db * inv * 6.0) * exp(-abs(da) * spikeFall)
                + exp(-da * da * inv * 6.0) * exp(-abs(db) * spikeFall);
    shape += spike * glintAmt * window;

    float temp = hash01(cell + 8.9);
    vec3 warm = vec3(1.00, 0.78, 0.64);
    vec3 white = vec3(1.00, 0.95, 0.88);
    vec3 cool = vec3(0.72, 0.82, 1.00);
    vec3 tone = mix(warm, white, smoothstep(0.0, 0.42, temp));
    tone = mix(tone, cool, smoothstep(0.58, 1.0, temp));
    float tint = flagTintAmount(mix(tintMin, tintMax, hash01(cell + 2.1)));
    vec3 sc = mix(tone, max(flagTint, vec3(0.42)), tint);

    float twinkle = 0.86 + 0.14 * sin(t * (0.45 + rBright * 0.9) + hash01(cell + 9.1) * 6.2831853);
    return sc * shape * bright * twinkle;
}

float starField(vec3 wdir, float t, int pal, out vec3 starCol) {
    vec3 a = abs(wdir);
    vec2 uv;
    float face;
    if (a.x >= a.y && a.x >= a.z) {
        uv = wdir.yz / max(a.x, 1e-5);
        face = 0.0;
    } else if (a.y >= a.x && a.y >= a.z) {
        uv = wdir.xz / max(a.y, 1e-5);
        face = 1.0;
    } else {
        uv = wdir.xy / max(a.z, 1e-5);
        face = 2.0;
    }

    float tAlt = clamp(0.5 - wdir.y * 0.5, 0.0, 0.9999);
    vec3 flagTint = max(flagGradient(pal, tAlt), vec3(0.42));
    float density = clamp((STAR_DENSITY - 0.84) / 0.155, 0.0, 1.0);
    vec3 stars = vec3(0.0);
    stars += starLayer(uv, face, 140.0, 0.075 * density, 1.0, t, flagTint,
                       0.035, 0.085, 0.12, 0.45, 0.22, 0.00, 0.10, 0.32);
    stars += starLayer(uv, face, 88.0, 0.052 * density, 2.0, t, flagTint,
                       0.030, 0.085, 0.25, 0.85, 0.20, 0.06, 0.16, 0.42);
#if CLOUD_QUALITY > 12
    stars += starLayer(uv, face, 48.0, 0.040 * density, 3.0, t, flagTint,
                       0.025, 0.070, 0.50, 1.35, 0.20, 0.22, 0.22, 0.52);
#endif
    starCol = stars;
    return 1.0;
}

#ifdef VOLUMETRIC_CLOUDS

const float CLOUD_MID = 198.0;   // Vanilla cloud height, world Y.
const float CLOUD_HALF = 26.0 * CLOUD_THICKNESS;
const float CLOUD_FAR = 2400.0;  // Cap: 2400 blocks.

float cloudField(vec3 wpos, float midRel) {
    float wind = frameTimeCounter * 0.05 * CLOUD_SPEED;
    float n = fbmH(wpos.xz * 0.0045 + vec2(wind, wind * 0.6));
    n = mix(n, fbmH(wpos.xz * 0.022 + vec2(-wind * 0.55, wind * 0.35) + vec2(0.0, 0.5)), 0.30);
    float vert = 1.0 - clamp(abs(wpos.y - midRel) / CLOUD_HALF, 0.0, 1.0);
    vert *= vert * (3.0 - 2.0 * vert);
    float threshold = 0.65 - 0.28 * CLOUD_AMOUNT;
    float ramp = 0.28 + 0.05 * CLOUD_AMOUNT;
    return clamp((n - threshold) / ramp, 0.0, 1.0) * vert;
}

bool cloudSlabSpan(vec3 dir, float maxDist, float midRel, out float t0, out float t1) {
    t0 = 0.0;
    t1 = 0.0;
    if (abs(dir.y) < 1e-4) return false;
    float tTop = (midRel + CLOUD_HALF) / dir.y;
    float tBot = (midRel - CLOUD_HALF) / dir.y;
    t0 = min(tTop, tBot);
    t1 = max(tTop, tBot);
    if (max(t0, t1) < 0.0) return false;
    t0 = max(t0, 0.0);
    if (t0 > CLOUD_FAR) return false;
    t1 = min(t1, maxDist);
    t1 = min(t1, CLOUD_FAR);
    if (t1 - t0 <= 0.0) return false;
    return true;
}

vec3 cloudRayMarch(vec3 dir, float maxDist, float midRel, float sunY, int pal,
                   vec3 sunDir, vec3 horizonSkyLin, vec3 moonLight, vec3 moonDir,
                   float rainAmt, float dither, out float cloudTrans) {
    float t0, t1;
    if (!cloudSlabSpan(dir, maxDist, midRel, t0, t1)) { cloudTrans = 1.0; return vec3(0.0); }
    float span = t1 - t0;

    #if CLOUD_QUALITY >= 32
        float stepLen = max(span / float(CLOUD_QUALITY), 4.0);
    #elif CLOUD_QUALITY >= 16
        float stepLen = max(span / float(CLOUD_QUALITY), 6.0);
    #else
        float stepLen = max(span / float(CLOUD_QUALITY), 9.0);
    #endif
    int steps = int(min(ceil(span / stepLen), 96.0));

    float night = skyNightAmount(sunY);
    float rain = clamp(rainAmt, 0.0, 1.0);
    float overcast = smoothstep(0.05, 0.80, rain);
    vec3 coolGrey = vec3(0.84, 0.90, 1.02);
    coolGrey /= dot(coolGrey, vec3(0.2126, 0.7152, 0.0722));
    vec3 litTint = mix(vec3(1.0, 0.96, 0.92), vec3(1.0, 0.67, 0.44), skyGoldAmount(sunY) * 0.70);

    float cosSun = clamp(dot(dir, sunDir), 0.0, 1.0);
    float sunLit = 0.62 * pow(cosSun, 3.0);
    vec3 nightMul = 1.0 - night * vec3(0.70, 0.70, 0.55);
    float slabBot = midRel - CLOUD_HALF;
    float slabSpan = 2.0 * CLOUD_HALF;
#ifdef CLOUD_PALETTE
    float hw = frameTimeCounter * 0.05 * CLOUD_SPEED;
    float palNight = 1.0 - night * mix(0.3, 0.5, clamp(NIGHT_PALETTE, 0.0, 1.0));
#endif
#ifdef CLOUD_SILVER_LINING
    float phase = cosSun * cosSun;
    phase = phase * phase * phase;
    float notNight = 1.0 - night;
#endif

    float moonLit = pow(clamp(dot(dir, moonDir), 0.0, 1.0), 3.0);
    float T = 1.0;
    vec3 cols = vec3(0.0);
    float t = t0 + dither * stepLen;
#ifdef CLOUD_SILVER_LINING
    float denPrev = 0.0;
#endif
    for (int i = 0; i < 96; i++) {
        if (i >= steps) break;
        if (t > t1) break;
        vec3 pos = dir * t;
        float farFade = 1.0 - smoothstep(CLOUD_FAR * 0.55, CLOUD_FAR, t);
        if (farFade <= 0.002) break;
        float den = min(cloudField(pos, midRel) * (1.0 + rain * 0.70), 1.0);
#ifdef CLOUD_SILVER_LINING
        float sunEdge = clamp((denPrev - den) * 3.0, 0.0, 1.0);
        denPrev = den;
#endif
        if (den > 0.003) {
            float alpha = (1.0 - exp(-den * stepLen * 0.055)) * farFade;
            float hgt = clamp((pos.y - slabBot) / slabSpan, 0.0, 1.0);
            float lit = 0.40 + 0.52 * hgt + sunLit;
            vec3 cn = litTint * lit;
            cn *= nightMul;
            cn += moonLight * moonLit;
            vec3 cl = srgbToLinear(clamp(cn, 0.0, 1.0));
            float farMelt = smoothstep(900.0, CLOUD_FAR, t);
            cl = mix(cl, horizonSkyLin, farMelt * 0.55);
#ifdef CLOUD_PALETTE
            float hueF = fbmH(pos.xz * 0.006 + vec2(hw * 1.33, hw * 0.8));
            float hue = clamp((hueF - 0.2) * 1.6, 0.0, 1.0);
            vec3 grad = flagGradient(pal, hue);
            vec3 tintLin = srgbToLinear(mix(vec3(1.0), grad, 0.55));
            vec3 painted = tintLin * clamp(0.75 + 0.5 * lit, 0.3, 1.35) * palNight + moonLight * moonLit;
            float pa = CLOUD_PALETTE_STRENGTH;
            cl = mix(cl, painted, pa);
#endif
#ifdef CLOUD_SILVER_LINING
            float edgeBand = 4.0 * den * (1.0 - den);
            float rim = phase * edgeBand * sunEdge * CLOUD_SILVER_STRENGTH * notNight;
            rim *= 1.0 - overcast * 0.85;
            if (rim > 0.0) {
#ifdef CLOUD_PALETTE
                vec3 rimTint = srgbToLinear(mix(vec3(1.0), grad, CLOUD_PALETTE_STRENGTH));
#else
                vec3 rimTint = vec3(1.0);
#endif
                cl += rimTint * (rim * 1.8);
            }
#endif
            float clLum = dot(cl, vec3(0.2126, 0.7152, 0.0722));
            vec3 rainy = mix(vec3(clLum), cl, 0.30) * coolGrey * 0.68;
            cl = mix(cl, rainy, overcast * 0.85);
            cols += T * alpha * cl;
            T *= 1.0 - alpha;
            if (T < 0.02) break;
        }
        t += stepLen;
    }
    cloudTrans = T;
    return cols;
}

float cloudDither(vec2 fragCoord) {
    return fract(52.9829189 * fract(0.06711056 * fragCoord.x + 0.00583715 * fragCoord.y));
}

vec3 cloudMoonLight(int pal, float sunY, vec3 moonDir, float rainStrength) {
    float moonUp = smoothstep(-0.10, 0.06, moonDir.y);
    float phase = clamp(0.2 + 0.8 * cos(0.125 * 6.2831853 * float(moonPhase)), 0.0, 1.0);
    float night = skyNightAmount(sunY);
    vec3 tint = mix(vec3(1.0), flagAccentVivid(pal), NIGHT_PALETTE);
    return tint * (CLOUD_MOONLIGHT * moonUp * phase * night * (1.0 - rainStrength * 0.6));
}

vec4 cloudSlab(vec3 dir, float maxDist, float camY, float sunY, int pal, vec3 fogCol,
               vec3 sunDir, vec3 moonDir, vec3 moonLight, float rainAmt, float dither) {
    float spanT0, spanT1;
    if (!cloudSlabSpan(dir, maxDist, CLOUD_MID - camY, spanT0, spanT1)) return vec4(0.0, 0.0, 0.0, 1.0);
    vec3 horizonDir = vec3(0.0, 0.03, 0.0);
    vec3 horizonSky = flagSkyColor(horizonDir, sunDir, pal, sunY, 1.0, fogCol);
    horizonSky = srgbToLinear(skyWeather(horizonSky, horizonDir, sunY, rainAmt));
    float trans;
    vec3 col = cloudRayMarch(dir, maxDist, CLOUD_MID - camY, sunY, pal, sunDir, horizonSky, moonLight, moonDir, rainAmt, dither, trans);
    return vec4(col, trans);
}

float cloudOccult(vec3 dir, float camY) {
    float midRel = CLOUD_MID - camY;
    if (abs(dir.y) < 1e-4) return 1.0;
    float tTop = (midRel + CLOUD_HALF) / dir.y;
    float tBot = (midRel - CLOUD_HALF) / dir.y;
    float t0 = min(tTop, tBot);
    float t1 = max(tTop, tBot);
    t0 = max(t0, 0.0);
    if (t1 <= 0.0) return 1.0;
    float span = min(t1, CLOUD_FAR) - min(t0, CLOUD_FAR);
    if (span <= 0.0) return 1.0;
    vec3 pos = dir * (t0 + 0.5 * span);
    float den = cloudField(pos, midRel);
    float od = den * min(span, 300.0) * 0.055;
    return exp(-od);
}

#endif

vec3 endAuroraStripe(int pal, float t, float palette) {
    float pm = clamp(palette, 0.0, 1.0);
    vec3 flag = flagReadableColor(pal, t, 0.32);
    vec3 teal = vec3(0.24, 0.90, 0.72);
    return mix(teal, flag, pm) * (0.74 + 0.30 * min(palette, 1.5));
}

vec3 endBlackHoleBend(vec3 wdir) {
#if defined(END_BLACK_HOLE) && CLOUD_QUALITY > 12
    float bhSize = clamp(END_BLACK_HOLE_SIZE, 0.25, 2.5);
    float yawR = radians(END_BLACK_HOLE_YAW);
    float pitchR = radians(END_BLACK_HOLE_PITCH);
    vec3 holeDir = normalize(vec3(sin(yawR) * cos(pitchR), sin(pitchR), -cos(yawR) * cos(pitchR)));
    float front = dot(wdir, holeDir);
    if (front > 0.25) {
        vec3 right = cross(vec3(0.0, 1.0, 0.0), holeDir);
        float rightLen = length(right);
        right = rightLen > 0.001 ? right / rightLen : vec3(1.0, 0.0, 0.0);
        vec3 up = cross(holeDir, right);
        vec2 p = vec2(dot(wdir, right), dot(wdir, up)) / front / bhSize;
        float rC = length(p);
        if (rC > 0.001 && rC < 0.30) {
            const float rS = 0.055;
            float defl = 0.46 * rS * rS / max(rC, rS) * (1.0 - smoothstep(0.12, 0.30, rC));
            float rSrc = max(rC - defl, 0.003);
            vec2 pb = p * (rSrc / rC);
            return normalize(holeDir + right * (pb.x * bhSize) + up * (pb.y * bhSize));
        }
    }
#endif
    return wdir;
}

vec3 endBlackHole(vec3 sky, vec3 wdir, float t, int pal) {
#ifdef END_BLACK_HOLE
    float bhSize = clamp(END_BLACK_HOLE_SIZE, 0.25, 2.5);
    float yawR = radians(END_BLACK_HOLE_YAW);
    float pitchR = radians(END_BLACK_HOLE_PITCH);
    vec3 holeDir = normalize(vec3(sin(yawR) * cos(pitchR), sin(pitchR), -cos(yawR) * cos(pitchR)));
    float front = dot(wdir, holeDir);
    if (front > 0.25) {
        vec3 right = cross(vec3(0.0, 1.0, 0.0), holeDir);
        float rightLen = length(right);
        right = rightLen > 0.001 ? right / rightLen : vec3(1.0, 0.0, 0.0);
        vec3 up = cross(holeDir, right);
        vec2 p = vec2(dot(wdir, right), dot(wdir, up)) / front / bhSize;
        float rC = length(p);
        if (rC < 0.42) {
            float bt = t * clamp(END_BLACK_HOLE_SPIN, 0.0, 2.0);
            float bhGain = clamp(END_BLACK_HOLE_BRIGHTNESS, 0.0, 2.5);
            const float rS = 0.055;
            float shadow = 1.0 - smoothstep(rS * 0.97, rS * 1.04, rC);
            vec3 col = sky * (1.0 - shadow * 0.992);

            float tiltR = radians(END_BLACK_HOLE_TILT);
            float ca = cos(tiltR);
            float sa = sin(tiltR);
            vec2 d = vec2(ca * p.x - sa * p.y, sa * p.x + ca * p.y);
            d.y /= 0.32;
            float rd = length(d);
            float angD = atan(d.y, d.x);
            float rIn = rS * 1.12;
            float rOut = 0.255;
            float uD = clamp((rd - rIn) / (rOut - rIn), 0.0, 1.0);
            float band = smoothstep(rIn, rIn + 0.020, rd) * (1.0 - smoothstep(rOut - 0.14, rOut, rd));
#if CLOUD_QUALITY > 12
            float lanes = 0.72 + 0.28 * sin(angD * 5.0 + uD * 10.0 - bt * 0.16 + 1.4 * sin(angD * 2.0 - uD * 3.0 + bt * 0.05));
#else
            float lanes = 0.72 + 0.28 * sin(angD * 5.0 + uD * 10.0 - bt * 0.16);
#endif
            float doppler = clamp(0.62 + 0.58 * cos(angD - 0.65), 0.05, 1.25);
            float innerHot = exp(-uD * 3.5);
            float radial = 0.50 + 0.65 * innerHot;
            float tDisk = fract(angD * 0.15915494 + 0.12 * log(max(rd, 0.02) / rIn) + 0.58 + bt * 0.0035);
            vec3 diskHue = flagReadableColor(pal, tDisk, 0.24);
            vec3 diskCol = diskHue * (band * lanes * radial * 1.42) * doppler;
            diskCol += vec3(0.070, 0.065, 0.080) * (band * innerHot * doppler * doppler * 1.15);

            float angP = atan(p.y, p.x);
            float rPh = rS * 1.09;
            float ringCore = exp(-pow((rC - rPh) / 0.0044, 2.0));
            float ringGlow = exp(-pow((rC - rPh) / 0.013, 2.0));
            float ringBand = (ringCore + 0.24 * ringGlow) * (0.85 + 0.35 * cos(angP + 1.0));
            vec3 ringHue = flagReadableColor(pal, fract(angP * 0.15915494 + 0.5 + bt * 0.002), 0.18);
            vec3 ringCol = ringHue * (ringBand * 1.72) + vec3(0.26, 0.26, 0.30) * (ringCore * 0.62);

            float aura = exp(-max(rC - rS, 0.0) * 28.0) * (1.0 - smoothstep(rS * 1.02, rS * 1.10, rC));
#if CLOUD_QUALITY > 12
            vec3 auraHue = flagReadableColor(pal, fract(angP * 0.15915494 + 0.5 - bt * 0.003), 0.35);
            vec3 auraCol = auraHue * (aura * 0.22);
#else
            vec3 auraCol = diskHue * (aura * 0.16);
#endif

            float arcBand = exp(-pow((rC - rS * 1.28) / 0.011, 2.0)) * (0.40 + 0.60 * abs(sin(angD)));
            float arcBand2 = exp(-pow((rC - rS * 1.62) / 0.008, 2.0)) * (0.30 + 0.70 * abs(sin(angD + 0.75)));
            vec3 arcCol = diskHue * (arcBand * 0.50 + arcBand2 * 0.24);

            float outside = smoothstep(rS * 0.97, rS * 1.04, rC);
            col += (diskCol + ringCol + auraCol + arcCol) * (outside * bhGain);
            sky = col;
        }
    }
#endif
    return sky;
}

vec3 endAuroraSky(vec3 wdir, float t, int pal) {
    vec3 skyDir = wdir;
#if defined(END_BLACK_HOLE) && CLOUD_QUALITY > 12
    wdir = endBlackHoleBend(wdir);
#endif
    float el = wdir.y;
    float az = atan(wdir.x, -wdir.z);
    float palette = clamp(END_SKY_PALETTE, 0.0, 1.5);

    vec3 zen = vec3(0.007, 0.010, 0.030);
    vec3 hor = vec3(0.018, 0.020, 0.055);
    vec3 below = vec3(0.008, 0.010, 0.022);
    vec3 skyUp = mix(hor, zen, pow(clamp(el, 0.0, 1.0), 0.55));
    vec3 col = mix(below, skyUp, smoothstep(-0.12, 0.02, el));

#ifdef STARS
    vec3 starCol;
    float stars = starField(wdir, t, pal, starCol);
    col += starCol * (stars * 0.55 * smoothstep(-0.08, 0.12, el));
#endif

    // Lower curtain: wave moves one way, its rays drift the other.
    float drift1 = t * 0.016;
    float base1 = 0.15 + 0.080 * sin(az * 2.0 - drift1 * 0.85 + 0.4)
                       + 0.035 * sin(az * 4.0 + drift1 * 0.55 + 1.7)
                       + 0.016 * sin(az * 9.0 - drift1 * 0.35 + 2.1);
    float span1 = 0.47 + 0.045 * sin(az - drift1 * 0.2 + 0.8);
    float v1 = (el - base1) / span1;
    float env1 = smoothstep(-0.03, 0.045, v1) * (1.0 - smoothstep(0.66, 1.0, v1));
    float rayCoord1 = az + drift1 * 0.45 + 0.032 * sin(v1 * 7.0 + drift1 * 1.2 + az * 2.0);
    float rA = 0.5 + 0.5 * sin(rayCoord1 * 27.0 + 1.7 * sin(az * 3.0 + drift1 * 0.9) + drift1 * 0.35);
#if CLOUD_QUALITY > 12
    float rB = 0.5 + 0.5 * sin(rayCoord1 * 47.0 - 2.0 * sin(az * 5.0 - drift1 * 0.7) - drift1 * 0.55);
#else
    float rB = 0.5;
#endif
    float rays1 = 0.30 + 0.52 * rA * rA + 0.24 * rB * rB;
    float hem1 = exp(-pow((v1 - 0.035) / 0.055, 2.0));
    float body1 = env1 * (0.58 + 0.42 * exp(-max(v1, 0.0) * 2.4));
    float band1 = body1 * rays1 + hem1 * (0.30 + 0.34 * rB);
    col += endAuroraStripe(pal, clamp(v1, 0.0, 1.0), palette) * (band1 * 0.58);

    // Upper curtain: folds run the opposite way to the lower curtain.
    float drift2 = t * 0.021;
    float base2 = 0.30 + 0.085 * sin(az * 3.0 + drift2 * 0.70 + 2.2)
                       + 0.038 * sin(az * 5.0 - drift2 * 0.75 + 0.9);
    float span2 = 0.36 + 0.040 * sin(az * 2.0 + drift2 * 0.3 + 0.3);
    float v2 = (el - base2) / span2;
    float env2 = smoothstep(-0.035, 0.05, v2) * (1.0 - smoothstep(0.60, 1.0, v2));
    float rayCoord2 = az - drift2 * 0.30 + 0.028 * sin(v2 * 8.0 - drift2 + az * 2.0);
    float rC = 0.5 + 0.5 * sin(rayCoord2 * 39.0 + 2.0 * sin(az * 4.0 + drift2 * 0.8) - drift2 * 0.45);
#if CLOUD_QUALITY > 12
    float rD = 0.5 + 0.5 * sin(rayCoord2 * 63.0 + 1.6 * sin(az * 6.0 - drift2 * 0.4) + drift2 * 0.3);
#else
    float rD = 0.5;
#endif
    float rays2 = 0.26 + 0.54 * rC * rC + 0.20 * rD * rD;
    float hem2 = exp(-pow((v2 - 0.04) / 0.060, 2.0));
    float body2 = env2 * (0.55 + 0.45 * exp(-max(v2, 0.0) * 2.8));
    float band2 = body2 * rays2 + hem2 * (0.22 + 0.26 * rD);
    col += endAuroraStripe(pal, clamp(v2, 0.0, 1.0), palette) * (band2 * 0.38);

    // Overhead veils sample horizontal sky coordinates, keeping the zenith smooth.
    float overhead = smoothstep(0.24, 0.52, el);
    if (overhead > 0.001) {
        vec2 sp = wdir.xz;
        float flowA = t * 0.0095;
        float flowB = t * 0.0072;
        float flowC = t * 0.0108;

        // Streaming curtain with fine rays and a bright lower hem.
        float ca1 = cos(0.55);
        float sa1 = sin(0.55);
        vec2 q1 = vec2(ca1 * sp.x - sa1 * sp.y, sa1 * sp.x + ca1 * sp.y);
        float sheet1 = q1.y
            + 0.240 * sin(q1.x * 2.1 - flowA * 0.8 + 0.4)
            + 0.100 * sin(q1.x * 4.4 + flowA * 0.5 + 1.7);
#if CLOUD_QUALITY > 12
        sheet1 += 0.040 * sin(q1.x * 8.7 - flowA * 0.4 + 2.2);
#endif
        float center1 = -0.28 + 0.07 * sin(flowA * 0.65 + 0.3);
        float span1h = 0.66 + 0.06 * sin(q1.x * 2.6 + flowA * 0.7 + 0.8);
        float u1 = (sheet1 - center1) / span1h;
        float env1h = smoothstep(-0.04, 0.06, u1) * (1.0 - smoothstep(0.78, 1.02, u1));
        float rayCoord1h = q1.x + flowA * 0.36 + 0.040 * sin(u1 * 5.0 + flowA);
        float rG = 0.5 + 0.5 * sin(rayCoord1h * 19.0 + 1.9 * sin(q1.x * 3.1 + flowA * 0.9) + flowA * 0.4);
#if CLOUD_QUALITY > 12
        float rH = 0.5 + 0.5 * sin(rayCoord1h * 33.0 - 1.6 * sin(q1.x * 5.3 - flowA * 0.7) - flowA * 0.5);
#else
        float rH = 0.5;
#endif
        float rays1h = 0.30 + 0.52 * rG * rG + 0.24 * rH * rH;
        float hem1h = exp(-pow((u1 - 0.06) / 0.05, 2.0));
        float body1h = env1h * (0.58 + 0.42 * exp(-max(u1, 0.0) * 2.2));
        float band1h = body1h * rays1h + hem1h * (0.20 + 0.22 * rH);
        col += endAuroraStripe(pal, clamp(u1, 0.0, 1.0), palette)
             * (band1h * 0.44 * overhead);

        // Soft folded drapery carries broad pleated folds and diffuse edges.
        float ca2 = cos(-0.66);
        float sa2 = sin(-0.66);
        vec2 q2 = vec2(ca2 * sp.x - sa2 * sp.y, sa2 * sp.x + ca2 * sp.y);
        float sheet2 = q2.y
            + 0.200 * sin(q2.x * 2.0 + flowB * 0.9 + 2.1)
            + 0.085 * sin(q2.x * 4.7 - flowB * 0.6 + 0.3);
#if CLOUD_QUALITY > 12
        sheet2 += 0.040 * sin(q2.x * 9.0 + flowB * 0.35 + 1.4);
#endif
        float center2 = 0.18 + 0.07 * sin(flowB * 0.55 + 1.7);
        float span2h = 0.62 + 0.07 * sin(q2.x * 1.9 - flowB * 0.6 + 0.5);
        float u2 = (sheet2 - center2) / span2h;
        float env2h = smoothstep(-0.08, 0.10, u2) * (1.0 - smoothstep(0.76, 1.0, u2));
#if CLOUD_QUALITY > 12
        float foldPhase = q2.x * 4.6 + u2 * 7.5 + flowB * 1.1 + 1.5 * sin(q2.x * 1.7 - flowB * 0.5);
#else
        float foldPhase = q2.x * 4.6 + u2 * 7.5 + flowB * 1.1;
#endif
        float pleatA = 0.5 + 0.5 * sin(foldPhase);
#if CLOUD_QUALITY > 12
        float pleatB = 0.5 + 0.5 * sin(q2.x * 8.3 - u2 * 4.2 - flowB * 0.8 + 1.3);
#else
        float pleatB = 0.5;
#endif
        float core2 = exp(-pow((u2 - 0.42) / 0.24, 2.0));
        float band2h = env2h * (0.18 + 0.42 * pleatA * pleatA + 0.22 * pleatB) * (0.72 + 0.28 * core2);
        col += endAuroraStripe(pal, clamp(u2, 0.0, 1.0), palette)
             * (band2h * 0.40 * overhead);

#if CLOUD_QUALITY > 12
        // Twin silk filaments shimmer above a faint wispy trail.
        float ca3 = cos(1.30);
        float sa3 = sin(1.30);
        vec2 q3 = vec2(ca3 * sp.x - sa3 * sp.y, sa3 * sp.x + ca3 * sp.y);
        float sheet3 = q3.y
            + 0.150 * sin(q3.x * 3.0 + flowC * 0.8 + 0.7)
            + 0.060 * sin(q3.x * 6.2 - flowC * 0.6 + 1.9);
        float center3 = -0.52 + 0.055 * sin(flowC * 0.5 + 0.8);
        float span3h = 0.58 + 0.05 * sin(q3.x * 2.4 - flowC * 0.7 + 2.2);
        float u3 = (sheet3 - center3) / span3h;
        float env3h = smoothstep(-0.03, 0.05, u3) * (1.0 - smoothstep(0.86, 1.0, u3));
        float wispA = exp(-pow((u3 - 0.28) / 0.095, 2.0));
        float wispB = exp(-pow((u3 - 0.66) / 0.075, 2.0));
        float shimmer = 0.5 + 0.5 * sin(q3.x * 17.0 - flowC * 1.4 + 3.0 * sin(q3.x * 2.5 + flowC * 0.5));
        float feather = 0.5 + 0.5 * sin(q3.x * 41.0 + flowC * 0.8 + 2.4 * sin(q3.x * 4.1 - flowC * 0.6));
        float strands = wispA * (0.55 + 0.45 * shimmer)
                      + wispB * (0.50 + 0.30 * feather + 0.20 * shimmer);
        float trail = 0.16 + 0.22 * (0.5 + 0.5 * sin(q3.x * 12.0 - flowC * 0.5 + u3 * 2.0));
        float band3h = env3h * (strands + trail);
        col += endAuroraStripe(pal, clamp(u3, 0.0, 1.0), palette)
             * (band3h * 0.58 * overhead);
#endif
    }

#if CLOUD_QUALITY > 12
    float hGlow = exp(-abs(el) * 7.0) * 0.10;
    col += endAuroraStripe(pal, 0.04, palette) * hGlow;
#endif
    col = endBlackHole(col, skyDir, t, pal);

    return clamp(col, 0.0, 1.6) * END_SKY_BRIGHTNESS;
}


const vec3 NETHER_MURK = vec3(0.058, 0.008, 0.004);

vec3 netherMurk(vec3 fogCol, int pal, float h) {
#ifndef NETHER_BIOME_TINT
    return NETHER_MURK;
#else
#ifdef NETHER_FLAG_HUE
    vec3 fc = max(flagGradient(pal, clamp(h, 0.0, 1.0)), vec3(1e-4));
#else
    vec3 fc = max(fogCol, vec3(1e-4));
#endif
    vec3 hue = normalize(fc);
#ifdef NETHER_FLAG_HUE
    float tint = NETHER_FLAG_HUE_STRENGTH;
#else
    // Nether fogColors run dark: crimson #330303, warped #1a051a, soul #1b4745, wastes #330808.
    float chroma = max(hue.r, max(hue.g, hue.b)) - min(hue.r, min(hue.g, hue.b));
    float tint = smoothstep(0.05, 0.30, chroma) * NETHER_BIOME_TINT_STRENGTH;
#endif
    float lum = dot(NETHER_MURK, vec3(0.299, 0.587, 0.114));
    vec3 tinted = hue * (lum / max(dot(hue, vec3(0.2126, 0.7152, 0.0722)), 1e-4));
    return mix(NETHER_MURK, tinted, tint);
#endif
}

// tools/nether_churn_check.py pins netherHazeDepth mean 0 and std 1.
float netherHazeDepth(vec3 p) {
    float s = fbmH(p.xz * 0.014 + vec2(frameTimeCounter * 0.003, frameTimeCounter * 0.0015)) * 0.65;
    s += fbmH(p.xz * 0.040 + vec2(frameTimeCounter * -0.004, p.y * 0.035)) * 0.35;
    return (s - 0.437) * 11.0;
}

vec3 netherSky(vec3 wdir, vec3 fogCol, vec3 hazePos, int pal) {
    float h = clamp(wdir.y * 0.5 + 0.5, 0.0, 1.0);
    vec3 murk = netherMurk(fogCol, pal, h);

    vec3 base = mix(murk * 1.35, murk * 0.85, pow(h, 0.75));

    vec3 glow = mix(murk * 2.2, vec3(0.17, 0.020, 0.009), 0.30);
    float band = exp(-abs(h - 0.42) / 0.14);
    float banks = 1.0 + 0.18 * netherHazeDepth(hazePos);
    return mix(base, glow, band) * banks;
}
