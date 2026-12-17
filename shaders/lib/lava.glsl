vec3 moltenColor(vec3 hue, float temp) {
    vec3 c = hue;
    c *= 0.34 + 0.78 * temp;
    return max(c, vec3(0.0));
}

// matID 8 den glows by itself.
vec3 lavaSurface(vec3 wp, vec3 faceNormal, float t, int pal) {
    vec3 n = faceNormal;
    vec3 b1 = normalize(abs(n.y) < 0.99 ? cross(n, vec3(0.0, 1.0, 0.0)) : vec3(1.0, 0.0, 0.0));
    vec3 b2 = normalize(cross(n, b1));
    vec2 uv = vec2(dot(wp, b1), dot(wp, b2));

    float pool = abs(n.y);
    vec2 flow = vec2(t * (0.028 + 0.012 * pool), t * (0.010 + 0.070 * (1.0 - pool)));

    float contour = fbmH(wp.xz * 0.025 + flow * 0.35);
    float hue = fract(contour + fbmH(wp.xz * 0.14 - flow * 0.2) * 0.28 + t * 0.0004);
    vec3 palette = flagGradient(pal, hue);

    vec2 q = uv * 0.055;
    vec2 warp = vec2(
        fbmH(q * 1.7 + vec2(0.03, 0.02) * t) * 1.1 - 0.55,
        fbmH(q * 1.7 - vec2(0.02, 0.03) * t + 13.1) * 1.1 - 0.55);
    float big  = fbmH(q * 1.7 + warp + flow * 0.6);
    float fine = fbmH(q * 4.4 - warp * 1.5 + flow * 1.7);

    float crust  = smoothstep(0.50, 0.74, big);
    float channel = 1.0 - crust;
    float core   = 1.0 - smoothstep(0.30, 0.46, big);
    float foam   = smoothstep(0.64, 0.88, fine) * channel;
    float crack  = 1.0 - smoothstep(0.30, 0.42, fine);

    float temp = clamp(0.26 + 0.62 * core + 0.16 * foam, 0.0, 1.0);

    vec3 cold   = vec3(0.05, 0.02, 0.014);
    vec3 white  = vec3(1.0, 0.92, 0.85);
    vec3 molten = moltenColor(palette, temp);
    vec3 col = mix(cold, molten, channel);
    col += white * foam * 0.30;
    col += (palette + white * 0.4) * crack * (0.25 + 0.40 * channel);
    return col;
}
