
#include "/lib/common.glsl"

/* RENDERTARGETS: 0 */

uniform sampler2D colortex0;
uniform sampler2D colortex2;
uniform sampler2D colortex5;
uniform sampler2D depthtex0;
uniform sampler2D depthtex1;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform float viewWidth;
uniform float viewHeight;
uniform int isEyeInWater;

in vec2 texcoord;

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

vec3 screenToView(vec2 uv, float depth) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 v = gbufferProjectionInverse * ndc;
    return v.xyz / v.w;
}

void main() {
    vec3 scene = texture(colortex0, texcoord).rgb;
#if RS_WATER_REFL == 1
#define WATER_MIRROR_WORLD 1
#endif

#if defined(WATER_MIRROR_WORLD)
    vec4 maskTex = texture(colortex2, texcoord);
    vec4 normData = texture(colortex5, texcoord);
    float reflAmt = clamp(maskTex.b, 0.0, 1.0);
    if (abs(normData.a - 5.0) < 0.5 && reflAmt > 0.001 && isEyeInWater == 0) {
        float surfDepth = texture(depthtex0, texcoord).r;
        float surfDist = (surfDepth < 0.9999) ? length(screenToView(texcoord, surfDepth)) : 0.0;

        if (surfDist > 0.01) {
            vec3 rayView = normalize(screenToView(texcoord, 1.0));
            vec3 nView = normalize(gbufferModelView[1].xyz);
            vec3 rView = reflect(rayView, nView);
            vec3 rWorld = normalize((gbufferModelViewInverse * vec4(rView, 0.0)).xyz);
            vec3 pos0 = rayView * surfDist;

            if (rWorld.y > 0.0005) {
                vec3 mirror = vec3(0.0);
                float amount = 0.0;

                float t = 0.0;
                float tPrev = 0.0;
                float stepLen = 0.5;
                float thick = 1.0;
                float prevDelta = 0.0;
                bool prevValid = false;
                bool hit = false;
                vec2 hitUv = texcoord;
                float hitDelta = 0.0;

                float pxScale = max(viewHeight / 720.0, 1.0);
                float stepCount = float(SSR_STEPS);
                float baseReach = stepCount * (2.0 * 1.6 + 0.30 * (stepCount - 1.0)) * 0.5;
                float wantedReach = viewHeight * 1.15 / pxScale;
                float reachScale = max(1.0, wantedReach / max(baseReach, 1.0));

                for (int i = 0; i < SSR_STEPS; i++) {
                    vec3 pA = pos0 + rView * t;
                    vec3 pB = pos0 + rView * (t + 0.01);
                    vec4 cA = gbufferProjection * vec4(pA, 1.0);
                    vec4 cB = gbufferProjection * vec4(pB, 1.0);
                    if (cA.w <= 0.001 || cB.w <= 0.001) break;

                    vec2 uvA = cA.xy / cA.w * 0.5 + 0.5;
                    vec2 uvB = cB.xy / cB.w * 0.5 + 0.5;
                    // Convert the 0.01-unit pB offset to pixels per unit.
                    float pxPerUnit = length((uvB - uvA) * vec2(viewWidth, viewHeight)) / 0.01;

                    float targetPx = (1.6 + float(i) * 0.30) * pxScale * reachScale;
                    stepLen = clamp(targetPx / max(pxPerUnit, 0.0001), 0.02, 32.0);
                    if (i < 6) stepLen = min(stepLen, 1.5);

                    tPrev = t;
                    t += stepLen;

                    vec3 p = pos0 + rView * t;
                    vec4 clip = gbufferProjection * vec4(p, 1.0);
                    if (clip.w <= 0.001) break;

                    vec2 suv = clip.xy / clip.w * 0.5 + 0.5;
                    if (suv.x < 0.0 || suv.x > 1.0 || suv.y < 0.0 || suv.y > 1.0) break;

                    float sd = texture(depthtex1, suv).r;
                    bool valid = sd < 0.9999;
                    float delta = valid ? screenToView(suv, sd).z - p.z : -1.0;
                    thick = max(0.5, stepLen * 1.5);

                    bool behind = valid && delta > 0.0;
                    bool crossed = behind && prevValid && prevDelta <= 0.0;

                    if (crossed || (behind && delta < thick)) {
                        float tA = tPrev;
                        float tB = t;
                        vec2 bestUv = suv;
                        float bestDelta = delta;
                        for (int k = 0; k < 3; k++) {
                            float tM = 0.5 * (tA + tB);
                            vec3 pM = pos0 + rView * tM;
                            vec4 cM = gbufferProjection * vec4(pM, 1.0);
                            if (cM.w <= 0.001) break;
                            vec2 uvM = cM.xy / cM.w * 0.5 + 0.5;
                            float sdM = texture(depthtex1, uvM).r;
                            if (sdM >= 0.9999) {
                                tB = tM;
                            } else {
                                float dM = screenToView(uvM, sdM).z - pM.z;
                                if (dM > 0.0) {
                                    tB = tM;
                                    bestUv = uvM;
                                    bestDelta = dM;
                                } else {
                                    tA = tM;
                                }
                            }
                        }
                        hitUv = bestUv;
                        hitDelta = bestDelta;
                        hit = true;
                        break;
                    }

                    prevDelta = delta;
                    prevValid = valid;
                }

                if (hit) {
                    float edge = smoothstep(0.0, 0.06, hitUv.x) * smoothstep(0.0, 0.06, 1.0 - hitUv.x)
                               * smoothstep(0.0, 0.06, hitUv.y) * smoothstep(0.0, 0.14, 1.0 - hitUv.y);
                    float conf = 1.0 - smoothstep(thick * 0.5, thick, hitDelta);
                    float w = edge * conf * SSR_STRENGTH;
                    if (w > 0.001) {
                        mirror = texture(colortex0, hitUv).rgb;
                        amount = w;
                    }
                }

                if (amount > 0.001) {
                    float w = 0.706 * reflAmt * amount * WATER_TERRAIN_STRENGTH;
                    scene = mix(scene, mirror, clamp(w, 0.0, 1.0));
                }
            }
        }
    }
#endif
    color = vec4(scene, 1.0);
}
