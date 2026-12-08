// Procedural Crystalline Frost Lens Vignette during Snowstorms
#ifndef FROST_VIGNETTE_GLSL
#define FROST_VIGNETTE_GLSL

#ifdef FROST_LENS_VIGNETTE

vec3 applyFrostLensVignette(
    sampler2D colorTex,
    sampler2D noiseSampler,
    vec2 uv,
    vec3 baseColor,
    float frostAmount,
    float aspect
) {
    if (frostAmount <= 0.01) return baseColor;

    // Radial edge distance (stronger at screen corners and outer rim, completely clear in center)
    vec2 centered = (uv - 0.5) * vec2(aspect * 0.62, 1.0);
    float edgeDist = length(centered);
    float edgeMask = smoothstep(0.32, 0.72, edgeDist);
    if (edgeMask <= 0.001) return baseColor;

    // Two-layer crystalline ice-fern & frost-grain pattern from noisetex
    vec2 frostUV1 = vec2(uv.x * aspect, uv.y) * 1.45;
    vec2 frostUV2 = vec2(uv.x * aspect, uv.y) * 4.20;
    float n1 = texture2D(noiseSampler, frostUV1 * 0.25).r;
    float n2 = texture2D(noiseSampler, frostUV2 * 0.25 + vec2(n1 * 0.18)).g;
    float crystal = n1 * 0.62 + n2 * 0.38;

    // Jagged frost creep along the edge
    float frostMask = smoothstep(0.18, 0.86, edgeMask * (0.65 + 0.75 * crystal)) * clamp(frostAmount, 0.0, 1.0);
    if (frostMask <= 0.002) return baseColor;

    // Subtle icy refraction blur through frosted glass edges
    vec2 refractOff = (vec2(n1, n2) - 0.5) * 0.012 * frostMask;
    vec3 refracted = texture2D(colorTex, clamp(uv + refractOff, vec2(0.002), vec2(0.998))).rgb;

    // Translucent glacial frost tint with crisp crystalline ice-needle sparkle
    float sparkle = pow(clamp(n2, 0.0, 1.0), 6.0) * 0.45;
    vec3 frostColor = mix(refracted * vec3(0.84, 0.94, 1.08), vec3(0.78, 0.91, 1.04) + sparkle, 0.42);

    return mix(baseColor, frostColor, frostMask * 0.78);
}

#endif // FROST_LENS_VIGNETTE
#endif // FROST_VIGNETTE_GLSL
