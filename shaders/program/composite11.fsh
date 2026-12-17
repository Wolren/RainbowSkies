
#include "/lib/common.glsl"

/* RENDERTARGETS: 0,11 */
const bool colortex11Clear = false;


uniform sampler2D colortex0;
// Value 3.0 marks the hand.
uniform sampler2D colortex5;
uniform sampler2D colortex11;
uniform sampler2D depthtex0;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferPreviousProjection;
uniform mat4 gbufferPreviousModelView;
uniform vec3 cameraPosition;
uniform vec3 previousCameraPosition;
uniform int frameCounter;
uniform float viewWidth;
uniform float viewHeight;

in vec2 texcoord;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif
#if MC_VERSION < 11802
#define historyOut gl_FragData[1]
#else
layout (location = 1) out vec4 historyOut;
#endif

vec3 screenToView(vec2 uv, float depth) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    return v.xyz / v.w;
}

void main() {
    vec3 current = texture(colortex0, texcoord).rgb;
    vec3 result = current;
    float distOut = 1.0;
    bool isHand = false;

#ifdef TAA
    vec2 px = vec2(1.0 / viewWidth, 1.0 / viewHeight);

    float depth = texture(depthtex0, texcoord).r;
    float viewDist = (depth >= 0.9999) ? 1e9 : length(screenToView(texcoord, depth));
    distOut = min(viewDist, 4096.0);
    vec3 worldPos = (gbufferModelViewInverse * vec4(screenToView(texcoord, depth), 1.0)).xyz + cameraPosition;
    vec4 prevClip = gbufferPreviousProjection * (gbufferPreviousModelView * vec4(worldPos - previousCameraPosition, 1.0));
    vec2 prevUv = prevClip.xy / prevClip.w * 0.5 + 0.5;
    bool behindCamera = prevClip.w <= 0.0;

    float matID = texture(colortex5, texcoord).a;
    isHand = (matID > 2.5 && matID < 3.5);
    if (isHand) {
        prevUv = texcoord;
    }

    vec2 prevUvClamped = clamp(prevUv, vec2(0.0), vec2(1.0));
    float prevDepth = texture(depthtex0, prevUvClamped).r;
    float prevDist = (prevDepth >= 0.9999) ? 1e9 : length(screenToView(prevUvClamped, prevDepth));
    bool disoccluded = behindCamera || abs(prevDist - viewDist) > max(0.35, viewDist * 0.03);

    vec4 historyTex = texture(colortex11, prevUvClamped);
    float histDist = abs(historyTex.a);
    bool histHand = historyTex.a < 0.0;
    bool historyStale = abs(histDist - distOut) > max(0.35, distOut * 0.03);

    vec3 curG = pow(max(current, vec3(0.0)), vec3(1.0 / 2.2));
    vec3 m1 = curG;
    vec3 m2 = curG * curG;
    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            if (x == 0 && y == 0) continue;
            vec3 c = pow(max(texture(colortex0, texcoord + vec2(float(x), float(y)) * px).rgb, vec3(0.0)), vec3(1.0 / 2.2));
            m1 += c;
            m2 += c * c;
        }
    }
    m1 /= 9.0;
    m2 /= 9.0;
    vec3 sigma = sqrt(max(m2 - m1 * m1, vec3(0.0)));
    vec3 spread = max(1.25 * sigma, vec3(TAA_CLAMP_FLOOR) + TAA_CLAMP_RELATIVE * m1);
    vec3 lo = m1 - spread;
    vec3 hi = m1 + spread;

    vec3 historyRaw = pow(max(historyTex.rgb, vec3(0.0)), vec3(1.0 / 2.2));
    vec3 history = clamp(historyRaw, lo, hi);

    float blend = TAA_BLEND;
    if (isHand && !histHand) blend = 1.0;
    if (isHand && max(abs(historyRaw.r - curG.r), max(abs(historyRaw.g - curG.g), abs(historyRaw.b - curG.b))) > 0.20) blend = 1.0;
    if (prevUv.x < 0.0 || prevUv.x > 1.0 || prevUv.y < 0.0 || prevUv.y > 1.0) blend = 1.0;
    if (disoccluded) blend = 1.0;
    if (historyStale) blend = 1.0;
    if (max(historyRaw.r, max(historyRaw.g, historyRaw.b)) < 0.002 && max(curG.r, max(curG.g, curG.b)) > 0.01) blend = 1.0;
    if (frameCounter < 3) blend = 1.0;

    result = pow(mix(history, curG, blend), vec3(2.2));
#endif

    color = vec4(result, 1.0);
    historyOut = vec4(result, isHand ? -distOut : distOut);
}
