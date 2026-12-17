// SMAA 1x (Enhanced Subpixel Morphological Antialiasing).

#define SMAA_RT_METRICS rt

#if SMAA_QUALITY == 0
    #define SMAA_MAX_SEARCH_STEPS 4
    #define SMAA_MAX_SEARCH_STEPS_DIAG 0
    #define SMAA_DISABLE_DIAG_DETECTION 1
    #define SMAA_DISABLE_CORNER_DETECTION 1
#elif SMAA_QUALITY == 1
    #define SMAA_MAX_SEARCH_STEPS 8
    #define SMAA_MAX_SEARCH_STEPS_DIAG 0
    #define SMAA_DISABLE_DIAG_DETECTION 1
    #define SMAA_DISABLE_CORNER_DETECTION 1
#elif SMAA_QUALITY == 2
    #define SMAA_MAX_SEARCH_STEPS 16
    #define SMAA_MAX_SEARCH_STEPS_DIAG 8
#else
    #define SMAA_MAX_SEARCH_STEPS 32
    #define SMAA_MAX_SEARCH_STEPS_DIAG 16
#endif

#define SMAA_CORNER_ROUNDING 25
#define SMAA_LOCAL_CONTRAST_ADAPTATION_FACTOR 2.0

#define SMAA_AREATEX_MAX_DISTANCE 16
#define SMAA_AREATEX_MAX_DISTANCE_DIAG 20
#define SMAA_AREATEX_PIXEL_SIZE (1.0 / vec2(160.0, 560.0))
#define SMAA_AREATEX_SUBTEX_SIZE (1.0 / 7.0)
#define SMAA_SEARCHTEX_SIZE vec2(66.0, 33.0)
#define SMAA_SEARCHTEX_PACKED_SIZE vec2(64.0, 16.0)
#define SMAA_CORNER_ROUNDING_NORM (float(SMAA_CORNER_ROUNDING) / 100.0)

#define mad(a, b, c) ((a) * (b) + (c))
#define saturate(a) clamp(a, 0.0, 1.0)
#define SMAASampleLevelZero(tex, coord) textureLod(tex, coord, 0.0)
#define SMAASample(tex, coord) texture(tex, coord)
#define SMAASampleLevelZeroOffset(tex, coord, off) textureLodOffset(tex, coord, 0.0, off)
#define SMAA_AREATEX_SELECT(sample) sample.rg
#define SMAA_SEARCHTEX_SELECT(sample) sample.r

void smaaMovc(bvec2 cond, inout vec2 variable, vec2 value) {
    if (cond.x) variable.x = value.x;
    if (cond.y) variable.y = value.y;
}

void smaaMovc(bvec4 cond, inout vec4 variable, vec4 value) {
    smaaMovc(cond.xy, variable.xy, value.xy);
    smaaMovc(cond.zw, variable.zw, value.zw);
}

vec2 smaaDecodeDiagBilinearAccess(vec2 e) {
    e.r = e.r * abs(5.0 * e.r - 5.0 * 0.75);
    return round(e);
}

vec4 smaaDecodeDiagBilinearAccess(vec4 e) {
    e.rb = e.rb * abs(5.0 * e.rb - 5.0 * 0.75);
    return round(e);
}

vec2 smaaSearchDiag1(sampler2D edgesTex, vec4 rt, vec2 texcoord, vec2 dir, out vec2 e) {
    vec4 coord = vec4(texcoord, -1.0, 1.0);
    vec3 t = vec3(SMAA_RT_METRICS.xy, 1.0);
    while (coord.z < float(SMAA_MAX_SEARCH_STEPS_DIAG - 1) && coord.w > 0.9) {
        coord.xyz = mad(t, vec3(dir, 1.0), coord.xyz);
        e = SMAASampleLevelZero(edgesTex, coord.xy).rg;
        coord.w = dot(e, vec2(0.5));
    }
    return coord.zw;
}

vec2 smaaSearchDiag2(sampler2D edgesTex, vec4 rt, vec2 texcoord, vec2 dir, out vec2 e) {
    vec4 coord = vec4(texcoord, -1.0, 1.0);
    coord.x += 0.25 * SMAA_RT_METRICS.x; // See @SearchDiag2Optimization
    vec3 t = vec3(SMAA_RT_METRICS.xy, 1.0);
    while (coord.z < float(SMAA_MAX_SEARCH_STEPS_DIAG - 1) && coord.w > 0.9) {
        coord.xyz = mad(t, vec3(dir, 1.0), coord.xyz);
        e = SMAASampleLevelZero(edgesTex, coord.xy).rg;
        e = smaaDecodeDiagBilinearAccess(e);
        coord.w = dot(e, vec2(0.5));
    }
    return coord.zw;
}

vec2 smaaAreaDiag(sampler2D areaTex, vec2 dist, vec2 e, float offset) {
    vec2 texcoord = mad(vec2(SMAA_AREATEX_MAX_DISTANCE_DIAG), e, dist);
    texcoord = mad(SMAA_AREATEX_PIXEL_SIZE, texcoord, 0.5 * SMAA_AREATEX_PIXEL_SIZE);
    texcoord.x += 0.5;
    texcoord.y += SMAA_AREATEX_SUBTEX_SIZE * offset;
    return SMAA_AREATEX_SELECT(SMAASampleLevelZero(areaTex, texcoord));
}

vec2 smaaCalculateDiagWeights(sampler2D edgesTex, sampler2D areaTex, vec4 rt, vec2 texcoord, vec2 e, vec4 subsampleIndices) {
    vec2 weights = vec2(0.0);

    vec4 d;
    vec2 end;
    if (e.r > 0.0) {
        d.xz = smaaSearchDiag1(edgesTex, rt, texcoord, vec2(-1.0, 1.0), end);
        d.x += float(end.y > 0.9);
    } else {
        d.xz = vec2(0.0);
    }
    d.yw = smaaSearchDiag1(edgesTex, rt, texcoord, vec2(1.0, -1.0), end);

    if (d.x + d.y > 2.0) { // d.x + d.y + 1 > 3
        vec4 coords = mad(vec4(-d.x + 0.25, d.x, d.y, -d.y - 0.25), SMAA_RT_METRICS.xyxy, texcoord.xyxy);
        vec4 c;
        c.xy = SMAASampleLevelZeroOffset(edgesTex, coords.xy, ivec2(-1, 0)).rg;
        c.zw = SMAASampleLevelZeroOffset(edgesTex, coords.zw, ivec2( 1, 0)).rg;
        c.yxwz = smaaDecodeDiagBilinearAccess(c.xyzw);

        vec2 cc = mad(vec2(2.0), c.xz, c.yw);

        smaaMovc(bvec2(step(0.9, d.zw)), cc, vec2(0.0));

        weights += smaaAreaDiag(areaTex, d.xy, cc, subsampleIndices.z);
    }

    d.xz = smaaSearchDiag2(edgesTex, rt, texcoord, vec2(-1.0, -1.0), end);
    if (SMAASampleLevelZeroOffset(edgesTex, texcoord, ivec2(1, 0)).r > 0.0) {
        d.yw = smaaSearchDiag2(edgesTex, rt, texcoord, vec2(1.0, 1.0), end);
        d.y += float(end.y > 0.9);
    } else {
        d.yw = vec2(0.0);
    }

    if (d.x + d.y > 2.0) { // d.x + d.y + 1 > 3
        vec4 coords = mad(vec4(-d.x, -d.x, d.y, d.y), SMAA_RT_METRICS.xyxy, texcoord.xyxy);
        vec4 c;
        c.x  = SMAASampleLevelZeroOffset(edgesTex, coords.xy, ivec2(-1,  0)).g;
        c.y  = SMAASampleLevelZeroOffset(edgesTex, coords.xy, ivec2( 0, -1)).r;
        c.zw = SMAASampleLevelZeroOffset(edgesTex, coords.zw, ivec2( 1,  0)).gr;
        vec2 cc = mad(vec2(2.0), c.xz, c.yw);

        smaaMovc(bvec2(step(0.9, d.zw)), cc, vec2(0.0));

        weights += smaaAreaDiag(areaTex, d.xy, cc, subsampleIndices.w).gr;
    }

    return weights;
}

float smaaSearchLength(sampler2D searchTex, vec2 e, float offset) {
    vec2 scale = SMAA_SEARCHTEX_SIZE * vec2(0.5, -1.0);
    vec2 bias = SMAA_SEARCHTEX_SIZE * vec2(offset, 1.0);

    scale += vec2(-1.0, 1.0);
    bias  += vec2(0.5, -0.5);

    scale *= 1.0 / SMAA_SEARCHTEX_PACKED_SIZE;
    bias *= 1.0 / SMAA_SEARCHTEX_PACKED_SIZE;

    return SMAA_SEARCHTEX_SELECT(SMAASampleLevelZero(searchTex, mad(scale, e, bias)));
}

float smaaSearchXLeft(sampler2D edgesTex, sampler2D searchTex, vec4 rt, vec2 texcoord, float end) {
    vec2 e = vec2(0.0, 1.0);
    while (texcoord.x > end &&
           e.g > 0.8281 && // Is there some edge not activated?
           e.r == 0.0) {   // Or is there a crossing edge that breaks the line?
        e = SMAASampleLevelZero(edgesTex, texcoord).rg;
        texcoord = mad(-vec2(2.0, 0.0), SMAA_RT_METRICS.xy, texcoord);
    }
    float offset = mad(-(255.0 / 127.0), smaaSearchLength(searchTex, e, 0.0), 3.25);
    return mad(SMAA_RT_METRICS.x, offset, texcoord.x);
}

float smaaSearchXRight(sampler2D edgesTex, sampler2D searchTex, vec4 rt, vec2 texcoord, float end) {
    vec2 e = vec2(0.0, 1.0);
    while (texcoord.x < end &&
           e.g > 0.8281 &&
           e.r == 0.0) {
        e = SMAASampleLevelZero(edgesTex, texcoord).rg;
        texcoord = mad(vec2(2.0, 0.0), SMAA_RT_METRICS.xy, texcoord);
    }
    float offset = mad(-(255.0 / 127.0), smaaSearchLength(searchTex, e, 0.5), 3.25);
    return mad(-SMAA_RT_METRICS.x, offset, texcoord.x);
}

float smaaSearchYUp(sampler2D edgesTex, sampler2D searchTex, vec4 rt, vec2 texcoord, float end) {
    vec2 e = vec2(1.0, 0.0);
    while (texcoord.y > end &&
           e.r > 0.8281 &&
           e.g == 0.0) {
        e = SMAASampleLevelZero(edgesTex, texcoord).rg;
        texcoord = mad(-vec2(0.0, 2.0), SMAA_RT_METRICS.xy, texcoord);
    }
    float offset = mad(-(255.0 / 127.0), smaaSearchLength(searchTex, e.gr, 0.0), 3.25);
    return mad(SMAA_RT_METRICS.y, offset, texcoord.y);
}

float smaaSearchYDown(sampler2D edgesTex, sampler2D searchTex, vec4 rt, vec2 texcoord, float end) {
    vec2 e = vec2(1.0, 0.0);
    while (texcoord.y < end &&
           e.r > 0.8281 &&
           e.g == 0.0) {
        e = SMAASampleLevelZero(edgesTex, texcoord).rg;
        texcoord = mad(vec2(0.0, 2.0), SMAA_RT_METRICS.xy, texcoord);
    }
    float offset = mad(-(255.0 / 127.0), smaaSearchLength(searchTex, e.gr, 0.5), 3.25);
    return mad(-SMAA_RT_METRICS.y, offset, texcoord.y);
}

vec2 smaaArea(sampler2D areaTex, vec2 dist, float e1, float e2, float offset) {
    vec2 texcoord = mad(vec2(SMAA_AREATEX_MAX_DISTANCE), round(4.0 * vec2(e1, e2)), dist);
    texcoord = mad(SMAA_AREATEX_PIXEL_SIZE, texcoord, 0.5 * SMAA_AREATEX_PIXEL_SIZE);
    texcoord.y = mad(SMAA_AREATEX_SUBTEX_SIZE, offset, texcoord.y);
    return SMAA_AREATEX_SELECT(SMAASampleLevelZero(areaTex, texcoord));
}

vec2 smaaDetectHorizontalCornerPattern(sampler2D edgesTex, vec2 weights, vec4 texcoord, vec2 d) {
#if !defined(SMAA_DISABLE_CORNER_DETECTION)
    vec2 leftRight = step(d.xy, d.yx);
    vec2 rounding = (1.0 - SMAA_CORNER_ROUNDING_NORM) * leftRight;

    rounding /= leftRight.x + leftRight.y; // Reduce blending for pixels in the center of a line.

    vec2 factor = vec2(1.0);
    factor.x -= rounding.x * SMAASampleLevelZeroOffset(edgesTex, texcoord.xy, ivec2(0,  1)).r;
    factor.x -= rounding.y * SMAASampleLevelZeroOffset(edgesTex, texcoord.zw, ivec2(1,  1)).r;
    factor.y -= rounding.x * SMAASampleLevelZeroOffset(edgesTex, texcoord.xy, ivec2(0, -2)).r;
    factor.y -= rounding.y * SMAASampleLevelZeroOffset(edgesTex, texcoord.zw, ivec2(1, -2)).r;

    weights *= saturate(factor);
#endif
    return weights;
}

vec2 smaaDetectVerticalCornerPattern(sampler2D edgesTex, vec2 weights, vec4 texcoord, vec2 d) {
#if !defined(SMAA_DISABLE_CORNER_DETECTION)
    vec2 leftRight = step(d.xy, d.yx);
    vec2 rounding = (1.0 - SMAA_CORNER_ROUNDING_NORM) * leftRight;

    rounding /= leftRight.x + leftRight.y;

    vec2 factor = vec2(1.0);
    factor.x -= rounding.x * SMAASampleLevelZeroOffset(edgesTex, texcoord.xy, ivec2( 1, 0)).g;
    factor.x -= rounding.y * SMAASampleLevelZeroOffset(edgesTex, texcoord.zw, ivec2( 1, 1)).g;
    factor.y -= rounding.x * SMAASampleLevelZeroOffset(edgesTex, texcoord.xy, ivec2(-2, 0)).g;
    factor.y -= rounding.y * SMAASampleLevelZeroOffset(edgesTex, texcoord.zw, ivec2(-2, 1)).g;

    weights *= saturate(factor);
#endif
    return weights;
}

vec2 smaaEdgeDetection(sampler2D colorTex, vec2 texcoord, vec4 rt) {
    vec2 threshold = vec2(SMAA_THRESHOLD);

    vec4 off0 = mad(SMAA_RT_METRICS.xyxy, vec4(-1.0, 0.0, 0.0, -1.0), texcoord.xyxy);
    vec4 off1 = mad(SMAA_RT_METRICS.xyxy, vec4( 1.0, 0.0, 0.0,  1.0), texcoord.xyxy);
    vec4 off2 = mad(SMAA_RT_METRICS.xyxy, vec4(-2.0, 0.0, 0.0, -2.0), texcoord.xyxy);

    vec3 weights = vec3(0.2126, 0.7152, 0.0722);
    float L     = dot(pow(max(SMAASampleLevelZero(colorTex, texcoord).rgb, vec3(0.0)), vec3(1.0 / 2.2)), weights);

    float Lleft = dot(pow(max(SMAASampleLevelZero(colorTex, off0.xy).rgb, vec3(0.0)), vec3(1.0 / 2.2)), weights);
    float Ltop  = dot(pow(max(SMAASampleLevelZero(colorTex, off0.zw).rgb, vec3(0.0)), vec3(1.0 / 2.2)), weights);

    vec4 delta;
    delta.xy = abs(L - vec2(Lleft, Ltop));
    vec2 edges = step(threshold, delta.xy);

    if (dot(edges, vec2(1.0)) == 0.0) return vec2(0.0);

    float Lright  = dot(pow(max(SMAASampleLevelZero(colorTex, off1.xy).rgb, vec3(0.0)), vec3(1.0 / 2.2)), weights);
    float Lbottom = dot(pow(max(SMAASampleLevelZero(colorTex, off1.zw).rgb, vec3(0.0)), vec3(1.0 / 2.2)), weights);
    delta.zw = abs(L - vec2(Lright, Lbottom));

    vec2 maxDelta = max(delta.xy, delta.zw);

    float Lleftleft = dot(pow(max(SMAASampleLevelZero(colorTex, off2.xy).rgb, vec3(0.0)), vec3(1.0 / 2.2)), weights);
    float Ltoptop   = dot(pow(max(SMAASampleLevelZero(colorTex, off2.zw).rgb, vec3(0.0)), vec3(1.0 / 2.2)), weights);
    delta.zw = abs(vec2(Lleft, Ltop) - vec2(Lleftleft, Ltoptop));

    maxDelta = max(maxDelta.xy, delta.zw);
    float finalDelta = max(maxDelta.x, maxDelta.y);

    edges *= step(finalDelta, SMAA_LOCAL_CONTRAST_ADAPTATION_FACTOR * delta.xy);

    return edges;
}

vec4 smaaBlendingWeights(sampler2D edgesTex, sampler2D areaTex, sampler2D searchTex, vec2 texcoord, vec4 rt) {
    vec4 weights = vec4(0.0);

    vec2 pixcoord = texcoord * SMAA_RT_METRICS.zw;
    vec4 off0 = mad(SMAA_RT_METRICS.xyxy, vec4(-0.25, -0.125,  1.25, -0.125), texcoord.xyxy);
    vec4 off1 = mad(SMAA_RT_METRICS.xyxy, vec4(-0.125, -0.25, -0.125,  1.25), texcoord.xyxy);
    vec4 off2 = mad(SMAA_RT_METRICS.xxyy,
                    vec4(-2.0, 2.0, -2.0, 2.0) * float(SMAA_MAX_SEARCH_STEPS),
                    vec4(off0.x, off0.z, off1.y, off1.w));

    vec4 subsampleIndices = vec4(0.0);

    vec2 e = SMAASample(edgesTex, texcoord).rg;

    if (e.g > 0.0) { // Edge at north
#if !defined(SMAA_DISABLE_DIAG_DETECTION)
        weights.rg = smaaCalculateDiagWeights(edgesTex, areaTex, rt, texcoord, e, subsampleIndices);

        if (weights.r == -weights.g) { // weights.r + weights.g == 0.0
#endif

        vec2 d;

        vec3 coords;
        coords.x = smaaSearchXLeft(edgesTex, searchTex, rt, off0.xy, off2.x);
        coords.y = off1.y; // off1.y = texcoord.y - 0.25 * SMAA_RT_METRICS.y (@CROSSING_OFFSET)
        d.x = coords.x;

        float e1 = SMAASampleLevelZero(edgesTex, coords.xy).r;

        coords.z = smaaSearchXRight(edgesTex, searchTex, rt, off0.zw, off2.y);
        d.y = coords.z;

        d = abs(round(mad(SMAA_RT_METRICS.zz, d, -pixcoord.xx)));

        vec2 sqrt_d = sqrt(d);

        float e2 = SMAASampleLevelZeroOffset(edgesTex, coords.zy, ivec2(1, 0)).r;

        weights.rg = smaaArea(areaTex, sqrt_d, e1, e2, subsampleIndices.y);

        vec2 hCoords = vec2(coords.x, texcoord.y);
        weights.rg = smaaDetectHorizontalCornerPattern(edgesTex, weights.rg, vec4(hCoords.x, hCoords.y, coords.z, hCoords.y), d);

#if !defined(SMAA_DISABLE_DIAG_DETECTION)
        } else {
            e.r = 0.0; // Skip vertical processing.
        }
#endif
    }

    if (e.r > 0.0) { // Edge at west
        vec2 d;

        vec3 coords;
        coords.y = smaaSearchYUp(edgesTex, searchTex, rt, off1.xy, off2.z);
        coords.x = off0.x; // off1.x = texcoord.x - 0.25 * SMAA_RT_METRICS.x
        d.x = coords.y;

        float e1 = SMAASampleLevelZero(edgesTex, coords.xy).g;

        coords.z = smaaSearchYDown(edgesTex, searchTex, rt, off1.zw, off2.w);
        d.y = coords.z;

        d = abs(round(mad(SMAA_RT_METRICS.ww, d, -pixcoord.yy)));

        vec2 sqrt_d = sqrt(d);

        float e2 = SMAASampleLevelZeroOffset(edgesTex, coords.xz, ivec2(0, 1)).g;

        weights.ba = smaaArea(areaTex, sqrt_d, e1, e2, subsampleIndices.x);

        vec2 vCoords = vec2(texcoord.x, coords.y);
        weights.ba = smaaDetectVerticalCornerPattern(edgesTex, weights.ba, vec4(vCoords.x, vCoords.y, vCoords.x, coords.z), d);
    }

    return weights;
}

vec3 smaaNeighborhoodBlending(sampler2D colorTex, sampler2D blendTex, vec2 texcoord, vec4 rt) {
    vec4 offset = mad(SMAA_RT_METRICS.xyxy, vec4(1.0, 0.0, 0.0, 1.0), texcoord.xyxy);

    vec4 a;
    a.x = SMAASample(blendTex, offset.xy).a;  // Right
    a.y = SMAASample(blendTex, offset.zw).g;  // Top
    a.wz = SMAASample(blendTex, texcoord).xz; // Bottom / Left

    if (dot(a, vec4(1.0)) < 1e-5) {
        return SMAASampleLevelZero(colorTex, texcoord).rgb;
    }

    bool h = max(a.x, a.z) > max(a.y, a.w); // max(horizontal) > max(vertical)

    vec4 blendingOffset = vec4(0.0, a.y, 0.0, a.w);
    vec2 blendingWeight = a.yw;
    smaaMovc(bvec4(h), blendingOffset, vec4(a.x, 0.0, a.z, 0.0));
    smaaMovc(bvec2(h), blendingWeight, a.xz);
    blendingWeight /= dot(blendingWeight, vec2(1.0));

    vec4 blendingCoord = mad(blendingOffset, vec4(SMAA_RT_METRICS.xy, -SMAA_RT_METRICS.xy), texcoord.xyxy);

    vec3 color = blendingWeight.x * SMAASampleLevelZero(colorTex, blendingCoord.xy).rgb;
    color += blendingWeight.y * SMAASampleLevelZero(colorTex, blendingCoord.zw).rgb;

    return color;
}
