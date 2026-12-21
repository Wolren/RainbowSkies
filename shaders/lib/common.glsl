
#define FLAG_PALETTE 1 // [1 2 3 4 5 6 7 8 10 11 12 13 14 15 16 17 19 21 22 23 24 25 26 27 28 29 30 31 32 35 18 34] Flag palette driving the sky dome and flare
#define FLAG_ACCESSIBILITY 1 // [0 1 2] Accessibility mode applied to every flag palette
//#define FLAG_CYCLE // Flag palette rotates with time of day (dawn trans to night progress)
#define FLAG_TINT_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.625 1.75 1.875 2] Flag colour amount on tinted surfaces (wash, stars, fogbow)
#define FLAG_FIELD_SPEED 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.5 3.0 3.5 4 4.5 5] Stripe drift speed. 0 freezes it
#define FLAG_FIELD_SCALE 1.0 // [0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.5 3.0 3.5 4 4.5 5] Stripe size in the flag field
#define FIREFLIES // Glowing particles hovering over ground at night
#define FIREFLIES_STRENGTH 1.0 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.5 4.0 4.5 5.0 5.5 6 6.5 7] Brightness of the glowing night fireflies
#define FIREFLIES_DENSITY 0.4 // [0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.25 1.3 1.35 1.4 1.45 1.5 1.625 1.75 1.875 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] How many fireflies fill the night
//#define CONTACT_SHADOWS // Occlusion where blocks meet, beyond shadow map range
#define CONTACT_SHADOW_STRENGTH 0.6 // [0.0 0.1 0.2 0.3 0.4 0.45 0.5 0.55 0.6 0.675 0.75 0.875 1.0 1.125 1.25 1.375 1.5] Darkness of screen-space contact occlusion
#define SMOOTH_LIGHT // Smooths lightmap across block corners and joins
//#define SSAO // Ambient occlusion in corners and block joins
#define SSAO_STRENGTH 0.6 // [0.0 0.1 0.2 0.275 0.35 0.425 0.5 0.55 0.6 0.675 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.625 1.75 1.875 2] How far ambient occlusion darkens lit surfaces
#define SSAO_RADIUS 1.2 // [0 0.2 0.4 0.6 0.8 1 1.2 1.5 1.8 2.15 2.5 3.25 4.0 4.75 5.5 6.25 7] Sampler reach in blocks
#define SSAO_SAMPLES 12 // [2 3 4 5 6 7 8 9 10 11 12 14 16 18 20 22 24 28 32 36 40 44 48] Hemisphere samples per half-res pixel
#define SSR // Screen-space reflections in glass and smooth LabPBR
#define SSR_STEPS 64 // [0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191 192 193 194 195 196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214 215 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233 234 235 236 237 238 239 240 241 242 243 244 245 246 247 248 249 250 251 252 253 254 255 256] Reflection march steps
#define SSR_STRENGTH 1.5 // [0.025 0.1 0.175 0.25 0.325 0.4 0.45 0.5 0.575 0.65 0.7 0.75 0.825 0.9 0.95 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3] How strong world reflections appear on the surface
#define VOLUMETRICS // God rays and air light along the sun direction
#define VOLUMETRIC_STEPS 24 // [2 3 4 5 6 7 8 10 12 14 16 20 24 28 32 36 40 44 48] God ray march steps
#define VOLUMETRIC_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.5 3.0 3.5 4 4.5 5] Brightness of raymarched god rays and air light
//#define CLOUD_SHADOWS // Dappled shadows from drifting cloud coverage
#define CLOUD_SHADOW_STRENGTH 0.5 // [0.0 0.075 0.15 0.2 0.25 0.3 0.35 0.425 0.5 0.575 0.65 0.7 0.75 0.825 0.9 0.95 1.0 1.05 1.1 1.15 1.2] Share of sun removed by cloud shadows
#define SHADOWS // Sun shadows from the shadow map
#define SHADOW_SAMPLES 0 // [0 1 2] Shadow filtering quality: minimal, standard or high
#define SHADOW_SOFTNESS 30.0 // [0.0 2.5 5.0 7.5 10.0 12.5 15.0 17.5 20.0 25 30.0 35 40.0 45 50 55 60] Penumbra width, 20 is true sun size
#define SHADOW_OFFSET 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] Normal slide stopping self-shadow acne
#define SHADOW_DISTORTION 0.5 // [0.0 0.125 0.25 0.375 0.5 0.575 0.65 0.75 0.85] Texel density toward camera
#define SHADOW_JITTER 1 // [0 1] Filter disk motion
#define SHADOW_STRENGTH 0.8 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2] Share of daylight a shadow removes
//#define SHADOW_LEGACY // Pre-fix shadow maths for comparison: flat dim, fixed blur
#define SUN_ANGULAR_RADIUS 0.0046
#define SHADOW_MAX_PENUMBRA 24.0
#define SHADOW_RAMP 0.0006
#define SHADOW_MIN_PENUMBRA 2.5
#define SHADOW_FADE_START 0.85
const bool shadowHardwareFiltering1 = true;
//#define FLARE // Lens flare with rainbow ghosts around the sun
#define FLARE_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] Brightness of the flare streaks and ghost images
#define VIGNETTE // Dark vignette creeping in at screen edges
#define STATUS_EFFECTS // Night vision and Warden darkness handled over pack sky
#define VIGNETTE_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3] Strength of the edge darkening and cool tint
#define EMITTER_BLOOM // Soft halo around emitters: lava, glowstone, fires
#define EMITTER_BLOOM_STRENGTH 1.25 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.5 4.0 4.5 5.0 5.5 6 6.5 7] How strong the halo around emitters glows
#define EMITTER_HALO_SPREAD 1.0 // [0.0 0.25 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3] How halo width grows as emitter brightness rises
#define EMITTER_HALO_QUARTER_LO 0.25
#define EMITTER_HALO_QUARTER_HI 0.90
#define EMITTER_HALO_EIGHTH_LO 0.60
#define EMITTER_HALO_EIGHTH_HI 1.60
#define EMITTER_BRIGHTNESS 1.25 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.5 3.0 3.5 4 4.5 5] Brightness of glowstone, lanterns and fires
#define DISPERSION 0.0 // [0.0 0.001 0.002 0.003 0.004 0.005 0.006 0.007 0.008 0.01 0.012 0.014 0.016 0.018 0.02 0.022 0.024 0.026 0.028] Wavelength fringing at screen edges
#define WATER_IRIDESCENCE // Thin-film rainbow sheen on the water surface
#define WATER_IRIDESCENCE_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] Thin-film sheen brightness at grazing angles
#define WATER_CAUSTICS // Flag-tinted ripple pattern under the water surface
#define WATER_CAUSTICS_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] How visible the underwater ripple pattern is
#define WATER_FOAM_STRENGTH 0.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] How much white foam coats the shore rim
#define WATER_WAVE_STRENGTH 0.35 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.6 0.7 0.8 0.9 1.0 1.25 1.5] Surface wave height bending the water normal
#define WATER_WAVE_SPEED 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.5 1.75 2.0 2.5 3.0] Drift speed of the surface wave pattern
#define UNDERWATER_FOG_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.5 3.0 4.0] Fog density when the camera is underwater
#define LAVA_FOG_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.5 3.0 4.0] Fog density when the camera is in lava
#define WATER_REFLECTION_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3] Strength of sky reflection on the water surface
#define WATER_REFLECTION 1 // [0 1] Mirror source: sky dome only, or terrain reflection
#define WATER_TERRAIN_STRENGTH 2.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3] Terrain reflection brightness on water
#define IRIDESCENT_SHEEN // Grazing-angle iridescence on blocks and items
#define SHEEN_STRENGTH 0.14 // [0.0 0.015 0.03 0.05 0.07 0.085 0.1 0.12 0.14 0.17 0.2 0.225 0.25 0.285 0.32 0.36 0.4 0.44 0.48 0.52 0.56] Amount of grazing-angle sheen
#define DITHERING // Blue-noise dither before tonemapping, breaks banding
#define SATURATION 1 // [0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1 1.05 1.1 1.15 1.2 1.25 1.3 1.35 1.4 1.45 1.5 1.55 1.6 1.65 1.7 1.75 1.8 1.85 1.9 1.95 2] Colour strength of the finished frame
//#define FILM_GRAIN // Subtle film grain over the finished frame
#define FILM_GRAIN_STRENGTH 1.0 // [0.0 0.25 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.5 3.0 3.5 4 4.5 5] How much grain sits over the finished frame
#define STARS // Procedural pastel stars added after tonemapping
#define STARS_STRENGTH 2.5 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.5 4.0 4.5 5.0 5.5 6 6.5 7] How bright the procedural night stars shine
#define STAR_DENSITY 0.93 // [0.84 0.855 0.87 0.885 0.90 0.915 0.93 0.94 0.95 0.96 0.97 0.9775 0.985 0.9875 0.99 0.9925 0.995] Multiplier for star coverage
#define CELESTIAL_DISCS // Drawn sun and moon discs, with true moon phases
#define SUN_RADIUS 4.0 // [0 0.25 0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4.0 4.25 4.5 4.75 5.0 5.5 6.0 6.5 7.0 7.5 8.0 9 10.0 11 12.0 13 14 15 16] Angular size of the sun disc, in degrees
#define MOON_RADIUS 4.5 // [0 0.25 0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4.0 4.25 4.5 4.75 5.0 5.5 6.0 6.5 7.0 7.5 8.0 9 10.0 11 12.0 13 14 15 16] Angular size of the moon disc, in degrees
#define SUN_GLOW 1.25 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.625 1.75 1.875 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] Strength of the corona glow around the sun
#define MOON_GLOW 0.85 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.8 0.85 0.925 1.0 1.125 1.25 1.375 1.5 1.625 1.75 1.875 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] Strength of the halo glow around the moon
#define RAINBOW_AFTER_RAIN // Double rainbow after rain, secondary reversed
#define RAINBOW_DROP 0.5 // [0.025 0.05 0.075 0.1 0.125 0.15 0.175 0.2 0.225 0.25 0.275 0.3 0.35 0.4 0.45 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.5 3.0 3.5 4 4.5 5] Drop radius in millimetres
#define RAINBOW_WIDTH 3.0 // [0 0.25 0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4.0 4.5 5.0 5.5 6.0 6.5 7 7.5 8] Bow width around its centre
#define RAINBOW_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] Brightness of the rainbow arc in the sky
#define RAINBOW_LIGHTNING // Storm lightning flashes in flag colours
#define COLORED_LIGHT // Torch light sweeps the flag palette at night
#define COLORED_LIGHT_STRENGTH 0.25 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] Strength of the coloured night light sweep
#define BLOCK_LIGHT_STRENGTH 1.0 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.5 3.0 3.5 4 4.5 5] Light source output for torches, lamps and fires

//#define RC_GI // Radiance cascades: one bounce of indirect light
#define RC_GI_STRENGTH 0.2 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.25 1.5 1.75 2.0 2.5 3.0 3.5 4 4.5 5] Amount of bounced light landing on surfaces
//#define RC_SVGF // Temporal reconstruction smoothing cascade light

#define RC_GI_CASCADE_COUNT 4
#define RC_GI_BASE_INTERVAL 0.5
#define RC_GI_PROBE_SPACING 4
#define RC_GI_SHELL_THICKNESS 2
#define RC_GI_EMIT_DEPTH 6
#define RC_GI_EMIT_BOOST 3.0

#define RC_GI_TEMPORAL_ALPHA 0.08 // [0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.1 0.12 0.14 0.16 0.205 0.25 0.325 0.4 0.475 0.55 0.625 0.7] New-frame share blended into history each frame
#define RC_GI_TEMPORAL_TOL 2.5 // [0 0.25 0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.5 4.0 5 6.0 7 8 9 10] Distance a sample may stray before history drops
#define RC_GI_TEMPORAL_FLOOR 0.005 // [0 0.0005 0.001 0.0015 0.002 0.0035 0.005 0.0075 0.01 0.015 0.02 0.035 0.05 0.065 0.08 0.095 0.11] Rejection floor for dark regions
#define RC_GI_ATROUS_ZREL 0.08 // [0 0.01 0.02 0.03 0.04 0.06 0.08 0.115 0.15 0.225 0.3 0.375 0.45 0.525 0.6] Depth difference filtering may blend across
#define RC_GI_ATROUS_NPOW 64.0 // [4 8.0 12 16.0 24 32.0 48 64.0 96 128.0 160 192 224 256] Sharpness of the normal-edge stop in filtering
#define RC_GI_ATROUS_LSIGMA 4.0 // [0 0.5 1.0 1.5 2.0 3 4.0 6 8.0 12 16.0 20 24 28 32] Variance-scaled colour tolerance for smoothing
#define RC_GI_ATROUS_LFLOOR 0.01 // [0 0.0005 0.001 0.0015 0.002 0.0035 0.005 0.0075 0.01 0.015 0.02 0.035 0.05 0.065 0.08 0.095 0.11] Luminance floor under reconstruction tolerance

#define RC_VX_SIZE ivec3(160, 96, 160)
#define RC_VX_VOXEL_SIZE 1.0
#define RC_VX_MAX_STEPS 512

#define RC_SKY_R 0.30
#define RC_SKY_G 0.38
#define RC_SKY_B 0.55
#define RC_SKY_STRENGTH 1.0

#if (RC_GI_CASCADE_COUNT - 1) % 2 == 0
    #define RC_GI_FINAL_A 1
#else
    #define RC_GI_FINAL_A 0
#endif

#if defined(IS_IRIS) && defined(IRIS_FEATURE_CUSTOM_IMAGES)
    #define RS_CUSTOM_IMAGES 1
#else
    #define RS_CUSTOM_IMAGES 0
#endif
#if RS_CUSTOM_IMAGES == 0
    #undef RC_GI
    #undef RC_SVGF
#endif
#ifdef IS_IRIS
#if IRIS_VERSION < 11005
    #undef RC_GI
    #undef RC_SVGF
#endif
#endif
#if MC_VERSION >= 11800 && MC_VERSION < 11802
    #undef RC_GI
    #undef RC_SVGF
#endif

#define ITEM_TRIM_FIRST 2
#define ITEM_TRIM_LAST 12
#define SPECULAR_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.5 3.0 3.5 4 4.5 5] How strong the sun glint is on materials
//#define CUSTOM_LAVA // Palette lava surface with crust and channels
#define AUTO_EXPOSURE // Exposure adapts to average scene luminance
#define EXPOSURE 1.0 // [0.275 0.35 0.425 0.5 0.575 0.65 0.725 0.8 0.85 0.9 0.95 1.0 1.075 1.15 1.25 1.35 1.475 1.6 1.8 2.0 2.2 2.4 2.6 2.8] Global exposure gain on both exposure paths
#define EXPOSURE_SPEED 0.016 // [0.0 0.002 0.004 0.006 0.008 0.012 0.016 0.02 0.024 0.032 0.04 0.048 0.064 0.08 0.096 0.128 0.16 0.192 0.256 0.384 0.512 0.75 1.0] Auto exposure chase rate per frame
#define EXPOSURE_MIN 0.2 // [0.0 0.025 0.05 0.075 0.1 0.125 0.15 0.175 0.2 0.225 0.25 0.275 0.3 0.35 0.4] Lowest auto exposure target in bright scenes
#define EXPOSURE_MAX 0.4 // [0.1 0.15 0.2 0.25 0.3 0.325 0.35 0.375 0.4 0.45 0.5 0.6 0.7 0.8 0.9 1.0 1.25 1.5 2.0] Highest auto exposure target in dark scenes
#define TONE_MAPPER 1 // [0 1 2 3] Tone curve: ACES, AgX, Ember or Warp
#define NETHER_TONE_MAPPER 0 // [0 1 2 3] Tone curve used in the Nether dimension
#define HDR_BLACK_POINT 0.005 // [0.0 0.0025 0.005 0.0075 0.01 0.0125 0.015 0.0175 0.02 0.025 0.03 0.04 0.05 0.06 0.07 0.08 0.09] Width of the smooth black toe before the curve
#define HDR_RANGE 3.0 // [0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.5 4.0 4.5 5.0 5.5 6.0 7 8.0 9 10.0 11 12.0 14 16.0 18 20.0 22 24 26 28] Gain above the toe, before the tone curve
#define CAVE_TONEMAP // Caves use a separate tone curve underground
#define CAVE_TONE_MAPPER 0 // [0 1 2 3] Underground curve pick: ACES/AgX/Ember/Warp
#define NETHER_FOG_DISTANCE 96 // [0 5 10 15 20 25 30 35 40 45 50 55 60 65 70 75 80 88 96 104 112 120 128 144 160 176 192 224 256 288 320 352 384 448 512 576 640 704 768] Visibility distance where murk seals the Nether
#define NETHER_BIOME_TINT // Nether murk takes its hue from the biome
//#define NETHER_FLAG_HUE // Flag hue replaces biome hue in the murk
#define NETHER_BIOME_TINT_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5] Reach of biome hue inside the Nether murk
#define NETHER_FLAG_HUE_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5] Reach of flag hue inside the Nether murk
#define PALETTE_PARTICLES // Particles sweep through flag palette colours
#define NETHER_MURK_AMOUNT 1.3 // [0.025 0.1 0.175 0.25 0.325 0.4 0.45 0.5 0.6 0.7 0.775 0.85 0.925 1.0 1.075 1.15 1.225 1.3 1.4 1.5 1.625 1.75 1.875 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] How dense the sealed Nether murk is
#define NETHER_HEAT_STRENGTH 2.0 // [0.0 0.5 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0 5.5 6.0 6.5 7.0 7.5 8.0 8.5 9.0 9.5 10.0 11 12.0 13.5 15.0 17.5 20.0 22.5 25 27.5 30] Lava glow bleed and heat shimmer strength
#define NETHER_HEAT_GLOW 2.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] Additive lava air glow
//#define NETHER_HEAT_LEGACY // Pre-fix heat maths kept for comparison
#define NETHER_LAVA_HALO 1.5 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.5 3.0 3.5 4.0 4.5 5.0 5.5 6 6.5 7] Lava bloom shining through the Nether murk
#define NETHER_FOG_MODE 1 // [0 1] Sealed murk (0) or aerial visibility (1)

#define END_SKY_BRIGHTNESS 1.0 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3] How bright the End aurora sky appears
#define END_SKY_PALETTE 1.0 // [0.0 0.075 0.15 0.225 0.3 0.4 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5] Flag colour strength on the End aurora
#define END_BLACK_HOLE // Pride-coloured black hole in the End sky
#define END_BLACK_HOLE_SIZE 1.25 // [0.25 0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.5] End black hole size multiplier
#define END_BLACK_HOLE_BRIGHTNESS 1.5 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0 2.5] End black hole brightness
#define END_BLACK_HOLE_YAW -15.0 // [-180 -165 -150 -135 -120 -105 -90 -75 -60 -45 -30 -15 0 15 30 45 60 75 90 105 120 135 150 165 180] Horizontal black hole angle in degrees, zero faces negative Z
#define END_BLACK_HOLE_PITCH 20.0 // [-20 -10 0 10 20 30 40 50 60 70 80 90] Vertical black hole angle in degrees above the horizon
#define END_BLACK_HOLE_TILT -15.0 // [-75 -60 -45 -30 -15 0 15 30 45 60 75] Black hole accretion disk tilt in degrees
#define END_BLACK_HOLE_SPIN 1.5 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0] Black hole colour swirl speed
#define NIGHT_FOG_DISTANCE 80 // [16 20 24 28 32 36 40 44 48 52 56 60 64 68 72 76 80 84 88 92 96 103 110 115 120 124 128 136 144 152 160 168 176 184 192 200 208 216 224 240 256 272 288 304 320 352 384 416 448 480 512 544 576 608 640] Distance where night mist seals visibility
#define FOG_DENSITY 0.004 // [0.0 0.001 0.002 0.0025 0.003 0.0035 0.004 0.0045 0.005 0.0055 0.006 0.007 0.008 0.009 0.010 0.012 0.014 0.017 0.020 0.023 0.026 0.029 0.032] Distance fog density by day, Overworld and End
#define RAIN_FOG_BOOST 0.6 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.8 0.9 1.0 1.25 1.5 1.75 2.0] Extra day fog density while it rains
#define NIGHT_FOG_CEILING 24 // [4 6 8 10 12 14 16 18 20 22 24 26 28 30 32 34 36 38 40 42 44 46 48 50 52 54 56 60 64 68 72 76 80 88 96 104 112 120 128 136 144] Height the night mist deck pools up to
#define NIGHT_FOG_STRENGTH 0.625 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] How dense the night mist deck hangs
#define NIGHT_HAZE 0.05 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.575 0.65 0.725 0.8 0.9 1.0 1.125 1.25 1.375 1.5 1.625 1.75 1.875 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] Colour level of the night mist; 0 clears it
#define NIGHT_DARKNESS 1.3 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.725 0.75 0.775 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.225 1.25 1.275 1.3 1.35 1.4 1.45 1.5 1.625 1.75 1.875 2.0 2.125 2.25 2.375 2.5 2.625 2.75 2.875 3.0 3.125 3.25 3.375 3.5] How far night darkness is allowed to crawl
#define NIGHT_PALETTE 0.55 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.825 0.85 0.875 0.9 0.95 1.0 1.05 1.1 1.15 1.2] Night colour share from the flag palette
#define MOONLIGHT_STRENGTH 0.4 // [0.0 0.025 0.05 0.075 0.1 0.125 0.15 0.175 0.2 0.225 0.25 0.275 0.3 0.325 0.35 0.375 0.4 0.425 0.45 0.475 0.5 0.525 0.55 0.575 0.6 0.625 0.65 0.675 0.7 0.725 0.75 0.775 0.8 0.825 0.85 0.875 0.9 0.925 0.95 0.975 1.0 1.025 1.05 1.075 1.1] Moonlight redistributes night ambient by direction
#define STARLIGHT_AMBIENT 0.0 // [0.0 0.00125 0.0025 0.00375 0.005 0.00625 0.0075 0.00875 0.01 0.01125 0.0125 0.01325 0.014 0.0145 0.015 0.01625 0.0175 0.01875 0.02 0.0225 0.025 0.0275 0.03 0.0325 0.035 0.0375 0.04 0.045 0.05 0.055 0.06 0.065 0.07 0.075 0.08] Star colour added at the near-black end
#define CLOUD_MOONLIGHT 0.15 // [0.0 0.025 0.05 0.075 0.1 0.125 0.15 0.175 0.2 0.225 0.25 0.275 0.3 0.325 0.35 0.375 0.4 0.425 0.45 0.475 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2] Moonlight lobe on top of the cloud slab
#define MOONLIGHT_RIM 0.022 // [0.0 0.002 0.004 0.006 0.008 0.01 0.012 0.013 0.014 0.015 0.016 0.019 0.022 0.026 0.03 0.035 0.04 0.0475 0.055 0.0625 0.07 0.0775 0.085] Bright rim highlight on moon-facing edges
#define VOLUMETRIC_CLOUDS // Volumetric cloud slab, raymarched overhead
#define CLOUD_AMOUNT 0.6 // [0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.25 1.3 1.4 1.5 1.625 1.75 1.875 2.0 2.125 2.25 2.375 2.5] How much sky the volumetric clouds cover
#define CLOUD_THICKNESS 1.4 // [0.025 0.1 0.175 0.25 0.325 0.4 0.45 0.5 0.55 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.45 1.5 1.625 1.75 1.875 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] Thickness of the cloud layer, top to bottom
#define CLOUD_SPEED 1.0 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4.0 4.5 5.0 5.5 6.0 7 8.0 9 10 11 12] How fast the cloud field drifts overhead
#define CLOUD_PALETTE // Clouds coated in flag palette colour
#define CLOUD_PALETTE_STRENGTH 0.85 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.8 0.85 0.925 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3] How strongly flag colour grips the clouds
#define CLOUD_QUALITY 16 // [2 4 6 8 10 12 14 16 18 20 22 24 26 28 30 32 36 40 44 48 52 56 60 64 68 72 76 80] Raymarch steps
//#define FXAA // Fallback AA when TAA and SMAA are both off
#define SMAA // Edge-blending AA
#define SMAA_QUALITY 2 // [0 1 2 3] SMAA search effort: Low, Medium, High, Ultra
#define SMAA_THRESHOLD 0.1 // [0.0 0.025 0.05 0.075 0.1 0.125 0.15 0.175 0.2 0.25 0.3 0.4] SMAA edge sensitivity
//#define TAA // Sub-pixel jitter resolved against the last frame
#define TAA_BLEND 0.08 // [0.005 0.02 0.035 0.05 0.065 0.08 0.1 0.12 0.14 0.16 0.18 0.2 0.225 0.25 0.3 0.35 0.425 0.5 0.575 0.65 0.725 0.8] Current-frame share
#define TAA_CLAMP_FLOOR 0.02 // [0.0 0.005 0.01 0.015 0.02 0.025 0.03 0.04 0.05 0.075 0.1] Minimum TAA history clamp half-width
#define TAA_CLAMP_RELATIVE 0.1 // [0.0 0.025 0.05 0.075 0.1 0.125 0.15 0.2 0.25 0.3 0.4 0.5] TAA history clamp width as a share of local average
#define UPSCALING 0 // [0 1 2 3] Post-effect resolution: Half, 37%, 25% or 12%
#define WAVING_FOLIAGE // Plants and leaves sway in the wind field
#define WAVING_AMPLITUDE 1.0 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5 1.75 2.0 2.25 2.5 2.75 3] Sway travel size
#define WAVING_SPEED 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] Sway rate
#define PBR // LabPBR materials need _n and _s textures
#define PBR_SSS // Sunlight passes through thin LabPBR leaves
#define PBR_SSS_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] Backlight amount through thin materials
//#define POM // LabPBR height channel displaces the surface
#define POM_DEPTH 0.2 // [0.025 0.05 0.075 0.1 0.125 0.15 0.175 0.2 0.225 0.25 0.275 0.3 0.35 0.4 0.45 0.5 0.55 0.6] Deepest height dig below surface, in blocks
#define POM_STEPS 24 // [2 4 6 8 10 12 14 16 18 20 22 24 28 32 36 40 44 48 56 64 72 80 88 96] Parallax march steps through the height field

#define ICE_HALO // 22-degree ring with parhelia around sun/moon
#define ICE_HALO_STRENGTH 1.0 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] Ice halo brightness around sun and moon
#define FOGBOW // Colourless bow appearing in mist opposite sun
#define FOGBOW_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] How bright the colourless mist bow shows
#define CLOUD_SILVER_LINING // Silver rim on the sun-facing cloud edge
#define CLOUD_SILVER_STRENGTH 0.75 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] How strong the sun-side cloud rim shines
#define PRIDE_LIGHTS // Lights take a stripe of the flag palette
#define PRIDE_LIGHTS_STRENGTH 0.35 // [0.0 0.05 0.1 0.125 0.15 0.175 0.2 0.225 0.25 0.3 0.35 0.425 0.5 0.55 0.6 0.675 0.75 0.875 1.0 1.125 1.25 1.375 1.5] How much flag stripe light sources carry
#define SOUL_PRIDE // Soul fire wears flag colour over blue
#define SOUL_PRIDE_STRENGTH 1.0 // [0.0 0.1 0.2 0.275 0.35 0.425 0.5 0.575 0.65 0.725 0.8 0.9 1.0 1.1 1.2 1.3 1.4] How far soul fire shifts to flag
#define FIRE_PRIDE // Normal fire wears flag colour too
#define FIRE_PRIDE_STRENGTH 0.0 // [0.0 0.05 0.1 0.15 0.2 0.275 0.35 0.425 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2] How much flag colour warm flames take
#define REDSTONE_PRIDE // Wire colour walks the flag with power level
#define REDSTONE_PRIDE_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5] How far flag replaces the wire's own red
#define END_PORTAL_PRIDE // End portal surfaces wear the flag
#define END_PORTAL_STRENGTH 1.0 // [0.0 0.25 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3] Brightness of the portal nebula surface
#define WORLD_BORDER_PRIDE // World border tinted with a flag gradient
#define PRIDE_ENTITY_FLAME // Fire on burning entities wears the flag
#define PRIDE_ENTITY_FLAME_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5] Flag amount in burning entity flames
#define EMISSIVE_MOBS // Blaze, magma cubes, glow squid light themselves
#define EMISSIVE_MOBS_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5] Flag colour share on self-lit mobs
#define PRIDE_EYES // Glowing eyes take a flag palette sweep
#define PRIDE_EYES_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5] Flag amount in the glowing eye sweep
#define PRIDE_TRIMS // Armour trim overlays take a flag stripe
#define PRIDE_TRIMS_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5] Flag amount on the armour trim overlay
#define CREEPER_CHARGE_PRIDE // Charged creeper swirl sweeps flag colour
#define CREEPER_CHARGE_STRENGTH 1.0 // [0.0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.125 1.25 1.375 1.5] Flag amount in the charged creeper swirl
#define PRIDE_GLINT // Enchantment glint sweeps the flag palette
#define PRIDE_GLINT_STRENGTH 1.0 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.25 2.5 2.75 3.0 3.25 3.5 3.75 4] Strength of the flag-tinted enchantment glint
#define PARTICLE_GRADIENT_SCALE 1.0 // [0 0.125 0.25 0.375 0.5 0.625 0.75 0.875 1.0 1.25 1.5 1.75 2.0 2.5 3.0 3.5 4.0 4.5 5.0 6.5 8.0 9.5 11 12.5 14] Stripe width of the flag sweep on particles

#if UPSCALING == 1
    #define POST_SCALE 0.375
#elif UPSCALING == 2
    #define POST_SCALE 0.25
#elif UPSCALING == 3
    #define POST_SCALE 0.125
#else
    #define POST_SCALE 0.5
#endif

#if defined(OVERWORLD)
    #define DIM_OVERWORLD 1
    #define DIM_NETHER 0
    #define DIM_END 0
    #define DIM_MODDED 0
#elif defined(NETHER)
    #define DIM_OVERWORLD 0
    #define DIM_NETHER 1
    #define DIM_END 0
    #define DIM_MODDED 0
#elif defined(END)
    #define DIM_OVERWORLD 0
    #define DIM_NETHER 0
    #define DIM_END 1
    #define DIM_MODDED 0
#elif defined(MODDED)
    #define DIM_OVERWORLD 0
    #define DIM_NETHER 0
    #define DIM_END 0
    #define DIM_MODDED 1
#else
    #define DIM_OVERWORLD 1
    #define DIM_NETHER 0
    #define DIM_END 0
    #define DIM_MODDED 0
#endif

#define DIM_SKY_FLAG    DIM_OVERWORLD
#define DIM_SKY_HAZE    DIM_NETHER
#define DIM_SKY_LAVA    DIM_END
#define DIM_SKY_PLAIN   DIM_MODDED
#define DIM_CLOUDS      DIM_OVERWORLD
#define DIM_RAINBOW     DIM_OVERWORLD
#define DIM_STARS       DIM_OVERWORLD
#define DIM_RAIN        DIM_OVERWORLD
#define DIM_SUN         DIM_OVERWORLD
#define DIM_WATER       DIM_OVERWORLD

#ifdef CELESTIAL_DISCS
#define RS_CELESTIAL_SUN DIM_SUN
#else
#define RS_CELESTIAL_SUN 0
#endif
#ifdef CLOUD_SHADOWS
#define RS_CLOUD_SHADOWS DIM_CLOUDS
#else
#define RS_CLOUD_SHADOWS 0
#endif
#ifdef VOLUMETRIC_CLOUDS
#define RS_VOLUMETRIC_CLOUDS DIM_CLOUDS
#else
#define RS_VOLUMETRIC_CLOUDS 0
#endif
#ifdef FLARE
#define RS_FLARE_SUN DIM_SUN
#else
#define RS_FLARE_SUN 0
#endif
#ifdef FIREFLIES
#define RS_FIREFLIES DIM_OVERWORLD
#else
#define RS_FIREFLIES 0
#endif
#define RS_RAINBOW 0
#ifdef RAINBOW_AFTER_RAIN
#undef RS_RAINBOW
#define RS_RAINBOW DIM_RAINBOW
#endif
#ifdef FOGBOW
#undef RS_RAINBOW
#define RS_RAINBOW DIM_RAINBOW
#endif
#ifdef TAA
#define RS_TAA_JITTER SHADOW_JITTER
#else
#define RS_TAA_JITTER 0
#endif
#if WATER_REFLECTION == 1
#define RS_WATER_REFL DIM_WATER
#else
#define RS_WATER_REFL 0
#endif

uniform int worldTime; // int only: a float declaration kills the uniform.
uniform int moonPhase; // moon phase code: 0 full, 4 new, 7 waxing gibbous

uniform float frameTimeCounter; // Shared by sky fill and skybox: a second declaration errors.

uniform sampler2D noisetex;
uniform sampler2D customPalette; // 1xN flag strip at shaders/custompalette.png

#include "/lib/noise.glsl"
#include "/lib/colorspace.glsl"

vec2 decodeLightmap(vec2 lm) {
    return clamp(lm * (32.0 / 30.0) - vec2(1.0 / 32.0), vec2(0.0), vec2(1.0));
}

float lightmapLuminance(vec3 col) {
    return dot(col, vec3(0.299, 0.587, 0.114));
}

float emitterHaloGate(float peakLum, float lo, float hi) {
    return clamp(mix(1.0, smoothstep(lo, hi, peakLum), EMITTER_HALO_SPREAD), 0.0, 1.0);
}

vec3 flagGradient(int pal, float t); // defined below in palette.glsl
int flagSize(int pal);
vec3 flagColor(int pal, int i);
vec3 avgFlagColor8(int pal);

vec3 lmapSmooth(sampler2D lmap, vec2 lm, int pal) {
    vec3 col = texture(lmap, lm).rgb;
    vec2 level = decodeLightmap(lm);
    float rawLum = lightmapLuminance(col);
    float cave = 1.0 - smoothstep(0.06, 0.22, level.y);
    #if defined(NETHER)
    cave *= 0.35;
    #endif
    float liftedLum = sqrt(max(rawLum, 0.0)) * 1.15;
    float curvedLum = mix(rawLum, liftedLum, cave * 0.45);
    col *= curvedLum / max(rawLum, 0.001);

    float blockShare = level.x / max(level.x + level.y, 1e-4);
    col *= 1.0 + (BLOCK_LIGHT_STRENGTH - 1.0) * blockShare;

    #ifdef COLORED_LIGHT
    float lum = lightmapLuminance(col);
    float blockAmt = level.x;
    float skyAmt = level.y;
    float share = blockAmt / max(blockAmt + skyAmt, 1e-4);
    float nightAmt = 1.0 - skyAmt;
    float amt = share * nightAmt * COLORED_LIGHT_STRENGTH;
    if (amt > 0.02 && lum > 0.004) {
#if defined(NETHER)
        vec3 tint = avgFlagColor8(pal);
#else
        float tintTime = frameTimeCounter * 0.01;
        vec3 tint = max(flagGradient(pal, fract(tintTime)), vec3(0.08));
#endif
        float tl = lightmapLuminance(tint);
        vec3 tintN = clamp(tint / max(tl, 0.05), 0.0, 3.0);
        col = mix(col, col * tintN, amt);
    }
    #endif
    return col;
}

vec3 domeSpace(vec3 c) {
    return pow(c, vec3(2.2));
}

float caveAmount(float skyLight) {
    return 1.0 - smoothstep(-0.15, 1.0, skyLight);
}

float linDepthInv(float depth, mat4 invProj) {
    depth = depth * 2.0 - 1.0;
    vec2 zw = depth * invProj[2].zw + invProj[3].zw;
    return -zw.x / zw.y;
}

float sunElevation(mat4 modelViewInverse, vec3 eyeSpaceSun) {
    return normalize((modelViewInverse * vec4(normalize(eyeSpaceSun), 0.0)).xyz).y;
}

int activeFlagPalette(float sunY) {
    #ifdef FLAG_CYCLE
    #if DIM_OVERWORLD
    if (sunY < -0.08) return 0;
    float twilight = pow(clamp(1.0 - abs(sunY * 3.5), 0.0, 1.0), 1.8);
    if (twilight > 0.5) {
        return (worldTime < 12000) ? 2 : 5;
    }
    return 1;
    #else
    return FLAG_PALETTE;
    #endif
    #else
    return FLAG_PALETTE;
    #endif
}

#ifdef WAVING_FOLIAGE
vec3 foliageWave(int id, vec3 wp) {
    vec3 off = vec3(0.0);
    float t = frameTimeCounter * WAVING_SPEED;
    if (id == 10100) {
        float gust = fbmH(wp.xz * 0.06 + vec2(t * 0.35, t * 0.22));
        off.x = (gust - 0.5) * 0.10 + sin(t * 1.7 + wp.x * 0.8 + wp.z * 1.1) * 0.012;
        off.z = (gust - 0.5) * 0.07 + cos(t * 1.3 + wp.z * 0.9) * 0.010;
    } else if (id == 10101) {
        float gust = fbmH(wp.xz * 0.03 + vec2(t * 0.22, t * 0.15));
        off.x = (gust - 0.5) * 0.030;
        off.y = sin(t * 0.9 + wp.x * 0.4 + wp.z * 0.5) * 0.008;
        off.z = (gust - 0.5) * 0.024;
    }
    return off * WAVING_AMPLITUDE;
}
#endif

#include "/lib/palette.glsl"
#include "/lib/pbr.glsl"
#include "/lib/sky.glsl"
#include "/lib/celestial.glsl"
#include "/lib/tonemap.glsl"
