
uniform vec3 cameraPosition;
uniform int frameCounter;
#if RS_CUSTOM_IMAGES
layout(rgba16f) uniform image3D rcVoxels;
layout(rgba16f) uniform image3D rcVoxelsRoll;
#endif

vec4 rcVoxelLoad(ivec3 vi) {
#if RS_CUSTOM_IMAGES
    return (frameCounter % 2 == 0) ? imageLoad(rcVoxels, vi) : imageLoad(rcVoxelsRoll, vi);
#else
    return vec4(0.0);
#endif
}

vec4 rcVoxelLoadOther(ivec3 vi) {
#if RS_CUSTOM_IMAGES
    return (frameCounter % 2 == 0) ? imageLoad(rcVoxelsRoll, vi) : imageLoad(rcVoxels, vi);
#else
    return vec4(0.0);
#endif
}

void rcVoxelStore(ivec3 vi, vec4 v) {
#if RS_CUSTOM_IMAGES
    if (frameCounter % 2 == 0) {
        imageStore(rcVoxels, vi, v);
    } else {
        imageStore(rcVoxelsRoll, vi, v);
    }
#endif
}

vec3 rcVoxelOriginRel() {
    return -fract(cameraPosition) - vec3(RC_VX_SIZE) * 0.5;
}

ivec3 rcVoxelOriginBlock(vec3 camPos) {
    return ivec3(floor(camPos)) - RC_VX_SIZE / 2;
}

ivec3 rcVoxelIndex(vec3 relPos) {
    return ivec3(floor((relPos - rcVoxelOriginRel()) / RC_VX_VOXEL_SIZE));
}

bool rcVoxelInBounds(ivec3 v) {
    return all(greaterThanEqual(v, ivec3(0))) && all(lessThan(v, RC_VX_SIZE));
}

bool rcRayMarchVoxels(vec3 start, vec3 dirIn, float maxDist,
                      out vec3 hitPos, out vec3 hitNormal, out vec4 hitVoxel) {
    hitPos = start + dirIn * maxDist;
    hitNormal = vec3(0.0);
    hitVoxel = vec4(0.0);

    vec3 dir = normalize(dirIn);
    dir += vec3(equal(dir, vec3(0.0))) * 1e-6;

    vec3 p = (start - rcVoxelOriginRel()) / RC_VX_VOXEL_SIZE;
    ivec3 vi = ivec3(floor(p));

    vec3 invDir = 1.0 / dir;
    vec3 tDelta = abs(invDir);

    vec3 tMax;
    tMax.x = dir.x > 0.0 ? (float(vi.x + 1) - p.x) * invDir.x
           : dir.x < 0.0 ? (float(vi.x) - p.x) * invDir.x : 1e30;
    tMax.y = dir.y > 0.0 ? (float(vi.y + 1) - p.y) * invDir.y
           : dir.y < 0.0 ? (float(vi.y) - p.y) * invDir.y : 1e30;
    tMax.z = dir.z > 0.0 ? (float(vi.z + 1) - p.z) * invDir.z
           : dir.z < 0.0 ? (float(vi.z) - p.z) * invDir.z : 1e30;

    float t = 0.0;
    for (int k = 0; k < RC_VX_MAX_STEPS; k++) {
        if (tMax.x < tMax.y) {
            if (tMax.x < tMax.z) {
                t = tMax.x; tMax.x += tDelta.x; vi.x += dir.x > 0.0 ? 1 : -1;
                hitNormal = vec3(dir.x > 0.0 ? -1.0 : 1.0, 0.0, 0.0);
            } else {
                t = tMax.z; tMax.z += tDelta.z; vi.z += dir.z > 0.0 ? 1 : -1;
                hitNormal = vec3(0.0, 0.0, dir.z > 0.0 ? -1.0 : 1.0);
            }
        } else {
            if (tMax.y < tMax.z) {
                t = tMax.y; tMax.y += tDelta.y; vi.y += dir.y > 0.0 ? 1 : -1;
                hitNormal = vec3(0.0, dir.y > 0.0 ? -1.0 : 1.0, 0.0);
            } else {
                t = tMax.z; tMax.z += tDelta.z; vi.z += dir.z > 0.0 ? 1 : -1;
                hitNormal = vec3(0.0, 0.0, dir.z > 0.0 ? -1.0 : 1.0);
            }
        }

        if (!rcVoxelInBounds(vi)) return false;
        if (t > maxDist) return false;

        vec4 voxel = rcVoxelLoad(vi);
        if (voxel.a > 0.5) {
            hitPos = start + dir * t;
            hitVoxel = voxel;
            return true;
        }
    }
    return false;
}
