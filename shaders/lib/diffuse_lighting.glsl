#ifdef Hand_Held_lights
uniform int heldItemId;
uniform int heldItemId2;
#endif

vec3 GetHandLight(const in int itemId, const in vec3 playerPos, const in vec3 normal) {
    if (itemId <= 0) return vec3(0.0);

    vec3 lightColor = vec3(1.0, 0.60, 0.20);
    float lightRange = float(HANDHELD_LIGHT_RANGE);

    #if defined IS_LPV_ENABLED && defined MC_GL_EXT_shader_image_load_store
        uvec2 blockData = texelFetch(texBlockData, itemId, 0).rg;
        vec4 lightColorRange = unpackUnorm4x8(blockData.r);
        vec3 lpvCol = srgbToLinear(lightColorRange.rgb);
        float lpvRange = lightColorRange.a * 255.0;
        if (lpvRange > 0.0) {
            lightColor = lpvCol;
            lightRange = lpvRange;
        }
    #endif

    #ifdef COLORED_HANDHELD_LIGHT
        // Distinct specialized spectral colors for held items
        if (itemId == 1022 || itemId == 1023) {
            // Soul Lantern / Soul Torch / Soul Campfire: Spectral Ice Cyan
            lightColor = vec3(0.10, 0.78, 1.15);
        } else if (itemId == 1018) {
            // Redstone Torch: Vivid Crimson Red
            lightColor = vec3(1.15, 0.09, 0.05);
            lightRange = min(lightRange, 8.5);
        } else if (itemId == 1020) {
            // Sea Lantern / Conduit / Glow Ink: Crystal Pale Aqua
            lightColor = vec3(0.28, 0.96, 0.92);
        } else if (itemId == 1016 || itemId == 1017) {
            // Lava Bucket / Magma Block: Molten Volcanic Amber
            lightColor = vec3(1.15, 0.36, 0.05);
        } else if (itemId == 1001 || itemId == 1002 || itemId == 1003 || itemId == 1008) {
            // Amethyst Clusters & Pearlescent Froglight: Mystic Violet-Magenta
            lightColor = vec3(0.85, 0.32, 1.10);
            lightRange = min(lightRange, 9.5);
        } else if (itemId == 1009 || itemId == 1011) {
            // Verdant Froglight / Glow Lichen: Soft Emerald Mint
            lightColor = vec3(0.32, 1.00, 0.55);
            lightRange = min(lightRange, 9.5);
        } else if (itemId == 1004 || itemId == 1006) {
            // Beacon / End Rod: Pure Celestial White-Blue
            lightColor = vec3(0.88, 0.96, 1.12);
        } else if (itemId == 1019) {
            // Sculk Catalyst: Deep Bioluminescent Teal
            lightColor = vec3(0.06, 0.68, 0.78);
            lightRange = min(lightRange, 8.5);
        } else if (itemId == 1005 || itemId == 1010 || itemId == 1007 || itemId == 1012 || itemId == 1013) {
            // Blaze Rod / Glow Berries / Ochre Froglight / Glowstone: Warm Golden Radiance
            lightColor = vec3(1.08, 0.78, 0.24);
        }
    #endif

    float lightDist = length(playerPos);
    if (lightDist >= lightRange) return vec3(0.0);

    float falloff = pow(clamp(1.0 - lightDist / lightRange, 0.0, 1.0), 2.2);
    float handFlicker = 1.0;
    #ifdef TORCHLIGHT_FLICKER
        bool isSteadyHandLight = (itemId == 1001 || itemId == 1002 || itemId == 1003 || itemId == 1004 || itemId == 1006 || itemId == 1008 || itemId == 1009 || itemId == 1011 || itemId == 1018 || itemId == 1019 || itemId == 1020);
        if (!isSteadyHandLight) {
            float hf = sin(frameTimeCounter * 3.2) * 0.014
                     + cos(frameTimeCounter * 5.3 + 1.3) * 0.009
                     + sin(frameTimeCounter * 7.8 + 2.7) * 0.005;
            handFlicker = 1.0 + hf * float(TORCH_FLICKER_STRENGTH);
        }
    #endif
    return lightColor * falloff * 1.35 * handFlicker;
}

vec3 doBlockLightLighting(
    vec3 lightColor, float lightmap, float exposureValue,
    vec3 playerPos, vec3 lpvPos
){

    float lightmapCurve = pow(1.0-sqrt(1.0-clamp(lightmap,0.0,1.0)),2.0) * 2.0;
    
    vec3 blockLight = lightColor * lightmapCurve;
    
    #if defined IS_LPV_ENABLED && defined MC_GL_EXT_shader_image_load_store
        vec4 lpvSample = SampleLpvLinear(lpvPos);
        vec3 lpvBlockLight = GetLpvBlockLight(lpvSample);

        // create a smooth falloff at the edges of the voxel volume.
        float fadeLength = 10.0; // in meters
        vec3 cubicRadius = clamp( min(((LpvSize3-1.0) - lpvPos)/fadeLength,      lpvPos/fadeLength) ,0.0,1.0);
        float voxelRangeFalloff = cubicRadius.x*cubicRadius.y*cubicRadius.z;
        voxelRangeFalloff = 1.0 - pow(1.0-pow(voxelRangeFalloff,1.5),3.0);
        
        // outside the voxel volume, lerp to vanilla lighting as a fallback
        blockLight = mix(blockLight, lpvBlockLight/5.0, voxelRangeFalloff);

    #endif

    #ifdef TORCHLIGHT_FLICKER
        float blockLuma = dot(blockLight, vec3(0.2126, 0.7152, 0.0722));
        if (blockLuma > 0.001) {
            // Warm flame lights (torches, campfires, candles, lava) flicker organically
            float warmFlameMask = smoothstep(0.55, 1.15, blockLight.r / max(blockLight.b, 0.001));
            float torchFlame = sin(frameTimeCounter * 3.1 + dot(playerPos.xz, vec2(0.8, 1.1))) * 0.016
                             + cos(frameTimeCounter * 4.7 + playerPos.y * 1.4) * 0.010
                             + sin(frameTimeCounter * 7.3 + dot(playerPos, vec3(0.3, 0.4, 0.5))) * 0.006;

            // Spectral Soul Fire / Soul Lanterns (vivid cyan-blue) get a slower, ghostly wave shimmer
            float soulFlameMask = smoothstep(1.35, 2.20, (blockLight.b + blockLight.g * 0.6) / max(blockLight.r, 0.001));
            float soulShimmer = sin(frameTimeCounter * 2.1 + dot(playerPos.xz, vec2(0.5, 0.7))) * 0.022
                              + cos(frameTimeCounter * 3.4 - playerPos.y * 0.9) * 0.012;

            float totalFlicker = (torchFlame * warmFlameMask + soulShimmer * soulFlameMask) * float(TORCH_FLICKER_STRENGTH);
            blockLight *= (1.0 + totalFlicker);
        }
    #endif

    #ifdef Hand_Held_lights
        const vec3 handNormal = vec3(0.0);
        if (heldItemId > 0)
            blockLight += GetHandLight(heldItemId, playerPos, handNormal);
        if (heldItemId2 > 0)
            blockLight += GetHandLight(heldItemId2, playerPos, handNormal);
    #endif

    // try to make blocklight have consistent visiblity in different light levels.
    float autoBrightness = mix(1.0, 30.0,  clamp(exp(-10.0*exposureValue),0.0,1.0));
    blockLight *= autoBrightness;
    
    return blockLight * TORCH_AMOUNT;
}

vec3 doIndirectLighting(
    vec3 lightColor, vec3 minimumLightColor, float lightmap
){

    float lightmapCurve = (pow(lightmap,15.0)*2.0 + pow(lightmap,2.5))*0.5;

    vec3 indirectLight = lightColor * lightmapCurve * ambient_brightness * 0.7; 

    indirectLight += minimumLightColor * max(MIN_LIGHT_AMOUNT*0.01, nightVision * 0.1);

    return indirectLight;
}