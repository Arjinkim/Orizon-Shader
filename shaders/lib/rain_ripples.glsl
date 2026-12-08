// Procedural Concentric Rain Ripples for Water Surfaces and Wet Puddles
#ifndef RAIN_RIPPLES_GLSL
#define RAIN_RIPPLES_GLSL

#ifdef RAIN_RIPPLES

vec2 rainRippleHash22(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.xx + p3.yz) * p3.zy);
}

vec2 computeRippleLayer(vec2 uv, float time) {
    vec2 cell = floor(uv);
    vec2 f = fract(uv);

    vec2 normalAccum = vec2(0.0);

    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            vec2 neighbor = vec2(float(x), float(y));
            vec2 cellId = cell + neighbor;
            vec2 rnd = rainRippleHash22(cellId);

            // Asynchronous drop timing per cell
            float t = fract(time * 0.85 + rnd.x * 1.7 + rnd.y * 0.9);
            vec2 dropCenter = neighbor + 0.18 + 0.64 * rnd;
            vec2 diff = f - dropCenter;
            float dist = length(diff);

            float maxRadius = 0.45 * t;
            float ringDist = dist - maxRadius;

            // Sharp concentric ripple ring that expands and fades out naturally
            float ringMask = exp(-pow(ringDist * 26.0, 2.0));
            float wave = sin(ringDist * 52.0);
            float fade = (1.0 - t) * (1.0 - t) * smoothstep(0.0, 0.08, t);

            vec2 dir = diff / max(dist, 0.001);
            normalAccum += dir * wave * ringMask * fade;
        }
    }

    return normalAccum;
}

vec2 getRainRippleNormal(vec2 worldXZ, float time, float rainAmt, float distToCam) {
    if (rainAmt <= 0.01) return vec2(0.0);

    // Distance fade to prevent high-frequency aliasing in the far distance
    float distFade = 1.0 - smoothstep(14.0, 42.0, distToCam);
    if (distFade <= 0.001) return vec2(0.0);

    vec2 layer1 = computeRippleLayer(worldXZ * 0.95, time);
    vec2 layer2 = computeRippleLayer(worldXZ * 1.45 + vec2(17.3, 9.1), time * 1.15 + 0.37);

    return (layer1 + layer2 * 0.7) * rainAmt * distFade * float(RAIN_RIPPLE_STRENGTH);
}

#endif // RAIN_RIPPLES
#endif // RAIN_RIPPLES_GLSL
