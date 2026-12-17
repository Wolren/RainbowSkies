
float shadowDistortFactor(vec2 clipXY) {
#ifdef SHADOW_LEGACY
    return 1.0;
#else
    // Floor guards division by zero at the map centre.
    return max((1.0 - SHADOW_DISTORTION) + length(clipXY) * SHADOW_DISTORTION, 0.15);
#endif
}

// Offsets use undistorted clip space: 1 unit = shadowDistance blocks.
vec3 shadowDistortClip(vec3 clipPos) {
    return vec3(clipPos.xy / shadowDistortFactor(clipPos.xy), clipPos.z);
}
