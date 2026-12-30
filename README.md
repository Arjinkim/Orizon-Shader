<div align="center">

# Orizon Shader

**A cinematic, photorealistic Minecraft GLSL shaderpack engineered for breathtaking atmospherics, 35mm cinema optics, Distant Horizons vistas, and rich visual identity across every dimension.**

[![Minecraft](https://img.shields.io/badge/Minecraft-1.20%20--%2026.4-4CAF50?style=for-the-badge&logo=minecraft&logoColor=white)](https://github.com/Arjinkim/Orizon-Shader)
[![Iris + Sodium](https://img.shields.io/badge/Iris%20%2B%20Sodium-Recommended-6C63FF?style=for-the-badge)](https://irisshaders.dev/)
[![OptiFine](https://img.shields.io/badge/OptiFine-Supported-2EA44F?style=for-the-badge)](https://optifine.net/)
[![Distant Horizons](https://img.shields.io/badge/Distant%20Horizons-Supported-00B4D8?style=for-the-badge)](https://modrinth.com/mod/distanthorizons)
[![Localization](https://img.shields.io/badge/UI%20Languages-English%20%7C%20%E0%B9%84%E0%B8%97%E0%B8%A2-FF9800?style=for-the-badge)](#localization--profiles)

<br>

<img src="assets/screenshots/golden-mist-valley-hero.jpg" width="100%" alt="Orizon Shader — Golden Hour Sea of Mist, Volumetric Clouds & Distant Horizons">

*Golden Hour Sea of Mist, Black Pro-Mist Diffusion, 3D Volumetric Clouds & Distant Horizons Altitude Haze — captured live in-game with Orizon Shader.*

</div>

---

## Screenshot Gallery

### Overworld Atmospherics, Cinema Optics & Distant Horizons

<table>
  <tr>
    <td width="50%">
      <img src="assets/screenshots/golden-forest-canopy-rays.jpg" width="100%" alt="Golden Hour Forest Canopy Rays">
      <p align="center"><b>Golden Hour Forest Canopy</b><br>Crepuscular sunbeams, backlit foliage SSS & warm valley mist</p>
    </td>
    <td width="50%">
      <img src="assets/screenshots/sunrise-twilight-horizon.jpg" width="100%" alt="Twilight-to-Gold Sunrise Panorama">
      <p align="center"><b>Twilight-to-Gold Sunrise Horizon</b><br>Multi-layer clouds, cool-to-warm sky gradient & Distant Horizons peaks</p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="assets/screenshots/golden-lake-godrays.jpg" width="100%" alt="Misty Forest Lake & God Rays">
      <p align="center"><b>Misty Forest Lake & Sun Shafts</b><br>Radial god rays, Black Pro-Mist glow & sunlit water ripples</p>
    </td>
    <td width="50%">
      <img src="assets/screenshots/morning-sea-of-mist-dh.jpg" width="100%" alt="Morning Sea of Mist & Alpine Ridge">
      <p align="center"><b>Morning Sea of Mist</b><br>Billowing valley fog, crisp snow peaks & Distant Horizons aerial perspective</p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="assets/screenshots/alpine-blizzard-peaks.jpg" width="100%" alt="Alpine Snowstorm & Cherry Valley">
      <p align="center"><b>Alpine Blizzard & Cherry Valley</b><br>Full-screen crisp snowfall over jagged snowy peaks & Distant Horizons mist</p>
    </td>
    <td width="50%">
      <img src="assets/screenshots/daytime-coastal-vista.jpg" width="100%" alt="Daytime Coastal Vista">
      <p align="center"><b>Daytime Coastal Vista</b><br>Tropical shallow turquoise water, shore foam, sun glitter & Distant Horizons</p>
    </td>
  </tr>
</table>

### Nocturnal Skies, Underwater, Caves & Dimensions

<table>
  <tr>
    <td width="50%">
      <img src="assets/screenshots/night-aurora-meteor.jpg" width="100%" alt="Night Sky, Aurora & Shooting Star">
      <p align="center"><b>Nocturnal Sky, Aurora & Shooting Stars</b><br>3 staggered meteor streams, Milky Way core & dithered emerald-violet Aurora</p>
    </td>
    <td width="50%">
      <img src="assets/screenshots/portal-night-meteor.jpg" width="100%" alt="Glowing Crying Obsidian Portal">
      <p align="center"><b>Colored LPV Lighting & Enhanced Portals</b><br>Swirling Nether Portal energy, glowing Crying Obsidian & crescent moon</p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="assets/screenshots/underwater-godrays.jpg" width="100%" alt="Underwater Sun Shafts">
      <p align="center"><b>Underwater Sun Shafts, Bubbles & Snell's Window</b><br>Volumetric sunbeams, caustics, rising micro-bubbles & deep ocean grading</p>
    </td>
    <td width="50%">
      <img src="assets/screenshots/cave-glowing-ores.jpg" width="100%" alt="Cave Glowing Ores">
      <p align="center"><b>Deep Caves & Auto-PBR Glowing Ores</b><br>Cave luminescence, Deep Dark atmosphere & mineral speculars for survival mining</p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="assets/screenshots/nether-crimson-lava.jpg" width="100%" alt="Nether Crimson Fog & Lava Crust">
      <p align="center"><b>The Nether — Flowing Magma Crust</b><br>Biome-adaptive volumetric plumes, cooling volcanic lava crust & Soul Fire LPV</p>
    </td>
    <td width="50%">
      <img src="assets/screenshots/nether-bastion-embers.jpg" width="100%" alt="Nether Bastion & Rising Embers">
      <p align="center"><b>Nether Bastion Atmosphere</b><br>Lava sea under-lighting, rising embers & volcanic brick speculars</p>
    </td>
  </tr>
</table>

---

## Key Features

### Cinema Pack (35mm Film & Optical Lens Suite)
* **35mm Film Halation**: Signature Kodak Vision3 / Cinestill 800T warm red-orange emulsion glow bleeding softly around bright light sources and highlights.
* **Black Pro-Mist Filter Glow**: Dreamy cinema highlight diffusion that softens sunbeams, torches, and skies while preserving deep, crisp shadows.
* **Anamorphic Horizontal Streaks**: Silky sci-fi horizontal lens streaks sampled from blurred HDR mipmaps across bright light sources.
* **Edge Chromatic Aberration, 35mm Film Grain & Letterbox**: Subtle optical glass color fringing at screen edges, organic analog grain, vignette, and optional 2.35:1 Cinema Mode.

### Photorealism & Surface Materials
* **Auto-Generated Micro-Normals**: Procedurally generates crisp 3D surface relief from vanilla and modded textures automatically — no PBR resource pack required.
* **3-Point Outdoor Sky/Ground Bounce**: Physically separates cool cerulean zenith sky light on top faces, warm horizon light on vertical walls, and sunlit ground bounce under overhangs.
* **Natural Foliage Waxy Sheen & Backlit Leaf SSS**: Botanical cuticle speculars and true foliage-masked emerald-gold subsurface scattering (leaving snow pure crisp white).
* **Snow Micro-Crystal Sparkle & Wet Surface Fresnel Sheen**: View-dependent diamond glints across sunlit/moonlit snow, plus rain-darkened porous stone, brick, and wood with grazing damp reflections.
* **Distant Horizons Altitude Haze & Shadowmaps**: Altitude-stratified aerial perspective that blends far mountain ridges naturally into the sky, with Distant Horizons shadowmaps enabled in `ULTRA` & `CINEMATIC`.

### Overworld Atmospherics & Weather
* **Dynamic Daily Cloud Rhythm & Ground Cloud Shadows**: Multi-layered 3D volumetric clouds with cloud-occluded sun disc and drifting shadows across terrain, oceans, and Distant Horizons vistas.
* **Morning Mountain Valley Mist**: Thick, billowing white sea of mist settling across valleys, forests, and mountain foothills during mornings and snowy biomes.
* **Cold-Biome Sun Pillars & 22° Ice Halo**: Vertical solar/lunar light pillars, prismatic 22-degree circular ice crystal halos, and sundogs (parhelia) in snowy biomes.
* **Golden Hour God Rays, Lens Flare & Dynamic Rainbows**: Radial crepuscular sunbeams, 3×3 smooth-occluded cinematic lens flare, and double rainbows during or after rain.
* **Desert Sandstorms & Dedicated Full-Screen Weather**: Wind-driven golden sand grains and amber dust haze during desert storms, plus a dedicated weather buffer so rain and snow render cleanly over skies, clouds, water, and terrain.
* **Signature Biome Atmospheres**: Enhanced fog moods for **Swamp**, **Jungle**, and **Dark Forest** with smooth 12-second transitions and drifting biome ambient particles.

### Nocturnal Sky & Celestial Events
* **Sleek Vertical Aurora Borealis**: 14-slice dithered emerald-to-violet Northern Lights curtains across the northern sky with real-time **water reflections**.
* **3 Staggered Shooting Star Streams**: Natural downward-streaking meteors with varied color temperatures and smooth burn-out fades.
* **Milky Way, Blackbody Stars & Lunar Optics**: Subtle galactic band with dark dust rifts, twinkling stars, procedural lunar maria with phase-accurate halos & earthshine, **Lunar Silver Lining** clouds, and optional **Blood Moon / Solar Eclipse** events.
* **Playable Moonlight & Fireflies**: Balanced silvery-blue moonlight paired with glowing nocturnal fireflies and **Emissive Mob Eyes** (Enderman, Spider, Phantom, Dragon, Warden).

### Water & Underwater Optics
* **Storm-Adaptive Water Waves**: Calm, mirror-like reflective lakes in clear weather that dynamically grow choppier, taller, and faster during rain and thunderstorms.
* **Tropical Shallow Water, Caustics & Bioluminescent Night Shore**: Crystal-clear turquoise coastal shallows, sunlit seabed caustics, animated **Shore Foam**, and glowing cyan-blue **Bioluminescent Plankton** shimmering along shorelines at night.
* **Physically-Based 48.6° Snell's Window**: Authentic underwater total internal reflection surrounding a clear sky window when looking up from beneath the surface.
* **Underwater Sun Shafts, Rising Bubbles & Deep Ocean Grading**: Volumetric underwater rays, drifting micro-bubbles, and depth-driven color transitions from shallow turquoise to deep abyssal navy.
* **Day & Night Water Glitter**: Diamond sun sparkles by day and a shimmering **Silver Moonpath** at night, plus concentric **Rain Ripples**, **Cloud Lightning Flashes**, optional **Screen-Space Raindrops**, and **Snowstorm Frost Lens Vignette**.

### Caves, Auto-PBR & Colored Lighting (LPV)
* **FloodFill Colored Block Lighting (LPV)**: Enabled out of the box for Iris — End Portal Frames cast emerald-mint light, Soul Fire/Lanterns cast vivid cyan, and colored candles & Respawn Anchors illuminate surrounding surfaces.
* **Natural Fire & Torch Flicker**: Smooth, organic flame flickering across torches, campfires, lanterns, LPV colored lights, and handheld flames (while keeping steady lights like Sea Lanterns and End Rods rock-solid).
* **Deep Dark & Sculk Pulse Atmosphere**: Mysterious abyssal indigo-teal cave fog below `Y = 12`, floating bioluminescent deep-cave spores, and traveling pulse waves across Sculk blocks.
* **Dynamic Colored Handheld Lights & Auto-PBR Minerals**: Real-time colored handheld lighting, metallic reflections and subtle cave luminescence for ores, volcanic-glass Obsidian, and jitter-free deterministic Auto-Exposure for smooth cave transitions.

### The Nether & The End Overhauls
* **The Nether**: Biome-adaptive volumetric fog across all 5 Nether biomes, **Animated Flowing Magma Crust**, warm lava sea under-lighting above `Y = 31`, and biome-reactive rising embers, Warped spores, and Basalt ash.
* **The End**: **Gargantua Supermassive Black Hole** with gravitational lensing Einstein arcs and Doppler-beamed accretion disk, **Giant Planetary Ring**, pulsing **Dimensional Space Rifts**, billowing **End Abyss Sea of Mist**, and floating **Cosmic Sparks**.

---

## Localization & Profiles

Orizon Shader ships with **100% English (`en_us`) and Thai (`th_th`)** shader menus (including dedicated **Cinema Pack**, **Atmospheric FX**, **Water**, and **Distant Horizons** screens), one-click **Color Look Presets** (`Cinematic`, `Warm Fantasy`, `Moody Atmospheric`, `Vibrant Crisp`), and five calibrated performance profiles:

| Profile | Shadow Map | Shadow Dist | LPV Colored Light | DH Shadows | Best For |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **LOW** | 1024 | 96 blocks | Off | Off | Maximum FPS / integrated or older GPUs |
| **MEDIUM** | 1024 | 144 blocks | Off | Off | Smooth everyday play with Aurora, Valley Mist, Snow Sparkle & Lava Crust |
| **HIGH** *(Recommended)* | 2048 | 192 blocks | On (`128³`) | Off | Full Orizon Cinema Pack & Photorealism on RTX 2060 / RX 6600+ |
| **ULTRA** | 2048 | 256 blocks | On (`128³`) | On | High-end GPUs with shooting stars, rainbows & Distant Horizons shadows |
| **CINEMATIC** | 4096 | 320 blocks | On (`256³`) | On | Screenshots, showcases, and video recording |

---

## Installation

1. Install **Minecraft Java Edition** with **Fabric** (or NeoForge), **Sodium**, and **Iris Shaders** *(OptiFine is also supported)*.
2. *(Optional, Recommended)* Install **Distant Horizons** for seamless extreme view distances.
3. Download `Orizon-Shader.zip` from the **Releases** page (or click **Code → Download ZIP**).
4. Place the `.zip` file directly inside your `shaderpacks/` folder:
   * **Windows**: `%APPDATA%\.minecraft\shaderpacks\` (or your Modrinth/Prism profile's `shaderpacks\` folder)
   * **Linux**: `~/.minecraft/shaderpacks/`
   * **macOS**: `~/Library/Application Support/minecraft/shaderpacks/`
5. In-game, open **Options → Video Settings → Shader Packs**, select **Orizon-Shader**, and pick your preferred profile.

### Recommended Settings (with Distant Horizons)
* **Minecraft Render Distance**: `12 – 16` chunks
* **Distant Horizons Target Distance**: `64 – 128` chunks
* **Distant Horizons CPU Load**: `Balanced` or `Low Impact`
* **Java Memory (`-Xmx`)**: `6 GB – 8 GB`

---

## Credits & License

* Built upon the architectural foundation of **[Bliss Shader](https://github.com/X0nk/Bliss-Shader)** by **X0nk** and **Chocapic13 Shaders**.
* See [CREDITS.txt](CREDITS.txt) for full upstream attributions and [LICENSE.md](LICENSE.md) for license terms.
