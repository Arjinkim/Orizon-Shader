// Orizon Epic Arctic-Abyss End Sky: Swirling Storm Nebula, Glacial Aurora Curtains,
// Branching Sky Lightning Bolts, Icy Planetary Ring, Void Meteors & Gargantua Black Hole
#ifndef END_NEBULA_GLSL
#define END_NEBULA_GLSL

#ifdef END_NEBULA_BLACKHOLE

float endHash31(vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.zyx + 31.32);
    return fract((p.x + p.y) * p.z);
}

float endHash11(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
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

// Animated branching jagged sky lightning arcs cracking across the upper End storm dome
vec3 renderEndSkyLightning(vec3 dir, float time) {
    if (dir.y < -0.02) return vec3(0.0);
    vec3 bolts = vec3(0.0);

    for (int b = 0; b < 3; b++) {
        float seed = float(b) * 3.71 + 1.13;
        float period = 3.2 + float(b) * 1.4;
        float cycle = floor(time / period + seed);
        float localT = fract(time / period + seed) * period;

        float activeRnd = endHash11(cycle * 17.3 + seed * 9.1);
        if (activeRnd < 0.20) continue;

        float t0 = endHash11(cycle * 31.7 + seed * 5.3) * (period * 0.58);
        float dt = localT - t0;
        if (dt < 0.0 || dt > 0.68) continue;

        float flash = exp(-dt * 11.0) + exp(-abs(dt - 0.14) * 22.0) * 0.90;

        float targetAz = (endHash11(cycle * 43.1 + seed) * 2.0 - 1.0) * 3.14159;
        float ca = cos(targetAz), sa = sin(targetAz);
        vec3 bDir = vec3(dir.x * ca - dir.z * sa, dir.y, dir.x * sa + dir.z * ca);

        if (bDir.z > 0.30) {
            vec2 uv = bDir.xy / max(bDir.z, 0.25);
            float tilt = (endHash11(cycle * 11.9 + seed) - 0.5) * 0.95;
            float jagged = (endFbm(vec3(uv.y * 5.8, cycle * 2.7, 1.3)) - 0.5) * 0.44
                         + (endNoise3D(vec3(uv.y * 20.0, cycle * 6.1, 4.2)) - 0.5) * 0.12;
            float distMain = abs(uv.x - uv.y * tilt - jagged);

            float forkY = 0.24 + endHash11(cycle * 19.3 + seed) * 0.36;
            float forkMask = smoothstep(forkY - 0.04, forkY + 0.06, uv.y);
            float forkDir = (endHash11(cycle * 27.1 + seed) > 0.5) ? 0.58 : -0.58;
            float distFork = abs((uv.x - uv.y * tilt - jagged) - (uv.y - forkY) * forkDir * forkMask);

            float verticalBounds = smoothstep(0.02, 0.14, bDir.y) * smoothstep(0.90, 0.48, bDir.y);
            float coreMain = exp(-distMain * 145.0) * 4.8;
            float glowMain = exp(-distMain * 18.0) * 0.95;
            float coreFork = exp(-distFork * 170.0) * 2.5 * forkMask;
            float glowFork = exp(-distFork * 22.0) * 0.48 * forkMask;
            float sheetHalo = exp(-dot(uv - vec2(0.0, 0.35), uv - vec2(0.0, 0.35)) * 2.0) * 0.52;

            vec3 boltCoreCol = vec3(0.90, 0.98, 1.45);
            vec3 boltHaloCol = vec3(0.30, 0.80, 1.25);
            bolts += (boltCoreCol * (coreMain + coreFork) + boltHaloCol * (glowMain + glowFork + sheetHalo))
                   * verticalBounds * flash;
        }
    }
    return bolts;
}

// Flowing multi-ribbon 3D-projected Arctic-Cyan & Violet-Tipped Aurora Borealis across the upper sky
vec3 renderEndAurora(vec3 dir, float time) {
    if (dir.y < 0.04) return vec3(0.0);
    vec3 aurora = vec3(0.0);
    float fade = smoothstep(0.04, 0.22, dir.y) * smoothstep(0.94, 0.42, dir.y);

    // 4 layered perspective curtain slices for genuine 3D ribbon depth
    for (int i = 0; i < 4; i++) {
        float h = 1.0 + float(i) * 0.24;
        vec2 p = dir.xz / (dir.y + 0.16) * (0.65 * h);
        float wave = sin(p.x * 1.4 + time * 0.18 + float(i) * 0.4) * 0.55
                   + cos(p.y * 1.1 - time * 0.14) * 0.45;
        float ribbon = endFbm(vec3(p * 1.15 + vec2(time * 0.04, -time * 0.03), float(i) * 0.35 + wave * 0.5));
        float band = exp(-pow((ribbon - 0.52) / 0.085, 2.0));
        float rays = 0.55 + 0.45 * endNoise3D(vec3(p * 7.5 + vec2(0.0, time * 0.15), 2.1));

        // Base glows bright electric arctic-cyan, upper curtain tips shimmer mystical violet-magenta!
        float heightFrac = float(i) / 3.0;
        vec3 col = mix(vec3(0.18, 0.88, 1.08), vec3(0.58, 0.32, 1.05), heightFrac * 0.85);
        aurora += col * band * rays * (0.42 - 0.06 * float(i));
    }
    return aurora * fade * 0.85;
}

// Photorealistic Domain-Warped Grand Cosmic River (Milky Way + Deep-Space Ionized Nebula)
// Sweeps seamlessly 360 degrees across the sky dome with rich dark dust rifts & dense star clouds
vec3 renderEndCosmicRiver(vec3 dir, float time) {
    if (dir.y < -0.15) return vec3(0.0);

    // Tilted galactic coordinate frame arching gracefully from NW through zenith to SE
    vec3 galNormal = normalize(vec3(0.58, 0.48, -0.66));
    vec3 galU = normalize(cross(vec3(0.0, 1.0, 0.0), galNormal));
    vec3 galV = normalize(cross(galNormal, galU));

    float planeDist = dot(dir, galNormal);
    float bandEnvelope = exp(-pow(planeDist / 0.24, 2.0));
    if (bandEnvelope < 0.005) return vec3(0.0);

    vec3 p = vec3(dot(dir, galU), planeDist * 2.2, dot(dir, galV));

    // Double domain-warping creates silky, organic NASA/JWST-style cosmic gas & dust filaments
    vec3 q = vec3(
        endFbm(p * 2.6 + vec3(0.0, 1.3, time * 0.006)),
        endFbm(p * 2.6 + vec3(4.2, -2.1, -time * 0.005)),
        endFbm(p * 2.6 + vec3(-3.1, 2.7, 0.8))
    );
    float nebCloud = endFbm(p * 3.8 + q * 1.45);
    float fineFilaments = endFbm(p * 9.5 - q * 1.85);

    // Crisp dark cosmic dust lanes carving dramatic depth through the bright star river
    float dustRift = smoothstep(0.42, 0.74, endFbm(p * 5.2 + q * 0.95 + vec3(2.4, 0.5, -1.7)));
    float dustMask = 1.0 - dustRift * 0.72 * exp(-pow(planeDist / 0.095, 2.0));

    // Rich deep-space astrophotography palette matching our Arctic-Abyss End tone
    vec3 outerSapphire = vec3(0.06, 0.18, 0.36);
    vec3 midArcticCyan = vec3(0.18, 0.52, 0.76);
    vec3 coreStarlight = vec3(0.76, 0.92, 1.15);
    vec3 ionizedOrchid = vec3(0.48, 0.24, 0.72);

    vec3 riverCol = mix(outerSapphire, midArcticCyan, smoothstep(0.28, 0.72, nebCloud));
    riverCol = mix(riverCol, ionizedOrchid, smoothstep(0.56, 0.86, q.x) * 0.42);
    riverCol += coreStarlight * smoothstep(0.54, 0.88, fineFilaments) * exp(-pow(planeDist / 0.11, 2.0)) * 0.58;

    // Dense pinpoint star-cloud dust embedded along the bright galactic ridge
    float starDust = smoothstep(0.72, 0.95, endNoise3D(dir * 165.0)) * exp(-pow(planeDist / 0.14, 2.0));
    riverCol += vec3(0.85, 0.96, 1.25) * starDust * 0.85;

    float horizonFade = smoothstep(-0.08, 0.24, dir.y);
    return riverCol * bandEnvelope * (0.45 + 0.85 * nebCloud) * dustMask * horizonFade * 0.92;
}

vec3 renderEndNebulaAndBlackHole(vec3 viewDir, float time) {
    vec3 dir = normalize(viewDir);

    // 1. Abyssal Midnight Teal & Arctic Storm Nebula (matching Image 2's atmospheric steel-blue/cyan tone)
    vec3 rotDir = dir;
    float ang = time * 0.008;
    float ca = cos(ang), sa = sin(ang);
    rotDir.xz = mat2(ca, -sa, sa, ca) * rotDir.xz;

    float swirlBand = exp(-abs(rotDir.y * 0.62 + rotDir.x * 0.44) * 2.6);
    float neb1 = endFbm(rotDir * 3.0 + vec3(0.0, time * 0.015, -time * 0.010));
    float neb2 = endFbm(rotDir * 6.4 - vec3(time * 0.014, 0.0, time * 0.018));
    float dustLane = 1.0 - smoothstep(0.46, 0.80, endFbm(rotDir * 5.2 + vec3(3.1, -1.7, 2.4))) * 0.55;

    // Deep stormy midnight slate-teal sky base
    vec3 baseSpace = vec3(0.026, 0.058, 0.098);
    vec3 stormNeb  = mix(vec3(0.055, 0.135, 0.220), vec3(0.18, 0.40, 0.56), smoothstep(0.30, 0.74, neb1));
    stormNeb       = mix(stormNeb, vec3(0.42, 0.78, 0.96), smoothstep(0.56, 0.86, neb2) * 0.42);
    vec3 sky = baseSpace + stormNeb * (0.22 + 0.62 * swirlBand) * (0.40 + 0.75 * neb1) * dustLane;

    // 2. Luminous Glacial-Cyan Horizon Aura & Rippling Arctic Astral Curtains (360-deg seamless)
    vec2 horizDir = normalize(dir.xz + vec2(1e-5, 0.0));
    float horizonGlow = exp(-max(dir.y, 0.0) * 4.8) * smoothstep(-0.45, 0.04, dir.y);
    float belowGlow   = smoothstep(0.05, -0.45, dir.y);

    float tShift = time * 0.065;
    float cBroad = endFbm(vec3(horizDir * 2.8 + vec2(tShift, -tShift * 0.6), dir.y * 0.35 + 1.2));
    float cFine  = endFbm(vec3(horizDir * 8.5 - vec2(tShift * 1.4, tShift * 0.8), dir.y * 0.25 + 4.7));
    float cShaft = smoothstep(0.32, 0.78, cBroad) * (0.45 + 0.85 * smoothstep(0.36, 0.80, cFine));
    float zenithFade = smoothstep(0.68, 0.14, dir.y);
    float curtainHeight = exp(-max(dir.y, 0.0) * 2.5) * smoothstep(-0.18, 0.05, dir.y) * zenithFade;
    float icePatch = smoothstep(0.42, 0.76, endFbm(vec3(horizDir * 2.1 + vec2(-tShift * 0.5, 2.1), 0.4)));

    vec3 arcticTeal = vec3(0.18, 0.56, 0.78);
    vec3 glacialIce = vec3(0.55, 0.92, 1.15);
    vec3 curtainCol = mix(arcticTeal, glacialIce, icePatch);

    sky += mix(vec3(0.12, 0.28, 0.44), vec3(0.32, 0.62, 0.82), icePatch * 0.65) * horizonGlow * zenithFade * 0.85;
    sky += curtainCol * cShaft * curtainHeight * 0.85;

    // Seamless abyssal storm-blue cloud ocean backdrop below the horizon
    float belowWave = 0.60 + 0.40 * endFbm(vec3(horizDir * 3.8 + vec2(tShift * 0.45, 0.0), dir.y * 4.0));
    vec3 cloudSeaHorizon = mix(vec3(0.045, 0.095, 0.165), vec3(0.24, 0.42, 0.58), belowWave);
    sky = mix(sky, cloudSeaHorizon * 0.90, belowGlow * 0.88);

    // 3. Jewel-Box Multi-Layer Starfield (pinpoint stars + rare blazing hero stars with diamond cross-flares)
    vec3 starCell = floor(dir * 240.0);
    float sRnd = endHash31(starCell);
    if (sRnd > 0.980) {
        vec3 starCenter = normalize(starCell + 0.5);
        float dStar = length(dir - starCenter) * 240.0;
        float twinkle = 0.65 + 0.35 * sin(time * 3.0 + sRnd * 95.0);
        float starGlow = exp(-dStar * dStar * 34.0) * twinkle;
        float starVis = smoothstep(0.0, 0.24, dir.y);
        float colorIdx = fract(sRnd * 53.7);
        vec3 starTint = mix(vec3(0.75, 0.94, 1.05), vec3(1.0, 0.72, 1.05), colorIdx);
        if (colorIdx > 0.85) starTint = vec3(1.10, 0.95, 0.68);
        sky += starTint * starGlow * starVis * 3.2;
    }

    // Bright Hero Supergiant Stars with crisp 4-point JWST-style diffraction spikes
    vec3 heroCell = floor(dir * 75.0);
    float hRnd = endHash31(heroCell + vec3(19.3, 7.1, 31.7));
    if (hRnd > 0.992 && dir.y > 0.08) {
        vec3 hCenter = normalize(heroCell + 0.5);
        vec3 hRight = normalize(cross(vec3(0.0, 1.0, 0.0), hCenter));
        vec3 hUp = normalize(cross(hCenter, hRight));
        vec2 hd = vec2(dot(dir - hCenter, hRight), dot(dir - hCenter, hUp)) * 75.0;
        float hTwinkle = 0.75 + 0.25 * sin(time * 2.4 + hRnd * 140.0);
        float hCore = exp(-dot(hd, hd) * 42.0) * 4.2;
        float spikeH = exp(-abs(hd.y) * 58.0) * exp(-abs(hd.x) * 6.5) * 1.65;
        float spikeV = exp(-abs(hd.x) * 58.0) * exp(-abs(hd.y) * 6.5) * 1.65;
        vec3 hCol = mix(vec3(0.75, 0.96, 1.35), vec3(1.25, 0.88, 1.15), fract(hRnd * 41.9));
        sky += hCol * (hCore + spikeH + spikeV) * hTwinkle * smoothstep(0.08, 0.28, dir.y);
    }

    // Live 3-Stream Cosmic Meteor Shower streaking across the upper dome with luminous ionized tails
    if (dir.y > 0.08) {
        for (int m = 0; m < 3; m++) {
            float mSeed = float(m) * 2.91 + 0.4;
            float mPeriod = 4.2 + float(m) * 1.7;
            float mCycle = floor(time / mPeriod + mSeed);
            float mPhase = fract(time / mPeriod + mSeed);
            if (mPhase < 0.26) {
                float mProg = mPhase / 0.26;
                float mAz = endHash11(mCycle * 19.7 + mSeed) * 6.28318;
                vec3 mOrigin = normalize(vec3(cos(mAz) * 0.74, 0.46 + endHash11(mCycle * 7.3 + mSeed) * 0.34, sin(mAz) * 0.74));
                vec3 mVel = normalize(vec3(-sin(mAz) * 0.85, -0.32 - 0.12 * float(m), cos(mAz) * 0.85));
                vec3 mHead = normalize(mOrigin + mVel * (mProg * 0.56));
                vec3 rel = dir - mHead;
                float along = dot(rel, -mVel);
                float perp = length(rel - (-mVel) * clamp(along, 0.0, 0.16));
                if (along > -0.008 && along < 0.16) {
                    float tailFade = exp(-max(along, 0.0) * 22.0) * smoothstep(-0.008, 0.003, along);
                    float meteor = exp(-perp * 410.0) * tailFade * sin(mProg * 3.14159);
                    vec3 mCol = (m == 1) ? vec3(0.95, 0.72, 1.45) : vec3(0.72, 0.98, 1.50);
                    sky += mCol * meteor * 4.8;
                }
            }
        }
    }

    // 4. Sweeping Glacial-Silver & Sapphire Planetary Ring
    #ifdef END_PLANETARY_RING
        vec3 ringNormal = normalize(vec3(-0.34, 0.84, 0.42));
        float planeDist = dot(dir, ringNormal);
        float ringEnvelope = exp(-pow(planeDist / 0.072, 2.0));
        if (ringEnvelope > 0.008) {
            float azim = atan(dir.z, dir.x);
            float fineNoise = endFbm(vec3(planeDist * 38.0, azim * 2.5 + time * 0.02, 2.4));
            float microNoise = endNoise3D(vec3(planeDist * 110.0, azim * 9.0, 5.1));
            float ringlets = smoothstep(0.20, 0.82, fineNoise) * (0.65 + 0.35 * microNoise);
            float cassiniGap = 1.0 - 0.88 * exp(-pow((planeDist - 0.014) / 0.0075, 2.0));
            float enckeGap   = 1.0 - 0.65 * exp(-pow((planeDist + 0.026) / 0.0040, 2.0));
            float horizonFade = smoothstep(-0.10, 0.22, dir.y);
            vec3 ringCol = mix(vec3(0.22, 0.48, 0.78), vec3(0.78, 0.96, 1.15), smoothstep(0.30, 0.75, fineNoise));
            sky += ringCol * ringEnvelope * ringlets * cassiniGap * enckeGap * horizonFade * 0.72;
        }
    #endif

    // 5. Crackling Electric-Cyan Dimensional Space Rifts
    #ifdef END_SPACE_RIFTS
        if (dir.y > 0.02) {
            vec2 riftUV = dir.xz / (dir.y + 0.35);
            float warp = endFbm(vec3(riftUV * 2.2, time * 0.07)) * 0.88;
            float crackField = abs(sin(riftUV.x * 2.4 + riftUV.y * 1.6 + warp * 4.5));
            float riftMask = smoothstep(0.05, 0.35, dir.y) * (1.0 - smoothstep(0.75, 0.98, dir.y));
            float riftCore = exp(-crackField * 38.0);
            float riftHalo = exp(-crackField * 9.0) * 0.32;
            float riftPulse = 0.62 + 0.38 * sin(time * 2.0 + warp * 6.0);
            float pocket = smoothstep(0.54, 0.78, endFbm(vec3(riftUV * 0.95 + vec2(4.2, -2.8), 0.5)));
            vec3 riftCol = mix(vec3(0.16, 0.52, 1.05), vec3(0.62, 0.98, 1.35), riftCore);
            sky += riftCol * (riftCore * 1.55 + riftHalo) * riftMask * pocket * riftPulse;
        }
    #endif

    // 6. Seamless Grand Cosmic Milky Way River & Arctic Aurora
    sky += renderEndCosmicRiver(dir, time);
    sky += renderEndAurora(dir, time);

    // 7. Animated Branching Sky Lightning Bolts
    #ifdef END_LIGHTNING
        sky += renderEndSkyLightning(dir, time);
    #endif

    // 8. Gargantua Supermassive Black Hole (Colossal Glacial-Cyan & Sapphire Storm Edition)
    vec3 bhDir = normalize(vec3(0.24, 0.60, -0.76));
    vec3 bhRight = normalize(cross(vec3(0.0, 1.0, 0.0), bhDir));
    vec3 bhUp = normalize(cross(bhDir, bhRight));

    float cosTheta = dot(dir, bhDir);
    if (cosTheta > 0.45) {
        float bhConeFade = smoothstep(0.45, 0.70, cosTheta);
        vec2 localPos = vec2(dot(dir, bhRight), dot(dir, bhUp));
        float r = length(localPos);

        const float horizonRadius = 0.140;

        const float tiltCos = 0.9135;
        const float tiltSin = 0.4067;
        vec2 diskCoord = vec2(
            localPos.x * tiltCos + localPos.y * tiltSin,
           -localPos.x * tiltSin + localPos.y * tiltCos
        );

        // Relativistic Polar Jets (blazing electric cyan-white plasma beams)
        float jetAxisDist = abs(diskCoord.x);
        float jetAlong = abs(diskCoord.y);
        float jetWidth = 0.012 + jetAlong * 0.072;
        float jetBeam = exp(-pow(jetAxisDist / jetWidth, 2.0))
                      * smoothstep(horizonRadius * 0.85, horizonRadius * 1.35, jetAlong)
                      * exp(-jetAlong * 4.8)
                      * bhConeFade;
        float jetFlow = 0.68 + 0.32 * endFbm(vec3(diskCoord.x * 24.0, jetAlong * 18.0 - time * 2.1, 2.0));
        vec3 jetColor = mix(vec3(0.18, 0.55, 1.15), vec3(0.75, 0.98, 1.50), exp(-jetAxisDist * 45.0));
        vec3 relativisticJets = jetColor * jetBeam * jetFlow * 1.85;

        // Primary Equatorial Accretion Disk
        vec2 squashed = vec2(diskCoord.x, diskCoord.y * 4.4);
        float diskR = length(squashed);
        float diskAngle = atan(squashed.y, squashed.x);

        float swirl1 = endFbm(vec3(cos(diskAngle * 2.0 + time * 0.68), sin(diskAngle * 2.0 + time * 0.68), diskR * 15.0));
        float swirl2 = endFbm(vec3(cos(diskAngle * 4.0 - time * 1.05), sin(diskAngle * 4.0 - time * 1.05), diskR * 24.0));
        float diskBand = smoothstep(horizonRadius * 0.92, horizonRadius * 1.32, diskR)
                       * exp(-max(diskR - horizonRadius * 1.28, 0.0) * 9.2);

        // Relativistic Doppler Beaming: blazing ice-white/cyan approaching side, deep sapphire receding side
        float doppler = clamp(diskCoord.x / max(diskR, 0.001), -1.0, 1.0);
        float beaming = 0.65 + 0.65 * (doppler * 0.5 + 0.5);
        vec3 recedingCol = vec3(0.16, 0.42, 0.95);
        vec3 approachingCol = vec3(0.85, 1.28, 1.48);
        vec3 diskBaseCol = mix(recedingCol, approachingCol, doppler * 0.5 + 0.5);
        diskBaseCol = mix(diskBaseCol, vec3(0.95, 1.05, 1.35), smoothstep(0.60, 0.90, swirl1 * swirl2 * 1.9));
        vec3 accretion = diskBaseCol * diskBand * (0.55 + 0.95 * swirl1) * beaming * 3.2;

        // Gravitational Lensing Einstein Arcs
        float lensR = length(vec2(diskCoord.x, diskCoord.y * 1.04));
        float lensArc = exp(-pow((lensR - horizonRadius * 1.14) / 0.022, 2.0))
                      * smoothstep(0.02, 0.25, abs(diskCoord.y) / max(lensR, 0.001));
        float lensSwirl = 0.65 + 0.55 * endFbm(vec3(diskCoord.x * 12.0 + time * 0.48, diskCoord.y * 12.0, 3.0));
        vec3 lensedDisk = mix(vec3(0.32, 0.78, 1.25), vec3(0.82, 0.96, 1.35), 0.35 + 0.35 * sin(diskCoord.x * 8.0))
                        * lensArc * lensSwirl * beaming * 2.15;

        // Razor-sharp Photon Ring + Arctic Corona
        float photonRing = exp(-pow((r - horizonRadius * 1.03) / 0.0065, 2.0)) * 3.4;
        float outerHalo = exp(-pow(max(r - horizonRadius, 0.0) / 0.105, 2.0)) * 0.62;
        vec3 ringColor = vec3(0.82, 1.12, 1.45) * photonRing + vec3(0.16, 0.52, 0.88) * outerHalo;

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
