
#include "/lib/common.glsl"
#include "/lib/cloud_pass.glsl"
#include "/lib/smaa.glsl"

/* RENDERTARGETS: 0 */

#if DIM_NETHER
    #define TONE_MAPPER_EFF NETHER_TONE_MAPPER
#else
    #define TONE_MAPPER_EFF TONE_MAPPER
#endif

uniform sampler2D colortex0;
uniform sampler2D colortex2;
uniform sampler2D colortex3;
uniform sampler2D colortex4;
uniform sampler2D colortex5;
uniform sampler2D colortex6;
uniform sampler2D colortex7;
uniform sampler2D colortex8;
uniform sampler2D colortex14;
uniform sampler2D depthtex0;
#ifdef DISTANT_HORIZONS
uniform sampler2D dhDepthTex0;
#endif

uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform float viewWidth;
uniform float viewHeight;
uniform float rainStrength;
uniform int isEyeInWater;
#ifndef PPT_NONE
#define PPT_NONE 0
#define PPT_RAIN 1
#define PPT_SNOW 2
#endif
uniform int biome_precipitation;
uniform float temperature;
uniform float blindness;
uniform float nightVision;
uniform float darknessFactor;
uniform float darknessLightFactor;

in vec2 texcoord;

#ifdef FXAA
float fxaaLuma(vec3 c) {
    return dot(min(c, vec3(2.0)), vec3(0.299, 0.587, 0.114));
}

vec3 fxaaSample(vec2 uv) {
    float handID = texture(colortex5, uv).a;
    if (handID > 2.5 && handID < 3.5) return texture(colortex0, uv).rgb;
    vec2 px = vec2(1.0 / viewWidth, 1.0 / viewHeight);
    float lNW = fxaaLuma(texture(colortex0, uv + px * vec2(-1.0, -1.0)).rgb);
    float lNE = fxaaLuma(texture(colortex0, uv + px * vec2( 1.0, -1.0)).rgb);
    float lSW = fxaaLuma(texture(colortex0, uv + px * vec2(-1.0,  1.0)).rgb);
    float lSE = fxaaLuma(texture(colortex0, uv + px * vec2( 1.0,  1.0)).rgb);
    vec3 rgbM = texture(colortex0, uv).rgb;
    float lM = fxaaLuma(rgbM);

    float lMin = min(lM, min(min(lNW, lNE), min(lSW, lSE)));
    float lMax = max(lM, max(max(lNW, lNE), max(lSW, lSE)));
    if (lMax - lMin < 0.02 * max(lMax, 0.05)) return rgbM;

    vec2 dir = vec2(-((lNW + lNE) - (lSW + lSE)), ((lNW + lSW) - (lNE + lSE)));
    float dirReduce = max((lNW + lNE + lSW + lSE) * 0.03125, 0.0078125);
    float rcpDirMin = 1.0 / (min(abs(dir.x), abs(dir.y)) + dirReduce);
    dir = clamp(dir * rcpDirMin, vec2(-8.0), vec2(8.0)) * px;

    vec3 rgbA = 0.5 * (
        texture(colortex0, uv + dir * (1.0 / 3.0 - 0.5)).rgb +
        texture(colortex0, uv + dir * (2.0 / 3.0 - 0.5)).rgb);
    vec3 rgbB = rgbA * 0.5 + 0.25 * (
        texture(colortex0, uv + dir * -0.5).rgb +
        texture(colortex0, uv + dir * 0.5).rgb);
    float lB = fxaaLuma(rgbB);
    return (lB < lMin || lB > lMax) ? rgbA : rgbB;
}
#endif

vec3 aaSample(vec2 uv) {
#ifdef TAA
	return texture(colortex0, uv).rgb;
#else
#ifdef SMAA
	return smaaNeighborhoodBlending(colortex0, colortex14, uv, vec4(1.0 / viewWidth, 1.0 / viewHeight, viewWidth, viewHeight));
#elif defined(FXAA)
	return fxaaSample(uv);
#else
	return texture(colortex0, uv).rgb;
#endif
#endif
}

vec3 screenToView(vec2 uv, float depth) {
	vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
	vec4 v = gbufferProjectionInverse * ndc;
	return v.xyz / v.w;
}

#ifdef FLARE
vec3 lensFlare(vec3 col, vec2 uv, int pal, float sunY, float twilight) {
	vec4 sp = gbufferProjection * vec4(sunPosition, 1.0);
	vec2 sunUV = sp.xy / sp.w * 0.5 + 0.5;

	if (sunUV.x < 0.0 || sunUV.x > 1.0 || sunUV.y < 0.0 || sunUV.y > 1.0) return col;
	if (sunPosition.z > -0.3) return col;

	float occl = texture(depthtex0, sunUV).r;
	float occ = (occl >= 0.9999) ? 1.0 : 0.25;

	vec2 d = sunUV - uv;
	float dist2 = dot(d, d);
	vec2 cdir = normalize(vec2(0.5) - sunUV + vec2(1e-6));
	float along = dot(d, cdir);
	float perp2 = max(dist2 - along * along, 0.0);

	float streak = exp(-perp2 * 80.0) * exp(-max(along, 0.0) * 6.0);

	vec3 ghostCol = vec3(0.0);
	for (int i = 1; i <= 3; i++) {
		vec2 gp = sunUV + (vec2(0.5) - sunUV) * (float(i) * 0.35);
		float g = exp(-dot(gp - uv, gp - uv) * 900.0);
		ghostCol += flagColor(pal, i * 2 - 1) * g;
	}

	float day = smoothstep(-0.05, 0.15, sunY);
	float power = (day * 0.30 + twilight * 0.55) * occ;

	col += (streak * vec3(1.0, 0.85, 0.65) * 0.35 + ghostCol * 0.22) * power * FLARE_STRENGTH;
	return col;
}
#endif

#if MC_VERSION < 11802
#define color gl_FragData[0]
#else
layout (location = 0) out vec4 color;
#endif

void main() {
	vec2 uv = texcoord;

	float sunY = sunElevation(gbufferModelViewInverse, sunPosition);
	int pal = activeFlagPalette(sunY);

	vec3 col;
	{
		float d = DISPERSION;
		if (d == 0.0) {
			col = aaSample(uv);
		} else {
			vec2 off = (uv - vec2(0.5)) * d * 4.0;
			col.r = aaSample(uv + off).r;
			col.g = aaSample(uv + off * 0.5).g;
			col.b = aaSample(uv - off * 0.5).b;
		}
	}

#ifdef FIREFLIES
#if DIM_OVERWORLD
	float ffNightAmt = 1.0 - smoothstep(-0.02, 0.12, sunY);
	if (isEyeInWater == 0 && ffNightAmt > 0.02) {
#endif
	vec2 eptex = vec2(1.0 / (viewWidth * POST_SCALE), 1.0 / (viewHeight * POST_SCALE));
	vec3 part = texture(colortex3, uv).rgb;
	part += texture(colortex3, uv + vec2(eptex.x, 0.0)).rgb;
	part += texture(colortex3, uv - vec2(eptex.x, 0.0)).rgb;
	part += texture(colortex3, uv + vec2(0.0, eptex.y)).rgb;
	part += texture(colortex3, uv - vec2(0.0, eptex.y)).rgb;
	col += part * 0.2 * FIREFLIES_STRENGTH;
#if DIM_OVERWORLD
	}
#endif
#endif

	vec4 normDataF = texture(colortex5, uv);
	bool handPx = normDataF.a > 2.5 && normDataF.a < 3.5;
	vec4 vol = texture(colortex6, uv);
	#ifdef DISTANT_HORIZONS
float volSky = (texture(depthtex0, uv).r >= 0.9999 && texture(dhDepthTex0, uv).r >= 1.0) ? 1.0 : clamp(texture(colortex2, uv).a, 0.0, 1.0);
#else
float volSky = (texture(depthtex0, uv).r >= 0.9999) ? 1.0 : clamp(texture(colortex2, uv).a, 0.0, 1.0);
#endif
	if (abs(normDataF.a - 5.0) < 0.5) {
		vec2 pxW = vec2(1.0 / viewWidth, 1.0 / viewHeight);
		float shoreSky = 1.0;
		for (int ringW = 0; ringW < 4; ringW++) {
			float distW = 2.0 * exp2(float(ringW));
			bool foundW = false;
			for (int dxW = -1; dxW <= 1 && !foundW; dxW++) {
				for (int dyW = -1; dyW <= 1; dyW++) {
					if (dxW == 0 && dyW == 0) continue;
					vec2 tapW = uv + vec2(float(dxW), float(dyW)) * distW * pxW;
					if (tapW.x < 0.0 || tapW.x > 1.0 || tapW.y < 0.0 || tapW.y > 1.0) continue;
					vec4 tapN = texture(colortex5, tapW);
					if (abs(tapN.a - 5.0) >= 0.5 && dot(tapN.xyz, tapN.xyz) > 0.5) {
						shoreSky = texture(colortex2, tapW).a;
						foundW = true;
						break;
					}
				}
			}
			if (foundW) break;
		}
		volSky = shoreSky;
	}
	float volMix = handPx ? 0.0 : smoothstep(0.03, 0.16, volSky);
	col = mix(col, col * vol.a + vol.rgb, volMix);

float cloudTrans = 1.0;

#if RS_VOLUMETRIC_CLOUDS == 1
	if (isEyeInWater == 0 && !handPx) {
		float cDepth = texture(depthtex0, uv).r;
		bool skyPixel = cDepth >= 0.9999;
		vec4 acc = texture(colortex7, uv);
		float wsum = 1.0;
		if (!skyPixel) {
			float cDist = length(screenToView(uv, cDepth));
			vec2 px7 = vec2(1.0 / (viewWidth * POST_SCALE), 1.0 / (viewHeight * POST_SCALE));
			for (int i = 0; i < 4; i++) {
				vec2 off = vec2((i & 1) == 0 ? -0.75 : 0.75, (i & 2) == 0 ? -0.75 : 0.75) * px7;
				vec2 tuv = clamp(uv + off, vec2(0.001), vec2(0.999));
				float td = texture(depthtex0, tuv).r;
				float tDist = (td >= 0.9999) ? 1e9 : length(screenToView(tuv, td));
				float w = exp(-abs(tDist - cDist) / max(cDist * 0.06, 0.5));
				acc += w * texture(colortex7, tuv);
				wsum += w;
			}
			acc /= wsum;
		}
		cloudTrans = clamp(acc.a, 0.0, 1.0);
		col = acc.rgb + acc.a * col;
	}
#endif

	float day = smoothstep(-0.08, 0.15, sunY);
	float night = 1.0 - day;
	float twilight = pow(clamp(1.0 - abs(sunY * 3.5), 0.0, 1.0), 1.8);
	float gradeDay = day;
	float gradeNight = night;
	float gradeTwilight = twilight;
	#if DIM_OVERWORLD == 0
	gradeDay = 0.5;
	gradeNight = 0.5;
	gradeTwilight = 0.0;
	#endif

	float nightAmt = 1.0 - smoothstep(-0.02, 0.15, sunY);
#if DIM_SKY_FLAG
	nightAmt *= smoothstep(0.08, 0.5, texture(colortex4, vec2(1.0 / viewWidth, 1.0 / viewHeight)).a);
#else
	nightAmt = 0.0;
#endif

	float expoScale = 1.0;
#ifdef AUTO_EXPOSURE
	float adaptedExposure = texture(colortex4, vec2(1.0 / viewWidth, 1.0 / viewHeight)).r;
	float nd = clamp(NIGHT_DARKNESS, 0.0, 3.0);
	float expoFloor = 0.2 + (0.55 * min(nd, 1.0) + 0.22 * max(nd - 1.0, 0.0)) * nightAmt;
	float expoKey = clamp(adaptedExposure, expoFloor, 10.0);
	expoScale = 0.457 / (expoKey + 0.0568 + 0.02 * expoKey * expoKey / (1.0 + expoKey));
	col *= expoScale;
#else
	col *= 1.0 + gradeNight * 0.35 + gradeTwilight * 0.12;
	col *= mix(1.0, 0.56, min(NIGHT_DARKNESS, 1.0) * nightAmt);
	col *= mix(1.0, 0.80, max(NIGHT_DARKNESS - 1.0, 0.0) * 0.5 * nightAmt);
#endif

	col *= EXPOSURE;

	float gradeDepth = texture(depthtex0, uv).r;
	vec3 gradeView = screenToView(uv, gradeDepth);
	float gradeT;
	if (gradeDepth >= 0.9999) {
		vec3 gradeDir = normalize((gbufferModelViewInverse * vec4(normalize(gradeView), 0.0)).xyz);
		float az = (abs(gradeDir.x) + abs(gradeDir.z) > 1e-4) ? atan(gradeDir.z, gradeDir.x) * 0.15915494 : 0.0;
		float azC = 0.5 + 0.5 * cos(az * 6.2831853);
		float azS = 0.5 + 0.5 * sin(az * 6.2831853);
		gradeT = min(azC * 0.60 + azS * 0.32 + gradeDir.y * 0.10, 0.9999);
	} else {
		vec3 gradeWorld = (gbufferModelViewInverse * vec4(gradeView, 1.0)).xyz + cameraPosition;
		gradeT = flagFieldAt(vec3(gradeWorld.x, 0.0, gradeWorld.z), 2.2);
	}
	vec3 nightPaletteHue = flagNightHue(pal, gradeT);

	float gradeLum = dot(col, vec3(0.2126, 0.7152, 0.0722));
	float litShare = smoothstep(0.003, 0.06, gradeLum);
	vec3 nightCool = vec3(0.86, 0.93, 1.06);
	nightCool /= max(lightmapLuminance(nightCool), 0.05);
	vec3 nightColor = mix(nightCool, nightPaletteHue, mix(0.65, 0.92, litShare));
	vec3 nightGrade = mix(vec3(0.90, 0.94, 1.06), nightColor, nightAmt * NIGHT_PALETTE * 0.80);
	vec3 grade = mix(nightGrade, vec3(1.02, 1.0, 0.97), gradeDay);
	grade = mix(grade, vec3(1.06, 0.94, 0.98), gradeTwilight * 0.5);
	col *= grade;

	float shadowLum = dot(col, vec3(0.2126, 0.7152, 0.0722));
	float shadowGate = 1.0 - smoothstep(0.0, 0.12, shadowLum);
	vec3 toeHue = mix(vec3(0.82, 0.90, 1.08), nightPaletteHue, 0.75);
	col *= mix(vec3(1.0), toeHue, shadowGate * nightAmt * NIGHT_PALETTE * 0.50);

#ifdef EMITTER_BLOOM
	col += texture(colortex8, uv).rgb * EMITTER_BLOOM_STRENGTH * 0.07; // composite8/9 sum 3 levels: 0.07 x 3 ~= 0.20. Raise EMITTER_BLOOM_STRENGTH.
#endif

#if RS_RAINBOW == 1
    bool rainHere = (biome_precipitation != PPT_NONE) && (temperature >= 0.15); // Rain only: precipitation present and temperature at least 0.15. Snow stays below 0.15.
    if (rainHere && rainStrength > 0.15 && sunY > -0.20 && sunY < 0.80) {
		float rainAmt = smoothstep(0.10, 0.45, rainStrength);
		vec3 vdir = normalize(screenToView(uv, 1.0));
		vec3 sunDirView = normalize(sunPosition);
		vec3 viewUp = normalize((gbufferModelView * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
		vec3 antAnchor = normalize(-sunDirView);
		float depth = texture(depthtex0, uv).r;
		float dist = length(screenToView(uv, depth));
		float farGate = mix(smoothstep(20.0, 90.0, dist), 1.0, step(0.9999, depth));
		float wdirY = (gbufferModelViewInverse * vec4(vdir, 0.0)).y;
		vec3 topProj = viewUp - antAnchor * dot(viewUp, antAnchor);
		float topLen = length(topProj);
		vec3 topDir = topLen > 0.001
			? topProj / topLen
			: normalize(cross(antAnchor, abs(antAnchor.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
		vec3 rp = vdir - antAnchor * dot(vdir, antAnchor);
		float rpLen = length(rp);
		vec3 ringPlane = rpLen > 0.001 ? rp / rpLen : topDir;
		float arcGate = farGate * step(0.0, wdirY) * step(0.0, dot(ringPlane, topDir));
		if (arcGate > 0.0) {
		float theta = degrees(acos(clamp(dot(vdir, antAnchor), -1.0, 1.0)));
#ifdef RAINBOW_AFTER_RAIN
		float dropScale = pow(RAINBOW_DROP / 0.5, 0.6666667);
		vec3 rb = rainbowColor(theta, rainAmt, pal, dropScale, RAINBOW_WIDTH);
		col += rb * arcGate * RAINBOW_STRENGTH;
#endif
#ifdef FOGBOW
		float mist = smoothstep(0.45, 0.90, wetness) * smoothstep(0.30, 0.80, rainStrength);
		float fbLowSun = 1.0 - smoothstep(0.15, 0.45, sunY);
		float fbD = (theta - 40.4) / 3.2;
		if (mist * fbLowSun > 0.004 && abs(fbD) < 1.0) {
			float fbBand = 1.0 - smoothstep(0.30, 1.0, abs(fbD));
			vec3 fbCol = vec3(1.0);
			fbCol = mix(fbCol, vec3(1.0, 0.86, 0.72), clamp(fbD, 0.0, 1.0) * 0.30);
			fbCol = mix(fbCol, vec3(0.80, 0.88, 1.0), clamp(-fbD, 0.0, 1.0) * 0.30);
			fbCol = mix(fbCol, flagGradient(pal, clamp(0.5 - 0.5 * fbD, 0.0, 1.0)), flagTintAmount(0.22));
			col += fbCol * (fbBand * 0.16 * mist * fbLowSun) * arcGate * FOGBOW_STRENGTH;
		}
#endif
		}
	}
#endif

#if RS_FLARE_SUN == 1
	col = lensFlare(col, uv, pal, sunY, twilight);
#endif

#ifdef VIGNETTE
	float d = length(uv - vec2(0.5));
	float vig = smoothstep(0.45, 0.95, d);
	col *= 1.0 - vig * 0.38 * VIGNETTE_STRENGTH;
	col = mix(col, col * vec3(0.70, 0.55, 0.85), vig * 0.12 * VIGNETTE_STRENGTH);
#endif

	float rcLum = dot(col, vec3(0.2126, 0.7152, 0.0722));
#if DIM_OVERWORLD
	float toeWide = max(HDR_BLACK_POINT, 1e-4) * 2.0 * mix(1.0, 1.45, nightAmt);
	col *= smoothstep(vec3(0.0), vec3(toeWide), col) * HDR_RANGE;
#endif


	// Kept in final.fsh for composite1's colortex0 exposure meter.
	{
		vec3 moonDirView = normalize(moonPosition);
		vec3 moonDirW = normalize((gbufferModelViewInverse * vec4(moonDirView, 0.0)).xyz);
		float moonUp = smoothstep(-0.10, 0.06, moonDirW.y);
		float moonPhaseTerm = clamp(0.2 + 0.8 * cos(0.125 * 6.2831853 * float(moonPhase)), 0.0, 1.0);
		vec3 moonTint = mix(vec3(1.0), mix(flagAccentVivid(pal), nightPaletteHue, 0.70), NIGHT_PALETTE);
		vec3 starTint = moonTint;

		float surfaceDepth = texture(depthtex0, uv).r;
		float geometry = step(surfaceDepth, 0.9999) * (handPx ? 0.0 : 1.0);
		float skyVis = clamp(texture(colortex2, uv).a, 0.0, 1.0);

		float moonAmt = nightAmt * moonUp * moonPhaseTerm * (1.0 - rainStrength * 0.5);
		float moonClear = 1.0;
#if RS_VOLUMETRIC_CLOUDS == 1
		{
			vec4 moonClip = gbufferProjection * vec4(moonDirView * 1000.0, 1.0);
			if (moonClip.w > 0.001) {
				vec2 moonUv = moonClip.xy / moonClip.w * 0.5 + 0.5;
				if (moonUv.x > 0.0 && moonUv.x < 1.0 && moonUv.y > 0.0 && moonUv.y < 1.0) {
					moonClear = smoothstep(0.15, 0.55, clamp(texture(colortex7, moonUv).a, 0.0, 1.0));
				}
			}
		}
#endif
		float moonFace = 0.0;
		float rim = 0.0;
		if (geometry > 0.5) {
			vec4 nrm = normDataF;
			vec3 nView = nrm.xyz;
			if (dot(nView, nView) > 0.5) {
				nView = normalize(nView);
				vec3 viewDirUnit = normalize(screenToView(uv, surfaceDepth));
				float ndl = clamp(dot(nView, moonDirView), 0.0, 1.0);
				moonFace = smoothstep(-0.35, 0.85, dot(nView, moonDirView));
				rim = pow(1.0 - abs(dot(viewDirUnit, nView)), 3.0) * smoothstep(0.05, 0.75, ndl);
			}
		}
		float moonGate = moonAmt * moonClear * skyVis;
		vec3 moonDirection = mix(vec3(1.0 - MOONLIGHT_STRENGTH * 0.35), vec3(1.0) + moonTint * (MOONLIGHT_STRENGTH * 0.25), moonFace);
		col *= mix(vec3(1.0), moonDirection, moonGate);
		col += moonTint * (MOONLIGHT_RIM * moonGate * rim);

		float darkGate = 1.0 - smoothstep(0.02, 0.20, rcLum);
		col += starTint * (STARLIGHT_AMBIENT * nightAmt * skyVis * cloudTrans * darkGate * geometry);
	}

#ifdef DITHERING
	col += (texture(noisetex, gl_FragCoord.xy / 64.0).r - 0.5) / 255.0;
#endif

#ifdef CAVE_TONEMAP
	#ifdef DISTANT_HORIZONS
float skyLight = (texture(depthtex0, uv).r >= 0.9999 && texture(dhDepthTex0, uv).r >= 1.0) ? 1.0 : clamp(texture(colortex2, uv).a, 0.0, 1.0);
#else
float skyLight = (texture(depthtex0, uv).r >= 0.9999) ? 1.0 : clamp(texture(colortex2, uv).a, 0.0, 1.0);
#endif
	vec2 cavePx = vec2(2.0 / viewWidth, 2.0 / viewHeight);
	float caveAvg = skyLight * 2.0;
	caveAvg += texture(colortex2, uv + vec2(cavePx.x, 0.0)).a;
	caveAvg += texture(colortex2, uv - vec2(cavePx.x, 0.0)).a;
	caveAvg += texture(colortex2, uv + vec2(0.0, cavePx.y)).a;
	caveAvg += texture(colortex2, uv - vec2(0.0, cavePx.y)).a;
	caveAvg /= 6.0;
	if (skyLight > 0.999) caveAvg = 1.0;
	float caveAmt = caveAmount(caveAvg);
#if DIM_OVERWORLD == 0
#if DIM_END == 0
	caveAmt = 0.0;
#endif
#endif
	vec3 surfaceCol = col;
	vec3 caveCol = col;
	#if TONE_MAPPER_EFF == 1
	surfaceCol *= 1.15;
	#endif
	if (CAVE_TONE_MAPPER == 1) caveCol *= 1.15;
	col = mix(applyToneMapper(surfaceCol, TONE_MAPPER_EFF),
	          applyToneMapper(caveCol, CAVE_TONE_MAPPER), caveAmt);
#else
	#if TONE_MAPPER_EFF == 1
	col *= 1.15; // gray 0.5 to 0.425 vs ACES 0.616
	col = agxtonemap(col);
	#elif TONE_MAPPER_EFF == 2
	col = embertonemap(col);
	#elif TONE_MAPPER_EFF == 3
	col = warptonemap(col);
	#else
	col = acestonemap(col);
	#endif
#endif
	col = pow(col, vec3(1.0 / 2.2));

#if DIM_STARS
#ifdef STARS
	{
		#ifdef STATUS_EFFECTS
						float starFade = (1.0 - smoothstep(-0.12, -0.02, sunY)) * (1.0 - nightVision);
#else
						float starFade = 1.0 - smoothstep(-0.12, -0.02, sunY); // Stars fade in once sunY drops below the horizon. Vanilla timing.
#endif
		if (starFade > 0.001) {
			float depth = texture(depthtex0, uv).r;
			#ifdef DISTANT_HORIZONS
			if (depth >= 0.9999 && texture(dhDepthTex0, uv).r >= 1.0) {
#else
			if (depth >= 0.9999) {
#endif
				float cloudMask = texture(colortex2, uv).g;
				if (cloudMask < 0.5) {
					vec3 vdir = normalize(screenToView(uv, 1.0));
					vec3 wdir = normalize((gbufferModelViewInverse * vec4(vdir, 0.0)).xyz);
					if (wdir.y > -0.02) {
	#ifdef VOLUMETRIC_CLOUDS
						float cloudGate = (cloudsDrawn() || RS_VOLUMETRIC_CLOUDS == 1) ? cloudOccult(wdir, cameraPosition.y) : 1.0;
	#else
						float cloudGate = 1.0;
	#endif
						if (cloudGate > 0.02) {
	#if defined(CELESTIAL_DISCS)
							vec3 cSunW = normalize((gbufferModelViewInverse * vec4(normalize(sunPosition), 0.0)).xyz);
							vec3 cMoonW = normalize((gbufferModelViewInverse * vec4(normalize(moonPosition), 0.0)).xyz);
							float celOcc = 1.0 - smoothstep(0.92, 1.30, acos(clamp(dot(wdir, cMoonW), -1.0, 1.0)) / MOON_ANG);
							celOcc = max(celOcc, 1.0 - smoothstep(0.92, 1.30, acos(clamp(dot(wdir, cSunW), -1.0, 1.0)) / SUN_ANG));
	#else
							float celOcc = 0.0;
	#endif
							vec3 starCol;
							float amt = starField(wdir, frameTimeCounter, pal, starCol);
							col += amt * starCol * STARS_STRENGTH * starFade * cloudGate * (1.0 - celOcc);
						}
					}
				}
			}
		}
	}
#endif
#endif

	col = mix(vec3(dot(col, vec3(0.2126, 0.7152, 0.0722))), col, SATURATION);

#ifdef FILM_GRAIN
	col += (texture(noisetex, gl_FragCoord.xy / 64.0 + vec2(0.37, 0.11)).g - 0.5) * 0.03 * FILM_GRAIN_STRENGTH;
#endif

	col *= 1.0 - blindness * 0.88;
#if defined(STATUS_EFFECTS)
	col *= 1.0 - darknessFactor * (0.45 + 0.45 * darknessLightFactor);
#endif

	color = vec4(col, 1.0);
}
