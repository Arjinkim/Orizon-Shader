#ifndef ORE_MATERIALS_GLSL
#define ORE_MATERIALS_GLSL

/*
 * Next-Gen Auto-PBR & Mineral Specular Generator
 * Strictly targets ore blocks defined in block.properties (IDs 600..609 and 101..103).
 * Leaves all normal stone, dirt, granite, diorite, andesite 100% untouched.
 */

// frameTimeCounter is declared by the parent fragment shader (all_solid.fsh)

float ore_max3(vec3 v) { return max(max(v.r, v.g), v.b); }
float ore_min3(vec3 v) { return min(min(v.r, v.g), v.b); }

void computeAutoOrePBR(
    vec3 albedo,
    vec3 worldPos,
    int blockID,
    inout float roughness,
    inout float f0,
    inout float emissive,
    inout vec3 normal,
    mat3 tbnMatrix
) {
    // STRICT GUARD: ONLY execute for confirmed Ore, Amethyst, End Mystic, and Polished Brick IDs!
    // Never touch normal stone (0), dirt (0), grass (0), foliage, etc.
    bool isTargetOre = (blockID >= 600 && blockID <= 620) || (blockID >= 101 && blockID <= 103) || (blockID >= 180 && blockID <= 183) || blockID == 215 || blockID == 237 || blockID == 80 || blockID == 81;
    if (!isTargetOre) return;

    // If a LabPBR resource pack already defined specular properties, respect them
    if (roughness > 0.08 || f0 > 0.08) return;

    #if defined ENTITIES || defined BLOCKENTITIES || defined HAND
    return;
    #endif

    // NOTE: In Bliss/Orizon LabPBR (SpecularTex.r), the `roughness` output channel is SMOOTHNESS
    // (0.0 = completely matte, 1.0 = mirror smooth), because lib/specular.glsl computes:
    //   Roughness = 1.0 - SpecularTex.r; Roughness *= Roughness;

    float cMax = ore_max3(albedo);
    float cMin = ore_min3(albedo);
    float cDelta = cMax - cMin;
    float sat = cMax > 0.001 ? cDelta / cMax : 0.0;
    float lum = dot(albedo, vec3(0.299, 0.587, 0.114));

    // Pseudorandom facet tilt per block + sub-texel coordinate
    vec3 pBlock = floor(worldPos * 16.0);
    float facetHash1 = sin(dot(pBlock, vec3(12.9898, 78.233, 45.164))) * 43758.5453;
    float facetHash2 = cos(dot(pBlock, vec3(39.346, 11.135, 71.564))) * 24634.6345;
    vec2 facetTilt = (fract(vec2(facetHash1, facetHash2)) - 0.5) * 0.45;

    bool isOrePixel = false;

    // 607: DIAMOND ORE / DIAMOND BLOCK
    if (blockID == 607) {
        // Only cyan diamond crystals, not the surrounding stone
        if (sat > 0.20 && albedo.b > albedo.r * 1.25) {
            roughness = 0.94;
            f0 = 0.45;
            #ifdef ORE_CAVE_LUMINESCENCE
            emissive = (0.18 + 0.08 * sin(frameTimeCounter * 1.6 + dot(pBlock, vec3(0.7)))) * float(ORE_GLOW_STRENGTH);
            #endif
            isOrePixel = true;
        }
    }
    // 605: EMERALD ORE / EMERALD BLOCK
    else if (blockID == 605) {
        if (sat > 0.22 && albedo.g > albedo.r * 1.25 && albedo.g > albedo.b * 1.15) {
            roughness = 0.92;
            f0 = 0.38;
            #ifdef ORE_CAVE_LUMINESCENCE
            emissive = (0.14 + 0.06 * cos(frameTimeCounter * 1.4 + dot(pBlock, vec3(0.5)))) * float(ORE_GLOW_STRENGTH);
            #endif
            isOrePixel = true;
        }
    }
    // 603: GOLD ORE / NETHER GOLD / GOLD BLOCK
    else if (blockID == 603) {
        if (sat > 0.22 && albedo.r > 0.32 && albedo.g > 0.22 && albedo.b < 0.40) {
            roughness = 0.88;
            f0 = 0.94; // Metallic Gold
            #ifdef ORE_CAVE_LUMINESCENCE
            emissive = (0.18 + 0.07 * sin(frameTimeCounter * 1.4 + dot(pBlock, vec3(0.6)))) * float(ORE_GLOW_STRENGTH);
            #endif
            isOrePixel = true;
        }
    }
    // 602: COPPER ORE / COPPER BLOCK (matches both orange copper & oxidized teal patina veins)
    else if (blockID == 602) {
        bool isCopperOrange = (sat > 0.18 && albedo.r > 0.25 && albedo.r > albedo.b * 1.25);
        bool isCopperPatina = (sat > 0.16 && albedo.g > 0.20 && albedo.g > albedo.r * 1.15);
        if (isCopperOrange || isCopperPatina) {
            roughness = 0.84;
            f0 = 0.92; // Metallic Copper
            #ifdef ORE_CAVE_LUMINESCENCE
            emissive = (0.17 + 0.06 * sin(frameTimeCounter * 1.5 + dot(pBlock, vec3(0.6)))) * float(ORE_GLOW_STRENGTH);
            #endif
            isOrePixel = true;
        }
    }
    // 604: REDSTONE ORE / REDSTONE BLOCK
    else if (blockID == 604) {
        if (sat > 0.20 && albedo.r > max(albedo.g, albedo.b) * 1.35) {
            roughness = 0.90;
            f0 = 0.35;
            #ifdef ORE_CAVE_LUMINESCENCE
            emissive = (0.32 + 0.18 * sin(frameTimeCounter * 2.8 + dot(pBlock, vec3(1.1)))) * float(ORE_GLOW_STRENGTH);
            #endif
            isOrePixel = true;
        }
    }
    // 606: LAPIS ORE / LAPIS BLOCK
    else if (blockID == 606) {
        if (sat > 0.20 && albedo.b > max(albedo.r, albedo.g) * 1.25) {
            roughness = 0.86;
            f0 = 0.32;
            #ifdef ORE_CAVE_LUMINESCENCE
            emissive = (0.12 + 0.05 * sin(frameTimeCounter * 1.2 + dot(pBlock, vec3(0.9)))) * float(ORE_GLOW_STRENGTH);
            #endif
            isOrePixel = true;
        }
    }
    // 601: IRON ORE / IRON BLOCK (warm beige/tan iron veins, leaving gray stone/deepslate untouched)
    else if (blockID == 601) {
        if (sat > 0.09 && albedo.r > 0.30 && (albedo.r - albedo.b) > 0.045) {
            roughness = 0.82;
            f0 = 0.88; // Metallic Iron
            #ifdef ORE_CAVE_LUMINESCENCE
            emissive = (0.16 + 0.05 * sin(frameTimeCounter * 1.3 + dot(pBlock, vec3(0.5)))) * float(ORE_GLOW_STRENGTH);
            #endif
            isOrePixel = true;
        }
    }
    // 608: NETHER QUARTZ ORE / QUARTZ BLOCK
    else if (blockID == 608) {
        if (lum > 0.75 && sat < 0.12) {
            roughness = 0.92;
            f0 = 0.30;
            #ifdef ORE_CAVE_LUMINESCENCE
            emissive = 0.07 * float(ORE_GLOW_STRENGTH);
            #endif
            isOrePixel = true;
        }
    }
    // 609: ANCIENT DEBRIS / NETHERITE BLOCK
    else if (blockID == 609) {
        roughness = 0.80;
        f0 = 0.90;
        #ifdef ORE_CAVE_LUMINESCENCE
        emissive = (0.10 + 0.04 * sin(frameTimeCounter * 1.5 + dot(pBlock, vec3(0.4)))) * float(ORE_GLOW_STRENGTH);
        #endif
        isOrePixel = true;
    }
    // 600: COAL ORE
    else if (blockID == 600) {
        if (lum < 0.22) {
            roughness = 0.65;
            f0 = 0.10;
            isOrePixel = true;
        }
    }
    // 101..103: AMETHYST CLUSTER & BUDS
    else if (blockID >= 101 && blockID <= 103) {
        roughness = 0.94;
        f0 = 0.42;
        #ifdef ORE_CAVE_LUMINESCENCE
        emissive = (0.20 + 0.10 * sin(frameTimeCounter * 1.8 + dot(pBlock, vec3(0.8)))) * float(ORE_GLOW_STRENGTH);
        #endif
        isOrePixel = true;
    }
    // 610: OBSIDIAN & CRYING OBSIDIAN (volcanic glass mirror specular + glowing purple veins)
    else if (blockID == 610) {
        #ifdef END_BLOCK_MYSTIC_GLOW
        roughness = 0.86;
        f0 = 0.26;
        // Crying obsidian glowing purple veins
        if (sat > 0.30 && albedo.b > 0.25 && albedo.r > 0.15 && albedo.b > albedo.g * 1.45) {
            roughness = 0.94;
            f0 = 0.45;
            emissive = 0.65 + 0.22 * sin(frameTimeCounter * 2.2 + dot(pBlock, vec3(0.9)));
            isOrePixel = true;
        }
        #endif
    }
    // 611: CHORUS FLOWER, DRAGON EGG, PURPUR PILLAR
    else if (blockID == 611) {
        #ifdef END_BLOCK_MYSTIC_GLOW
        roughness = 0.82;
        f0 = 0.24;
        bool isMysticViolet = (albedo.r > 0.22 && albedo.b > 0.25 && sat > 0.16);
        if (isMysticViolet) {
            roughness = 0.90;
            f0 = 0.40;
            emissive = 0.42 + 0.14 * sin(frameTimeCounter * 1.9 + dot(pBlock, vec3(0.7)));
            isOrePixel = true;
        }
        #endif
    }
    // 612: STRONGHOLD STONE BRICKS & POLISHED ARCHITECTURAL BLOCKS (matte-satin stone without noisy cave SSR speckles)
    else if (blockID == 612) {
        roughness = 0.34;
        f0 = 0.04;
    }
    // 613: END PORTAL FRAME (crisp glowing emerald eyes, bright mint pixel trims & mirror gloss)
    else if (blockID == 613) {
        #ifdef END_BLOCK_MYSTIC_GLOW
        roughness = 0.86;
        f0 = 0.28;
        bool isEnderEyeSlit = (albedo.g > 0.55 && albedo.g > albedo.r * 1.05 && albedo.b > 0.35);
        bool isEnderTeal    = (albedo.g > 0.22 && albedo.g > albedo.r * 1.22);
        if (isEnderEyeSlit) {
            roughness = 0.95;
            f0 = 0.50;
            emissive = 1.35 + 0.20 * sin(frameTimeCounter * 2.2 + dot(pBlock, vec3(0.6)));
            isOrePixel = true;
        } else if (isEnderTeal) {
            roughness = 0.90;
            f0 = 0.38;
            emissive = 0.72 + 0.14 * sin(frameTimeCounter * 1.9 + dot(pBlock, vec3(0.7)));
            isOrePixel = true;
        }
        #endif
    }

    // 614: GILDED BLACKSTONE (metallic glowing gold veins inside volcanic blackstone)
    else if (blockID == 614) {
        roughness = 0.72;
        f0 = 0.12;
        if (sat > 0.22 && albedo.r > 0.30 && albedo.g > 0.20 && albedo.b < 0.38) {
            roughness = 0.90;
            f0 = 0.94;
            #ifdef ORE_CAVE_LUMINESCENCE
            emissive = (0.22 + 0.08 * sin(frameTimeCounter * 1.5 + dot(pBlock, vec3(0.6)))) * float(ORE_GLOW_STRENGTH);
            #endif
            isOrePixel = true;
        }
    }
    // 215: MAGMA BLOCK (pulsing glowing molten cracks inside dark cooled volcanic rock)
    else if (blockID == 215) {
        roughness = 0.68;
        f0 = 0.10;
        if (albedo.r > 0.42 && albedo.r > albedo.b * 1.65) {
            roughness = 0.84;
            f0 = 0.24;
            emissive = 0.62 + 0.28 * sin(frameTimeCounter * 2.4 + dot(pBlock, vec3(0.45)));
            isOrePixel = true;
        }
    }
    // 80: PACKED ICE & BLUE ICE (crystal-clear glacial ice specular sheen)
    else if (blockID == 80) {
        if (albedo.b > 0.55 && albedo.g > 0.50 && albedo.b >= albedo.r) {
            roughness = 0.90;
            f0 = 0.24;
        }
    }
    // 81: SNOW & POWDER SNOW (sparkling diamond micro-crystal glint in sunlight & moonlight)
    else if (blockID == 81) {
        if (lum > 0.80 && sat < 0.12) {
            vec3 snowCell = floor(worldPos * 20.0);
            float snowSparkle = fract(sin(dot(snowCell, vec3(127.1, 311.7, 74.7))) * 43758.5453);
            if (snowSparkle > 0.935) {
                roughness = 0.96;
                f0 = 0.55;
                isOrePixel = true;
            } else {
                roughness = 0.52;
                f0 = 0.05;
            }
        }
    }
    // 615 & 237: ENCHANTING TABLE & SCULK FAMILY (matte organic sculk + subtle bioluminescent cyan hearts)
    else if (blockID == 615 || blockID == 237) {
        roughness = 0.18;
        f0 = 0.03;
        // Only target the brightest cyan-aqua accents (not every teal speck on regular sculk)
        bool isSculkCyan = (albedo.b > 0.42 && albedo.g > 0.40 && albedo.b > albedo.r * 1.65);
        if (isSculkCyan) {
            roughness = 0.48;
            f0 = 0.06;
            float sculkDistFade = smoothstep(26.0, 5.0, length(worldPos - cameraPosition));
            if (blockID == 237) {
                // Active sculk sensor remains clearly visible for gameplay feedback
                emissive = 0.36 + 0.16 * sin(frameTimeCounter * 2.6 + dot(pBlock, vec3(0.4)));
            } else {
                #ifdef DEEP_DARK_ATMOSPHERE
                    float sculkWave = 0.5 + 0.5 * sin(frameTimeCounter * 1.4 - length(worldPos.xz) * 0.22 + worldPos.y * 0.18);
                    emissive = (0.07 + 0.09 * pow(sculkWave, 2.0) * float(DEEP_DARK_FOG_STRENGTH)) * sculkDistFade;
                #else
                    emissive = 0.10 * sculkDistFade;
                #endif
            }
        }
    }
    // 616: TRIAL CHAMBERS 4-STAGE METALLIC COPPER & PATINA PBR
    else if (blockID == 616) {
        float patinaVar = fract(sin(dot(pBlock, vec3(41.7, 83.2, 19.5))) * 43758.5453);
        if (albedo.r > albedo.g * 1.25 && albedo.r > albedo.b * 1.35) {
            // Stage 1: Fresh Cut/Chiseled Copper — bright polished metallic reflection
            roughness = 0.86 + patinaVar * 0.08;
            f0 = 0.95;
        } else if (albedo.r > albedo.g * 1.04) {
            // Stage 2: Exposed Copper — warm satin-metallic bronze
            roughness = 0.76 + patinaVar * 0.10;
            f0 = 0.90;
        } else if (albedo.r > 0.28) {
            // Stage 3: Weathered Copper — aged semi-matte patina
            roughness = 0.70 + patinaVar * 0.12;
            f0 = 0.84;
        } else {
            // Stage 4: Oxidized Emerald Copper — deep jade-bronze architectural sheen
            roughness = 0.80 + patinaVar * 0.10;
            f0 = 0.88;
        }
    }
    // 617: TRIAL SPAWNER & VAULT (distinct Normal amber pulse vs fierce Ominous cyan pulse)
    else if (blockID == 617) {
        roughness = 0.82;
        f0 = 0.86;
        bool isWarmRune = (albedo.r > 0.45 && albedo.g > 0.25 && albedo.r > albedo.b * 1.45);
        bool isOminousRune = (albedo.b > 0.35 && albedo.g > 0.35 && albedo.b > albedo.r * 1.35);
        if (isOminousRune) {
            // Ominous Trial Spawner / Vault: faster, sharper electric-cyan boss pulse
            float ominousPulse = pow(0.5 + 0.5 * sin(frameTimeCounter * 3.8 + dot(pBlock, vec3(0.6))), 1.6);
            roughness = 0.95;
            f0 = 0.45;
            emissive = 0.86 + 0.44 * ominousPulse;
            isOrePixel = true;
        } else if (isWarmRune) {
            // Normal Trial Spawner / Vault: warm steady golden-amber glow
            roughness = 0.92;
            f0 = 0.40;
            emissive = 0.72 + 0.24 * sin(frameTimeCounter * 2.1 + dot(pBlock, vec3(0.45)));
            isOrePixel = true;
        }
    }
    // 180..183: LIT COPPER BULBS (vivid golden-amber glowing cross + metallic copper frame)
    else if (blockID >= 180 && blockID <= 183) {
        roughness = 0.84;
        f0 = 0.90;
        if (lum > 0.58 && albedo.r > 0.55) {
            roughness = 0.95;
            f0 = 0.35;
            emissive = 1.38;
        }
    }
    // 618: REINFORCED DEEPSLATE (Ancient City central portal frame — sleek ancient stone + mystic sleeping resonance)
    else if (blockID == 618) {
        roughness = 0.42;
        f0 = 0.08;
        #ifdef DEEP_DARK_ATMOSPHERE
            // Subtle bioluminescent teal-cyan resonance inside the bright carved inner bone/frame motifs
            if (lum > 0.34 && sat < 0.28) {
                float portalPulse = 0.5 + 0.5 * sin(frameTimeCounter * 1.15 - worldPos.y * 0.32 + length(worldPos.xz) * 0.12);
                emissive = (0.12 + 0.14 * pow(portalPulse, 2.0)) * float(DEEP_DARK_FOG_STRENGTH);
                roughness = 0.72;
                f0 = 0.18;
            }
        #endif
    }
    // 619: SCULK SHRIEKER (distinctive slow cyan-teal danger pulse on the inner acoustic core for atmosphere & survival clarity)
    else if (blockID == 619) {
        roughness = 0.28;
        f0 = 0.05;
        bool isShriekerCore = (albedo.b > 0.30 && albedo.g > 0.30 && albedo.b > albedo.r * 1.45);
        if (isShriekerCore) {
            float shriekDistFade = smoothstep(38.0, 8.0, length(worldPos - cameraPosition));
            float shriekPulse = pow(0.5 + 0.5 * sin(frameTimeCounter * 1.85 + dot(pBlock, vec3(0.3))), 2.0);
            roughness = 0.62;
            f0 = 0.14;
            emissive = (0.32 + 0.26 * shriekPulse) * shriekDistFade;
        }
    }
    // 620: IRON CHAINS, IRON BARS & HEAVY CORE (forged dark-iron specular rims catching Copper Bulb light)
    else if (blockID == 620) {
        float ironVar = fract(sin(dot(pBlock, vec3(53.1, 29.7, 91.3))) * 43758.5453);
        roughness = 0.78 + ironVar * 0.10;
        f0 = 0.91;
    }

    #ifdef ORE_CRYSTAL_FACET_SPARKLE
    if (isOrePixel) {
        vec3 tangentTilt = normalize(vec3(facetTilt.x, facetTilt.y, 0.88));
        normal = normalize(tbnMatrix * tangentTilt);
    }
    #endif
}

#endif // ORE_MATERIALS_GLSL
