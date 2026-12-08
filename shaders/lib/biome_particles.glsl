// Procedural Biome-Aware Ambient Particles
// Drifting Cherry/Forest Petals, Lush/Swamp Glowing Spores, and Snowy Biome Snowflakes
#ifndef BIOME_PARTICLES_GLSL
#define BIOME_PARTICLES_GLSL

#ifdef AMBIENT_BIOME_PARTICLES

float biomeParticleHash(vec3 p3) {
    p3 = fract(p3 * 0.1031);
    p3 += dot(p3, p3.zyx + 31.32);
    return fract((p3.x + p3.y) * p3.z);
}

vec3 renderBiomeAmbientParticles(
    vec3 rayDir,
    float pixelDist,
    vec3 camPos,
    float time,
    float swappedDepth,
    float isSnow,
    float isLushSwamp,
    float isForestCherry,
    float sunVis,
    float goldenMotes
) {
    float activeWeight = max(max(isSnow, max(isLushSwamp, isForestCherry)), goldenMotes * 0.85);
    if (activeWeight <= 0.05) return vec3(0.0);

    float maxD = swappedDepth >= 1.0 ? 28.0 : min(pixelDist - 0.3, 28.0);
    if (maxD <= 2.5) return vec3(0.0);

    vec3 accum = vec3(0.0);
    const float cellSize = 4.2;

    // Gentle wind drift vector depending on biome (snow falls faster, spores float gently)
    vec3 driftVel = vec3(0.55, -0.55, 0.35);
    if (isSnow > 0.5) {
        driftVel = vec3(0.85, -1.15, 0.50);
    } else if (isLushSwamp > 0.5) {
        driftVel = vec3(0.18, 0.15, 0.12);
    }

    for (int i = 0; i < 6; i++) {
        float sampleDist = 2.8 + float(i) * 4.0;
        if (sampleDist >= maxD) break;

        vec3 samplePos = camPos + rayDir * sampleDist;
        vec3 shiftedPos = samplePos - driftVel * time;
        vec3 cell = floor(shiftedPos / cellSize);

        float seed = biomeParticleHash(cell * 0.191 + vec3(5.3, 17.8, 29.1));
        if (seed < 0.80) continue;

        float px = biomeParticleHash(cell + vec3(1.7, 3.9, 6.1));
        float py = biomeParticleHash(cell + vec3(4.2, 8.5, 2.4));
        float pz = biomeParticleHash(cell + vec3(7.9, 2.1, 9.3));

        vec3 flutter = vec3(
            sin(time * 1.1 + px * 6.28318) * 0.55,
            cos(time * 0.8 + py * 6.28318) * 0.30,
            cos(time * 1.0 + pz * 6.28318) * 0.55
        );

        vec3 worldP = (cell + vec3(px, py, pz)) * cellSize + flutter + driftVel * time;
        vec3 toP = worldP - camPos;

        float projT = dot(toP, rayDir);
        if (projT < 2.2 || projT > maxD) continue;

        vec3 perp = toP - rayDir * projT;
        float angDist = length(perp) / projT;

        if (angDist < 0.0048) {
            float core = exp(-angDist * angDist * 650000.0) * 2.2;
            float halo = exp(-angDist * 900.0) * 0.25;

            float nearFade = smoothstep(2.2, 4.8, projT);
            float farFade = clamp(1.0 - projT / 28.0, 0.0, 1.0);

            vec3 pCol = vec3(0.0);
            float biomeMax = max(isSnow, max(isLushSwamp, isForestCherry));
            if (biomeMax < 0.25 && goldenMotes > 0.05) {
                // Warm shimmering Golden Hour sunlit dust & pollen motes
                float shimmer = 0.55 + 0.45 * sin(time * 2.4 + px * 6.28318);
                pCol = vec3(1.25, 0.96, 0.52) * shimmer * 0.78;
            } else if (isSnow >= isLushSwamp && isSnow >= isForestCherry) {
                // Crisp sunlit icy-white snowflakes
                pCol = vec3(0.85, 0.92, 1.05) * (0.28 + 0.72 * sunVis);
            } else if (isLushSwamp >= isForestCherry) {
                // Soft bioluminescent emerald-lime ambient spores
                float pulse = 0.6 + 0.4 * sin(time * 2.2 + px * 6.28318);
                pCol = vec3(0.45, 1.05, 0.42) * pulse * 0.85;
            } else {
                // Delicate cherry-pink blossom petals & sunlit forest pollen
                vec3 petalPink = vec3(1.05, 0.62, 0.78);
                vec3 warmPollen = vec3(1.05, 0.95, 0.62);
                pCol = mix(petalPink, warmPollen, step(0.55, py)) * (0.22 + 0.78 * sunVis);
            }

            accum += pCol * (core + halo) * nearFade * farFade * activeWeight;
        }
    }

    return accum * float(BIOME_PARTICLE_DENSITY);
}

#endif // AMBIENT_BIOME_PARTICLES
#endif // BIOME_PARTICLES_GLSL
