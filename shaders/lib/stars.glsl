//Original star code : https://www.shadertoy.com/view/Md2SR3 , optimised
//Enhanced with Photorealistic Flowing Aurora Curtains, Milky Way Galactic Core & Blackbody Stars

// Return random noise in the range [0.0, 1.0], as a function of x.
float hash12(vec2 p)
{
	vec3 p3  = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 19.19);
    return fract((p3.x + p3.y) * p3.z);
}
//  1 out, 3 in...
float hash13(vec3 p3)
{
	p3  = fract(p3 * .1031);
    p3 += dot(p3, p3.zyx + 31.32);
    return fract((p3.x + p3.y) * p3.z);
}

// Fast smooth 2D value noise for curtain folds and nebula wisps
float auroraNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);

    float a = hash12(i);
    float b = hash12(i + vec2(1.0, 0.0));
    float c = hash12(i + vec2(0.0, 1.0));
    float d = hash12(i + vec2(1.0, 1.0));

    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Smooth 3D value noise for Milky Way and Aurora curtains
float starValueNoise(vec3 p)
{
    vec3 i = floor(p);
    vec3 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);

    float n000 = hash13(i + vec3(0.0, 0.0, 0.0));
    float n100 = hash13(i + vec3(1.0, 0.0, 0.0));
    float n010 = hash13(i + vec3(0.0, 1.0, 0.0));
    float n110 = hash13(i + vec3(1.0, 1.0, 0.0));
    float n001 = hash13(i + vec3(0.0, 0.0, 1.0));
    float n101 = hash13(i + vec3(1.0, 0.0, 1.0));
    float n011 = hash13(i + vec3(0.0, 1.0, 1.0));
    float n111 = hash13(i + vec3(1.0, 1.0, 1.0));

    float nx00 = mix(n000, n100, f.x);
    float nx10 = mix(n010, n110, f.x);
    float nx01 = mix(n001, n101, f.x);
    float nx11 = mix(n011, n111, f.x);

    float nxy0 = mix(nx00, nx10, f.y);
    float nxy1 = mix(nx01, nx11, f.y);

    return mix(nxy0, nxy1, f.z);
}

float starFbm(vec3 p)
{
    float v = 0.0;
    float amp = 0.5;
    for (int i = 0; i < 3; i++) {
        v += amp * starValueNoise(p);
        p = p * 2.03 + vec3(13.7, 7.1, 19.3);
        amp *= 0.5;
    }
    return v;
}

// Convert Noise2d() into a "star field" by stomping everthing below fThreshhold to zero.
float NoisyStarField( in vec3 vSamplePos, float fThreshhold )
{
    float StarVal = hash13( vSamplePos );
    StarVal = clamp(StarVal/(1.0 - fThreshhold) - fThreshhold/(1.0 - fThreshhold),0.0,1.0);

    return StarVal;
}

// Stabilize NoisyStarField() by only sampling at integer values.
float StableStarField( in vec3 vSamplePos, float fThreshhold )
{
    float fractX = fract( vSamplePos.x );
    float fractY = fract( vSamplePos.y );
    vec3 floorSample = floor( vSamplePos.xyz );

    float v1 = NoisyStarField( floorSample, fThreshhold);
    float v2 = NoisyStarField( floorSample + vec3( 0.0, 1.0, 0.0), fThreshhold );
    float v3 = NoisyStarField( floorSample + vec3( 1.0, 0.0, 0.0), fThreshhold );
    float v4 = NoisyStarField( floorSample + vec3( 1.0, 1.0, 0.0), fThreshhold );

    float StarVal =   v1 * ( 1.0 - fractX ) * ( 1.0 - fractY )
        			+ v2 * ( 1.0 - fractX ) * fractY
        			+ v3 * fractX * ( 1.0 - fractY )
        			+ v4 * fractX * fractY;

	return StarVal;
}

float stars(vec3 viewPos){
    float stars = max(1.0 - StableStarField(viewPos*300.0 , 0.99),0.0);
	return exp( stars  * -20.0);
}

// Enhanced multi-layer stars with realistic stellar blackbody colors, clusters & twinkling
vec3 renderEnhancedStars(vec3 viewPos, float time) {
    vec3 sample1 = viewPos * 340.0;
    float primaryRaw = max(1.0 - StableStarField(sample1, 0.983), 0.0);
    float primaryStar = exp(primaryRaw * -20.0);

    vec3 cellId = floor(sample1);
    float tempHash  = hash13(cellId + vec3(17.3, 43.1, 9.7));
    float phaseHash = hash13(cellId + vec3(5.1, 89.2, 61.4));
    float magHash   = hash13(cellId + vec3(33.7, 11.9, 73.2));

    // Realistic stellar classification & blackbody tint:
    // O/B: Intense blue-white (15,000K+)
    // A/F: Pure crisp diamond white (8,000K)
    // G: Warm golden sun-like (5,500K)
    // K/M: Vibrant orange-red giant (3,500K)
    vec3 starColor = mix(vec3(0.65, 0.82, 1.00), vec3(1.00, 0.98, 0.95), clamp(tempHash * 2.2, 0.0, 1.0));
    starColor = mix(starColor, vec3(1.00, 0.68, 0.35), clamp(tempHash * 2.5 - 1.25, 0.0, 1.0));

    // Magnitude variation: brilliant prominent stars + dense star field
    float magnitude = 0.72 + 1.38 * pow(magHash, 3.0);

    // Natural atmospheric scintillation (independent star twinkle)
    float twinkle = 0.72 + 0.28 * sin(time * (2.0 + magHash * 2.8) + phaseHash * 6.2831853);

    // Dense faint background star field
    float secondaryRaw = max(1.0 - StableStarField(viewPos * 580.0 + vec3(23.1), 0.974), 0.0);
    float secondaryStar = exp(secondaryRaw * -24.0) * 0.62;

    // Fine pinpoint distant star dust
    float microRaw = max(1.0 - StableStarField(viewPos * 820.0 + vec3(67.4), 0.982), 0.0);
    float microStar = exp(microRaw * -26.0) * 0.38;

    // Pleiades-like open cluster accent
    vec3 clusterDir = normalize(vec3(0.35, 0.75, 0.55));
    float clusterDist = length(cross(viewPos, clusterDir));
    float clusterMask = exp(-clusterDist * clusterDist * 160.0);
    float clusterStars = max(1.0 - StableStarField(viewPos * 740.0, 0.978), 0.0);
    clusterStars = exp(clusterStars * -19.0) * clusterMask * 1.15;

    vec3 result = (primaryStar * magnitude * twinkle * starColor * 1.35) 
                + (secondaryStar * vec3(0.84, 0.91, 1.00))
                + (microStar * vec3(0.78, 0.88, 1.00))
                + (clusterStars * vec3(0.72, 0.88, 1.05));

    return result;
}

// Procedural Milky Way galactic band with galactic core bulge & dust rift
vec3 renderMilkyWay(vec3 orbitDir) {
    vec3 galacticNormal = normalize(vec3(0.45, 0.62, -0.64));
    float bandDist = abs(dot(orbitDir, galacticNormal));
    float bandEnvelope = exp(-bandDist * bandDist * 16.0);
    // Smoothly taper outer edge to true zero (no hard cutoff arc under night auto-exposure!)
    bandEnvelope *= smoothstep(0.001, 0.08, bandEnvelope);
    if (bandEnvelope <= 0.00001) return vec3(0.0);

    // Galactic center coordinates (Sagittarius A* core bulge)
    vec3 galacticCenter = normalize(vec3(-0.64, 0.18, 0.48));
    float coreDist = length(cross(orbitDir, galacticCenter));
    float coreBulge = exp(-coreDist * coreDist * 7.0) * exp(-bandDist * bandDist * 5.5);

    // Multi-octave stellar cloud structure
    float cloud1 = starFbm(orbitDir * 4.2);
    float cloud2 = starValueNoise(orbitDir * 8.5 + vec3(2.1, -1.4, 3.7));
    float cloudStructure = cloud1 * 0.68 + cloud2 * 0.32;

    // The Great Rift (dark interstellar absorption dust lanes)
    float dustNoise = starFbm(orbitDir * 8.0 + vec3(4.2, 1.8, -3.1));
    float dustLane = smoothstep(0.32, 0.66, dustNoise);
    float dustRift = 1.0 - (exp(-bandDist * bandDist * 50.0) * dustLane * 0.80);

    // Galactic colors: Warm amber-gold core + luminous violet-blue disk + faint H-II emission nebulae
    vec3 diskColor = vec3(0.15, 0.22, 0.45);
    vec3 coreColor = vec3(0.65, 0.48, 0.38);
    vec3 hAlphaPink = vec3(0.65, 0.16, 0.40);

    float hAlphaRegions = pow(clamp(starValueNoise(orbitDir * 12.0) - 0.62, 0.0, 1.0) * 3.0, 2.0);

    vec3 nebulaColor = mix(diskColor, coreColor, cloudStructure);
    nebulaColor += hAlphaPink * hAlphaRegions * 0.45;
    nebulaColor += coreColor * coreBulge * 2.2;

    float finalBrightness = bandEnvelope * cloudStructure * dustRift * 1.35;
    return nebulaColor * finalBrightness;
}

// Photorealistic flowing Northern Lights (Aurora Borealis) with sleek, dithered 3D vertical curtains
// Uses 2 distinct sinuous ribbons (never fills the whole sky) + dithered 14-slice integration (zero banding)
vec3 renderAuroraBorealis(vec3 viewDir, float time, float rain) {
    if (viewDir.y <= 0.015) return vec3(0.0);

    float horizonFade = smoothstep(0.015, 0.16, viewDir.y);
    float zenithFade  = 1.0 - smoothstep(0.58, 0.92, viewDir.y);
    float weatherFade = clamp(1.0 - rain * 1.35, 0.0, 1.0);
    // Keep aurora graceful and restrained in the northern sky so stars remain crisp
    float northMask   = smoothstep(-0.10, 0.48, -viewDir.z);
    if (zenithFade <= 0.001 || weatherFade <= 0.001 || northMask <= 0.001) return vec3(0.0);

    float auroraTime = time * 0.085;
    vec3 auroraAccum = vec3(0.0);

    // Silky Nordic emerald-green palette inspired by soft vertical aurora curtains
    const vec3 cEmeraldBase = vec3(0.10, 0.92, 0.46);
    const vec3 cSoftMint    = vec3(0.16, 0.78, 0.62);
    const vec3 cCrownTeal   = vec3(0.18, 0.50, 0.68);

    // Zero per-pixel dither: 18 overlapping smooth continuous layers = 100% flicker-free under TAA & camera motion
    const int SLICES = 18;
    for (int i = 0; i < SLICES; i++) {
        float h = (float(i) + 0.5) / float(SLICES); // 0 = lower curtain base, 1 = soft fading upper rays
        float planeAlt = 0.62 + h * 1.05;
        vec2 p = viewDir.xz * (planeAlt / max(viewDir.y + 0.16, 0.16));
        float px = p.x;
        float pz = -p.y; // positive = North

        // Slow, fluid ribbon undulation
        float w1 = auroraNoise(vec2(px * 0.35 + auroraTime * 0.22, auroraTime * 0.12));
        float w2 = auroraNoise(vec2(px * 0.30 - auroraTime * 0.18, 4.7 + auroraTime * 0.10));

        float curve1 = 1.75 + sin(px * 0.52 + auroraTime * 0.45) * 0.58
                            + sin(px * 1.05 - auroraTime * 0.28) * 0.22
                            + (w1 - 0.5) * 0.55;
        float curve2 = 2.95 + cos(px * 0.44 - auroraTime * 0.38) * 0.62
                            + (w2 - 0.5) * 0.48;

        float d1 = abs(pz - curve1);
        float d2 = abs(pz - curve2);

        // Soft, wide-feathered translucent curtains (eliminates hard banding without needing dither)
        float ribbon1 = exp(-d1 * d1 * 6.5);
        float ribbon2 = exp(-d2 * d2 * 5.2) * 0.55;

        // Vertical luminous ray striations rising smoothly along each curtain
        float ray1 = 0.38 + 0.62 * smoothstep(0.18, 0.86, auroraNoise(vec2(px * 2.8 + auroraTime * 0.32, w1 * 1.8)));
        float ray2 = 0.35 + 0.65 * smoothstep(0.22, 0.88, auroraNoise(vec2(px * 2.2 - auroraTime * 0.26, w2 * 1.8 + 2.9)));

        // Smooth bell-to-tail vertical profile: soft glowing base, long fading vertical rays upward
        float baseFade = smoothstep(0.0, 0.18, h);
        float topFade  = exp(-h * 2.15) * (1.0 - h * 0.55);
        float vertFade = baseFade * topFade * 1.85;

        float sliceDensity = (ribbon1 * ray1 + ribbon2 * ray2) * vertFade;

        vec3 sliceCol = mix(cEmeraldBase, cSoftMint, smoothstep(0.15, 0.62, h));
        sliceCol = mix(sliceCol, cCrownTeal, smoothstep(0.58, 1.0, h) * 0.55);

        auroraAccum += sliceCol * sliceDensity * (0.088 / float(SLICES));
    }

    return auroraAccum * horizonFade * zenithFade * northMask * weatherFade * float(AURORA_BRIGHTNESS);
}

// Dynamic Nocturnal Shooting Stars (3 staggered independent meteor streams)
vec3 renderSingleMeteor(vec3 viewDir, float time, float cycle, float offset, float duration, float streamSeed) {
    float shifted = time + offset;
    float tCycle = mod(shifted, cycle);
    if (tCycle > duration) return vec3(0.0);

    float meteorId = floor(shifted / cycle) + streamSeed * 137.0;

    float seedX = hash12(vec2(meteorId * 13.7, 47.1 + streamSeed * 19.0));
    float seedY = hash12(vec2(meteorId * 29.3, 83.5 + streamSeed * 31.0));
    float seedZ = hash12(vec2(meteorId * 71.9, 19.3 + streamSeed * 53.0));

    // Upper hemisphere origin & graceful angled downward trajectory
    vec3 meteorStart = normalize(vec3((seedX - 0.5) * 2.1, 0.36 + seedY * 0.54, (seedZ - 0.5) * 2.1));
    vec3 meteorDir   = normalize(vec3((seedZ - 0.5) * 1.4, -0.52 - seedX * 0.42, (seedX - 0.5) * 1.4));

    float progress = tCycle / duration;
    // Smooth fade-in and burn-out envelope
    float lifeFade = sin(progress * 3.14159265);
    float streakLength = 0.24;

    vec3 headPos = normalize(meteorStart + meteorDir * progress * 0.92);
    vec3 tailPos = normalize(meteorStart + meteorDir * max(0.0, progress * 0.92 - streakLength));

    vec3 ab = headPos - tailPos;
    float tSeg = clamp(dot(viewDir - tailPos, ab) / max(dot(ab, ab), 0.0001), 0.0, 1.0);
    vec3 closestPoint = tailPos + ab * tSeg;
    float distToStreak = length(viewDir - normalize(closestPoint));

    if (distToStreak < 0.0075) {
        float coreRadius = 0.0017;
        float tailTaper = pow(tSeg, 1.9);
        float core = exp(-pow(distToStreak / coreRadius, 2.0)) * tailTaper;
        float halo = exp(-distToStreak * 320.0) * tailTaper * 0.32;

        // Varied natural meteor color temperatures (icy cyan, warm gold-white, soft emerald-blue)
        vec3 tailTint = mix(vec3(0.48, 0.86, 1.25), vec3(1.15, 0.85, 0.55), fract(seedX * 3.7));
        vec3 meteorColor = mix(tailTint, vec3(1.15, 1.12, 1.05), tSeg);
        return meteorColor * (core * 2.4 + halo * 0.65) * lifeFade;
    }

    return vec3(0.0);
}

vec3 renderShootingStars(vec3 viewDir, float time) {
    if (viewDir.y <= 0.05) return vec3(0.0);

    vec3 meteors = vec3(0.0);
    meteors += renderSingleMeteor(viewDir, time, 3.1, 0.0, 0.72, 1.0);
    meteors += renderSingleMeteor(viewDir, time, 4.7, 1.6, 0.85, 2.0);
    meteors += renderSingleMeteor(viewDir, time, 6.3, 3.4, 0.95, 3.0);
    return meteors;
}
