# Espresso — True Color Film Cam

> Real-time Metal 3D LUT film-simulation camera with scene-referred Bayer RAW development

- Language: en (Alternate: https://bitsbyteslab.com/apps/espresso.md)
- Canonical URL: https://bitsbyteslab.com/en/apps/espresso/
- App Store: https://apps.apple.com/us/app/espresso-true-color-film-cam/id6802915035
- Platform: iOS | Version: v1.7.18 | Bundle ID: com.curry.tang.espresso
- Core Stack: Swift 6 · Metal 3D LUT · Bayer RAW · CoreML ANE

---

## Overview & Capabilities

Brings color-accurate film science (Bradford/CAT16 chromatic adaptation, halation, bloom, organic grain, and spline tone curves) to both a 60fps Metal live viewfinder and full-resolution Metal compute photo processing.

- Dual GPU architecture: MTKView live render pass + actor-isolated Metal compute darkroom pipeline
- Headless EspressoCore color-science engine with scene-referred Bayer CFA & Apple ProRAW strategies
- CoreML ANE PiperSR-2x neural super-resolution, iOS Camera Control widget & EXIF border typography

## Architecture Spec · Technical Profile

- **Color & GPU Pipeline**: Metal 3D .cube LUT Render + Compute Shaders
- **RAW Development**: Scene-Referred Bayer CFA & Apple ProRAW Linear
- **Neural Engine**: CoreML ANE PiperSR-2x Telephoto Super-Resolution

## Public Architecture Essays

- [Cross-Camera Metamerism: Quantitative Colorimetric & Visual Analysis](https://bitsbyteslab.com/en/blog/cross-camera-metamerism-analysis.md): Quantifying hardware CFA metamerism between iPhone Pro sensors and Fujifilm, Sony, and ARRI cameras using CIE 1931 2°, CIEDE2000, ISO 17321 SMI, Vora–Trussell subspace measures, and narrowband LED stress tests.
- [Film Bloom Optical Diffusion Architecture: Mie Scattering, Metal Pyramids & Pre-LUT EDR Pipelines](https://bitsbyteslab.com/en/blog/film-bloom-optical-diffusion-architecture.md): Inside Espresso's optical bloom architecture on Apple Silicon Metal: modeling Cauchy-Lorentzian heavy-tail PSF from forward Mie scattering, an adaptive 11-level FP16 in-place pyramid with Bridge-Fine scale invariance, and why bloom belongs in the Pre-LUT scene-referred EDR domain.
- [Calibrating Apple ProRAW for Film Simulation: Breaking Smart HDR Double Compression & EV100 Three-Tier Scheduling](https://bitsbyteslab.com/en/blog/proraw-film-tone-calibration.md): Quantifying why CIRAWFilter's default boost=1.0 / ltm=1.0 triggers double compression and spatial HDR warping under 3D film LUTs across 13 real 48 MP ProRAW scenes, and detailing Espresso's B3-NightAdapt C1 taper and three-tier tone intent architecture.

## Frequently Asked Questions

### Which platforms and RAW formats does Espresso support?

Espresso is a native iOS application whose EspressoCore engine decodes both single-frame Bayer CFA RAW and Apple ProRAW in scene-referred linear space.

### How does the real-time film simulation pipeline work?

It pairs a 60fps MTKView Metal 3D .cube LUT viewfinder with Bradford/CAT16 chromatic adaptation, an actor-isolated Metal compute darkroom pipeline, and CoreML ANE PiperSR-2x super-resolution.

## Support & Privacy · App Store Compliance

For troubleshooting, feature requests, or privacy inquiries, please reach out via the developer GitHub profile or consult the official App Privacy label on the Apple App Store product page.
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/us/app/espresso-true-color-film-cam/id6802915035
