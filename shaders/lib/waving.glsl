#ifndef WAVING_GLSL
#define WAVING_GLSL

// High quality dynamic wind simulation for plants, leaves, and trees in Orizon Shader

#ifndef RAIN_STRENGTH_UNIFORM_DEFINED
#define RAIN_STRENGTH_UNIFORM_DEFINED
// uniform float rainStrength is provided by the vertex stages
#endif

// Dynamic Weather Wind Simulation for Ground Plants
vec3 calcMovePlants(in vec3 pos) {
    float rainVal = clamp(rainStrength, 0.0, 1.0);
    float thunderVal = clamp(thunderStrength, 0.0, 1.0);
    float rainFactor = smoothstep(0.05, 0.65, rainVal);
    float stormFactor = max(smoothstep(0.75, 1.0, rainVal) * 0.35, thunderVal);

    float weatherMult = mix(1.0, float(WAVY_RAIN_MULTIPLIER), rainFactor);
    weatherMult = mix(weatherMult, float(WAVY_STORM_MULTIPLIER), stormFactor);

    float weatherSpeed = mix(1.0, 1.45, rainFactor);
    weatherSpeed = mix(weatherSpeed, 2.35, stormFactor);

    float t = frameTimeCounter * float(WAVY_SPEED) * weatherSpeed;
    const vec2 windDir = vec2(0.85, 0.52);
    float windCoord = dot(pos.xz, windDir);

    float wave1 = sin(windCoord * 0.25 - t * 3.0 + pos.y * 0.20);
    float wave2 = sin(windCoord * 0.55 + pos.x * 0.4 - t * 5.5);
    float flutter = sin(dot(pos, vec3(1.2, 0.9, 1.4)) * 2.5 - t * 9.0);

    float plantDisp = (wave1 * 0.70 + wave2 * 0.30 + flutter * (0.15 + 0.25 * stormFactor)) * weatherMult;
    vec2 xzOffset = windDir * plantDisp * 0.45 * float(WAVY_STRENGTH);
    float yOffset = -length(xzOffset) * 0.35;

    return vec3(xzOffset.x, yOffset, xzOffset.y);
}

// Organic leaf flutter & canopy sway (พริ้วสั่นไหวและขยับไปมา)
vec3 calcMoveLeaves(in vec3 pos) {
    float rainVal = clamp(rainStrength, 0.0, 1.0);
    float thunderVal = clamp(thunderStrength, 0.0, 1.0);
    float rainFactor = smoothstep(0.05, 0.65, rainVal);
    float stormFactor = max(smoothstep(0.75, 1.0, rainVal) * 0.35, thunderVal);

    float weatherMult = mix(1.0, float(WAVY_RAIN_MULTIPLIER), rainFactor);
    weatherMult = mix(weatherMult, float(WAVY_STORM_MULTIPLIER), stormFactor);

    float weatherSpeed = mix(1.0, 1.45, rainFactor);
    weatherSpeed = mix(weatherSpeed, 2.35, stormFactor);

    float t = frameTimeCounter * float(WAVY_SPEED) * weatherSpeed;

    // Wind axes
    const vec2 windDir = vec2(0.85, 0.52);
    const vec2 crossWind = vec2(-0.52, 0.85);
    float windCoord = dot(pos.xz, windDir);
    float crossCoord = dot(pos.xz, crossWind);

    // 1. Macro canopy wind sway (low spatial frequency so whole tree branches sway together)
    // Dynamic periodic gusts
    float gust = 0.80 + 0.35 * sin(windCoord * 0.08 - t * 0.90);
    float primarySway = sin(windCoord * 0.05 - t * 2.2) * gust;
    float crossSway = cos(crossCoord * 0.07 - t * 1.6 + 1.2) * 0.45;
    float verticalBob = -abs(primarySway + crossSway) * 0.20;

    vec3 canopySway = vec3(
        windDir.x * primarySway + crossWind.x * crossSway,
        verticalBob,
        windDir.y * primarySway + crossWind.y * crossSway
    ) * 0.38;

    // 2. High-frequency micro leaf cluster fluttering / rustling (สั่นไหวพริ้วรอบทิศทาง 3D)
    // Multi-frequency harmonic waves with spatially varying 3D phase per leaf block
    vec3 phase1 = pos.yzx * 1.7 + pos.xyz * 0.8;
    vec3 phase2 = pos.zxy * 2.5 - pos.yzx * 1.1;
    vec3 phase3 = pos.yxz * 3.6 + pos.zxy * 1.5;

    vec3 flutter1 = sin(t * vec3(4.2, 5.1, 4.7) + phase1) * 0.13;
    vec3 flutter2 = cos(t * vec3(7.4, 8.8, 8.1) + phase2) * 0.08;
    vec3 flutter3 = sin(t * vec3(11.3, 12.6, 10.9) + phase3) * (0.04 + 0.06 * stormFactor);

    vec3 microFlutter = flutter1 + flutter2 + flutter3;

    // 3. Storm turbulent whipping gusts
    float stormGust = sin(windCoord * 0.32 - t * 7.0) * stormFactor;
    vec3 turbulence = vec3(stormGust * 0.42, -abs(stormGust) * 0.28, stormGust * 0.32);

    vec3 totalMove = (canopySway + microFlutter + turbulence) * weatherMult * float(WAVY_STRENGTH);
    return totalMove;
}

vec3 calcMoveLeaves(in vec3 pos, in float f0, in float f1, in float f2, in float f3, in float f4, in float f5, in vec3 amp1, in vec3 amp2) {
    return calcMoveLeaves(pos);
}

#endif // WAVING_GLSL
