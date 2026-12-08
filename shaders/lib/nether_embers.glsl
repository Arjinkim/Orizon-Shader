// Procedural Rising Nether Embers & Glowing Ash Particles
#ifndef NETHER_EMBERS_GLSL
#define NETHER_EMBERS_GLSL

#ifdef NETHER_EMBERS

float emberHash(vec3 p3) {
    p3 = fract(p3 * 0.1031);
    p3 += dot(p3, p3.zyx + 31.32);
    return fract((p3.x + p3.y) * p3.z);
}

vec3 renderNetherEmbers(vec3 rayDir, float pixelDist, vec3 camPos, float time, float swappedDepth) {
    float maxD = swappedDepth >= 1.0 ? 42.0 : min(pixelDist - 0.35, 42.0);
    if (maxD <= 2.5) return vec3(0.0);

    vec3 emberAccum = vec3(0.0);
    const float cellSize = 4.5;

    for (int i = 0; i < 8; i++) {
        float sampleDist = 3.0 + float(i) * 4.5;
        if (sampleDist >= maxD) break;

        vec3 samplePos = camPos + rayDir * sampleDist;
        // Shift coordinate space downward so embers visually rise upward over time
        vec3 risingPos = samplePos - vec3(sin(time * 0.25) * 1.4, time * 1.15, cos(time * 0.21) * 1.4);
        vec3 cell = floor(risingPos / cellSize);

        float cellSeed = emberHash(cell * 0.173 + vec3(7.1, 19.4, 33.7));
        if (cellSeed < 0.78) continue;

        float px = emberHash(cell + vec3(2.3, 5.1, 8.7));
        float py = emberHash(cell + vec3(6.2, 1.9, 4.4));
        float pz = emberHash(cell + vec3(9.5, 3.8, 7.2));

        vec3 swirl = vec3(
            sin(time * 0.9 + px * 6.28318) * 0.75,
            sin(time * 0.6 + py * 6.28318) * 0.35,
            cos(time * 0.85 + pz * 6.28318) * 0.75
        );

        vec3 emberWorldPos = (cell + vec3(px, py, pz)) * cellSize + swirl
                           + vec3(sin(time * 0.25) * 1.4, time * 1.15, cos(time * 0.21) * 1.4);
        vec3 toEmber = emberWorldPos - camPos;

        float projT = dot(toEmber, rayDir);
        if (projT < 2.2 || projT > maxD) continue;

        vec3 perpVec = toEmber - rayDir * projT;
        float angularDist = length(perpVec) / projT;

        if (angularDist < 0.0042) {
            float flicker = 0.55 + 0.45 * sin(time * (3.5 + px * 4.0) + pz * 12.0);
            float core = exp(-angularDist * angularDist * 950000.0) * 3.2;
            float halo = exp(-angularDist * 1100.0) * 0.35;

            float nearFade = smoothstep(2.2, 5.0, projT);
            float farFade = clamp(1.0 - projT / 42.0, 0.0, 1.0);

            // Mix between bright molten gold-orange and deep ember crimson
            vec3 emberCol = mix(vec3(1.6, 0.32, 0.06), vec3(2.1, 0.95, 0.22), py);
            emberAccum += emberCol * (core + halo) * flicker * nearFade * farFade;
        }
    }

    return emberAccum * float(NETHER_EMBER_BRIGHTNESS);
}

#endif // NETHER_EMBERS
#endif // NETHER_EMBERS_GLSL
