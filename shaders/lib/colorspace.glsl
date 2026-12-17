
vec3 srgbToLinear(vec3 c) {
    return pow(c, vec3(2.2));
}

vec3 linearToSrgb(vec3 c) {
    return pow(c, vec3(1.0 / 2.2));
}

vec3 linearToOklab(vec3 c) {
    float l = 0.4122214708 * c.r + 0.5363325363 * c.g + 0.0514459929 * c.b;
    float m = 0.2119034982 * c.r + 0.6806995451 * c.g + 0.1073969566 * c.b;
    float s = 0.0883024619 * c.r + 0.2817188376 * c.g + 0.6299787005 * c.b;

    float l_ = pow(l, 1.0 / 3.0);
    float m_ = pow(m, 1.0 / 3.0);
    float s_ = pow(s, 1.0 / 3.0);

    return vec3(
        0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_,
        1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_,
        0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_
    );
}

vec3 oklabToLinear(vec3 c) {
    float l_ = c.r + 0.3963377774 * c.g + 0.2158037573 * c.b;
    float m_ = c.r - 0.1055613458 * c.g - 0.0638541728 * c.b;
    float s_ = c.r - 0.0894841775 * c.g - 1.2914855480 * c.b;

    float l = l_ * l_ * l_;
    float m = m_ * m_ * m_;
    float s = s_ * s_ * s_;

    return vec3(
         4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
        -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
        -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
    );
}

vec3 oklabMixSrgb(vec3 a, vec3 b, float t) {
    return linearToSrgb(clamp(oklabToLinear(mix(linearToOklab(srgbToLinear(a)), linearToOklab(srgbToLinear(b)), t)), 0.0, 1.0));
}

vec3 hueRotate(vec3 c, float angle) {
    float c0 = cos(angle);
    float s0 = sin(angle);
    mat3 rot = mat3(
    0.213 + 0.787 * c0 - 0.213 * s0, 0.213 - 0.213 * c0 + 0.143 * s0, 0.213 - 0.213 * c0 - 0.787 * s0,
    0.715 - 0.715 * c0 - 0.715 * s0, 0.715 + 0.285 * c0 + 0.140 * s0, 0.715 - 0.715 * c0 + 0.715 * s0,
    0.072 - 0.072 * c0 + 0.928 * s0, 0.072 - 0.072 * c0 - 0.283 * s0, 0.072 + 0.928 * c0 + 0.072 * s0
    );
    return rot * c;
}

// Kutz 2021 "Adaptive Spectral Model" (glTF KHR_materials_iridescence core).
vec3 filmIridescence(float cosTheta, float thickness) {
    float eta = 1.3;
    float sinT2 = max(1.0 - cosTheta * cosTheta, 0.0);
    float cosTt = sqrt(max(1.0 - sinT2 / (eta * eta), 0.0));
    const vec3 lambda = vec3(0.611, 0.546, 0.483);
    vec3 phi = 6.2831853 * thickness * eta * cosTt / lambda;
    float r01 = (1.0 - eta) / (1.0 + eta);
    float r12 = (eta - 1.4) / (eta + 1.4);
    vec3 c = 2.0 * r01 * r12 * cos(2.0 * phi);
    float r01sq = r01 * r01;
    float r12sq = r12 * r12;
    vec3 R = (vec3(r01sq + r12sq) + c) / (vec3(1.0 + r01sq * r12sq) + c);
    float maxR = r01sq + r12sq + 2.0 * abs(r01 * r12);
    return clamp(R / maxR, 0.0, 1.0);
}
