
#if MC_VERSION < 11802
#define outScratch gl_FragData[0]
#else
layout (location = 0) out vec4 outScratch;
#endif

uniform vec3 previousCameraPosition;

in vec2 texcoord;

#include "/lib/common.glsl"
#include "/lib/rc_voxel.glsl"

void main() {
    outScratch = vec4(0.0);

#ifdef RC_GI
    ivec2 xy = ivec2(gl_FragCoord.xy);
    if (xy.x >= RC_VX_SIZE.x || xy.y >= RC_VX_SIZE.y) return;

    if (frameCounter < 2) {
        for (int z = 0; z < RC_VX_SIZE.z; z++) {
            imageStore(rcVoxels, ivec3(xy, z), vec4(0.0));
            imageStore(rcVoxelsRoll, ivec3(xy, z), vec4(0.0));
        }
        return;
    }

    ivec3 delta = rcVoxelOriginBlock(cameraPosition) - rcVoxelOriginBlock(previousCameraPosition);

    for (int z = 0; z < RC_VX_SIZE.z; z++) {
        ivec3 dst = ivec3(xy, z);
        ivec3 src = dst + delta;
        vec4 v = rcVoxelInBounds(src) ? rcVoxelLoadOther(src) : vec4(0.0);
        if (v.a != 0.0 && v.a != 1.0) v = vec4(0.0);
        rcVoxelStore(dst, v);
    }
#endif
}
