// Physically-Based Atmospheric Dispersion Rainbow Model
// Primary (~40.2°-42.5°), Secondary (~50.5°-53.2°, inverted), Alexander's Dark Band & Post-Rain Visibility

#ifndef RAINBOW_GLSL
#define RAINBOW_GLSL

#ifdef DYNAMIC_RAINBOWS

// Smooth natural 7-band spectral curve (t = 0.0 violet -> 1.0 red)
vec3 rainbowSpectrum(float t) {
    vec3 col = vec3(0.0);
    // Violet / Indigo
    col += vec3(0.42, 0.10, 0.85) * exp(-pow((t - 0.06) / 0.13, 2.0));
    // Blue
    col += vec3(0.08, 0.35, 1.00) * exp(-pow((t - 0.24) / 0.14, 2.0));
    // Cyan
    col += vec3(0.05, 0.82, 0.90) * exp(-pow((t - 0.42) / 0.13, 2.0));
    // Green
    col += vec3(0.18, 0.95, 0.28) * exp(-pow((t - 0.57) / 0.14, 2.0));
    // Yellow
    col += vec3(1.00, 0.92, 0.12) * exp(-pow((t - 0.74) / 0.13, 2.0));
    // Orange
    col += vec3(1.00, 0.48, 0.06) * exp(-pow((t - 0.87) / 0.12, 2.0));
    // Red
    col += vec3(0.98, 0.12, 0.06) * exp(-pow((t - 0.96) / 0.12, 2.0));
    return col;
}

void applyDynamicRainbow(
    inout vec3 color,
    vec3 viewDir,
    vec3 sunVector,
    float rain,
    float lingeringWet,
    float isDesert,
    float isSnow,
    float depthFade
) {
    // Only during daytime when sun is above horizon and below ~52 degrees
    if (sunVector.y <= 0.015 || sunVector.y >= 0.78 || viewDir.y <= -0.04 || depthFade <= 0.001) return;

    // Biome guard: no rainbows in dry deserts or freezing blizzards
    float biomeMask = (1.0 - isDesert) * (1.0 - isSnow * 0.85);
    if (biomeMask <= 0.01) return;

    // Moisture visibility:
    // - Visible during light-to-moderate sunshowers (rain > 0)
    // - Peaks vividly right after rain stops while air is still misty (lingeringWetness > rain)
    float activeRainVis = smoothstep(0.02, 0.30, rain) * (1.0 - smoothstep(0.70, 1.0, rain) * 0.45);
    float postRainVis   = smoothstep(0.03, 0.40, clamp(lingeringWet - rain * 0.55, 0.0, 1.0));
    float moistureVis   = max(activeRainVis * 0.78, postRainVis * 1.15);
    if (moistureVis <= 0.002) return;

    vec3 antiSun = normalize(-sunVector);
    float cosAngle = dot(viewDir, antiSun);
    // Quick angular reject outside 34..58 degrees (cos(58 deg) ~= 0.53, cos(34 deg) ~= 0.83)
    if (cosAngle < 0.50 || cosAngle > 0.88) return;

    float angleDeg = acos(clamp(cosAngle, -1.0, 1.0)) * 57.2957795;

    // Sun altitude shaping: brightest in morning/afternoon, fades out near noon
    float sunAltFactor = smoothstep(0.015, 0.14, sunVector.y) * (1.0 - smoothstep(0.55, 0.78, sunVector.y));

    // Gentle dissolve near the horizon so rainbow legs blend into distant mist
    float horizonFade = smoothstep(-0.02, 0.14, viewDir.y);

    float masterStrength = moistureVis * sunAltFactor * horizonFade * biomeMask * depthFade;
    if (masterStrength <= 0.001) return;

    // Primary Rainbow (40.0 deg violet -> 42.4 deg red)
    float t1 = (angleDeg - 40.0) / 2.4;
    float mask1 = smoothstep(-0.18, 0.06, t1) * (1.0 - smoothstep(0.94, 1.18, t1));
    vec3 primaryBow = rainbowSpectrum(clamp(t1, 0.0, 1.0)) * mask1;

    // Secondary Rainbow (50.6 deg red -> 53.5 deg violet, inverted spectrum & fainter)
    float t2 = 1.0 - (angleDeg - 50.6) / 2.9;
    float mask2 = smoothstep(-0.18, 0.08, t2) * (1.0 - smoothstep(0.92, 1.18, t2));
    vec3 secondaryBow = rainbowSpectrum(clamp(t2, 0.0, 1.0)) * mask2 * 0.34;

    // Warm golden-hour shift when sun is very low (sunset/sunrise rainbows favor warm reds/oranges)
    float lowSun = 1.0 - smoothstep(0.04, 0.22, sunVector.y);
    vec3 sunsetTint = mix(vec3(1.0), vec3(1.22, 0.88, 0.58), lowSun * 0.65);

    // Subtle Alexander's Dark Band between primary (42.8 deg) and secondary (50.2 deg)
    float darkBand = smoothstep(42.5, 44.2, angleDeg) * (1.0 - smoothstep(48.8, 50.6, angleDeg));
    color *= mix(1.0, 0.92, darkBand * clamp(masterStrength * 0.8, 0.0, 1.0));

    // Subtle bright inner glow inside primary bow (< 40.0 deg) from internal droplet scatter
    float innerGlow = (1.0 - smoothstep(37.0, 40.2, angleDeg)) * smoothstep(34.0, 38.5, angleDeg);
    color *= 1.0 + innerGlow * 0.05 * clamp(masterStrength, 0.0, 1.0);

    // Adaptive HDR intensity so rainbow reads naturally against both dark storm clouds and bright sky
    float bgLuma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    float hdrScale = mix(0.24, 0.52, clamp(bgLuma * 0.45, 0.0, 1.0));

    vec3 totalRainbow = (primaryBow + secondaryBow) * sunsetTint * masterStrength * hdrScale * RAINBOW_BRIGHTNESS;
    color += totalRainbow;
}

#endif // DYNAMIC_RAINBOWS
#endif // RAINBOW_GLSL
