// Procedural Biome-Aware Ambient Particles
// Drifting Cherry/Forest Petals, Lush/Swamp Glowing Spores, and Snowy Biome Snowflakes
#ifndef BIOME_PARTICLES_GLSL
#define BIOME_PARTICLES_GLSL

float biomeParticleHash(vec3 p3) {
    p3 = fract(p3 * 0.1031);
    p3 += dot(p3, p3.zyx + 31.32);
    return fract((p3.x + p3.y) * p3.z);
}

#ifdef AMBIENT_BIOME_PARTICLES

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

#ifdef DESERT_SANDSTORM_FX
vec3 renderDesertSandstormParticles(
    vec3 rayDir,
    float pixelDist,
    vec3 camPos,
    float time,
    float swappedDepth,
    float sandStormWeight,
    float sunVis,
    float caveMask
) {
    float sandActive = sandStormWeight * (1.0 - caveMask);
    if (sandActive <= 0.03) return vec3(0.0);

    float maxD = swappedDepth >= 1.0 ? 24.0 : min(pixelDist - 0.25, 24.0);
    if (maxD <= 1.8) return vec3(0.0);

    vec3 accum = vec3(0.0);
    const float cellSize = 2.6;
    // Fast wind-driven desert sand drift
    vec3 windVel = vec3(6.8, -0.55, 3.4);

    for (int i = 0; i < 6; i++) {
        float sampleDist = 2.0 + float(i) * 3.4;
        if (sampleDist >= maxD) break;

        vec3 samplePos = camPos + rayDir * sampleDist;
        vec3 shiftedPos = samplePos - windVel * time;
        vec3 cell = floor(shiftedPos / cellSize);

        float seed = biomeParticleHash(cell * 0.273 + vec3(11.4, 3.7, 19.2));
        if (seed < 0.72) continue;

        float px = biomeParticleHash(cell + vec3(2.3, 7.1, 4.9));
        float py = biomeParticleHash(cell + vec3(6.8, 1.5, 8.2));
        float pz = biomeParticleHash(cell + vec3(3.1, 9.4, 2.7));

        vec3 swirl = vec3(
            sin(time * 3.2 + px * 6.28318) * 0.35,
            cos(time * 2.5 + py * 6.28318) * 0.22,
            cos(time * 2.9 + pz * 6.28318) * 0.35
        );

        vec3 worldP = (cell + vec3(px, py, pz)) * cellSize + swirl + windVel * time;
        vec3 toP = worldP - camPos;

        float projT = dot(toP, rayDir);
        if (projT < 1.6 || projT > maxD) continue;

        vec3 perp = toP - rayDir * projT;
        // Stretch slightly along wind direction for motion-blurred sand grain streaks
        vec3 windDir = normalize(windVel);
        float alongWind = dot(perp, windDir);
        vec3 crossWind = perp - windDir * alongWind;
        float stretchedDist = length(crossWind + windDir * (alongWind * 0.28)) / projT;

        if (stretchedDist < 0.0055) {
            float grain = exp(-stretchedDist * stretchedDist * 420000.0) * 1.45;
            float haze = exp(-stretchedDist * 650.0) * 0.18;

            float nearFade = smoothstep(1.6, 3.5, projT);
            float farFade = clamp(1.0 - projT / 24.0, 0.0, 1.0);

            vec3 sandCol = mix(vec3(0.92, 0.66, 0.36), vec3(1.12, 0.84, 0.48), py) * (0.22 + 0.78 * sunVis);
            accum += sandCol * (grain + haze) * nearFade * farFade * sandActive;
        }
    }

    return accum * float(SANDSTORM_PARTICLE_DENSITY);
}
#endif // DESERT_SANDSTORM_FX

#ifdef DEEP_DARK_ATMOSPHERE
vec3 renderDeepDarkSpores(
    vec3 rayDir,
    float pixelDist,
    vec3 camPos,
    float time,
    float swappedDepth,
    float caveMask
) {
    float depthFactor = smoothstep(6.0, -32.0, camPos.y) * caveMask;
    if (depthFactor <= 0.04) return vec3(0.0);

    float maxD = swappedDepth >= 1.0 ? 22.0 : min(pixelDist - 0.3, 22.0);
    if (maxD <= 2.0) return vec3(0.0);

    vec3 accum = vec3(0.0);
    const float cellSize = 3.8;
    vec3 driftVel = vec3(0.08, 0.14, -0.06);

    for (int i = 0; i < 5; i++) {
        float sampleDist = 2.4 + float(i) * 3.8;
        if (sampleDist >= maxD) break;

        vec3 samplePos = camPos + rayDir * sampleDist;
        vec3 shiftedPos = samplePos - driftVel * time;
        vec3 cell = floor(shiftedPos / cellSize);

        float seed = biomeParticleHash(cell * 0.317 + vec3(13.1, 27.4, 7.9));
        if (seed < 0.82) continue;

        float px = biomeParticleHash(cell + vec3(5.1, 2.8, 9.4));
        float py = biomeParticleHash(cell + vec3(8.3, 6.2, 1.9));
        float pz = biomeParticleHash(cell + vec3(2.7, 4.5, 7.3));

        vec3 floatWave = vec3(
            sin(time * 0.65 + px * 6.28318) * 0.45,
            cos(time * 0.50 + py * 6.28318) * 0.35,
            cos(time * 0.60 + pz * 6.28318) * 0.45
        );

        vec3 worldP = (cell + vec3(px, py, pz)) * cellSize + floatWave + driftVel * time;
        vec3 toP = worldP - camPos;

        float projT = dot(toP, rayDir);
        if (projT < 2.0 || projT > maxD) continue;

        vec3 perp = toP - rayDir * projT;
        float angDist = length(perp) / projT;

        if (angDist < 0.0052) {
            bool isSoulWisp = (seed > 0.91);
            // At Trial Chamber elevations (Y = -36..4), mix in warm floating copper dust motes
            float trialChamberElev = smoothstep(-40.0, -24.0, camPos.y) * (1.0 - smoothstep(-2.0, 8.0, camPos.y));
            bool isCopperDust = (!isSoulWisp && seed > 0.855 && trialChamberElev > 0.25);

            float core = exp(-angDist * angDist * (isSoulWisp ? 420000.0 : 550000.0)) * (isSoulWisp ? 2.1 : 1.7);
            float halo = exp(-angDist * (isSoulWisp ? 580.0 : 750.0)) * (isSoulWisp ? 0.42 : 0.28);
            float pulse = 0.48 + 0.52 * sin(time * (isSoulWisp ? 2.2 : 1.6) + px * 6.28318);

            float nearFade = smoothstep(2.0, 4.2, projT);
            float farFade = clamp(1.0 - projT / 22.0, 0.0, 1.0);

            vec3 sporeCol = isSoulWisp
                ? vec3(0.42, 0.90, 1.15) * pulse
                : (isCopperDust
                    ? vec3(1.05, 0.72, 0.36) * (0.62 + 0.38 * pulse) * 0.82
                    : mix(vec3(0.06, 0.72, 0.82), vec3(0.18, 0.96, 0.88), py) * pulse);
            accum += sporeCol * (core + halo) * nearFade * farFade * depthFactor;
        }
    }

    return accum * float(DEEP_DARK_FOG_STRENGTH);
}
#endif // DEEP_DARK_ATMOSPHERE

#ifdef UNDERWATER_BUBBLES
vec3 renderUnderwaterBubbles(
    vec3 rayDir,
    float pixelDist,
    vec3 camPos,
    float time,
    float swappedDepth,
    float sunVis
) {
    float maxD = swappedDepth >= 1.0 ? 18.0 : min(pixelDist - 0.25, 18.0);
    if (maxD <= 1.4) return vec3(0.0);

    vec3 accum = vec3(0.0);
    const float cellSize = 2.4;
    vec3 riseVel = vec3(0.06, 0.82, -0.04);

    for (int i = 0; i < 6; i++) {
        float sampleDist = 1.6 + float(i) * 2.6;
        if (sampleDist >= maxD) break;

        vec3 samplePos = camPos + rayDir * sampleDist;
        vec3 shiftedPos = samplePos - riseVel * time;
        vec3 cell = floor(shiftedPos / cellSize);

        float seed = biomeParticleHash(cell * 0.419 + vec3(9.2, 14.7, 23.5));
        if (seed < 0.78) continue;

        float px = biomeParticleHash(cell + vec3(3.4, 8.1, 1.7));
        float py = biomeParticleHash(cell + vec3(7.2, 2.9, 5.6));
        float pz = biomeParticleHash(cell + vec3(1.9, 6.4, 8.8));

        vec3 wobble = vec3(
            sin(time * 2.4 + px * 6.28318) * 0.22,
            cos(time * 1.6 + py * 6.28318) * 0.12,
            cos(time * 2.1 + pz * 6.28318) * 0.22
        );

        vec3 worldP = (cell + vec3(px, py, pz)) * cellSize + wobble + riseVel * time;
        vec3 toP = worldP - camPos;

        float projT = dot(toP, rayDir);
        if (projT < 1.3 || projT > maxD) continue;

        vec3 perp = toP - rayDir * projT;
        float angDist = length(perp) / projT;
        float bubbleRadius = mix(0.0022, 0.0046, py);

        if (angDist < bubbleRadius * 1.45) {
            // Hollow bubble rim + crisp specular glint
            float rim = exp(-pow((angDist - bubbleRadius * 0.78) / (bubbleRadius * 0.28), 2.0)) * 0.95;
            float fill = smoothstep(bubbleRadius, 0.0, angDist) * 0.22;
            float nearFade = smoothstep(1.3, 3.0, projT);
            float farFade = clamp(1.0 - projT / 18.0, 0.0, 1.0);

            vec3 bubbleCol = vec3(0.58, 0.88, 1.05) * (0.28 + 0.72 * sunVis);
            accum += bubbleCol * (rim + fill) * nearFade * farFade;
        }
    }

    return accum;
}
#endif // UNDERWATER_BUBBLES

#endif // BIOME_PARTICLES_GLSL
