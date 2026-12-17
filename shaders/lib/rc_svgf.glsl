
#ifdef RC_GI

// Separable 5-tap binomial filter: 1 4 6 4 1 over 16.
float rcAtrousKernel(int i) {
    if (i == 0 || i == 4) return 1.0 / 16.0;
    if (i == 1 || i == 3) return 4.0 / 16.0;
    return 6.0 / 16.0;
}

float rcViewDistance(mat4 projInv, vec2 uv, float depth) {
    vec4 v = projInv * vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    return length(v.xyz / v.w);
}

bool rcReprojectUv(mat4 prevProj, mat4 prevModelView, vec3 prevCamPos, vec3 worldAbs, out vec2 prevUv) {
    vec4 prevClip = prevProj * (prevModelView * vec4(worldAbs - prevCamPos, 1.0));
    if (prevClip.w <= 0.0) return false;
    prevUv = prevClip.xy / prevClip.w * 0.5 + 0.5;
    return prevUv.x >= 0.0 && prevUv.x <= 1.0 && prevUv.y >= 0.0 && prevUv.y <= 1.0;
}

float rcDepthWeight(float distCentre, float distTap) {
    return exp(-abs(distTap - distCentre) / max(distCentre * RC_GI_ATROUS_ZREL, 1e-4));
}

float rcNormalWeight(vec3 nCentre, vec3 nTap) {
    return pow(clamp(dot(nCentre, nTap), 0.0, 1.0), RC_GI_ATROUS_NPOW);
}

float rcLuminanceWeight(vec3 cCentre, vec3 cTap, float variance) {
    float lc = dot(cCentre, vec3(0.2126, 0.7152, 0.0722));
    float lt = dot(cTap, vec3(0.2126, 0.7152, 0.0722));
    return exp(-abs(lt - lc) / (RC_GI_ATROUS_LSIGMA * sqrt(max(variance, 0.0)) + RC_GI_ATROUS_LFLOOR));
}

#endif  // RC_GI
