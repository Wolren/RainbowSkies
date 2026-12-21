<div align="center">

<img src="icon.png" alt="Lake water with shore reflections" width="128">

# RainbowSkies (LGBTQIA+)

A cozy pastel pride shaderpack build on the idea of flags controlling the color palette. Built over more than four months and 400 hours of work.

**Alpha 0.2.** Features and settings may change between alpha builds.

![Minecraft](https://img.shields.io/badge/Minecraft-1.16.5--26.4-green?logo=minecraft)
![Iris](https://img.shields.io/badge/Iris-Fabric%20%7C%20Quilt%20%7C%20NeoForge-blue)
![Pack format](https://img.shields.io/badge/pack%20format-1--104-orange)
![GLSL](https://img.shields.io/badge/GLSL-330-yellow)
![Version](https://img.shields.io/badge/version-0.2--alpha-orange)
![Flag palettes](https://img.shields.io/badge/flag%20palettes-32-pink)
![LabPBR](https://img.shields.io/badge/LabPBR-1.3%20supported-purple)
[![License](https://img.shields.io/badge/license-All%20Rights%20Reserved-red)](LICENSE)

</div>

![](screenshots/banner-flag-canyon.jpg)

## Screenshots

| ![](screenshots/lake-mirror.jpg) | ![](screenshots/snow-lake.jpg) |
|---|---|
| ![](screenshots/forest-day.jpg) | ![](screenshots/nether.jpg) |
| ![](screenshots/cave.jpg) | ![](screenshots/interior.jpg) |
| ![](screenshots/cave-reflection.jpg) | ![](screenshots/end-pillars.jpg) |

## Features

- Flag palettes drive the sky, water, clouds, fog, particles, stars and coloured light.
- Volumetric clouds, rain, wet reflective surfaces, rainbows and fogbows.
- Layered stars and moonlit nights with low-lying mist over valleys and lakes.
- An End sky with flag-coloured aurora curtains, a pride-coloured black hole and palette-lit terrain.
- LabPBR materials, screen-space reflections, SSAO, TAA and optional radiance cascades.

## Flags

RainbowSkies includes both LGBTQ+ and alterhuman flags. Pick a flag in Shader Pack Settings on the Flag screen.

- **LGBTQ+ flags:** Rainbow, Trans, Bi, Pan, Lesbian, Nonbinary, Ace, Aro, Intersex, Genderfluid, Genderqueer, Agender, Bigender, Philly Pride, Bear, Aroace, Sapphic, Achillean, Pangender, Demiboy, Demigirl, Genderflux, Omni, Queer, Gilbert Baker, Trigender, Maverique, Abrosexual, Polysexual.
- **Alterhuman flags:** Therian, Alterhuman.
- **Custom:** 1 to 16 stripes defined in `custompalette.json` (see Custom flag below).

The Therian palette uses the five-stripe brown, tan, green, pale green and yellow flag.

## Profiles

- **Medium** is the baseline look. Every tier shares it and changes only detail levels.
- **Potato** drops sun shadows, reflections, god rays and volumetric clouds. Step counts sit at the floor.
- **Low** drops sun shadows and god rays, keeps reflections at reduced steps.
- **High** raises shadows to 2K, turns SSAO on, and lifts step counts.
- **Ultra** raises shadows to 4K with the highest step counts, SSAO, contact shadows, TAA and radiance cascade on.

## Custom flag

1. Open `custompalette.json` beside the downloaded pack zip. The `colors` list holds one hex entry per stripe, 1 to 16 stripes.
2. Double-click `apply-palette.bat` beside it. It checks the colours, rebuilds the strip and patches the pack zip.
3. Press `R` in game. Custom colours apply everywhere: sky, water, rain and rainbow.

## Limitations

- A lot of the pack still needs polish. If you think a setting would look better another way, feel free to tell me.
- If you want a flag added to the default pack, ask and I'll consider it. I'd prefer to keep the count under 64 for release because of Iris limits, though a mod could hold many more.
- OptiFine, Oculus, and the Minecraft 1.18 and 1.18.1 builds run without radiance cascades.
- Real flags don't always translate neatly to stripes in the sky. Some of mine are probably a bit off in width.
- Iris doesn't really give me a nice way to do custom flags. I might release this as a mod as well so flags are easier to change.
- Distant Horizons works on Fabric Iris wherever a Distant Horizons build exists. There is no Distant Horizons build for 1.20.3 or 1.20.5.

## Future

More weather, night and End polish is planned. I'm also working on support for more platforms, and a mod version to make flags easier to customize.

## Requirements

- OpenGL 4.2 or newer. Radiance cascades need ARB_shader_image_load_store where available.
- GTX 650 class hardware: Low profile runs at about 30 fps.

## Packs

- `RainbowSkies-0.2-alpha.zip` covers every target from 1.7.2 through 26.4 except 1.18 and 1.18.1. `RainbowSkies.zip` is the same pack.
- `RainbowSkies-0.2-alpha-mc1.18-1.18.1.zip` covers 1.18 and 1.18.1. Radiance cascades are off there because Iris 1.2.0 supports 16 color targets.

## License

RainbowSkies is proprietary software. Personal, noncommercial use and private modification are permitted free of charge. Redistribution, publication, sublicensing, and commercial use require prior written permission from Wolren. Screenshots and gameplay videos are permitted. The complete terms are in [LICENSE](LICENSE), with copyright, third-party notices, and inspiration credits in [NOTICE](NOTICE). Both files ship inside every pack zip.

<details>
<summary>Credits and third-party licences</summary>

RainbowSkies is Wolren's original work, apart from the third-party components and techniques listed below. Early design exploration studied lighting, atmospheric, and exposure behavior in existing shader projects. All code in this release is original or used under the permissive licenses listed below. These credits record technical context only and do not imply affiliation or endorsement. Full copyright and third-party notices ship in [NOTICE](NOTICE).

Techniques and specifications:

- ACES tone mapping curve from Krzysztof Narkowicz, published "ACES Filmic Tone Mapping Curve" approximation (2016).
- AgX tone mapping technique from Troy Sobotka AgX, minimal formulation by [iolite](https://iolite-engine.com/blog_posts/minimal_agx_implementation).
- FXAA 3.11 ported from the NVIDIA GameWorks sample, BSD-3-Clause.
- Thin-film iridescence spectral model follows Kutz et al. 2021, "Adaptive Spectral Model for Thin-Film Interference", and the Khronos [KHR_materials_iridescence](https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_materials_iridescence) specification.
- LabPBR 1.3 material standard from [shaderLABS](https://shaderlabs.org/wiki/LabPBR_Material_Standard).
- Bloom downsample kernel from Jimenez, SIGGRAPH 2014. Weights follow canonical form from the [LearnOpenGL](https://learnopengl.com) bloom article, code samples CC BY-NC 4.0.
- JzAzBz colour space matrices follow Safdar et al. 2017, implemented in [colour-science](https://github.com/colour-science/colour), BSD-3-Clause.
- The sin-based hash in `lib/noise.glsl` is the widely circulated `fract(sin(x) * 43758.5453)` one-liner. Origin stays unknown. Single arithmetic expression.

Code under a permissive licence, reproduced below.

`hash12` in `lib/noise.glsl` comes from Dave Hoskins, "Hash without Sine" (https://www.shadertoy.com/view/4djSRW), MIT licensed:

```
Copyright (c) 2014 David Hoskins

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

SMAA in `lib/smaa.glsl` plus its two lookup tables port and regenerate from [iryoku/smaa](https://github.com/iryoku/smaa) by Jorge Jimenez, Jose I. Echevarria, Belen Masia, Fernando Navarro and Diego Gutierrez, MIT licensed. `tools/smaa_textures.py` reproduces the reference generators byte-exactly:

```
Copyright (C) 2013 Jorge Jimenez (jorge@iryoku.com)
Copyright (C) 2013 Jose I. Echevarria (joseignacioechevarria@gmail.com)
Copyright (C) 2013 Belen Masia (bmasia@unizar.es)
Copyright (C) 2013 Fernando Navarro (fernandn@microsoft.com)
Copyright (C) 2013 Diego Gutierrez (diegog@unizar.es)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is furnished
to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

AgX block in `lib/tonemap.glsl` ports from [three.js](https://github.com/mrdoob/three.js) r160 (`tonemapping_pars_fragment.glsl.js`), MIT licensed:

```
Copyright (c) 2010-2024 three.js authors

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

That notice covers the AgX block only. The rest of the pack falls under the licence above.

</details>
