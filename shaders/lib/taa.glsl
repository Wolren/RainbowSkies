
#ifdef TAA
uniform int frameCounter;

float taaHalton(int i, int b) {
    float f = 1.0;
    float r = 0.0;
    for (int k = 0; k < 8; k++) {
        f /= float(b);
        r += f * float(i % b);
        i /= b;
    }
    return r;
}

vec4 taaApply(vec4 clip, vec2 viewSize) {
    int n = (frameCounter % 8) + 1;
    vec2 s = vec2(taaHalton(n, 2), taaHalton(n, 3)) - 0.5;
    // 1 NDC pixel = 2/viewSize.
    clip.xy += (s * 2.0 / viewSize) * clip.w;
    return clip;
}
#else
vec4 taaApply(vec4 clip, vec2 viewSize) { return clip; }
#endif
