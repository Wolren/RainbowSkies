// LabPBR 1.3: https://shaderlabs.org/wiki/LabPBR_Material_Standard
// _n holds tangent, AO and height, _s holds smooth, metal, SSS and emission.
const float PBR_F0_MAX = 229.0 / 255.0;
const float PBR_EMISSION_NONE = 254.5 / 255.0;
const float PBR_F0_DIELECTRIC = 0.04;

#if defined PBR && defined MC_TEXTURE_FORMAT_LAB_PBR
#define PBR_ACTIVE 1
#endif

uniform float wetness;

float pbrPorosity(vec4 specularMap) {
    float b = specularMap.b;
    return (b <= 64.5 / 255.0) ? clamp(b * (255.0 / 64.0), 0.0, 1.0) : 0.0;
}

float pbrSubsurface(vec4 specularMap) {
    float b = specularMap.b;
    return (b > 64.5 / 255.0) ? clamp((b - 65.0 / 255.0) * (255.0 / 190.0), 0.0, 1.0) : 0.0;
}

#ifdef PBR_ACTIVE

void pbrDecode(vec4 normalMap, vec4 specularMap,
               out vec3 tsNormal, out float materialAO,
               out float roughness, out vec3 f0, out float emission) {
    vec2 xy = normalMap.rg * 2.0 - 1.0;
    xy.y = -xy.y;
    float z = sqrt(clamp(1.0 - dot(xy, xy), 0.0, 1.0));
    tsNormal = vec3(xy, z);
    materialAO = normalMap.b;

    float perceptual = specularMap.r;
    roughness = (1.0 - perceptual) * (1.0 - perceptual);

    float g = specularMap.g;
    if (g > PBR_F0_MAX) {
        f0 = vec3(1.0);
    } else {
        f0 = vec3(max(g, PBR_F0_DIELECTRIC));
    }

    float a = specularMap.a;
    emission = (a >= PBR_EMISSION_NONE) ? 0.0 : clamp(a * (255.0 / 254.0), 0.0, 1.0);
}

vec3 pbrPerturbNormal(vec3 tsNormal, vec3 tangentView, vec3 normalView, float handedness) {
    vec3 T = normalize(tangentView);
    vec3 N = normalize(normalView);
    vec3 B = cross(T, N) * handedness;
    return normalize(mat3(T, B, N) * tsNormal);
}

void pbrApply(vec4 normalMap, vec4 specularMap, vec4 tangentView,
              inout vec3 normal, inout vec3 lightField,
              out float roughness, out float reflectance, out float emission,
              float wetness) {
    vec3 tsNormal;
    float materialAO;
    vec3 f0;
    pbrDecode(normalMap, specularMap, tsNormal, materialAO, roughness, f0, emission);
    normal = pbrPerturbNormal(tsNormal, tangentView.xyz, normal, sign(tangentView.w));
    lightField *= mix(0.7, 1.0, materialAO);
    reflectance = max(f0.r, max(f0.g, f0.b));

    float wet = pbrPorosity(specularMap) * wetness;
    if (wet > 0.001) {
        lightField *= mix(1.0, 0.72, wet);
        roughness = mix(roughness, roughness * 0.25, wet);
        reflectance = max(reflectance, wet * 0.06);
    }
}

#endif // PBR_ACTIVE
