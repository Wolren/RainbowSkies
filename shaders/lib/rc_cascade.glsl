ivec2 rcProbeGridSize(ivec2 res, int level) {
    return res / (RC_GI_PROBE_SPACING * (1 << level));
}

int rcRaysPerDim(int level) {
    return 1 << (level + 2);
}

vec2 rcIntervalRange(int level) {
    float lo = RC_GI_BASE_INTERVAL * pow(4.0, float(level));
    return vec2(lo, lo * 4.0);
}

vec2 rcSignNotZero(vec2 v) {
    return vec2(v.x >= 0.0 ? 1.0 : -1.0, v.y >= 0.0 ? 1.0 : -1.0);
}

vec3 rcOctDecode(vec2 f) {
    f = f * 2.0 - 1.0;
    vec3 n = vec3(f.x, f.y, 1.0 - abs(f.x) - abs(f.y));
    if (n.z < 0.0) n.xy = (1.0 - abs(n.yx)) * rcSignNotZero(n.xy);
    return normalize(n);
}

vec4 rcBilinearWeights(vec2 r) {
    return vec4((1.0 - r.x) * (1.0 - r.y), r.x * (1.0 - r.y),
                (1.0 - r.x) * r.y, r.x * r.y);
}

ivec2 rcBilinearOffset(int i) {
    ivec2 o[4] = ivec2[](ivec2(0, 0), ivec2(1, 0), ivec2(0, 1), ivec2(1, 1));
    return o[i];
}

float rcProjectLinePerpendicular(vec3 lineStart, vec3 lineEnd, vec3 point) {
    vec3 line = lineEnd - lineStart;
    return clamp(dot(point - lineStart, line) / max(dot(line, line), 1e-6), 0.0, 1.0);
}

vec2 rcBilinear3dRatio(vec3 src[4], vec3 dst, vec2 initRatio, int iters) {
    vec2 ratio = initRatio;
    for (int i = 0; i < iters; i++) {
        vec3 mixedY1 = mix(src[0], src[2], ratio.y);
        vec3 mixedY2 = mix(src[1], src[3], ratio.y);
        ratio.x = rcProjectLinePerpendicular(mixedY1, mixedY2, dst);

        vec3 mixedX1 = mix(src[0], src[1], ratio.x);
        vec3 mixedX2 = mix(src[2], src[3], ratio.x);
        ratio.y = rcProjectLinePerpendicular(mixedX1, mixedX2, dst);
    }
    return ratio;
}

vec3 rcEnvColor(vec3 dir, vec3 sunDir, float sunY, int pal, vec3 fogCol) {
#if defined(OVERWORLD) || defined(MODDED)
    return flagSkyColor(dir, sunDir, pal, sunY, RC_SKY_STRENGTH, fogCol);
#else
    float up = clamp(dir.y * 0.5 + 0.5, 0.0, 1.0);
    return vec3(RC_SKY_R, RC_SKY_G, RC_SKY_B) * up * RC_SKY_STRENGTH;
#endif
}
