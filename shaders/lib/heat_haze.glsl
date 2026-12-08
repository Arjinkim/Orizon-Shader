// Procedural Nether & Desert Atmospheric Heat Haze Distortion
#ifndef HEAT_HAZE_GLSL
#define HEAT_HAZE_GLSL

#ifdef HEAT_HAZE

vec3 applyHeatHaze(sampler2D colorTex, vec2 uv, vec3 baseColor, float time, float depth, float intensity) {
    if (intensity <= 0.005 || depth < 0.56) return baseColor;

    // Rising turbulent thermal convection waves
    float wave1 = sin(uv.y * 42.0 - time * 5.2 + uv.x * 14.0);
    float wave2 = cos(uv.y * 78.0 - time * 8.1 - uv.x * 23.0) * 0.55;
    float wave3 = sin((uv.x + uv.y) * 32.0 - time * 3.8) * 0.35;

    float shimmerX = (wave1 + wave2) * 0.00065 * intensity * float(HEAT_HAZE_STRENGTH);
    float shimmerY = (wave2 + wave3) * 0.00040 * intensity * float(HEAT_HAZE_STRENGTH);

    // Only shimmer in the mid-to-far distance, never warping nearby blocks or the player's hand
    float distWeight = smoothstep(0.84, 0.996, depth);
    // Soft screen-edge fade so sampling never clamps visibly at borders
    float edgeFade = smoothstep(0.0, 0.05, uv.x) * smoothstep(1.0, 0.95, uv.x)
                   * smoothstep(0.0, 0.05, uv.y) * smoothstep(1.0, 0.95, uv.y);

    vec2 offset = vec2(shimmerX, shimmerY) * distWeight * edgeFade;
    vec2 sampleUV = clamp(uv + offset, vec2(0.002), vec2(0.998));

    return texture2D(colorTex, sampleUV).rgb;
}

#endif // HEAT_HAZE
#endif // HEAT_HAZE_GLSL
