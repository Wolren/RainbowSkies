
const float SUN_ANG = radians(SUN_RADIUS);
const float MOON_ANG = radians(MOON_RADIUS);

vec3 celestialSun(vec3 wdir, vec3 sunDir, float sunY) {
    float mu = clamp(dot(wdir, sunDir), -1.0, 1.0);
    float theta = acos(mu);
    float ang = theta / SUN_ANG;

    float disc = 1.0 - smoothstep(0.94, 1.0, ang);
    disc *= smoothstep(-0.015, 0.012, sunY);

    float ld = pow(max(1.0 - ang * ang, 0.0), 0.32);
    float horiz = pow(clamp(1.0 - sunY * 4.0, 0.0, 1.0), 2.0);
    vec3 sunCol = mix(vec3(1.00, 0.98, 0.90), vec3(1.00, 0.50, 0.18), horiz);
    vec3 rim = mix(sunCol, vec3(1.00, 0.62, 0.28),
                   pow(clamp(ang, 0.0, 1.0), 1.6) * 0.7);
    vec3 discRad = rim * (2.0 + 10.0 * ld) * disc;

    float vis = smoothstep(-0.26, 0.00, sunY);
    float u = max(ang - 0.9, 0.0);
    float halo = (0.30 * exp(-u * 1.6) + 0.26 * exp(-u * 4.5)
                  + 0.24 * exp(-u * 12.0)) * SUN_GLOW * vis;
    return discRad + sunCol * halo * 1.6;
}

vec3 celestialMoon(vec3 wdir, vec3 moonDir, int pal) {
    float mu = clamp(dot(wdir, moonDir), -1.0, 1.0);
    float theta = acos(mu);
    float ang = theta / MOON_ANG;

    float disc = 1.0 - smoothstep(0.92, 1.0, ang);
    disc *= smoothstep(-0.02, 0.015, moonDir.y);

    float t = mu;
    float q = t - sqrt(max(t * t - 1.0 + MOON_ANG * MOON_ANG, 0.0));
    vec3 n = normalize(wdir * q - moonDir);

    // moonPhase: 0 full, 4 new, 7 waxing gibbous, 8 wraps orbit.
    float la = 0.125 * 6.2831853 * float(moonPhase);
    vec3 up = vec3(0.0, 1.0, 0.0);
    vec3 left = normalize(cross(up, moonDir));
    if (length(left) < 1e-4) {
        left = normalize(cross(vec3(1.0, 0.0, 0.0), moonDir));
    }
    vec3 lightDir = cos(la) * (-moonDir) + sin(la) * left;
    float lit = smoothstep(-0.06, 0.42, dot(n, lightDir));

    vec3 t1 = normalize(cross(up, moonDir));
    if (length(t1) < 1e-4) {
        t1 = normalize(cross(vec3(1.0, 0.0, 0.0), moonDir));
    }
    vec3 b1 = cross(moonDir, t1);
    vec2 p = vec2(dot(wdir, t1), dot(wdir, b1)) / MOON_ANG;   // -1 .. 1
    float maria = fbmH(p * 1.35 + vec2(4.17, 7.31));
    float grain = fbmH(p * 3.20 - vec2(9.23, 2.71));
    float surf = 0.62 + 0.28 * maria + 0.06 * (grain - 0.5);
    surf = clamp(surf, 0.26, 1.10);

    float sea = smoothstep(0.46, 0.72, maria);
    surf = mix(surf, surf * 0.35, sea * 0.90);

    vec2 cg = p * 11.0;
    vec2 ci = floor(cg);
    vec2 cf = fract(cg);
    float h1 = hash12(ci);
    vec2 cpos = vec2(fract(h1 * 7.31), fract(h1 * 13.7));
    float cd = length(cf - cpos);
    float cr = 0.20 + 0.20 * hash12(ci + vec2(9.9));
    float foreshorten = 1.0 - 0.55 * clamp(ang, 0.0, 1.0);
    float bowl = (1.0 - smoothstep(cr * 0.35, cr, cd)) * foreshorten;
    float rimr = ((1.0 - smoothstep(cr * 1.02, cr * 1.35, cd))
                  - (1.0 - smoothstep(cr * 0.5, cr, cd))) * foreshorten;
    surf *= 1.0 - bowl * 0.55;
    surf += rimr * 0.30;

    float ldL = 0.70 + 0.30 * sqrt(max(1.0 - ang * ang, 0.0));

    vec3 moonBase = vec3(0.94, 0.95, 1.00);
    vec3 litCol = moonBase * surf * ldL * 2.2;
    vec3 darkCol = moonBase * (0.035 + 0.025 * surf);   // earthshine

    vec3 rad = mix(darkCol, litCol, lit) * disc;

    rad = vec3(1.0) - exp(-rad);

    float rim = pow(clamp(ang, 0.0, 1.0), 7.0) * 0.08 * disc;
    float u = max(ang - 0.9, 0.0);
    float vis = smoothstep(-0.16, 0.02, moonDir.y);
    float halo = (0.10 * exp(-u * 1.8) + 0.12 * exp(-u * 6.0)
                  + 0.15 * exp(-u * 16.0)) * MOON_GLOW * vis
               * smoothstep(0.85, 1.0, ang);
    vec3 haloCol = mix(moonBase, flagAccentVivid(pal), NIGHT_PALETTE * 0.6);
    return rad + haloCol * (rim + halo) * 1.2;
}
