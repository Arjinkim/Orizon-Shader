// Subtle Screen-Space Raindrops on Camera Lens
#ifndef RAINDROPS_GLSL
#define RAINDROPS_GLSL

#ifdef SCREEN_RAINDROPS

vec2 lensDropHash22(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.xx + p3.yz) * p3.zy);
}

vec3 computeLensDropLayer(vec2 uv, float time, float scale, float aspect) {
    vec2 aspectUV = vec2(uv.x * aspect, uv.y) * scale;
    vec2 grid = vec2(aspectUV.x, aspectUV.y * 0.55);

    vec2 id = floor(grid);
    vec2 rnd = lensDropHash22(id);

    // Slow downward slide with natural pause/go cadence
    float speed = 0.22 + rnd.x * 0.18;
    float t = time * speed + rnd.y * 6.28318;
    float slideY = fract(grid.y + t * 0.35);

    // Slight horizontal wiggle as the drop runs down the lens
    float wiggle = sin(grid.y * 6.0 + rnd.x * 12.0) * 0.08 * sin(t);
    vec2 dropPos = vec2(0.25 + 0.5 * rnd.x + wiggle, 0.2 + 0.6 * fract(rnd.y + t * 0.12));

    vec2 local = vec2(fract(grid.x), slideY);
    vec2 d = local - dropPos;
    d.y *= 1.55; // Teardrop elongation

    float r = length(d);
    float dropRadius = 0.11 + 0.06 * rnd.y;

    float dropMask = smoothstep(dropRadius, dropRadius * 0.35, r);
    // Faint vertical moisture trail behind the drop
    float trailX = smoothstep(dropRadius * 0.45, 0.0, abs(local.x - dropPos.x));
    float trailY = smoothstep(dropPos.y, dropPos.y + 0.35, local.y) * (1.0 - smoothstep(dropPos.y + 0.35, dropPos.y + 0.55, local.y));
    float trail = trailX * trailY * 0.25;

    // Sparse occupancy so the lens stays clean and cinematic
    float active = step(0.68, fract(rnd.x * 7.31 + rnd.y * 3.17));
    float mask = max(dropMask, trail) * active;
    vec2 refrOffset = (d / max(r, 0.001)) * dropMask * active;

    return vec3(refrOffset, mask);
}

vec3 applyScreenRaindrops(sampler2D colorTex, vec2 uv, vec3 baseColor, float time, float rainAmt, float aspect, float outdoors, float pitchUp) {
    float strength = rainAmt * outdoors * float(RAINDROP_INTENSITY);
    if (strength <= 0.01) return baseColor;

    // Stronger when looking toward the horizon/sky, gentler when looking straight down
    float lookFactor = smoothstep(-0.65, 0.35, pitchUp);
    strength *= mix(0.25, 1.0, lookFactor);

    vec3 layer1 = computeLensDropLayer(uv, time, 6.5, aspect);
    vec3 layer2 = computeLensDropLayer(uv + vec2(0.37, 0.19), time * 0.85, 10.5, aspect);

    vec2 totalOffset = (layer1.xy * 0.012 + layer2.xy * 0.007) * strength;
    float totalMask = clamp((layer1.z + layer2.z * 0.65) * strength, 0.0, 1.0);

    if (totalMask <= 0.001) return baseColor;

    vec2 sampleUV = clamp(uv - totalOffset, vec2(0.002), vec2(0.998));
    vec3 refracted = texture2D(colorTex, sampleUV).rgb;

    // Subtle specular rim highlight on the bottom edge of each droplet
    float rim = clamp(dot(normalize(totalOffset + vec2(0.0001)), vec2(0.0, 1.0)) * 0.5 + 0.5, 0.0, 1.0);
    vec3 dropColor = refracted * (1.0 + 0.08 * totalMask) + vec3(0.04, 0.05, 0.06) * rim * totalMask;

    return mix(baseColor, dropColor, totalMask * 0.85);
}

#endif // SCREEN_RAINDROPS
#endif // RAINDROPS_GLSL
