// Screen-Space Radial Crepuscular Golden Hour God Rays
#ifndef GOD_RAYS_GLSL
#define GOD_RAYS_GLSL

#ifdef GOLDEN_HOUR_GOD_RAYS

vec3 renderGoldenHourGodRays(
    sampler2D depthTex,
    vec2 uv,
    vec2 sunScreenPos,
    float sunElevationVal,
    float rainVal,
    float dither
) {
    // Only active when sun is above horizon and not raining heavily
    float dayMask = smoothstep(0.01, 0.10, sunElevationVal);
    if (dayMask <= 0.001 || rainVal > 0.75) return vec3(0.0);

    // Strongest during Golden Hour (sunrise & sunset), subtle crisp beams at midday
    float goldenBoost = mix(1.0, 2.35, 1.0 - smoothstep(0.08, 0.42, sunElevationVal));
    float weatherFade = 1.0 - smoothstep(0.15, 0.75, rainVal);

    vec2 delta = (uv - sunScreenPos);
    float distToSun = length(delta);
    // Radial envelope around the sun
    float radialMask = exp(-distToSun * 1.85);
    if (radialMask <= 0.01) return vec3(0.0);

    const int SAMPLES = 12;
    vec2 stepUV = (sunScreenPos - uv) * (0.72 / float(SAMPLES));
    vec2 curUV = uv + stepUV * dither;

    float rayAccum = 0.0;
    float weight = 1.0;

    for (int i = 0; i < SAMPLES; i++) {
        curUV += stepUV;
        if (curUV.x >= 0.0 && curUV.x <= 1.0 && curUV.y >= 0.0 && curUV.y <= 1.0) {
            float d = texture2D(depthTex, curUV).r;
            // Sky pixels (unoccluded by trees/mountains) contribute radiant sunbeam energy
            float skyVis = step(0.9999, d);
            rayAccum += skyVis * weight;
        }
        weight *= 0.90;
    }

    rayAccum /= float(SAMPLES);

    // Warm golden-amber tint at sunrise/sunset transitioning to clean warm sunlit white at midday
    vec3 goldenTint = vec3(1.15, 0.68, 0.30);
    vec3 middayTint = vec3(1.00, 0.94, 0.82);
    vec3 beamColor = mix(goldenTint, middayTint, smoothstep(0.08, 0.45, sunElevationVal));

    return beamColor * rayAccum * radialMask * dayMask * goldenBoost * weatherFade * float(GOD_RAY_STRENGTH) * 0.24;
}

#endif // GOLDEN_HOUR_GOD_RAYS
#endif // GOD_RAYS_GLSL
