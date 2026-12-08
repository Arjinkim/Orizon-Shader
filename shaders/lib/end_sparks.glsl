// Procedural Zero-Gravity Cosmic Ender Sparks & Void Stardust
#ifndef END_SPARKS_GLSL
#define END_SPARKS_GLSL

#ifdef END_COSMIC_SPARKS

float endSparkHash(vec3 p3) {
    p3 = fract(p3 * 0.1031);
    p3 += dot(p3, p3.zyx + 31.32);
    return fract((p3.x + p3.y) * p3.z);
}

vec3 renderEndCosmicSparks(vec3 rayDir, float pixelDist, vec3 camPos, float time, float swappedDepth) {
    float maxD = swappedDepth >= 1.0 ? 44.0 : min(pixelDist - 0.35, 44.0);
    if (maxD <= 2.5) return vec3(0.0);

    vec3 sparkAccum = vec3(0.0);
    const float cellSize = 5.0;

    for (int i = 0; i < 7; i++) {
        float sampleDist = 3.2 + float(i) * 5.2;
        if (sampleDist >= maxD) break;

        vec3 samplePos = camPos + rayDir * sampleDist;
        // Slow weightless upward spiral drift
        vec3 driftShift = vec3(sin(time * 0.18) * 1.6, time * 0.42, cos(time * 0.15) * 1.6);
        vec3 cell = floor((samplePos - driftShift) / cellSize);

        float seed = endSparkHash(cell * 0.163 + vec3(11.4, 27.9, 41.2));
        if (seed < 0.79) continue;

        float px = endSparkHash(cell + vec3(1.9, 4.7, 7.3));
        float py = endSparkHash(cell + vec3(5.8, 2.2, 6.4));
        float pz = endSparkHash(cell + vec3(8.3, 6.1, 3.5));

        vec3 orbit = vec3(
            sin(time * 0.55 + px * 6.28318) * 0.85,
            cos(time * 0.45 + py * 6.28318) * 0.55,
            cos(time * 0.50 + pz * 6.28318) * 0.85
        );

        vec3 sparkWorldPos = (cell + vec3(px, py, pz)) * cellSize + orbit + driftShift;
        vec3 toSpark = sparkWorldPos - camPos;

        float projT = dot(toSpark, rayDir);
        if (projT < 2.2 || projT > maxD) continue;

        vec3 perp = toSpark - rayDir * projT;
        float angularDist = length(perp) / projT;

        if (angularDist < 0.0045) {
            float pulse = 0.45 + 0.55 * sin(time * (2.2 + px * 2.8) + pz * 14.0);
            float core = exp(-angularDist * angularDist * 880000.0) * 3.0;
            float halo = exp(-angularDist * 1050.0) * 0.38;

            float nearFade = smoothstep(2.2, 5.2, projT);
            float farFade = clamp(1.0 - projT / 44.0, 0.0, 1.0);

            // Royal Violet, Electric Cyan, and rare Stardust Gold motes
            vec3 sparkCol = mix(vec3(0.85, 0.28, 1.45), vec3(0.32, 0.88, 1.45), py);
            if (px > 0.82) sparkCol = vec3(1.45, 1.05, 0.45);

            sparkAccum += sparkCol * (core + halo) * pulse * nearFade * farFade;
        }
    }

    return sparkAccum * float(END_SPARK_BRIGHTNESS);
}

#endif // END_COSMIC_SPARKS
#endif // END_SPARKS_GLSL
