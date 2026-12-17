
#if RS_CUSTOM_IMAGES
// Image load/store needs GLSL 420.
layout(rgba32f) uniform image3D cloudPass;

void stampCloudPass() {
    imageStore(cloudPass, ivec3(0), vec4(frameTimeCounter));
}

bool cloudsDrawn() {
    return imageLoad(cloudPass, ivec3(0)).r == frameTimeCounter;
}
#else
void stampCloudPass() {
}

bool cloudsDrawn() {
    return false;
}
#endif
