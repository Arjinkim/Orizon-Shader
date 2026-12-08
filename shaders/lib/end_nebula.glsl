// Orizon Signature End Sky: Gargantua Supermassive Black Hole with Relativistic Jets,
// Giant Planetary Ring, Dimensional Space Rifts, Cosmic Nebula, and Void Abyss Glow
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

    // 1. Velvety Plum-Violet Deep Space + Subtle Cosmic Nebula
    vec3 rotDir = dir;
    float ang = time * 0.004;
    float ca = cos(ang), sa = sin(ang);
    rotDir.xz = mat2(ca, -sa, sa, ca) * rotDir.xz;

    float band = exp(-abs(rotDir.y * 0.72 + rotDir.x * 0.48) * 3.4);
    float neb1 = endFbm(rotDir * 3.2 + vec3(0.0, time * 0.008, 0.0));
    float neb2 = endFbm(rotDir * 6.8 - vec3(time * 0.008, 0.0, time * 0.011));
    float dustLane = 1.0 - smoothstep(0.45, 0.78, endFbm(rotDir * 5.4 + vec3(3.1, -1.7, 2.4))) * 0.60;

    // Deep velvety plum-indigo zenith so stars, curtains, Black Hole & Ring pop cleanly
    vec3 baseSpace = vec3(0.032, 0.014, 0.056);
    vec3 nebulaCol = mix(vec3(0.08, 0.03, 0.16), vec3(0.32, 0.12, 0.48), smoothstep(0.32, 0.74, neb1));
    nebulaCol = mix(nebulaCol, vec3(0.68, 0.34, 0.52), smoothstep(0.58, 0.88, neb2) * 0.35);
    vec3 sky = baseSpace + nebulaCol * (0.10 + 0.55 * band) * (0.35 + 0.75 * neb1) * dustLane;

    // 2. Luminous Lavender-Orchid Horizon Aura & Vertical Astral Curtain Beams (360-deg seamless)
    vec2 horizDir = normalize(dir.xz + vec2(1e-5, 0.0));
    float horizonGlow = exp(-max(dir.y, 0.0) * 5.4) * smoothstep(-0.45, 0.02, dir.y);
    float belowGlow   = smoothstep(0.05, -0.45, dir.y);

    // Seamless vertical shimmering light pillars rising smoothly from the horizon (zero at zenith — no pinwheel!)
    float tShift = time * 0.045;
    float cBroad = endFbm(vec3(horizDir * 2.8 + vec2(tShift, -tShift * 0.6), dir.y * 0.35 + 1.2));
    float cFine  = endFbm(vec3(horizDir * 8.5 - vec2(tShift * 1.4, tShift * 0.8), dir.y * 0.25 + 4.7));
    float cShaft = smoothstep(0.34, 0.78, cBroad) * (0.45 + 0.85 * smoothstep(0.38, 0.82, cFine));
    float zenithFade = smoothstep(0.62, 0.14, dir.y);
    float curtainHeight = exp(-max(dir.y, 0.0) * 2.8) * smoothstep(-0.20, 0.04, dir.y) * zenithFade;
    float warmPatch = smoothstep(0.46, 0.76, endFbm(vec3(horizDir * 1.9 + vec2(-tShift * 0.5, 2.1), 0.4)));

    vec3 orchidCol = vec3(0.68, 0.36, 0.92);
    vec3 roseCol   = vec3(0.96, 0.56, 0.80);
    vec3 curtainCol = mix(orchidCol, roseCol, warmPatch);

    sky += mix(vec3(0.46, 0.22, 0.70), vec3(0.76, 0.44, 0.84), warmPatch * 0.65) * horizonGlow * zenithFade * 0.72;
    sky += curtainCol * cShaft * curtainHeight * 0.95;
    // Seamless distant warm champagne-gold cloud sea backdrop below the horizon
    float belowWave = 0.65 + 0.35 * endFbm(vec3(horizDir * 3.5 + vec2(tShift * 0.4, 0.0), dir.y * 4.0));
    vec3 cloudSeaHorizon = mix(vec3(0.32, 0.27, 0.25), vec3(0.76, 0.69, 0.54), belowWave);
    sky = mix(sky, cloudSeaHorizon * 0.85, belowGlow * 0.82);

    // 3. Crisp Sparkling Starfield (bright white-lavender pinpoints visible in the upper plum sky)
    vec3 starCell = floor(dir * 240.0);
    float sRnd = endHash31(starCell);
    if (sRnd > 0.985) {
        vec3 starCenter = normalize(starCell + 0.5);
        float dStar = length(dir - starCenter) * 240.0;
        float twinkle = 0.72 + 0.28 * sin(time * 2.4 + sRnd * 95.0);
        float starGlow = exp(-dStar * dStar * 38.0) * twinkle;
        float starVis = smoothstep(-0.02, 0.22, dir.y);
        vec3 starTint = mix(vec3(0.92, 0.90, 1.0), vec3(1.0, 0.82, 0.96), fract(sRnd * 53.7));
        sky += starTint * starGlow * starVis * 3.2;
    }

    // 4. Sweeping Dusty Astral Planetary Ring (organic fine ringlets + Cassini gap, no simple stripes)
    #ifdef END_PLANETARY_RING
        vec3 ringNormal = normalize(vec3(-0.34, 0.84, 0.42));
        float planeDist = dot(dir, ringNormal);
        float ringEnvelope = exp(-pow(planeDist / 0.072, 2.0));
        if (ringEnvelope > 0.008) {
            float azim = atan(dir.z, dir.x);
            float fineNoise = endFbm(vec3(planeDist * 38.0, azim * 2.5 + time * 0.015, 2.4));
            float microNoise = endNoise3D(vec3(planeDist * 110.0, azim * 9.0, 5.1));
            float ringlets = smoothstep(0.20, 0.82, fineNoise) * (0.65 + 0.35 * microNoise);
            // Crisp dark Cassini division & subtle Encke gap
            float cassiniGap = 1.0 - 0.88 * exp(-pow((planeDist - 0.014) / 0.0075, 2.0));
            float enckeGap   = 1.0 - 0.65 * exp(-pow((planeDist + 0.026) / 0.0040, 2.0));
            float horizonFade = smoothstep(-0.12, 0.22, dir.y);
            vec3 ringCol = mix(vec3(0.42, 0.24, 0.68), vec3(1.05, 0.82, 0.58), smoothstep(0.30, 0.75, fineNoise));
            sky += ringCol * ringEnvelope * ringlets * cassiniGap * enckeGap * horizonFade * 0.78;
        }
    #endif

    // 5. Dimensional Space Rifts (fractured glowing violet-cyan cracks in space-time)
    #ifdef END_SPACE_RIFTS
        if (dir.y > 0.02) {
            vec2 riftUV = dir.xz / (dir.y + 0.35);
            float warp = endFbm(vec3(riftUV * 2.2, time * 0.05)) * 0.85;
            float crackField = abs(sin(riftUV.x * 2.4 + riftUV.y * 1.6 + warp * 4.5));
            float riftMask = smoothstep(0.05, 0.35, dir.y) * (1.0 - smoothstep(0.75, 0.98, dir.y));
            float riftCore = exp(-crackField * 38.0);
            float riftHalo = exp(-crackField * 9.0) * 0.30;
            float riftPulse = 0.65 + 0.35 * sin(time * 1.4 + warp * 6.0);
            // Keep rifts localized to specific sky pockets rather than covering the whole dome
            float pocket = smoothstep(0.56, 0.78, endFbm(vec3(riftUV * 0.95 + vec2(4.2, -2.8), 0.5)));
            vec3 riftCol = mix(vec3(0.48, 0.12, 1.15), vec3(0.35, 0.92, 1.25), riftCore);
            sky += riftCol * (riftCore * 1.4 + riftHalo) * riftMask * pocket * riftPulse;
        }
    #endif

    // 6. Gargantua Supermassive Black Hole + Gravitational Lensing + Relativistic Jets
    vec3 bhDir = normalize(vec3(0.24, 0.64, -0.73));
    vec3 bhRight = normalize(cross(vec3(0.0, 1.0, 0.0), bhDir));
    vec3 bhUp = normalize(cross(bhDir, bhRight));

    float cosTheta = dot(dir, bhDir);
    if (cosTheta > 0.52) {
        float bhConeFade = smoothstep(0.52, 0.74, cosTheta);
        vec2 localPos = vec2(dot(dir, bhRight), dot(dir, bhUp));
        float r = length(localPos);

        const float horizonRadius = 0.115;

        // Tilted coordinate frame for the accretion disk & polar jets
        const float tiltCos = 0.9135; // ~24 deg tilt
        const float tiltSin = 0.4067;
        vec2 diskCoord = vec2(
            localPos.x * tiltCos + localPos.y * tiltSin,
           -localPos.x * tiltSin + localPos.y * tiltCos
        );

        // Relativistic Polar Jets (collimated plasma beams shooting from north & south poles, smoothly faded)
        float jetAxisDist = abs(diskCoord.x);
        float jetAlong = abs(diskCoord.y);
        float jetWidth = 0.012 + jetAlong * 0.070;
        float jetBeam = exp(-pow(jetAxisDist / jetWidth, 2.0))
                      * smoothstep(horizonRadius * 0.85, horizonRadius * 1.35, jetAlong)
                      * exp(-jetAlong * 5.2)
                      * bhConeFade;
        float jetFlow = 0.7 + 0.3 * endFbm(vec3(diskCoord.x * 24.0, jetAlong * 18.0 - time * 1.6, 2.0));
        vec3 jetColor = mix(vec3(0.45, 0.18, 1.10), vec3(0.65, 0.88, 1.45), exp(-jetAxisDist * 45.0));
        vec3 relativisticJets = jetColor * jetBeam * jetFlow * 1.65;

        // Primary Equatorial Accretion Disk (flattened perspective ring)
        vec2 squashed = vec2(diskCoord.x, diskCoord.y * 4.4);
        float diskR = length(squashed);
        float diskAngle = atan(squashed.y, squashed.x);

        float swirl1 = endFbm(vec3(cos(diskAngle * 2.0 + time * 0.55), sin(diskAngle * 2.0 + time * 0.55), diskR * 15.0));
        float swirl2 = endFbm(vec3(cos(diskAngle * 4.0 - time * 0.85), sin(diskAngle * 4.0 - time * 0.85), diskR * 24.0));
        float diskBand = smoothstep(horizonRadius * 0.92, horizonRadius * 1.32, diskR)
                       * exp(-max(diskR - horizonRadius * 1.28, 0.0) * 9.5);

        // Relativistic Doppler Beaming: approaching side (left/right) blazes gold-white, receding shifts violet-crimson
        float doppler = clamp(diskCoord.x / max(diskR, 0.001), -1.0, 1.0);
        float beaming = 0.65 + 0.65 * (doppler * 0.5 + 0.5);
        vec3 recedingCol = vec3(0.88, 0.16, 0.58);
        vec3 approachingCol = vec3(1.35, 0.92, 0.48);
        vec3 diskBaseCol = mix(recedingCol, approachingCol, doppler * 0.5 + 0.5);
        diskBaseCol = mix(diskBaseCol, vec3(0.95, 0.92, 1.25), smoothstep(0.62, 0.92, swirl1 * swirl2 * 1.9));
        vec3 accretion = diskBaseCol * diskBand * (0.55 + 0.95 * swirl1) * beaming * 3.4;

        // Gravitational Lensing Einstein Arcs (rear disk light bent OVER and UNDER the event horizon!)
        float lensR = length(vec2(diskCoord.x, diskCoord.y * 1.04));
        float lensArc = exp(-pow((lensR - horizonRadius * 1.14) / 0.022, 2.0))
                      * smoothstep(0.02, 0.25, abs(diskCoord.y) / max(lensR, 0.001));
        float lensSwirl = 0.65 + 0.55 * endFbm(vec3(diskCoord.x * 12.0 + time * 0.4, diskCoord.y * 12.0, 3.0));
        vec3 lensedDisk = mix(vec3(1.15, 0.58, 0.28), vec3(0.92, 0.65, 1.35), 0.35 + 0.35 * sin(diskCoord.x * 8.0))
                        * lensArc * lensSwirl * beaming * 2.2;

        // Razor-sharp Photon Ring + Soft Cosmic Corona around the Shadow
        float photonRing = exp(-pow((r - horizonRadius * 1.03) / 0.0065, 2.0)) * 3.2;
        float outerHalo = exp(-pow(max(r - horizonRadius, 0.0) / 0.095, 2.0)) * 0.58;
        vec3 ringColor = vec3(1.15, 0.78, 1.35) * photonRing + vec3(0.38, 0.14, 0.78) * outerHalo;

        // Pure black Event Horizon occludes background + rear disk, while front equatorial disk crosses in front
        float horizonMask = smoothstep(horizonRadius * 0.93, horizonRadius * 1.03, r);
        float frontDisk = smoothstep(-0.018, 0.018, -diskCoord.y);

        sky *= horizonMask;
        sky += relativisticJets * horizonMask;
        sky += ringColor;
        sky += lensedDisk * horizonMask;
        sky += accretion * mix(horizonMask, 1.0, frontDisk);
    }

    return sky * float(END_NEBULA_BRIGHTNESS);
}

#endif // END_NEBULA_BLACKHOLE
#endif // END_NEBULA_GLSL
