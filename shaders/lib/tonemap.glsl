
float acestonemap(float x) {
    return (x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14);
}

vec3 acestonemap(vec3 c) {
    return vec3(acestonemap(c.r), acestonemap(c.g), acestonemap(c.b));
}

// AgX: iolite's minimal port via three.js r160. MIT licensed.
// https://github.com/mrdoob/three.js/blob/dev/src/renderers/shaders/ShaderChunk/tonemapping_pars_fragment.glsl.js
const mat3 AGX_LINEAR_SRGB_TO_LINEAR_REC2020 = mat3(
    vec3(0.6274, 0.0691, 0.0164),
    vec3(0.3293, 0.9195, 0.0880),
    vec3(0.0433, 0.0113, 0.8956)
);

const mat3 AGX_LINEAR_REC2020_TO_LINEAR_SRGB = mat3(
    vec3(1.6605, -0.1246, -0.0182),
    vec3(-0.5876, 1.1329, -0.1006),
    vec3(-0.0728, -0.0083, 1.1187)
);

vec3 agxDefaultContrastApprox(vec3 x) {
    vec3 x2 = x * x;
    vec3 x4 = x2 * x2;
    return 15.5 * x4 * x2
        - 40.14 * x4 * x
        + 31.96 * x4
        - 6.868 * x2 * x
        + 0.4298 * x2
        + 0.1191 * x
        - 0.00232;
}

vec3 agxtonemap(vec3 color) {
    const mat3 AgXInsetMatrix = mat3(
        vec3(0.856627153315983, 0.137318972929847, 0.11189821299995),
        vec3(0.0951212405381588, 0.761241990602591, 0.0767994186031903),
        vec3(0.0482516061458583, 0.101439036467562, 0.811302368396859)
    );

    const mat3 AgXOutsetMatrix = mat3(
        vec3(1.1271005818144368, -0.1413297634984383, -0.14132976349843826),
        vec3(-0.11060664309660323, 1.157823702216272, -0.11060664309660294),
        vec3(-0.016493938717834573, -0.016493938717834257, 1.2519364065950405)
    );

    const float AgxMinEv = -12.47393;
    const float AgxMaxEv = 4.026069;

    color = AGX_LINEAR_SRGB_TO_LINEAR_REC2020 * color;

    color = AgXInsetMatrix * color;

    color = max(color, 1e-10); // log2 needs a floor at 1e-10.
    color = log2(color);
    color = (color - AgxMinEv) / (AgxMaxEv - AgxMinEv);

    color = clamp(color, 0.0, 1.0);

    color = agxDefaultContrastApprox(color);

    color = AgXOutsetMatrix * color;

    color = pow(max(vec3(0.0), color), vec3(2.2));

    return AGX_LINEAR_REC2020_TO_LINEAR_SRGB * color;
}

// Ember & Ash over JzAzBz (Safdar 2017, Opt. Express 25(13):15131, doi:10.1364/OE.25.015131; colour-science jzazbz.py, BSD-3).
// High luma gets a spark hue nudge, mirroring tools/ember_split_tone_sim.py.

const mat3 EMBER_SRGB_TO_XYZ = mat3(
    vec3(0.4124564, 0.2126729, 0.0193339),
    vec3(0.3575761, 0.7151522, 0.1191920),
    vec3(0.1804375, 0.0721750, 0.9503041)
);
const mat3 EMBER_XYZ_TO_LMS = mat3(
    vec3(0.41478972, -0.2015100, -0.0166008),
    vec3(0.579999, 1.120649, 0.264800),
    vec3(0.0146480, 0.0531008, 0.6684799)
);
const mat3 EMBER_LMSP_TO_IZAZBZ = mat3(
    vec3(0.5, 3.524, 0.199076),
    vec3(0.5, -4.066708, 1.096799),
    vec3(0.0, 0.542708, -1.295875)
);
const mat3 EMBER_LMS_TO_XYZ = mat3(
    vec3(1.92422644, 0.35031676, -0.09098281),
    vec3(-1.00479231, 0.72648119, -0.31272829),
    vec3(0.03765140, -0.06538442, 1.52276656)
);
const mat3 EMBER_IZAZBZ_TO_LMSP = mat3(
    vec3(1.0, 1.0, 1.0),
    vec3(0.13860504, -0.13860504, -0.09601924),
    vec3(0.05804732, -0.05804732, -0.81189190)
);
const mat3 EMBER_XYZ_TO_SRGB = mat3(
    vec3(3.2404542, -0.9692660, 0.0556434),
    vec3(-1.5371385, 1.8760108, -0.2040259),
    vec3(-0.4985314, 0.0415560, 1.0572252)
);

const float EMBER_PQ_M1 = 0.1593017578125;
const float EMBER_PQ_M2 = 134.034375;
const float EMBER_PQ_C1 = 0.8359375;
const float EMBER_PQ_C2 = 18.8515625;
const float EMBER_PQ_C3 = 18.6875;
const float EMBER_X_SCALE_B = 1.15;
const float EMBER_Y_SCALE_G = 0.66;
const float EMBER_D = -0.56;
const float EMBER_D0 = 1.6295499532821566e-11;

const vec2 EMBER_GOLD_CHROMA = vec2(0.022239, 0.126901);

vec3 emberPqEncode(vec3 lms) {
    lms = max(lms, vec3(0.0)); // Y' can dip slightly negative on extreme blues. Clamp at 0.0.
    vec3 l = pow(lms, vec3(EMBER_PQ_M1));
    return pow((vec3(EMBER_PQ_C1) + vec3(EMBER_PQ_C2) * l) /
               (vec3(1.0) + vec3(EMBER_PQ_C3) * l), vec3(EMBER_PQ_M2));
}

vec3 emberPqDecode(vec3 v) {
    v = clamp(v, vec3(0.0), vec3(2.5));
    vec3 x = pow(v, vec3(1.0 / EMBER_PQ_M2));
    vec3 den = vec3(EMBER_PQ_C2) - vec3(EMBER_PQ_C3) * x;
    return pow(max((x - vec3(EMBER_PQ_C1)) / max(den, vec3(1e-6)), vec3(0.0)),
               vec3(1.0 / EMBER_PQ_M1));
}

const float EMBER_TOE_SLOPE = 0.55;
const float EMBER_MID_SLOPE = 1.10;
const float EMBER_SPLIT = 0.45;
const float EMBER_ASH_CHROMA = 0.20;
const float EMBER_PLATEAU = 0.965;
const float EMBER_PLATEAU_WARMTH = 0.45;
const float EMBER_SPARK = 0.02;
const float EMBER_DARK_GAIN = 0.60;

float emberHermite(float t, float x0, float y0, float s0, float x1, float y1, float s1) {
    float t2 = t * t;
    float t3 = t2 * t;
    return (2.0 * t3 - 3.0 * t2 + 1.0) * y0
         + (t3 - 2.0 * t2 + t) * (x1 - x0) * s0
         + (-2.0 * t3 + 3.0 * t2) * y1
         + (t3 - t2) * (x1 - x0) * s1;
}

float emberCurve(float x) {
    x = clamp(x, 0.0, 6.0);
    float split = EMBER_SPLIT;
    if (x <= 0.34) {
        return emberHermite(x / 0.34, 0.0, 0.0, EMBER_TOE_SLOPE, 0.34, 0.28, EMBER_MID_SLOPE);
    } else if (x <= split) {
        return emberHermite((x - 0.34) / (split - 0.34), 0.34, 0.28, EMBER_MID_SLOPE, split, split, 0.95);
    } else {
        return EMBER_PLATEAU - (EMBER_PLATEAU - split) * exp(-2.0 * (x - split));
    }
}

vec3 embertonemap(vec3 color) {
    color = max(color, vec3(0.0));
    vec3 xyz = EMBER_SRGB_TO_XYZ * color;
    vec3 xyzp = vec3(EMBER_X_SCALE_B * xyz.x - (EMBER_X_SCALE_B - 1.0) * xyz.z,
                     EMBER_Y_SCALE_G * xyz.y - (EMBER_Y_SCALE_G - 1.0) * xyz.x,
                     xyz.z);
    vec3 lms_p = emberPqEncode(EMBER_XYZ_TO_LMS * xyzp);
    vec3 izazbz = EMBER_LMSP_TO_IZAZBZ * lms_p;
    float jz = (1.0 + EMBER_D) * izazbz.x / (1.0 + EMBER_D * izazbz.x) - EMBER_D0;

    float jz_out = emberCurve(jz);

    jz_out *= mix(EMBER_DARK_GAIN, 1.0, smoothstep(0.0, EMBER_SPLIT, jz_out));

    float liftMask = 1.0 - smoothstep(EMBER_SPLIT + 0.15, EMBER_SPLIT + 0.75, jz);

    float ashMask = 1.0 - smoothstep(EMBER_SPLIT - 0.12, EMBER_SPLIT + 0.18, jz);
    float warmMask = smoothstep(EMBER_SPLIT + 0.15, EMBER_SPLIT + 0.75, jz) * EMBER_PLATEAU_WARMTH;

    float az = mix(izazbz.y, EMBER_GOLD_CHROMA.x, warmMask);
    float bz = mix(izazbz.z, EMBER_GOLD_CHROMA.y, warmMask);

    float iz = (jz_out + EMBER_D0) / (1.0 + EMBER_D - EMBER_D * (jz_out + EMBER_D0));
    vec3 lms = emberPqDecode(EMBER_IZAZBZ_TO_LMSP * vec3(iz, az, bz));
    vec3 xyzr_p = EMBER_LMS_TO_XYZ * lms;
    vec3 xyzr = vec3(0.0);
    xyzr.x = (xyzr_p.x + (EMBER_X_SCALE_B - 1.0) * xyzr_p.z) / EMBER_X_SCALE_B;
    xyzr.y = (xyzr_p.y + (EMBER_Y_SCALE_G - 1.0) * xyzr.x) / EMBER_Y_SCALE_G;
    xyzr.z = xyzr_p.z;

    vec3 ret = EMBER_XYZ_TO_SRGB * xyzr;

    float lum = dot(ret, vec3(0.2126, 0.7152, 0.0722));
    ret.r = mix(ret.r, lum, EMBER_ASH_CHROMA * ashMask);

    ret *= 1.0 + 0.18 * smoothstep(0.15, 0.33, jz) * liftMask;

    float lumIn = dot(color, vec3(0.2126, 0.7152, 0.0722));
    float sparkMask = smoothstep(0.95, 1.08, lumIn) * EMBER_SPARK;
    if (sparkMask > 0.000001) {
        ret = hueRotate(ret, -sparkMask * 6.2831853);
    }

    return max(ret * 1.22, vec3(0.0));
}


float warpHueDeg(vec3 c) {
    c = max(c, vec3(0.0));
    float mx = max(c.r, max(c.g, c.b));
    float mn = min(c.r, min(c.g, c.b));
    float d = mx - mn;
    if (d < 1e-5) return -1.0; // achromatic
    float h;
    if (mx == c.r) {
        h = mod((c.g - c.b) / d, 6.0);
    } else if (mx == c.g) {
        h = (c.b - c.r) / d + 2.0;
    } else {
        h = (c.r - c.g) / d + 4.0;
    }
    return 60.0 * h;
}

float warpWarmth(vec3 c) {
    float h = warpHueDeg(c);
    if (h < 0.0) return 0.5;
    float dd = abs(h - 30.0);
    dd = min(dd, 360.0 - dd);
    return 1.0 - smoothstep(45.0, 75.0, dd);
}

// Monotone, asymptote near 0.99.
const float CINDER_A = 2.0;
const float CINDER_B = 0.5;
const float CINDER_D = 1.2;
const float CINDER_E = 0.2;

float cinderCurve(float x) {
    return (x * (CINDER_A * x + CINDER_B)) / (x * (CINDER_A * x + CINDER_D) + CINDER_E);
}

float warpCoolCurve(float x) {
    return 1.0 - exp(-1.6 * x);
}

vec3 warpCoolCurve(vec3 c) {
    return vec3(warpCoolCurve(c.r), warpCoolCurve(c.g), warpCoolCurve(c.b));
}

vec3 warptonemap(vec3 color) {
    color = max(color, vec3(0.0));
    float warmth = warpWarmth(color);
    float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    float mapped = cinderCurve(luma);
    vec3 warm = color * (mapped / max(luma, 1e-6));
    float peak = max(color.r, max(color.g, color.b));
    float heat = cinderCurve(peak);
    warm = mix(warm, vec3(heat), smoothstep(0.85, 1.6, peak) * 0.6);
    return mix(warpCoolCurve(color), warm, warmth);
}

vec3 applyToneMapper(vec3 color, int which) {
    if (which == 1) return agxtonemap(color);
    if (which == 2) return embertonemap(color);
    if (which == 3) return warptonemap(color);
    return acestonemap(color);
}
