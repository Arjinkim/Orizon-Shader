// Cold-Biome Ice Crystal Optical Phenomena:
// Vertical Sun/Moon Pillars, 22-Degree Circular Ice Halo, and Parhelia (Sundogs)
#ifndef ICE_HALO_GLSL
#define ICE_HALO_GLSL

#ifdef COLD_SUN_PILLARS

vec3 renderColdSunPillarAndHalo(
    vec3 viewDir,
    vec3 lightDir,
    float sunElevation,
    float snowBiomeWeight,
    float rain,
    vec3 directColor
) {
    if (snowBiomeWeight <= 0.02 || rain > 0.92) return vec3(0.0);

    // Only visible above horizon
    float horizonFade = smoothstep(-0.02, 0.06, viewDir.y);
    if (horizonFade <= 0.001) return vec3(0.0);

    float weatherVis = 1.0 - smoothstep(0.35, 0.92, rain);
    float isDay = smoothstep(-0.06, 0.06, sunElevation);

    // Optical light color: warm golden-peach at sunrise/sunset, crisp ice-white by day, pale silver-cyan at night
    vec3 dayTint = mix(vec3(1.18, 0.72, 0.36), vec3(0.95, 0.98, 1.05), smoothstep(0.04, 0.32, sunElevation));
    vec3 nightTint = vec3(0.62, 0.78, 1.02);
    vec3 baseCol = mix(nightTint, dayTint, isDay);
    // Keep lunar halo delicate at night (auto-exposure boosts night scenes heavily)
    float lightNorm = mix(0.16, clamp(dot(directColor, vec3(0.2126, 0.7152, 0.0722)) * 0.25 + 0.35, 0.25, 1.8), isDay);

    // Angular distance from active light source (sun by day, moon by night)
    float cosTheta = clamp(dot(viewDir, lightDir), -1.0, 1.0);
    float angleDeg = degrees(acos(cosTheta));

    // --- 1. 22-Degree Circular Ice Crystal Halo ---
    // Subtle prismatic dispersion by day; soft silvery-white monochromatic ring by night
    float haloR = exp(-pow((angleDeg - 21.6) / 0.78, 2.0));
    float haloG = exp(-pow((angleDeg - 22.1) / 0.95, 2.0));
    float haloB = exp(-pow((angleDeg - 22.7) / 1.15, 2.0));
    vec3 dayHalo = vec3(haloR * 1.08, haloG * 0.98, haloB * 1.06);
    vec3 nightHalo = vec3(haloG * 0.92, haloG * 0.96, haloG * 1.05);
    vec3 halo22 = mix(nightHalo * 0.45, dayHalo, isDay) * 0.12;
    // Slightly stronger when light source is moderately elevated
    float haloElevMask = smoothstep(-0.05, 0.12, abs(lightDir.y));
    halo22 *= haloElevMask;

    // --- 2. Parhelia (Sundogs) at left & right of 22-degree halo (daytime sun only) ---
    float elevDiff = abs(viewDir.y - lightDir.y);
    float sundogBand = exp(-pow(elevDiff / 0.055, 2.0));
    float sundogSpot = exp(-pow((angleDeg - 22.2) / 1.45, 2.0)) * sundogBand;
    float sundogLowMask = smoothstep(0.55, 0.18, abs(lightDir.y)) * smoothstep(-0.03, 0.04, lightDir.y) * isDay;
    vec3 sundogs = vec3(haloR * 1.25, haloG * 1.0, haloB * 0.90) * sundogSpot * sundogLowMask * 0.36;

    // --- 3. Vertical Sun / Moon Pillar (aligned with light source azimuth) ---
    // Project viewDir and lightDir onto XZ plane for horizontal azimuth alignment
    vec2 viewXZ = normalize(viewDir.xz + vec2(1e-5));
    vec2 lightXZ = normalize(lightDir.xz + vec2(1e-5));
    float azimAlign = clamp(dot(viewXZ, lightXZ), -1.0, 1.0);
    float azimAngle = acos(azimAlign); // radians off-axis horizontally

    // Narrow luminous vertical shaft extending above the low sun/moon
    float pillarWidth = mix(0.022, 0.048, clamp(abs(viewDir.y - lightDir.y) * 2.5, 0.0, 1.0));
    float pillarHoriz = exp(-pow(azimAngle / pillarWidth, 2.0));
    float vertDist = viewDir.y - max(lightDir.y, 0.0);
    float pillarVert = exp(-max(vertDist, 0.0) * 4.8) * smoothstep(-0.08, 0.03, vertDist);
    // Strongest during sunrise/sunset/low moon
    float lowLightMask = smoothstep(0.42, 0.04, abs(lightDir.y)) * smoothstep(-0.12, 0.02, lightDir.y);
    vec3 pillar = baseCol * pillarHoriz * pillarVert * lowLightMask * 0.55;

    vec3 totalIceOptics = (halo22 + sundogs) * baseCol + pillar;
    return totalIceOptics * lightNorm * snowBiomeWeight * weatherVis * horizonFade * float(SUN_PILLAR_BRIGHTNESS);
}

#endif // COLD_SUN_PILLARS
#endif // ICE_HALO_GLSL
