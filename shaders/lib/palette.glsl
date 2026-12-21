
int flagSize(int pal) {
    if (pal == 0) return 6;
    if (pal == 1) return 6;
    if (pal == 2) return 5;
    if (pal == 3) return 3;
    if (pal == 4) return 3;
    if (pal == 5) return 5;
    if (pal == 6) return 4;
    if (pal == 7) return 4;
    if (pal == 8) return 5;
    if (pal == 9) return 6;
    if (pal == 10) return 2;
    if (pal == 11) return 5;
    if (pal == 12) return 3;
    if (pal == 13) return 7;
    if (pal == 14) return 5;
    if (pal == 15) return 8;
    if (pal == 16) return 7;
    if (pal == 18) return 5;
    if (pal == 19) return 5;
    if (pal == 21) return 4;
    if (pal == 22) return 4;
    if (pal == 23) return 7;
    if (pal == 24) return 4;
    if (pal == 25) return 4;
    if (pal == 26) return 6;
    if (pal == 27) return 5;
    if (pal == 28) return 8;
    if (pal == 29) return 8;
    if (pal == 30) return 3;
    if (pal == 31) return 3;
    if (pal == 32) return 5;
    if (pal == 34) return 3;
    if (pal == 35) return 3;
    int customN = textureSize(customPalette, 0).x;
    if (customN >= 2) return clamp(customN, 1, 16);
    return 8;
}

vec3 customColor(int i);
vec3 flagCustomColor(int i);
vec3 flagColor(int pal, int i);
vec3 flagColorBase(int pal, int i);

vec3 flagColorBase(int pal, int i) {
    if (pal == 0 || pal == 1 || pal == 9) {
        if (i == 0)  return vec3(0.955, 0.098, 0.082);
        if (i == 1)  return vec3(0.933, 0.455, 0.157);
        if (i == 2)  return vec3(0.976, 0.847, 0.196);
        if (i == 3)  return vec3(0.055, 0.502, 0.149);
        if (i == 4)  return vec3(0.075, 0.298, 0.996);
        return vec3(0.463, 0.004, 0.533);
    }
    if (pal == 2) {
        if (i == 0)  return vec3(0.357, 0.808, 0.980);
        if (i == 1)  return vec3(0.961, 0.663, 0.722);
        if (i == 2)  return vec3(1.0, 1.0, 1.0);
        if (i == 3)  return vec3(0.961, 0.663, 0.722);
        return vec3(0.357, 0.808, 0.980);
    }
    if (pal == 3) {
        if (i == 0)  return vec3(0.839, 0.008, 0.439);
        if (i == 1)  return vec3(0.608, 0.310, 0.588);
        return vec3(0.004, 0.220, 0.659);
    }
    if (pal == 4) {
        if (i == 0)  return vec3(0.996, 0.129, 0.549);
        if (i == 1)  return vec3(0.996, 0.847, 0.0);
        return vec3(0.129, 0.694, 0.996);
    }
    if (pal == 5) {
        if (i == 0)  return vec3(0.839, 0.161, 0.0);
        if (i == 1)  return vec3(0.996, 0.608, 0.333);
        if (i == 2)  return vec3(1.0, 1.0, 1.0);
        if (i == 3)  return vec3(0.831, 0.380, 0.651);
        return vec3(0.647, 0.004, 0.384);
    }
    if (pal == 6) {
        if (i == 0)  return vec3(0.988, 0.957, 0.192);
        if (i == 1)  return vec3(0.988, 0.988, 0.988);
        if (i == 2)  return vec3(0.616, 0.349, 0.824);
        return vec3(0.157, 0.157, 0.157);
    }
    if (pal == 7) {
        if (i == 0)  return vec3(0.0, 0.0, 0.0);
        if (i == 1)  return vec3(0.643, 0.643, 0.643);
        if (i == 2)  return vec3(1.0, 1.0, 1.0);
        return vec3(0.506, 0.004, 0.506);
    }
    if (pal == 8) {
        if (i == 0)  return vec3(0.239, 0.647, 0.259);
        if (i == 1)  return vec3(0.655, 0.827, 0.475);
        if (i == 2)  return vec3(1.0, 1.0, 1.0);
        if (i == 3)  return vec3(0.663, 0.663, 0.663);
        return vec3(0.0, 0.0, 0.0);
    }
    if (pal == 10) {
        if (i == 0)  return vec3(1.0, 0.847, 0.0);
        return vec3(0.475, 0.0, 0.667);
    }
    if (pal == 11) {
        if (i == 0)  return vec3(1.0, 0.459, 0.635);
        if (i == 1)  return vec3(1.0, 1.0, 1.0);
        if (i == 2)  return vec3(0.745, 0.094, 0.839);
        if (i == 3)  return vec3(0.0, 0.0, 0.0);
        return vec3(0.2, 0.243, 0.741);
    }
    if (pal == 12) {
        if (i == 0)  return vec3(0.710, 0.494, 0.863);
        if (i == 1)  return vec3(1.0, 1.0, 1.0);
        return vec3(0.290, 0.506, 0.137);
    }
    if (pal == 13) {
        if (i == 0)  return vec3(0.0, 0.0, 0.0);
        if (i == 1)  return vec3(0.729, 0.729, 0.729);
        if (i == 2)  return vec3(1.0, 1.0, 1.0);
        if (i == 3)  return vec3(0.729, 0.957, 0.518);
        if (i == 4)  return vec3(1.0, 1.0, 1.0);
        if (i == 5)  return vec3(0.729, 0.729, 0.729);
        return vec3(0.0, 0.0, 0.0);
    }
    if (pal == 14) {
        if (i == 0)  return vec3(0.929, 0.471, 0.671);
        if (i == 1)  return vec3(0.992, 0.953, 0.298);
        if (i == 2)  return vec3(1.0, 1.0, 1.0);
        if (i == 3)  return vec3(0.682, 0.424, 0.753);
        return vec3(0.435, 0.616, 0.886);
    }
    if (pal == 15) {
        if (i == 0)  return vec3(0.0, 0.0, 0.0);
        if (i == 1)  return vec3(0.545, 0.271, 0.075);
        if (i == 2)  return vec3(0.955, 0.098, 0.082);
        if (i == 3)  return vec3(0.933, 0.455, 0.157);
        if (i == 4)  return vec3(0.976, 0.847, 0.196);
        if (i == 5)  return vec3(0.055, 0.502, 0.149);
        if (i == 6)  return vec3(0.075, 0.298, 0.996);
        return vec3(0.463, 0.004, 0.533);
    }
    if (pal == 16) {
        if (i == 0)  return vec3(0.353, 0.176, 0.075);
        if (i == 1)  return vec3(0.545, 0.271, 0.075);
        if (i == 2)  return vec3(0.847, 0.706, 0.549);
        if (i == 3)  return vec3(1.0, 1.0, 1.0);
        if (i == 4)  return vec3(0.847, 0.706, 0.549);
        if (i == 5)  return vec3(0.545, 0.271, 0.075);
        return vec3(0.353, 0.176, 0.075);
    }
    if (pal == 18) {
        if (i == 0)  return vec3(0.361, 0.235, 0.149);
        if (i == 1)  return vec3(0.627, 0.443, 0.318);
        if (i == 2)  return vec3(0.424, 0.776, 0.396);
        if (i == 3)  return vec3(0.580, 0.933, 0.557);
        return vec3(1.0, 0.953, 0.506);
    }
    if (pal == 19) {
        if (i == 0)  return vec3(0.886, 0.549, 0.0);
        if (i == 1)  return vec3(0.925, 0.804, 0.0);
        if (i == 2)  return vec3(1.0, 1.0, 1.0);
        if (i == 3)  return vec3(0.384, 0.682, 0.863);
        return vec3(0.125, 0.220, 0.337);
    }
    if (pal == 21) {
        if (i == 0)  return vec3(0.992, 0.545, 0.659);
        if (i == 1)  return vec3(0.984, 0.949, 1.0);
        if (i == 2)  return vec3(0.780, 0.420, 0.773);
        return vec3(0.561, 0.231, 0.463);
    }
    if (pal == 22) {
        if (i == 0)  return vec3(0.600, 0.776, 0.918);
        if (i == 1)  return vec3(0.976, 0.992, 0.918);
        if (i == 2)  return vec3(0.675, 0.867, 0.302);
        return vec3(0.396, 0.584, 0.200);
    }
    if (pal == 23) {
        if (i == 0)  return vec3(1.0, 0.969, 0.596);
        if (i == 1)  return vec3(1.0, 0.867, 0.804);
        if (i == 2)  return vec3(1.0, 0.922, 0.984);
        if (i == 3)  return vec3(1.0, 1.0, 1.0);
        if (i == 4)  return vec3(1.0, 0.922, 0.984);
        if (i == 5)  return vec3(1.0, 0.867, 0.804);
        return vec3(1.0, 0.969, 0.596);
    }
    if (pal == 24) {
        if (i == 0)  return vec3(0.498, 0.498, 0.498);
        if (i == 1)  return vec3(0.769, 0.769, 0.769);
        if (i == 2)  return vec3(0.616, 0.843, 0.918);
        return vec3(1.0, 1.0, 1.0);
    }
    if (pal == 25) {
        if (i == 0)  return vec3(0.498, 0.498, 0.498);
        if (i == 1)  return vec3(0.769, 0.769, 0.769);
        if (i == 2)  return vec3(0.992, 0.678, 0.784);
        return vec3(1.0, 1.0, 1.0);
    }
    if (pal == 26) {
        if (i == 0)  return vec3(0.961, 0.463, 0.580);
        if (i == 1)  return vec3(0.949, 0.639, 0.725);
        if (i == 2)  return vec3(0.812, 0.812, 0.812);
        if (i == 3)  return vec3(0.482, 0.882, 0.961);
        if (i == 4)  return vec3(0.243, 0.804, 0.980);
        return vec3(1.0, 0.957, 0.549);
    }
    if (pal == 27) {
        if (i == 0)  return vec3(0.996, 0.604, 0.808);
        if (i == 1)  return vec3(1.0, 0.325, 0.749);
        if (i == 2)  return vec3(0.125, 0.0, 0.267);
        if (i == 3)  return vec3(0.404, 0.376, 0.996);
        return vec3(0.557, 0.651, 1.0);
    }
    if (pal == 28) {
        if (i == 0)  return vec3(0.0, 0.0, 0.0);
        if (i == 1)  return vec3(0.600, 0.851, 0.918);
        if (i == 2)  return vec3(0.0, 0.635, 0.910);
        if (i == 3)  return vec3(0.710, 0.902, 0.114);
        if (i == 4)  return vec3(1.0, 1.0, 1.0);
        if (i == 5)  return vec3(1.0, 0.788, 0.055);
        if (i == 6)  return vec3(0.992, 0.400, 0.400);
        return vec3(1.0, 0.682, 0.788);
    }
    if (pal == 29) {
        if (i == 0)  return vec3(1.0, 0.412, 0.706);
        if (i == 1)  return vec3(0.894, 0.012, 0.012);
        if (i == 2)  return vec3(1.0, 0.549, 0.0);
        if (i == 3)  return vec3(1.0, 0.929, 0.0);
        if (i == 4)  return vec3(0.0, 0.502, 0.149);
        if (i == 5)  return vec3(0.0, 0.808, 0.820);
        if (i == 6)  return vec3(0.294, 0.0, 0.510);
        return vec3(0.561, 0.0, 1.0);
    }
    if (pal == 30) {
        if (i == 0)  return vec3(1.0, 0.584, 0.773);
        if (i == 1)  return vec3(0.584, 0.506, 1.0);
        return vec3(0.404, 0.851, 0.400);
    }
    if (pal == 31) {
        if (i == 0)  return vec3(1.0, 0.953, 0.267);
        if (i == 1)  return vec3(1.0, 1.0, 1.0);
        return vec3(0.957, 0.588, 0.133);
    }
    if (pal == 32) {
        if (i == 0)  return vec3(0.463, 0.796, 0.576);
        if (i == 1)  return vec3(0.706, 0.894, 0.796);
        if (i == 2)  return vec3(1.0, 1.0, 1.0);
        if (i == 3)  return vec3(0.910, 0.588, 0.706);
        return vec3(0.859, 0.259, 0.424);
    }
    if (pal == 35) {
        if (i == 0)  return vec3(0.969, 0.078, 0.729);
        if (i == 1)  return vec3(0.004, 0.839, 0.416);
        return vec3(0.082, 0.580, 0.965);
    }
    if (pal == 34) {
        if (i == 0)  return vec3(0.055, 0.482, 0.278);
        if (i == 1)  return vec3(1.0, 1.0, 1.0);
        return vec3(0.349, 0.224, 0.565);
    }
    if (pal == 17) return flagCustomColor(i);
    return vec3(0.955, 0.098, 0.082);
}

vec3 customColor(int i) {
    if (i == 0)  return vec3(0.955, 0.098, 0.082);
    if (i == 1)  return vec3(0.933, 0.455, 0.157);
    if (i == 2)  return vec3(0.976, 0.847, 0.196);
    if (i == 3)  return vec3(0.055, 0.502, 0.149);
    if (i == 4)  return vec3(0.0, 0.749, 0.749);
    if (i == 5)  return vec3(0.075, 0.298, 0.996);
    if (i == 6)  return vec3(0.463, 0.004, 0.533);
    if (i == 7)  return vec3(0.902, 0.0, 0.722);
    if (i == 8)  return vec3(1.0, 0.482, 0.643);
    if (i == 9)  return vec3(1.0, 1.0, 1.0);
    if (i == 10) return vec3(0.729, 0.729, 0.729);
    if (i == 11) return vec3(0.5, 0.5, 0.5);
    if (i == 12) return vec3(0.0, 0.0, 0.0);
    if (i == 13) return vec3(0.545, 0.271, 0.075);
    if (i == 14) return vec3(0.847, 0.706, 0.549);
    return vec3(0.824, 0.627, 0.961);
}

vec3 flagCustomColor(int i) {
    int customN = textureSize(customPalette, 0).x;
    if (customN >= 2) {
        float u = (float(i) + 0.5) / float(clamp(customN, 1, 16));
        return texture(customPalette, vec2(u, 0.5)).rgb;
    }
    return customColor(i);
}

vec3 flagGradient(int pal, float t) {
    int size = flagSize(pal);
    float s = clamp(t, 0.0, 0.9999) * float(size);
    int i = int(s);
    float f = fract(s);
    return oklabMixSrgb(flagColor(pal, i), flagColor(pal, min(i + 1, size - 1)), f);
}

vec3 avgFlagColorLoop(int pal) {
    vec3 tint = vec3(0.0);
    for (int i = 0; i < 16; i++) {
        if (i >= flagSize(pal)) break;
        tint += flagColor(pal, i);
    }
    return max(tint / float(flagSize(pal)), vec3(0.08));
}

vec3 avgFlagColorCappedLoop(int pal) {
    vec3 tint = vec3(0.0);
    for (int i = 0; i < 8; i++) {
        if (i >= flagSize(pal)) break;
        tint += flagColor(pal, i);
    }
    return max(tint / float(flagSize(pal)), vec3(0.08));
}


// ===== BEGIN GENERATED (tools/palette_tables_gen.py) =====
// Generated by tools/palette_tables_gen.py from palette data.

vec3 flagColor(int pal, int i) {
#if FLAG_ACCESSIBILITY == 1
    if (pal == 0) {
        if (i == 0)  return vec3(0.855869, 0.370308, 0.315296);
        if (i == 1)  return vec3(0.924816, 0.482499, 0.228252);
        if (i == 2)  return vec3(0.808403, 0.693525, 0.0);
        if (i == 3)  return vec3(0.203653, 0.585843, 0.241744);
        if (i == 4)  return vec3(0.268826, 0.43289, 0.817404);
        return vec3(0.570102, 0.276084, 0.627994);
    }
    if (pal == 1) {
        if (i == 0)  return vec3(0.855869, 0.370308, 0.315296);
        if (i == 1)  return vec3(0.924816, 0.482499, 0.228252);
        if (i == 2)  return vec3(0.808403, 0.693525, 0.0);
        if (i == 3)  return vec3(0.203653, 0.585843, 0.241744);
        if (i == 4)  return vec3(0.268826, 0.43289, 0.817404);
        return vec3(0.570102, 0.276084, 0.627994);
    }
    if (pal == 2) {
        if (i == 0)  return vec3(0.248961, 0.709229, 0.876128);
        if (i == 1)  return vec3(0.79591, 0.516122, 0.573652);
        if (i == 2)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 3)  return vec3(0.849267, 0.563324, 0.621315);
        return vec3(0.306287, 0.760097, 0.929673);
    }
    if (pal == 3) {
        if (i == 0)  return vec3(0.8061, 0.334653, 0.500557);
        if (i == 1)  return vec3(0.635287, 0.333927, 0.614435);
        return vec3(0.205501, 0.375924, 0.747907);
    }
    if (pal == 4) {
        if (i == 0)  return vec3(0.85808, 0.38152, 0.557388);
        if (i == 1)  return vec3(0.816502, 0.692913, 0.0);
        return vec3(0.0, 0.648767, 0.946412);
    }
    if (pal == 5) {
        if (i == 0)  return vec3(0.824385, 0.348595, 0.269527);
        if (i == 1)  return vec3(0.906498, 0.529642, 0.253306);
        if (i == 2)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 3)  return vec3(0.825598, 0.39224, 0.65083);
        return vec3(0.734353, 0.28626, 0.487744);
    }
    if (pal == 6) {
        if (i == 0)  return vec3(0.77856, 0.755047, 0.177386);
        if (i == 1)  return vec3(0.677779, 0.677779, 0.677779);
        if (i == 2)  return vec3(0.638702, 0.417091, 0.821785);
        return vec3(0.358091, 0.358091, 0.358091);
    }
    if (pal == 7) {
        if (i == 0)  return vec3(0.238932, 0.238932, 0.238932);
        if (i == 1)  return vec3(0.60288, 0.60288, 0.60288);
        if (i == 2)  return vec3(0.76291, 0.76291, 0.76291);
        return vec3(0.627471, 0.290806, 0.619507);
    }
    if (pal == 8) {
        if (i == 0)  return vec3(0.285677, 0.652639, 0.297107);
        if (i == 1)  return vec3(0.554558, 0.719374, 0.376181);
        if (i == 2)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 3)  return vec3(0.612101, 0.612101, 0.612101);
        return vec3(0.238932, 0.238932, 0.238932);
    }
    if (pal == 9) {
        if (i == 0)  return vec3(0.855869, 0.370308, 0.315296);
        if (i == 1)  return vec3(0.924816, 0.482499, 0.228252);
        if (i == 2)  return vec3(0.808403, 0.693525, 0.0);
        if (i == 3)  return vec3(0.203653, 0.585843, 0.241744);
        if (i == 4)  return vec3(0.268826, 0.43289, 0.817404);
        return vec3(0.570102, 0.276084, 0.627994);
    }
    if (pal == 10) {
        if (i == 0)  return vec3(0.819291, 0.692445, 0.0);
        return vec3(0.565843, 0.330423, 0.716243);
    }
    if (pal == 11) {
        if (i == 0)  return vec3(0.919483, 0.428148, 0.587068);
        if (i == 1)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 2)  return vec3(0.69669, 0.384997, 0.747235);
        if (i == 3)  return vec3(0.238932, 0.238932, 0.238932);
        return vec3(0.324953, 0.410681, 0.8101);
    }
    if (pal == 12) {
        if (i == 0)  return vec3(0.691731, 0.476818, 0.843425);
        if (i == 1)  return vec3(0.76291, 0.76291, 0.76291);
        return vec3(0.354657, 0.577162, 0.213141);
    }
    if (pal == 13) {
        if (i == 0)  return vec3(0.238932, 0.238932, 0.238932);
        if (i == 1)  return vec3(0.642275, 0.642275, 0.642275);
        if (i == 2)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 3)  return vec3(0.552984, 0.766479, 0.341355);
        if (i == 4)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 5)  return vec3(0.642275, 0.642275, 0.642275);
        return vec3(0.238932, 0.238932, 0.238932);
    }
    if (pal == 14) {
        if (i == 0)  return vec3(0.882542, 0.431751, 0.630625);
        if (i == 1)  return vec3(0.786534, 0.752241, 0.169787);
        if (i == 2)  return vec3(0.677779, 0.677779, 0.677779);
        if (i == 3)  return vec3(0.697654, 0.438252, 0.769085);
        return vec3(0.424289, 0.604419, 0.87321);
    }
    if (pal == 15) {
        if (i == 0)  return vec3(0.238932, 0.238932, 0.238932);
        if (i == 1)  return vec3(0.672122, 0.380348, 0.20277);
        if (i == 2)  return vec3(0.855869, 0.370308, 0.315296);
        if (i == 3)  return vec3(0.924816, 0.482499, 0.228252);
        if (i == 4)  return vec3(0.808403, 0.693525, 0.0);
        if (i == 5)  return vec3(0.203653, 0.585843, 0.241744);
        if (i == 6)  return vec3(0.268826, 0.43289, 0.817404);
        return vec3(0.570102, 0.276084, 0.627994);
    }
    if (pal == 16) {
        if (i == 0)  return vec3(0.546637, 0.343752, 0.24102);
        if (i == 1)  return vec3(0.69678, 0.40172, 0.22418);
        if (i == 2)  return vec3(0.753964, 0.617654, 0.465208);
        if (i == 3)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 4)  return vec3(0.753964, 0.617654, 0.465208);
        if (i == 5)  return vec3(0.672122, 0.380348, 0.20277);
        return vec3(0.52305, 0.323025, 0.221321);
    }
    if (pal == 18) {
        if (i == 0)  return vec3(0.527075, 0.385054, 0.291396);
        if (i == 1)  return vec3(0.672243, 0.484153, 0.356991);
        if (i == 2)  return vec3(0.367351, 0.714128, 0.341101);
        if (i == 3)  return vec3(0.478616, 0.823511, 0.458084);
        return vec3(0.742072, 0.694601, 0.25021);
    }
    if (pal == 19) {
        if (i == 0)  return vec3(0.845653, 0.513111, 0.0);
        if (i == 1)  return vec3(0.781443, 0.675803, 0.0);
        if (i == 2)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 3)  return vec3(0.344252, 0.640599, 0.81887);
        return vec3(0.292068, 0.399777, 0.534496);
    }
    if (pal == 21) {
        if (i == 0)  return vec3(0.909808, 0.475266, 0.588989);
        if (i == 1)  return vec3(0.746655, 0.746655, 0.746655);
        if (i == 2)  return vec3(0.771679, 0.420261, 0.7646);
        return vec3(0.679198, 0.332426, 0.570491);
    }
    if (pal == 22) {
        if (i == 0)  return vec3(0.505103, 0.675659, 0.812659);
        if (i == 1)  return vec3(0.74784, 0.768682, 0.669023);
        if (i == 2)  return vec3(0.572811, 0.73675, 0.252734);
        return vec3(0.420945, 0.611442, 0.228068);
    }
    if (pal == 23) {
        if (i == 0)  return vec3(0.788753, 0.75721, 0.397709);
        if (i == 1)  return vec3(0.787025, 0.663302, 0.604594);
        if (i == 2)  return vec3(0.658298, 0.574925, 0.641815);
        if (i == 3)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 4)  return vec3(0.72235, 0.636697, 0.705309);
        if (i == 5)  return vec3(0.85429, 0.727449, 0.667299);
        return vec3(0.736575, 0.704842, 0.347827);
    }
    if (pal == 24) {
        if (i == 0)  return vec3(0.534736, 0.534736, 0.534736);
        if (i == 1)  return vec3(0.660387, 0.660387, 0.660387);
        if (i == 2)  return vec3(0.548778, 0.771819, 0.8452);
        return vec3(0.660505, 0.660505, 0.660505);
    }
    if (pal == 25) {
        if (i == 0)  return vec3(0.534736, 0.534736, 0.534736);
        if (i == 1)  return vec3(0.660387, 0.660387, 0.660387);
        if (i == 2)  return vec3(0.812293, 0.518462, 0.620287);
        return vec3(0.76291, 0.76291, 0.76291);
    }
    if (pal == 26) {
        if (i == 0)  return vec3(0.913368, 0.423102, 0.540871);
        if (i == 1)  return vec3(0.877595, 0.575581, 0.660385);
        if (i == 2)  return vec3(0.718541, 0.718541, 0.718541);
        if (i == 3)  return vec3(0.316111, 0.714878, 0.790505);
        if (i == 4)  return vec3(0.0, 0.612244, 0.778124);
        return vec3(0.794059, 0.750909, 0.353429);
    }
    if (pal == 27) {
        if (i == 0)  return vec3(0.888307, 0.510524, 0.709706);
        if (i == 1)  return vec3(0.813268, 0.380706, 0.63703);
        if (i == 2)  return vec3(0.336297, 0.279779, 0.541358);
        if (i == 3)  return vec3(0.456922, 0.474303, 0.898541);
        return vec3(0.50841, 0.598861, 0.941324);
    }
    if (pal == 28) {
        if (i == 0)  return vec3(0.238932, 0.238932, 0.238932);
        if (i == 1)  return vec3(0.477445, 0.72106, 0.785471);
        if (i == 2)  return vec3(0.0, 0.622083, 0.895868);
        if (i == 3)  return vec3(0.603522, 0.746054, 0.249422);
        if (i == 4)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 5)  return vec3(0.841183, 0.656076, 0.0);
        if (i == 6)  return vec3(0.916638, 0.414318, 0.407143);
        return vec3(0.870213, 0.56656, 0.669621);
    }
    if (pal == 29) {
        if (i == 0)  return vec3(0.890872, 0.427455, 0.65088);
        if (i == 1)  return vec3(0.834323, 0.352376, 0.297647);
        if (i == 2)  return vec3(0.901562, 0.507883, 0.124017);
        if (i == 3)  return vec3(0.792368, 0.739151, 0.142746);
        if (i == 4)  return vec3(0.19961, 0.585847, 0.243562);
        if (i == 5)  return vec3(0.0, 0.729196, 0.741923);
        if (i == 6)  return vec3(0.459691, 0.294097, 0.690662);
        return vec3(0.564623, 0.408588, 0.825279);
    }
    if (pal == 30) {
        if (i == 0)  return vec3(0.898831, 0.49697, 0.682373);
        if (i == 1)  return vec3(0.569525, 0.505727, 0.942576);
        return vec3(0.380325, 0.742556, 0.374493);
    }
    if (pal == 31) {
        if (i == 0)  return vec3(0.790915, 0.751498, 0.16715);
        if (i == 1)  return vec3(0.677779, 0.677779, 0.677779);
        return vec3(0.882889, 0.527678, 0.0);
    }
    if (pal == 32) {
        if (i == 0)  return vec3(0.388471, 0.717093, 0.503625);
        if (i == 1)  return vec3(0.578462, 0.759542, 0.666118);
        if (i == 2)  return vec3(0.634819, 0.634819, 0.634819);
        if (i == 3)  return vec3(0.793953, 0.486216, 0.601162);
        return vec3(0.825086, 0.339416, 0.453329);
    }
    if (pal == 34) {
        if (i == 0)  return vec3(0.196713, 0.572411, 0.358432);
        if (i == 1)  return vec3(0.76291, 0.76291, 0.76291);
        return vec3(0.481141, 0.359691, 0.723106);
    }
    if (pal == 35) {
        if (i == 0)  return vec3(0.82017, 0.394447, 0.663549);
        if (i == 1)  return vec3(0.268886, 0.736737, 0.422072);
        return vec3(0.191838, 0.584508, 0.93132);
    }
#elif FLAG_ACCESSIBILITY == 2
    if (pal == 0) {
        if (i == 0)  return vec3(0.838599, 0.377006, 0.393385);
        if (i == 1)  return vec3(0.962482, 0.517614, 0.349485);
        if (i == 2)  return vec3(0.819156, 0.775566, 0.263599);
        if (i == 3)  return vec3(0.0, 0.596499, 0.386062);
        if (i == 4)  return vec3(0.041911, 0.41195, 0.72412);
        return vec3(0.49665, 0.187867, 0.476231);
    }
    if (pal == 1) {
        if (i == 0)  return vec3(0.838599, 0.377006, 0.393385);
        if (i == 1)  return vec3(0.962482, 0.517614, 0.349485);
        if (i == 2)  return vec3(0.819156, 0.775566, 0.263599);
        if (i == 3)  return vec3(0.0, 0.596499, 0.386062);
        if (i == 4)  return vec3(0.041911, 0.41195, 0.72412);
        return vec3(0.49665, 0.187867, 0.476231);
    }
    if (pal == 2) {
        if (i == 0)  return vec3(0.247248, 0.709589, 0.875232);
        if (i == 1)  return vec3(0.747913, 0.475356, 0.540024);
        if (i == 2)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 3)  return vec3(0.84409, 0.560254, 0.62604);
        return vec3(0.350171, 0.803112, 0.973549);
    }
    if (pal == 3) {
        if (i == 0)  return vec3(0.790382, 0.350501, 0.502514);
        if (i == 1)  return vec3(0.600631, 0.277051, 0.526303);
        return vec3(0.170422, 0.504123, 0.825314);
    }
    if (pal == 4) {
        if (i == 0)  return vec3(0.842722, 0.396616, 0.555995);
        if (i == 1)  return vec3(0.766953, 0.712244, 0.184343);
        return vec3(0.0, 0.657025, 0.91527);
    }
    if (pal == 5) {
        if (i == 0)  return vec3(0.809336, 0.354278, 0.348807);
        if (i == 1)  return vec3(0.918102, 0.51889, 0.287815);
        if (i == 2)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 3)  return vec3(0.820748, 0.403466, 0.624138);
        return vec3(0.691316, 0.275457, 0.453173);
    }
    if (pal == 6) {
        if (i == 0)  return vec3(0.710991, 0.776474, 0.293128);
        if (i == 1)  return vec3(0.631982, 0.631982, 0.631982);
        if (i == 2)  return vec3(0.690259, 0.405249, 0.747109);
        return vec3(0.358091, 0.358091, 0.358091);
    }
    if (pal == 7) {
        if (i == 0)  return vec3(0.238932, 0.238932, 0.238932);
        if (i == 1)  return vec3(0.60288, 0.60288, 0.60288);
        if (i == 2)  return vec3(0.76291, 0.76291, 0.76291);
        return vec3(0.641448, 0.294294, 0.569925);
    }
    if (pal == 8) {
        if (i == 0)  return vec3(0.0, 0.664095, 0.43972);
        if (i == 1)  return vec3(0.48445, 0.766484, 0.478154);
        if (i == 2)  return vec3(0.598203, 0.598203, 0.598203);
        if (i == 3)  return vec3(0.733252, 0.733252, 0.733252);
        return vec3(0.238932, 0.238932, 0.238932);
    }
    if (pal == 9) {
        if (i == 0)  return vec3(0.838599, 0.377006, 0.393385);
        if (i == 1)  return vec3(0.962482, 0.517614, 0.349485);
        if (i == 2)  return vec3(0.819156, 0.775566, 0.263599);
        if (i == 3)  return vec3(0.0, 0.596499, 0.386062);
        if (i == 4)  return vec3(0.041911, 0.41195, 0.72412);
        return vec3(0.49665, 0.187867, 0.476231);
    }
    if (pal == 10) {
        if (i == 0)  return vec3(0.770447, 0.711613, 0.182896);
        return vec3(0.608518, 0.321675, 0.646741);
    }
    if (pal == 11) {
        if (i == 0)  return vec3(0.902072, 0.443175, 0.591298);
        if (i == 1)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 2)  return vec3(0.721947, 0.383571, 0.686297);
        if (i == 3)  return vec3(0.238932, 0.238932, 0.238932);
        return vec3(0.264905, 0.433353, 0.787591);
    }
    if (pal == 12) {
        if (i == 0)  return vec3(0.746586, 0.457087, 0.787625);
        if (i == 1)  return vec3(0.76291, 0.76291, 0.76291);
        return vec3(0.202528, 0.596017, 0.322104);
    }
    if (pal == 13) {
        if (i == 0)  return vec3(0.238932, 0.238932, 0.238932);
        if (i == 1)  return vec3(0.642275, 0.642275, 0.642275);
        if (i == 2)  return vec3(0.510614, 0.510614, 0.510614);
        if (i == 3)  return vec3(0.446273, 0.806092, 0.46782);
        if (i == 4)  return vec3(0.620668, 0.620668, 0.620668);
        if (i == 5)  return vec3(0.756954, 0.756954, 0.756954);
        return vec3(0.238932, 0.238932, 0.238932);
    }
    if (pal == 14) {
        if (i == 0)  return vec3(0.880015, 0.436304, 0.620329);
        if (i == 1)  return vec3(0.720851, 0.773548, 0.285435);
        if (i == 2)  return vec3(0.631982, 0.631982, 0.631982);
        if (i == 3)  return vec3(0.729264, 0.417949, 0.713619);
        return vec3(0.408128, 0.67131, 0.913836);
    }
    if (pal == 15) {
        if (i == 0)  return vec3(0.238932, 0.238932, 0.238932);
        if (i == 1)  return vec3(0.680866, 0.371282, 0.234671);
        if (i == 2)  return vec3(0.877251, 0.409372, 0.423716);
        if (i == 3)  return vec3(1.0, 0.553726, 0.385769);
        if (i == 4)  return vec3(0.590808, 0.545068, 0.0);
        if (i == 5)  return vec3(0.0, 0.506712, 0.306923);
        if (i == 6)  return vec3(0.215398, 0.533322, 0.861501);
        return vec3(0.615997, 0.294111, 0.590711);
    }
    if (pal == 16) {
        if (i == 0)  return vec3(0.552629, 0.337691, 0.261338);
        if (i == 1)  return vec3(0.739515, 0.421741, 0.283108);
        if (i == 2)  return vec3(0.755556, 0.616776, 0.46616);
        if (i == 3)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 4)  return vec3(0.755556, 0.616776, 0.46616);
        if (i == 5)  return vec3(0.680866, 0.371282, 0.234671);
        return vec3(0.498185, 0.290391, 0.216486);
    }
    if (pal == 18) {
        if (i == 0)  return vec3(0.532071, 0.381294, 0.300335);
        if (i == 1)  return vec3(0.692663, 0.491818, 0.380547);
        if (i == 2)  return vec3(0.231262, 0.759444, 0.511612);
        if (i == 3)  return vec3(0.0, 0.615031, 0.386195);
        return vec3(0.745665, 0.7679, 0.336511);
    }
    if (pal == 19) {
        if (i == 0)  return vec3(0.839995, 0.515074, 0.079151);
        if (i == 1)  return vec3(0.763555, 0.730314, 0.211785);
        if (i == 2)  return vec3(0.623491, 0.623491, 0.623491);
        if (i == 3)  return vec3(0.250496, 0.569394, 0.729201);
        return vec3(0.266617, 0.407766, 0.527099);
    }
    if (pal == 21) {
        if (i == 0)  return vec3(0.907793, 0.475349, 0.597333);
        if (i == 1)  return vec3(0.746655, 0.746655, 0.746655);
        if (i == 2)  return vec3(0.788131, 0.422517, 0.710497);
        return vec3(0.660801, 0.302606, 0.518769);
    }
    if (pal == 22) {
        if (i == 0)  return vec3(0.490552, 0.681084, 0.804506);
        if (i == 1)  return vec3(0.711503, 0.786965, 0.62422);
        if (i == 2)  return vec3(0.455726, 0.742179, 0.37179);
        return vec3(0.275281, 0.60989, 0.310209);
    }
    if (pal == 23) {
        if (i == 0)  return vec3(0.74367, 0.77328, 0.419752);
        if (i == 1)  return vec3(0.786586, 0.605216, 0.543371);
        if (i == 2)  return vec3(0.641122, 0.490514, 0.590718);
        if (i == 3)  return vec3(0.76291, 0.76291, 0.76291);
        if (i == 4)  return vec3(0.749843, 0.59175, 0.696266);
        if (i == 5)  return vec3(0.901257, 0.711867, 0.647235);
        return vec3(0.660838, 0.688223, 0.339718);
    }
    if (pal == 24) {
        if (i == 0)  return vec3(0.534736, 0.534736, 0.534736);
        if (i == 1)  return vec3(0.66625, 0.66625, 0.66625);
        if (i == 2)  return vec3(0.373037, 0.582217, 0.654815);
        return vec3(0.76291, 0.76291, 0.76291);
    }
    if (pal == 25) {
        if (i == 0)  return vec3(0.534736, 0.534736, 0.534736);
        if (i == 1)  return vec3(0.66625, 0.66625, 0.66625);
        if (i == 2)  return vec3(0.748178, 0.461419, 0.55912);
        return vec3(0.76291, 0.76291, 0.76291);
    }
    if (pal == 26) {
        if (i == 0)  return vec3(0.897988, 0.434029, 0.557734);
        if (i == 1)  return vec3(0.928367, 0.621064, 0.708312);
        if (i == 2)  return vec3(0.573197, 0.573197, 0.573197);
        if (i == 3)  return vec3(0.35705, 0.742088, 0.837567);
        if (i == 4)  return vec3(0.0, 0.608447, 0.777474);
        return vec3(0.74701, 0.768089, 0.377267);
    }
    if (pal == 27) {
        if (i == 0)  return vec3(0.895323, 0.508842, 0.693031);
        if (i == 1)  return vec3(0.769996, 0.359826, 0.577446);
        if (i == 2)  return vec3(0.365533, 0.269271, 0.526214);
        if (i == 3)  return vec3(0.447264, 0.484093, 0.877975);
        return vec3(0.485594, 0.646552, 0.977035);
    }
    if (pal == 28) {
        if (i == 0)  return vec3(0.238932, 0.238932, 0.238932);
        if (i == 1)  return vec3(0.481016, 0.719111, 0.792232);
        if (i == 2)  return vec3(0.0, 0.586807, 0.834877);
        if (i == 3)  return vec3(0.504599, 0.766458, 0.379263);
        if (i == 4)  return vec3(0.595411, 0.595411, 0.595411);
        if (i == 5)  return vec3(0.805102, 0.671821, 0.121387);
        if (i == 6)  return vec3(0.896061, 0.424411, 0.468813);
        return vec3(0.907023, 0.598322, 0.69971);
    }
    if (pal == 29) {
        if (i == 0)  return vec3(0.880177, 0.440631, 0.635161);
        if (i == 1)  return vec3(0.795628, 0.341074, 0.358932);
        if (i == 2)  return vec3(0.896258, 0.508093, 0.220376);
        if (i == 3)  return vec3(0.737818, 0.768116, 0.272135);
        if (i == 4)  return vec3(0.0, 0.596338, 0.387547);
        if (i == 5)  return vec3(0.0, 0.721921, 0.787528);
        if (i == 6)  return vec3(0.519229, 0.278528, 0.618477);
        return vec3(0.645186, 0.405148, 0.76744);
    }
    if (pal == 30) {
        if (i == 0)  return vec3(0.90327, 0.496014, 0.670514);
        if (i == 1)  return vec3(0.576645, 0.47488, 0.876367);
        return vec3(0.203, 0.754762, 0.516252);
    }
    if (pal == 31) {
        if (i == 0)  return vec3(0.726112, 0.772743, 0.282465);
        if (i == 1)  return vec3(0.631982, 0.631982, 0.631982);
        return vec3(0.791467, 0.457078, 0.0);
    }
    if (pal == 32) {
        if (i == 0)  return vec3(0.286494, 0.724918, 0.587921);
        if (i == 1)  return vec3(0.593292, 0.807447, 0.749919);
        if (i == 2)  return vec3(0.63766, 0.63766, 0.63766);
        if (i == 3)  return vec3(0.727439, 0.427083, 0.536282);
        return vec3(0.970357, 0.493608, 0.610281);
    }
    if (pal == 34) {
        if (i == 0)  return vec3(0.0, 0.579781, 0.446053);
        if (i == 1)  return vec3(0.76291, 0.76291, 0.76291);
        return vec3(0.539504, 0.337831, 0.681464);
    }
    if (pal == 35) {
        if (i == 0)  return vec3(0.817228, 0.40488, 0.633555);
        if (i == 1)  return vec3(0.06666, 0.776588, 0.583352);
        return vec3(0.051913, 0.589297, 0.876971);
    }
#endif
    return flagColorBase(pal, i);
}

vec3 avgFlagColor(int pal) {
#if FLAG_ACCESSIBILITY == 1
    if (pal == 0) return vec3(0.605278194, 0.473524839, 0.371781677);
    if (pal == 1) return vec3(0.605278194, 0.473524839, 0.371781677);
    if (pal == 2) return vec3(0.592666984, 0.662336409, 0.752735555);
    if (pal == 3) return vec3(0.548962653, 0.348167986, 0.620966375);
    if (pal == 4) return vec3(0.558193982, 0.574400008, 0.501266658);
    if (pal == 5) return vec3(0.810748756, 0.463929355, 0.48486343);
    if (pal == 6) return vec3(0.613283038, 0.552002013, 0.508760214);
    if (pal == 7) return vec3(0.558048248, 0.47388202, 0.556057274);
    if (pal == 8) return vec3(0.490835577, 0.597191215, 0.457446188);
    if (pal == 9) return vec3(0.605278194, 0.473524839, 0.371781677);
    if (pal == 10) return vec3(0.692566991, 0.511433959, 0.358121514);
    if (pal == 11) return vec3(0.588593602, 0.445133597, 0.629248977);
    if (pal == 12) return vec3(0.603099346, 0.605629981, 0.606491983);
    if (pal == 13) return vec3(0.548745394, 0.579244673, 0.518512666);
    if (pal == 14) return vec3(0.693759561, 0.580888391, 0.624097228);
    if (pal == 15) return vec3(0.567840397, 0.432553619, 0.334049016);
    if (pal == 16) return vec3(0.672775269, 0.492437601, 0.368945301);
    if (pal == 18) return vec3(0.557471395, 0.620289445, 0.339556396);
    if (pal == 19) return vec3(0.60526526, 0.598439991, 0.423255205);
    if (pal == 21) return vec3(0.776834965, 0.493651986, 0.66768378);
    if (pal == 22) return vec3(0.561674774, 0.69813323, 0.490621001);
    if (pal == 23) return vec3(0.758600175, 0.689619362, 0.589637637);
    if (pal == 24) return vec3(0.601101518, 0.656861722, 0.675207019);
    if (pal == 25) return vec3(0.692581534, 0.619123697, 0.644580007);
    if (pal == 26) return vec3(0.603278995, 0.632542431, 0.640309215);
    if (pal == 27) return vec3(0.600640833, 0.448834598, 0.74559176);
    if (pal == 28) return vec3(0.588855386, 0.590999126, 0.501170874);
    if (pal == 29) return vec3(0.580381095, 0.505574107, 0.464589506);
    if (pal == 30) return vec3(0.616226971, 0.581750989, 0.66648066);
    if (pal == 31) return vec3(0.783860981, 0.652318299, 0.281643003);
    if (pal == 32) return vec3(0.644158185, 0.587417245, 0.571810603);
    if (pal == 34) return vec3(0.48025465, 0.565003991, 0.61481601);
    if (pal == 35) return vec3(0.42696467, 0.571897328, 0.67231369);
#elif FLAG_ACCESSIBILITY == 2
    if (pal == 0) return vec3(0.52646631, 0.477750331, 0.432147026);
    if (pal == 1) return vec3(0.52646631, 0.477750331, 0.432147026);
    if (pal == 2) return vec3(0.59046638, 0.662244201, 0.755550981);
    if (pal == 3) return vec3(0.520478308, 0.377225012, 0.618043661);
    if (pal == 4) return vec3(0.53655833, 0.588628352, 0.551869333);
    if (pal == 5) return vec3(0.800482392, 0.463000208, 0.49536863);
    if (pal == 6) return vec3(0.597830772, 0.542949021, 0.507577538);
    if (pal == 7) return vec3(0.561542511, 0.474754006, 0.543661773);
    if (pal == 8) return vec3(0.41096741, 0.600193143, 0.497652203);
    if (pal == 9) return vec3(0.52646631, 0.477750331, 0.432147026);
    if (pal == 10) return vec3(0.68948251, 0.516644001, 0.414818496);
    if (pal == 11) return vec3(0.578153193, 0.452388197, 0.613405585);
    if (pal == 12) return vec3(0.570674658, 0.605338037, 0.62421298);
    if (pal == 13) return vec3(0.493521124, 0.544923842, 0.496599227);
    if (pal == 14) return vec3(0.674048066, 0.586218596, 0.63304019);
    if (pal == 15) return vec3(0.527406514, 0.431565613, 0.380277872);
    if (pal == 16) return vec3(0.677888215, 0.488223881, 0.384404719);
    if (pal == 18) return vec3(0.440332234, 0.603097379, 0.383039981);
    if (pal == 19) return vec3(0.548830807, 0.569207788, 0.434145391);
    if (pal == 21) return vec3(0.775844991, 0.486781746, 0.643313468);
    if (pal == 22) return vec3(0.483265519, 0.705029488, 0.527681231);
    if (pal == 23) return vec3(0.749460876, 0.660537124, 0.571424305);
    if (pal == 24) return vec3(0.584233224, 0.636528254, 0.654677749);
    if (pal == 25) return vec3(0.678018451, 0.606328726, 0.630753994);
    if (pal == 26) return vec3(0.58393532, 0.624485672, 0.638591826);
    if (pal == 27) return vec3(0.592741966, 0.453716815, 0.730340183);
    if (pal == 28) return vec3(0.553517997, 0.575159132, 0.516328096);
    if (pal == 29) return vec3(0.559287012, 0.507481098, 0.505949497);
    if (pal == 30) return vec3(0.560971677, 0.575218678, 0.687711);
    if (pal == 31) return vec3(0.716520309, 0.620600998, 0.30481568);
    if (pal == 32) return vec3(0.643048406, 0.618143201, 0.624412656);
    if (pal == 34) return vec3(0.43413797, 0.560173988, 0.630142391);
    if (pal == 35) return vec3(0.311933666, 0.590255022, 0.697959363);
#else
    if (pal == 0) return vec3(0.576166689, 0.367333323, 0.352166653);
    if (pal == 1) return vec3(0.576166689, 0.367333323, 0.352166653);
    if (pal == 2) return vec3(0.727200031, 0.788399994, 0.880800068);
    if (pal == 3) return vec3(0.483666658, 0.179333329, 0.561999977);
    if (pal == 4) return vec3(0.707000017, 0.556666672, 0.515000045);
    if (pal == 5) return vec3(0.862599969, 0.430600017, 0.4736);
    if (pal == 6) return vec3(0.687250018, 0.612749994, 0.540250003);
    if (pal == 7) return vec3(0.537249982, 0.411749989, 0.537249982);
    if (pal == 8) return vec3(0.511399984, 0.627400041, 0.479399979);
    if (pal == 9) return vec3(0.576166689, 0.367333323, 0.352166653);
    if (pal == 10) return vec3(0.737500012, 0.423500001, 0.333499998);
    if (pal == 11) return vec3(0.588999987, 0.359200001, 0.643000007);
    if (pal == 12) return vec3(0.666666687, 0.666666687, 0.666666627);
    if (pal == 13) return vec3(0.598142803, 0.630714297, 0.567999959);
    if (pal == 14) return vec3(0.807600021, 0.692799985, 0.721599996);
    if (pal == 15) return vec3(0.500250041, 0.309374988, 0.273499995);
    if (pal == 16) return vec3(0.64142859, 0.472285688, 0.342571467);
    if (pal == 18) return vec3(0.598399997, 0.668000042, 0.385200024);
    if (pal == 19) return vec3(0.663999975, 0.651000023, 0.439999968);
    if (pal == 21) return vec3(0.829249978, 0.536249995, 0.723749995);
    if (pal == 22) return vec3(0.661749959, 0.804749966, 0.584500015);
    if (pal == 23) return vec3(1.0, 0.930857122, 0.824000001);
    if (pal == 24) return vec3(0.720749974, 0.777499974, 0.796249986);
    if (pal == 25) return vec3(0.814749956, 0.736249983, 0.76274997);
    if (pal == 26) return vec3(0.741166651, 0.759500027, 0.767833412);
    if (pal == 27) return vec3(0.616400003, 0.391200006, 0.763999999);
    if (pal == 28) return vec3(0.662750006, 0.657250047, 0.523124993);
    if (pal == 29) return vec3(0.593625009, 0.401500016, 0.399625003);
    if (pal == 30) return vec3(0.662666678, 0.647000015, 0.724333346);
    if (pal == 31) return vec3(0.985666692, 0.847000062, 0.466666669);
    if (pal == 32) return vec3(0.787599981, 0.707400024, 0.700399995);
    if (pal == 34) return vec3(0.467999965, 0.568666637, 0.614333332);
    if (pal == 35) return vec3(0.351666659, 0.498999983, 0.703333318);
#endif
    return avgFlagColorLoop(pal);
}

// avgFlagColor8 matches avgFlagColor within the 8-stripe Nether cap.
vec3 avgFlagColor8(int pal) {
#if FLAG_ACCESSIBILITY == 1
    if (pal == 0) return vec3(0.605278194, 0.473524839, 0.371781677);
    if (pal == 1) return vec3(0.605278194, 0.473524839, 0.371781677);
    if (pal == 2) return vec3(0.592666984, 0.662336409, 0.752735555);
    if (pal == 3) return vec3(0.548962653, 0.348167986, 0.620966375);
    if (pal == 4) return vec3(0.558193982, 0.574400008, 0.501266658);
    if (pal == 5) return vec3(0.810748756, 0.463929355, 0.48486343);
    if (pal == 6) return vec3(0.613283038, 0.552002013, 0.508760214);
    if (pal == 7) return vec3(0.558048248, 0.47388202, 0.556057274);
    if (pal == 8) return vec3(0.490835577, 0.597191215, 0.457446188);
    if (pal == 9) return vec3(0.605278194, 0.473524839, 0.371781677);
    if (pal == 10) return vec3(0.692566991, 0.511433959, 0.358121514);
    if (pal == 11) return vec3(0.588593602, 0.445133597, 0.629248977);
    if (pal == 12) return vec3(0.603099346, 0.605629981, 0.606491983);
    if (pal == 13) return vec3(0.548745394, 0.579244673, 0.518512666);
    if (pal == 14) return vec3(0.693759561, 0.580888391, 0.624097228);
    if (pal == 15) return vec3(0.567840397, 0.432553619, 0.334049016);
    if (pal == 16) return vec3(0.672775269, 0.492437601, 0.368945301);
    if (pal == 18) return vec3(0.557471395, 0.620289445, 0.339556396);
    if (pal == 19) return vec3(0.60526526, 0.598439991, 0.423255205);
    if (pal == 21) return vec3(0.776834965, 0.493651986, 0.66768378);
    if (pal == 22) return vec3(0.561674774, 0.69813323, 0.490621001);
    if (pal == 23) return vec3(0.758600175, 0.689619362, 0.589637637);
    if (pal == 24) return vec3(0.601101518, 0.656861722, 0.675207019);
    if (pal == 25) return vec3(0.692581534, 0.619123697, 0.644580007);
    if (pal == 26) return vec3(0.603278995, 0.632542431, 0.640309215);
    if (pal == 27) return vec3(0.600640833, 0.448834598, 0.74559176);
    if (pal == 28) return vec3(0.588855386, 0.590999126, 0.501170874);
    if (pal == 29) return vec3(0.580381095, 0.505574107, 0.464589506);
    if (pal == 30) return vec3(0.616226971, 0.581750989, 0.66648066);
    if (pal == 31) return vec3(0.783860981, 0.652318299, 0.281643003);
    if (pal == 32) return vec3(0.644158185, 0.587417245, 0.571810603);
    if (pal == 34) return vec3(0.48025465, 0.565003991, 0.61481601);
    if (pal == 35) return vec3(0.42696467, 0.571897328, 0.67231369);
#elif FLAG_ACCESSIBILITY == 2
    if (pal == 0) return vec3(0.52646631, 0.477750331, 0.432147026);
    if (pal == 1) return vec3(0.52646631, 0.477750331, 0.432147026);
    if (pal == 2) return vec3(0.59046638, 0.662244201, 0.755550981);
    if (pal == 3) return vec3(0.520478308, 0.377225012, 0.618043661);
    if (pal == 4) return vec3(0.53655833, 0.588628352, 0.551869333);
    if (pal == 5) return vec3(0.800482392, 0.463000208, 0.49536863);
    if (pal == 6) return vec3(0.597830772, 0.542949021, 0.507577538);
    if (pal == 7) return vec3(0.561542511, 0.474754006, 0.543661773);
    if (pal == 8) return vec3(0.41096741, 0.600193143, 0.497652203);
    if (pal == 9) return vec3(0.52646631, 0.477750331, 0.432147026);
    if (pal == 10) return vec3(0.68948251, 0.516644001, 0.414818496);
    if (pal == 11) return vec3(0.578153193, 0.452388197, 0.613405585);
    if (pal == 12) return vec3(0.570674658, 0.605338037, 0.62421298);
    if (pal == 13) return vec3(0.493521124, 0.544923842, 0.496599227);
    if (pal == 14) return vec3(0.674048066, 0.586218596, 0.63304019);
    if (pal == 15) return vec3(0.527406514, 0.431565613, 0.380277872);
    if (pal == 16) return vec3(0.677888215, 0.488223881, 0.384404719);
    if (pal == 18) return vec3(0.440332234, 0.603097379, 0.383039981);
    if (pal == 19) return vec3(0.548830807, 0.569207788, 0.434145391);
    if (pal == 21) return vec3(0.775844991, 0.486781746, 0.643313468);
    if (pal == 22) return vec3(0.483265519, 0.705029488, 0.527681231);
    if (pal == 23) return vec3(0.749460876, 0.660537124, 0.571424305);
    if (pal == 24) return vec3(0.584233224, 0.636528254, 0.654677749);
    if (pal == 25) return vec3(0.678018451, 0.606328726, 0.630753994);
    if (pal == 26) return vec3(0.58393532, 0.624485672, 0.638591826);
    if (pal == 27) return vec3(0.592741966, 0.453716815, 0.730340183);
    if (pal == 28) return vec3(0.553517997, 0.575159132, 0.516328096);
    if (pal == 29) return vec3(0.559287012, 0.507481098, 0.505949497);
    if (pal == 30) return vec3(0.560971677, 0.575218678, 0.687711);
    if (pal == 31) return vec3(0.716520309, 0.620600998, 0.30481568);
    if (pal == 32) return vec3(0.643048406, 0.618143201, 0.624412656);
    if (pal == 34) return vec3(0.43413797, 0.560173988, 0.630142391);
    if (pal == 35) return vec3(0.311933666, 0.590255022, 0.697959363);
#else
    if (pal == 0) return vec3(0.576166689, 0.367333323, 0.352166653);
    if (pal == 1) return vec3(0.576166689, 0.367333323, 0.352166653);
    if (pal == 2) return vec3(0.727200031, 0.788399994, 0.880800068);
    if (pal == 3) return vec3(0.483666658, 0.179333329, 0.561999977);
    if (pal == 4) return vec3(0.707000017, 0.556666672, 0.515000045);
    if (pal == 5) return vec3(0.862599969, 0.430600017, 0.4736);
    if (pal == 6) return vec3(0.687250018, 0.612749994, 0.540250003);
    if (pal == 7) return vec3(0.537249982, 0.411749989, 0.537249982);
    if (pal == 8) return vec3(0.511399984, 0.627400041, 0.479399979);
    if (pal == 9) return vec3(0.576166689, 0.367333323, 0.352166653);
    if (pal == 10) return vec3(0.737500012, 0.423500001, 0.333499998);
    if (pal == 11) return vec3(0.588999987, 0.359200001, 0.643000007);
    if (pal == 12) return vec3(0.666666687, 0.666666687, 0.666666627);
    if (pal == 13) return vec3(0.598142803, 0.630714297, 0.567999959);
    if (pal == 14) return vec3(0.807600021, 0.692799985, 0.721599996);
    if (pal == 15) return vec3(0.500250041, 0.309374988, 0.273499995);
    if (pal == 16) return vec3(0.64142859, 0.472285688, 0.342571467);
    if (pal == 18) return vec3(0.598399997, 0.668000042, 0.385200024);
    if (pal == 19) return vec3(0.663999975, 0.651000023, 0.439999968);
    if (pal == 21) return vec3(0.829249978, 0.536249995, 0.723749995);
    if (pal == 22) return vec3(0.661749959, 0.804749966, 0.584500015);
    if (pal == 23) return vec3(1.0, 0.930857122, 0.824000001);
    if (pal == 24) return vec3(0.720749974, 0.777499974, 0.796249986);
    if (pal == 25) return vec3(0.814749956, 0.736249983, 0.76274997);
    if (pal == 26) return vec3(0.741166651, 0.759500027, 0.767833412);
    if (pal == 27) return vec3(0.616400003, 0.391200006, 0.763999999);
    if (pal == 28) return vec3(0.662750006, 0.657250047, 0.523124993);
    if (pal == 29) return vec3(0.593625009, 0.401500016, 0.399625003);
    if (pal == 30) return vec3(0.662666678, 0.647000015, 0.724333346);
    if (pal == 31) return vec3(0.985666692, 0.847000062, 0.466666669);
    if (pal == 32) return vec3(0.787599981, 0.707400024, 0.700399995);
    if (pal == 34) return vec3(0.467999965, 0.568666637, 0.614333332);
    if (pal == 35) return vec3(0.351666659, 0.498999983, 0.703333318);
#endif
    return avgFlagColorCappedLoop(pal);
}

// ===== END GENERATED (tools/palette_tables_gen.py) =====

float flagArcScale(int pal) {
    if (pal == 17) return 1.0;
    if (pal == 34) return 2.25;
    if (pal == 21 || pal == 23) return 1.5;
    return min(1.0, 6.0 / float(flagSize(pal)));
}

float flagFieldRaw(vec3 worldPos, float scale, float drift) {
    float s = max(scale * FLAG_FIELD_SCALE, 0.05);
    float along = worldPos.y * 0.018 * s
                + (worldPos.x + worldPos.z) * 0.0032 * s
                + fbmH(worldPos.xz * 0.010 * s) * 0.55
                + drift;
    return abs(fract(along) * 2.0 - 1.0);
}

float flagFieldAt(vec3 worldPos, float scale) {
    return flagFieldRaw(worldPos, scale, frameTimeCounter * 0.002 * FLAG_FIELD_SPEED);
}

float flagFieldAtStatic(vec3 worldPos, float scale) {
    return flagFieldRaw(worldPos, scale, 0.0);
}

vec3 flagFieldColor(int pal, vec3 worldPos, float scale) {
    return max(flagGradient(pal, flagFieldAt(worldPos, scale)), vec3(0.08));
}

vec3 flagFieldColorStatic(int pal, vec3 worldPos, float scale) {
    return max(flagGradient(pal, flagFieldAtStatic(worldPos, scale)), vec3(0.08));
}

float flagTintAmount(float amount) {
    return clamp(amount * FLAG_TINT_STRENGTH, 0.0, 1.0);
}

vec3 flagTintLuma(vec3 albedo, int pal, vec3 worldPos, float scale, float amount) {
    vec3 tint = flagFieldColor(pal, worldPos, scale);
    tint /= max(lightmapLuminance(tint), 0.05); // Normalised to unit luminance. Hue carries, and the caller picks the level.
    return mix(albedo, albedo * tint, clamp(amount, 0.0, 1.0));
}

vec3 flagTintLumaStatic(vec3 albedo, int pal, vec3 worldPos, float scale, float amount) {
    vec3 tint = flagFieldColorStatic(pal, worldPos, scale);
    tint /= max(lightmapLuminance(tint), 0.05); // Normalised to unit luminance. Hue carries, and the caller picks the level.
    return mix(albedo, albedo * tint, clamp(amount, 0.0, 1.0));
}

vec3 flagReadableColor(int pal, float t, float lift) {
    vec3 c = flagGradient(pal, clamp(t, 0.0, 0.9999));
    c = mix(max(c, vec3(0.08)), vec3(1.0), clamp(lift, 0.0, 1.0));
    return c / max(lightmapLuminance(c), 0.05);
}

vec3 flagNightHue(int pal, float t) {
    vec3 c = max(flagGradient(pal, clamp(t, 0.0, 0.9999)), vec3(0.08));
    c /= max(lightmapLuminance(c), 0.05);
    return clamp(c, vec3(0.15), vec3(3.0));
}

vec3 nightPaletteAccent(int pal) {
    vec3 best = vec3(0.0);
    float bestScore = -1.0;
    for (int i = 0; i < 3; i++) {
        float t = i == 0 ? 0.16 : (i == 1 ? 0.50 : 0.84);
        vec3 c = flagGradient(pal, t);
        float chroma = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
        float cool = clamp((c.b - c.r) * 1.5 + 0.25, 0.0, 1.0);
        float score = chroma * (0.65 + 0.55 * cool) + 0.10 * clamp(chroma * 2.0, 0.0, 1.0) * lightmapLuminance(c);
        if (score > bestScore) {
            bestScore = score;
            best = c;
        }
    }
    best = max(best, vec3(0.08));
    return best / max(lightmapLuminance(best), 0.05);
}

vec3 nightAccentTint(int pal, float amount) {
    vec3 accent = clamp(nightPaletteAccent(pal), vec3(0.25), vec3(2.2));
    accent /= max(lightmapLuminance(accent), 0.05);
    float k = clamp(amount * clamp(NIGHT_PALETTE, 0.0, 1.2), 0.0, 0.9);
    return mix(vec3(1.0), accent, k);
}

#ifdef RAINBOW_AFTER_RAIN
vec3 rainbowBand(float t, int pal) {
    int size = flagSize(pal);
    float n = float(size);
    float s = clamp(t, 0.0, 0.9999) * n;
    int i = int(s);
    float f = fract(s);
    vec3 c0 = flagColor(pal, i);
    vec3 c1 = flagColor(pal, min(i + 1, size - 1));
    float edge = smoothstep(0.0, 0.08, f) * (1.0 - smoothstep(0.92, 1.0, f));
    return mix(oklabMixSrgb(c0, c1, 1.0 - edge), vec3(1.0), 0.08);
}

const float AIRY_PEAK = 0.286928;
const float AIRY_K0 = 4.7467;
const float AIRY_K3_RATIO = 0.5598;
const float AIRY_Z_MAX = 8.0;
const float AIRY_SUN_DZ = 1.2579;
const float AIRY_SECONDARY = 0.1574;
const float AIRY_GAIN = 0.6942;
const float AIRY_EMISSIVE = 2.2;
const float AIRY_ASYM_C = 0.6666667;
const float AIRY_ASYM_PH = 0.7853982;

const float AIRY_TC2_REF = 41.9052;
const float AIRY_TC3_REF = 51.2024;
const float AIRY_CENTRE2 = 41.5343;
const float AIRY_CENTRE3 = 51.8742;

const float AIRY_U2_OUT = 0.918;
const float AIRY_U2_IN  = 6.430;
const float AIRY_U3_OUT = 0.423;
const float AIRY_U3_IN  = 4.000;

const vec4 AIRY_P0 = vec4(0.0132369, 0.2220323, 0.9297897, -0.1705590);
const vec3 AIRY_Q0 = vec3(-0.3664294, 0.0748075, 0.0491042);
const vec4 AIRY_P1 = vec4(0.9343479, -0.3408206, -0.3633309, 0.2254215);
const vec3 AIRY_Q1 = vec3(0.0166164, -0.0406438, 0.0076283);
const vec4 AIRY_P2 = vec4(0.1120885, -0.1811017, 0.1204643, -0.0352368);
const vec3 AIRY_Q2 = vec3(-0.0022746, 0.0056617, -0.0016640);
const vec4 AIRY_P3 = vec4(0.0019501, -0.0046694, 0.0052619, -0.0036645);
const vec3 AIRY_Q3 = vec3(0.0017344, -0.0005614, 0.0001003);

float airyPanel(vec4 p, vec3 q, float u) {
    return p.x + u * (p.y + u * (p.z + u * (p.w + u * (q.x + u * (q.y + u * q.z)))));
}

float airyIntensity(float z) {
    float v;
    if (z < -3.0) {
        float az = max(-z, 1e-6);
        float s = sin(AIRY_ASYM_C * az * sqrt(az) + AIRY_ASYM_PH);
        v = (s * s) / (3.1415927 * sqrt(az) * AIRY_PEAK);
    } else if (z < -1.5) {
        v = airyPanel(AIRY_P0, AIRY_Q0, (2.0 * z + 4.5) * 0.6666667);
    } else if (z < 0.0) {
        v = airyPanel(AIRY_P1, AIRY_Q1, (2.0 * z + 1.5) * 0.6666667);
    } else if (z < 1.5) {
        v = airyPanel(AIRY_P2, AIRY_Q2, (2.0 * z - 1.5) * 0.6666667);
    } else if (z < 3.0) {
        v = airyPanel(AIRY_P3, AIRY_Q3, (2.0 * z - 4.5) * 0.6666667);
    } else {
        v = 0.0;
    }
    v *= clamp((z + AIRY_Z_MAX) / 1.5, 0.0, 1.0);
    return max(v, 0.0);
}

float airySolar(float z, float dz) {
    return 0.25 * airyIntensity(z - dz) + 0.5 * airyIntensity(z)
         + 0.25 * airyIntensity(z + dz);
}

float rainbowBowU(float z, float order) {
    bool primary = order < 2.5;
    float uo = primary ? AIRY_U2_OUT : AIRY_U3_OUT;
    float ui = primary ? AIRY_U2_IN : AIRY_U3_IN;
    return clamp((uo - z) / (uo + ui), 0.0, 1.0);
}

vec3 rainbowOrder(float theta, float order, int pal, float dropScale,
                  float width) {
    bool primary = order < 2.5;
    float centre = primary ? AIRY_CENTRE2 : AIRY_CENTRE3;
    float t = centre + (theta - centre) / width;
    float k = AIRY_K0 * dropScale * (primary ? 1.0 : AIRY_K3_RATIO);
    float dz = AIRY_SUN_DZ * dropScale * (primary ? 1.0 : AIRY_K3_RATIO);
    float tc = primary ? AIRY_TC2_REF : AIRY_TC3_REF;
    float z = primary ? k * (t - tc) : k * (tc - t);
    float w = airySolar(z, dz);
    vec3 col = rainbowBand(rainbowBowU(z, order), pal);
    return pow(max(col * w * AIRY_GAIN * (primary ? 1.0 : AIRY_SECONDARY),
                   vec3(0.0)), vec3(2.2));
}

vec3 rainbowColor(float theta, float rainAmt, int pal, float dropScale,
                  float width) {
    float t2 = AIRY_CENTRE2 + (theta - AIRY_CENTRE2) / width;
    float t3 = AIRY_CENTRE3 + (theta - AIRY_CENTRE3) / width;
    if (rainAmt <= 0.001) return vec3(0.0);
    if ((t2 < 36.0 || t2 > 58.0) && (t3 < 36.0 || t3 > 58.0)) return vec3(0.0);

    vec3 col = rainbowOrder(theta, 2.0, pal, dropScale, width);
    col += rainbowOrder(theta, 3.0, pal, dropScale, width);
    return col * AIRY_EMISSIVE * rainAmt;
}
#endif
