// Animated Cosmic End Nebula & Gravitational-Lensed Void Black Hole
#ifndef END_NEBULA_GLSL
#define END_NEBULA_GLSL

#ifdef END_NEBULA_BLACKHOLE

float endHash31(vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.zyx + 31.32);
    return fract((p.x + p.y) * p.z);
}

float endNoise3D(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);

    float n000 = endHash31(i + vec3(0.0, 0.0, 0.0));
    float n100 = endHash31(i + vec3(1.0, 0.0, 0.0));
    float n010 = endHash31(i + vec3(0.0, 1.0, 0.0));
    float n110 = endHash31(i + vec3(1.0, 1.0, 0.0));
    float n001 = endHash31(i + vec3(0.0, 0.0, 1.0));
    float n101 = endHash31(i + vec3(1.0, 0.0, 1.0));
    float n011 = endHash31(i + vec3(0.0, 1.0, 1.0));
    float n111 = endHash31(i + vec3(1.0, 1.0, 1.0));

    float nx00 = mix(n000, n100, f.x);
    float nx10 = mix(n010, n110, f.x);
    float nx01 = mix(n001, n101, f.x);
    float nx11 = mix(n011, n111, f.x);

    float nxy0 = mix(nx00, nx10, f.y);
    float nxy1 = mix(nx01, nx11, f.y);
    return mix(nxy0, nxy1, f.z);
}

float endFbm(vec3 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * endNoise3D(p);
        p = p * 2.08 + vec3(13.1, 7.7, 19.3);
        a *= 0.5;
    }
    return v;
}

vec3 renderEndNebulaAndBlackHole(vec3 viewDir, float time) {
    vec3 dir = normalize(viewDir);

    // 1. Deep Void Cosmic Nebula Band
    vec3 rotDir = dir;
    float ang = time * 0.008;
    float ca = cos(ang), sa = sin(ang);
    rotDir.xz = mat2(ca, -sa, sa, ca) * rotDir.xz;

    float band = exp(-abs(rotDir.y * 0.85 + rotDir.x * 0.35) * 3.2);
    float neb1 = endFbm(rotDir * 3.2 + vec3(0.0, time * 0.015, 0.0));
    float neb2 = endFbm(rotDir * 6.5 - vec3(time * 0.01, 0.0, time * 0.012));

    vec3 nebulaCol = mix(vec3(0.08, 0.02, 0.18), vec3(0.32, 0.10, 0.55), smoothstep(0.32, 0.72, neb1));
    nebulaCol = mix(nebulaCol, vec3(0.14, 0.42, 0.72), smoothstep(0.45, 0.82, neb2) * 0.65);
    vec3 sky = nebulaCol * (0.28 + 0.95 * band) * (0.55 + 0.65 * neb1);

    // 2. Crisp Deep-Space End Stars
    vec3 starCell = floor(dir * 260.0);
    float sRnd = endHash31(starCell);
    if (sRnd > 0.992) {
        vec3 starCenter = normalize(starCell + 0.5);
        float dStar = length(dir - starCenter) * 260.0;
        float twinkle = 0.7 + 0.3 * sin(time * 2.4 + sRnd * 90.0);
        float starGlow = exp(-dStar * dStar * 42.0) * twinkle;
        vec3 starTint = mix(vec3(0.75, 0.85, 1.0), vec3(0.95, 0.65, 1.0), fract(sRnd * 53.7));
        sky += starTint * starGlow * 2.2;
    }

    // 3. Gravitational-Lensed Void Black Hole high in the End sky
    vec3 bhDir = normalize(vec3(0.28, 0.74, -0.60));
    vec3 bhRight = normalize(cross(vec3(0.0, 1.0, 0.0), bhDir));
    vec3 bhUp = normalize(cross(bhDir, bhRight));

    float cosTheta = dot(dir, bhDir);
    if (cosTheta > 0.75) {
        vec2 localPos = vec2(dot(dir, bhRight), dot(dir, bhUp));
        float r = length(localPos);

        const float horizonRadius = 0.072;

        // Tilted rotating accretion disk
        vec2 diskCoord = vec2(localPos.x * 0.92 + localPos.y * 0.38, -localPos.x * 0.38 + localPos.y * 0.92);
        vec2 squashed = vec2(diskCoord.x, diskCoord.y * 3.8);
        float diskR = length(squashed);
        float diskAngle = atan(squashed.y, squashed.x);

        float swirlNoise = endFbm(vec3(cos(diskAngle * 2.0 + time * 0.45), sin(diskAngle * 2.0 + time * 0.45), diskR * 16.0));
        float diskBand = smoothstep(horizonRadius * 0.95, horizonRadius * 1.45, diskR)
                       * exp(-max(diskR - horizonRadius * 1.35, 0.0) * 14.0);
        float doppler = 0.75 + 0.45 * clamp(diskCoord.x / max(diskR, 0.001), -1.0, 1.0);
        vec3 diskColor = mix(vec3(0.45, 0.12, 0.85), vec3(0.55, 0.82, 1.35), swirlNoise * doppler);
        vec3 accretion = diskColor * diskBand * (0.65 + 0.75 * swirlNoise) * 2.8;

        // Sharp photon ring around event horizon
        float photonRing = exp(-pow((r - horizonRadius * 1.06) / 0.0075, 2.0)) * 2.4;
        float outerHalo = exp(-pow(max(r - horizonRadius, 0.0) / 0.065, 2.0)) * 0.48;
        vec3 ringColor = vec3(0.68, 0.45, 1.25) * photonRing + vec3(0.28, 0.16, 0.65) * outerHalo;

        // Event horizon blackness occludes background behind the black hole, while front disk passes in front
        float horizonMask = smoothstep(horizonRadius * 0.92, horizonRadius * 1.04, r);
        float frontDisk = smoothstep(-0.015, 0.015, -diskCoord.y);

        sky *= horizonMask;
        sky += ringColor;
        sky += accretion * mix(horizonMask, 1.0, frontDisk);
    }

    return sky * float(END_NEBULA_BRIGHTNESS);
}

#endif // END_NEBULA_BLACKHOLE
#endif // END_NEBULA_GLSL
