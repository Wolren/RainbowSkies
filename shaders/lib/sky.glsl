vec3 biomeFogTint(vec3 fogCol, vec3 baseFog, float sunY) {
    float chroma = max(fogCol.r, max(fogCol.g, fogCol.b)) - min(fogCol.r, min(fogCol.g, fogCol.b));
    vec3 hue = max(fogCol, vec3(1e-4));
    vec3 hueN = hue / max(max(hue.r, max(hue.g, hue.b)), 1e-4);
    float day = smoothstep(-0.08, 0.15, sunY);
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

vec3 flagSkyColor(vec3 dir, int pal, float sunY, float strength, vec3 fogCol) {
    float h = clamp(dir.y * 0.9 + 0.1, 0.0, 1.0);
    float day = smoothstep(-0.08, 0.15, sunY);
    float twilight = pow(clamp(1.0 - abs(sunY * 3.5), 0.0, 1.0), 1.8);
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
    zenith = mix(zenith, vec3(0.30, 0.19, 0.38), twilight * 0.7);
    vec3 horizon = mix(mix(vec3(0.04, 0.05, 0.11), nightHor, NIGHT_PALETTE), fogCol, (day * 0.85 + 0.15) * 0.45);
    horizon = mix(horizon, vec3(1.0, 0.52, 0.30), twilight * 0.75);

    vec3 sky = mix(horizon, zenith, pow(h, 0.75));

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

vec3 skyDome(vec3 dir, int pal, float sunY, vec3 fogCol) {
    vec3 sky = flagSkyColor(dir, pal, sunY, 1.0, fogCol);
    return sky;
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

    vec2 q = uv * 100.0 + 0.5;
    vec2 id = floor(q);
    vec2 f = fract(q) - 0.5;

    float cell = dot(id, vec2(127.1, 311.7)) + face * 7.13;
    if (hash01(cell) < STAR_DENSITY) {
        starCol = vec3(1.0);
        return 0.0;
    }

    vec2 off = vec2(hash01(cell + 1.3), hash01(cell + 5.7)) - 0.5;
    vec2 d = f - off;
    float d2 = dot(d, d);

    float core = exp(-d2 * 320.0);
    float body = exp(-d2 * 45.0) * 0.85;
    float bloom = exp(-d2 * 6.0) * 0.35;
    float glow = core + body + bloom;

    float bright = 0.45 + 0.55 * hash01(cell + 3.1);

    float glint = 0.0;
    if (bright > 0.72) {
        float da = (d.x + d.y) * 0.7071;
        float db = (d.x - d.y) * 0.7071;
        glint = (exp(-db * db * 800.0) * exp(-abs(da) * 16.0)
               + exp(-da * da * 800.0) * exp(-abs(db) * 16.0)) * 0.14;
    }
    glow += glint;
    float tAlt = clamp(0.5 - wdir.y * 0.5, 0.0, 0.9999);
    vec3 flagTint = flagGradient(pal, tAlt);
    float pastel = flagTintAmount(0.30 + 0.45 * hash01(cell + 2.9));
    starCol = mix(vec3(1.0), flagTint, pastel);
    starCol = max(starCol, vec3(0.80));

    float coreTw = 0.92 + 0.08 * sin(t * 0.8 + hash01(cell + 4.7) * 6.28318);
    float glintTw = 0.80 + 0.20 * sin(t * 1.3 + hash01(cell + 9.1) * 6.28318);

    return (core * coreTw + (body + bloom) * coreTw + glint * glintTw) * bright;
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
                   float dither, out float cloudTrans) {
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

    float night = 1.0 - smoothstep(-0.15, 0.0, sunY);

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
        float den = cloudField(pos, midRel);
#ifdef CLOUD_SILVER_LINING
        float sunEdge = clamp((denPrev - den) * 3.0, 0.0, 1.0);
        denPrev = den;
#endif
        if (den > 0.003) {
            float alpha = (1.0 - exp(-den * stepLen * 0.055)) * farFade;
            float hgt = clamp((pos.y - slabBot) / slabSpan, 0.0, 1.0);
            float lit = 0.40 + 0.52 * hgt + sunLit;
            vec3 cn = vec3(1.0) * lit;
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
            if (rim > 0.0) {
#ifdef CLOUD_PALETTE
                vec3 rimTint = srgbToLinear(mix(vec3(1.0), grad, CLOUD_PALETTE_STRENGTH));
#else
                vec3 rimTint = vec3(1.0);
#endif
                cl += rimTint * (rim * 1.8);
            }
#endif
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
    float night = 1.0 - smoothstep(-0.02, 0.15, sunY);
    vec3 tint = mix(vec3(1.0), flagAccentVivid(pal), NIGHT_PALETTE);
    return tint * (CLOUD_MOONLIGHT * moonUp * phase * night * (1.0 - rainStrength * 0.6));
}

vec4 cloudSlab(vec3 dir, float maxDist, float camY, float sunY, int pal, vec3 fogCol,
               vec3 sunDir, vec3 moonDir, vec3 moonLight, float dither) {
    float spanT0, spanT1;
    if (!cloudSlabSpan(dir, maxDist, CLOUD_MID - camY, spanT0, spanT1)) return vec4(0.0, 0.0, 0.0, 1.0);
    vec3 horizonSky = srgbToLinear(flagSkyColor(vec3(0.0, 0.03, 0.0), pal, sunY, 1.0, fogCol));
    float trans;
    vec3 col = cloudRayMarch(dir, maxDist, CLOUD_MID - camY, sunY, pal, sunDir, horizonSky, moonLight, moonDir, dither, trans);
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

vec3 endLavaSky(vec3 wdir, float t) {
    float el = wdir.y;

    float h = clamp(el * 0.55 + 0.45, 0.0, 1.0);
    vec3 zen = vec3(0.010, 0.013, 0.028);
    vec3 hor = vec3(0.10, 0.05, 0.042);
    vec3 base = mix(hor, zen, pow(h, 0.8));

    vec2 p = wdir.xz / max(el, 0.15);
    vec2 flow = p * 0.22 + vec2(t * 0.05, t * 0.012);
    float band = fbmH(flow);
    float bandMask = smoothstep(0.42, 0.68, band);

    float dy = (el - 0.18) * 8.0;
    bandMask *= exp(-dy * dy);

    vec2 veinUv = p * 0.9 + vec2(-t * 0.09, t * 0.02) + vec2(5.3, 2.0);
    float vein = fbmH(veinUv);
    float hot  = smoothstep(0.55, 0.85, vein);
    float glow = bandMask * (0.45 + 0.55 * hot);

    vec3 deep  = vec3(0.02, 0.10, 0.38);
    vec3 mid   = vec3(0.10, 0.45, 1.00);
    vec3 white = vec3(0.85, 0.94, 1.00);
    vec3 lava  = mix(mid, white, smoothstep(0.35, 0.80, hot));
    lava = mix(deep, lava, bandMask);

    lava = mix(lava, avgFlagColor(FLAG_PALETTE) * (0.45 + 0.75 * hot), END_SKY_PALETTE);

    vec3 col = base + lava * glow * 1.6;

    float haze = exp(-abs(el - 0.18) * 4.0) * 0.5;
    col += vec3(0.05, 0.22, 0.60) * haze;

    return clamp(col, 0.0, 1.0) * END_SKY_BRIGHTNESS;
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
