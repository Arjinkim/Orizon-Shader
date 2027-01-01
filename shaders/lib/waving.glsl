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
    float rainFactor = smoothstep(0.02, 0.60, rainVal);
    // Storm wind/turbulence only activates during Thunder, not normal Rain
    float stormFactor = smoothstep(0.05, 0.85, thunderVal);

    float weatherMult = mix(1.0, float(WAVY_RAIN_MULTIPLIER), rainFactor);
    weatherMult = mix(weatherMult, float(WAVY_STORM_MULTIPLIER), stormFactor);

    // Keep phase time strictly monotonic (never multiply frameTimeCounter by rainStrength)
    // so starting/stopping rain never causes time-warp jumps!
    float t = frameTimeCounter * float(WAVY_SPEED);
    const vec2 windDir = vec2(0.85, 0.52);
    float windCoord = dot(pos.xz, windDir);

    // Calm slow wave + higher-frequency rain/storm harmonics blended smoothly by amplitude
    float calmWave  = sin(windCoord * 0.25 - t * 1.85 + pos.y * 0.20) * 0.72
                    + sin(windCoord * 0.55 + pos.x * 0.4 - t * 3.2) * 0.28;
    float rainWave  = sin(windCoord * 0.30 - t * 3.4 + pos.y * 0.25) * 0.65
                    + sin(windCoord * 0.65 - t * 5.6) * 0.35;
    float flutter   = sin(dot(pos, vec3(1.2, 0.9, 1.4)) * 2.5 - t * 7.2);

    float baseDisp = mix(calmWave, rainWave, clamp(rainFactor * 0.35 + stormFactor * 0.45, 0.0, 0.80));
    float plantDisp = (baseDisp + flutter * (0.05 + 0.03 * rainFactor + 0.16 * stormFactor)) * weatherMult;
    vec2 xzOffset = windDir * plantDisp * 0.16 * float(WAVY_STRENGTH);
    float yOffset = -length(xzOffset) * 0.28;

    return vec3(xzOffset.x, yOffset, xzOffset.y);
}

// Organic leaf flutter & canopy sway (ลมพัดเบาๆ ตอนอากาศปกติ และพัดแรงขึ้นอย่างนุ่มนวลตอนฝนตก/พายุ โดยไม่กระตุกวาป)
vec3 calcMoveLeaves(in vec3 pos) {
    float rainVal = clamp(rainStrength, 0.0, 1.0);
    float thunderVal = clamp(thunderStrength, 0.0, 1.0);
    float rainFactor = smoothstep(0.02, 0.60, rainVal);
    // Storm wind/turbulence only activates during Thunder, not normal Rain
    float stormFactor = smoothstep(0.05, 0.85, thunderVal);

    float weatherMult = mix(1.0, float(WAVY_RAIN_MULTIPLIER), rainFactor);
    weatherMult = mix(weatherMult, float(WAVY_STORM_MULTIPLIER), stormFactor);

    // Strictly monotonic time prevents phase-jump warping when rain/storm fades in or out
    float t = frameTimeCounter * float(WAVY_SPEED);

    // Wind axes
    const vec2 windDir = vec2(0.85, 0.52);
    const vec2 crossWind = vec2(-0.52, 0.85);
    float windCoord = dot(pos.xz, windDir);
    float crossCoord = dot(pos.xz, crossWind);

    // 1. Macro canopy wind sway (gentle breezy sway in normal rain, faster strong sway in thunder)
    float gust = 0.85 + 0.25 * sin(windCoord * 0.08 - t * 0.65);
    float calmSway = sin(windCoord * 0.05 - t * 1.40) * gust;
    float fastSway = sin(windCoord * 0.07 - t * 2.75) * gust;
    float primarySway = mix(calmSway, fastSway, clamp(rainFactor * 0.32 + stormFactor * 0.48, 0.0, 0.80));

    float crossSway = cos(crossCoord * 0.07 - t * 1.10 + 1.2) * 0.35;
    float verticalBob = -abs(primarySway + crossSway) * 0.15;

    vec3 canopySway = vec3(
        windDir.x * primarySway + crossWind.x * crossSway,
        verticalBob,
        windDir.y * primarySway + crossWind.y * crossSway
    ) * 0.11;

    // 2. High-frequency micro leaf cluster fluttering / rustling
    vec3 phase1 = pos.yzx * 1.7 + pos.xyz * 0.8;
    vec3 phase2 = pos.zxy * 2.5 - pos.yzx * 1.1;
    vec3 phase3 = pos.yxz * 3.6 + pos.zxy * 1.5;

    vec3 flutter1 = sin(t * vec3(2.8, 3.4, 3.1) + phase1) * 0.045;
    vec3 flutter2 = cos(t * vec3(5.2, 6.1, 5.6) + phase2) * (0.022 + 0.012 * rainFactor + 0.018 * stormFactor);
    vec3 flutter3 = sin(t * vec3(8.5, 9.6, 8.2) + phase3) * (0.012 + 0.032 * stormFactor);

    vec3 microFlutter = flutter1 + flutter2 + flutter3;

    // 3. Storm turbulent gusts (controlled so leaves stay attached to trunks)
    float stormGust = sin(windCoord * 0.28 - t * 5.2) * stormFactor;
    vec3 turbulence = vec3(stormGust * 0.14, -abs(stormGust) * 0.08, stormGust * 0.10);

    vec3 totalMove = (canopySway + microFlutter + turbulence) * weatherMult * float(WAVY_STRENGTH);
    return totalMove;
}

vec3 calcMoveLeaves(in vec3 pos, in float f0, in float f1, in float f2, in float f3, in float f4, in float f5, in vec3 amp1, in vec3 amp2) {
    return calcMoveLeaves(pos);
}

#endif // WAVING_GLSL
