<div align="center">

# Orizon Shader

**A cinematic, next-generation Minecraft GLSL shaderpack engineered for breathtaking atmospherics, Distant Horizons vistas, and rich visual identity across every dimension.**

[![Minecraft](https://img.shields.io/badge/Minecraft-1.20%20--%2026.3-4CAF50?style=for-the-badge&logo=minecraft&logoColor=white)](https://github.com/Arjinkim/Orizon-Shader)
[![Iris + Sodium](https://img.shields.io/badge/Iris%20%2B%20Sodium-Recommended-6C63FF?style=for-the-badge)](https://irisshaders.dev/)
[![OptiFine](https://img.shields.io/badge/OptiFine-Supported-2EA44F?style=for-the-badge)](https://optifine.net/)
[![Distant Horizons](https://img.shields.io/badge/Distant%20Horizons-Supported-00B4D8?style=for-the-badge)](https://modrinth.com/mod/distanthorizons)
[![Localization](https://img.shields.io/badge/UI%20Languages-English%20%7C%20%E0%B9%84%E0%B8%97%E0%B8%A2-FF9800?style=for-the-badge)](#localization--profiles)

<br>

<img src="assets/screenshots/morning-valley-mist.jpg" width="100%" alt="Orizon Shader — Morning Mountain Valley Mist & Volumetric Clouds">

*Morning Valley Sea of Mist, Volumetric 3D Clouds & Distant Horizons — captured in-game with Orizon Shader.*

</div>

---

## Screenshot Gallery

<table>
  <tr>
    <td width="50%">
      <img src="assets/screenshots/daytime-coastal-vista.jpg" width="100%" alt="Daytime Coastal Vista">
      <p align="center"><b>Daytime Coastal Vista</b><br>Tropical shallow turquoise water, shore foam, sun glitter & Distant Horizons</p>
    </td>
    <td width="50%">
      <img src="assets/screenshots/golden-hour-sunrise.jpg" width="100%" alt="Golden Hour Sunrise">
      <p align="center"><b>Golden Hour Sunrise</b><br>Crepuscular god rays slicing through misty forest canopies</p>
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="assets/screenshots/swamp-sunrise-mist.jpg" width="100%" alt="Swamp Sunrise & Solar Orb">
      <p align="center"><b>Misty Sunrise & Crisp Solar Orb</b><br>Natural atmospheric scattering & low-lying swamp mist</p>
    </td>
    <td width="50%">
      <img src="assets/screenshots/underwater-godrays.jpg" width="100%" alt="Underwater Sun Shafts">
      <p align="center"><b>Underwater Sun Shafts & Caustics</b><br>Volumetric sunbeams & shimmering caustics beneath the surface</p>
    </td>
  </tr>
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
      <img src="assets/screenshots/cave-glowing-ores.jpg" width="100%" alt="Cave Glowing Ores">
      <p align="center"><b>Deep Caves & Auto-PBR Glowing Ores</b><br>Subtle cave luminescence & mineral speculars for survival mining</p>
    </td>
    <td width="50%">
      <img src="assets/screenshots/nether-crimson-lava.jpg" width="100%" alt="Nether Crimson Fog & Lava Crust">
      <p align="center"><b>The Nether — Flowing Magma Crust</b><br>Biome-adaptive volumetric plumes, cooling volcanic lava crust & Soul Fire LPV</p>
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="assets/screenshots/nether-bastion-embers.jpg" width="75%" alt="Nether Bastion & Rising Embers">
      <p align="center"><b>Nether Bastion Atmosphere</b><br>Lava sea under-lighting, rising embers & volcanic brick speculars</p>
    </td>
  </tr>
</table>

---

## Key Features

### Overworld Daytime & Atmospherics
* **Dynamic Daily Cloud Rhythm**: Multi-layered 3D volumetric clouds that are thick and lush in the morning, open up into pleasant fair-weather skies by midday/afternoon, and randomly roll in as dramatic all-day overcast weather (~25% of days).
* **Cloud-Occluded Sun & Ground Cloud Shadows**: Volumetric clouds physically dim and occlude the sun disc while casting drifting shadows across hills, forests, oceans, and Distant Horizons mountains.
* **Morning Mountain Valley Mist**: Thick, billowing white mist settling in valleys and mountain foothills during mornings and snowy biomes.
* **Golden Hour God Rays & Dynamic Rainbows**: Radial crepuscular sunbeams at sunrise/sunset, cinematic lens flare, and double rainbows during rain.
* **Backlit Foliage & Warm Ground Bounce**: Emerald-gold leaf subsurface scattering (SSS) and soft sunlit ground bounce light that gently lifts shaded areas.
* **Signature Biome Atmospheres**: Enhanced fog palettes and cinematic moods for **Swamp**, **Jungle**, and **Dark Forest** with smooth 12-second transitions, plus drifting biome ambient particles (cherry petals, snowflakes, glowing spores, Golden Hour dust motes).

### Nocturnal Sky & Celestial Events
* **Sleek Vertical Aurora Borealis**: 14-slice dithered emerald-to-violet Northern Lights curtains across the northern sky with real-time **water reflections**.
* **3 Staggered Shooting Star Streams**: Natural downward-streaking meteors with varied color temperatures and smooth burn-out fades.
* **Milky Way, Blackbody Stars & Lunar Optics**: Subtle galactic band with dark dust rifts, twinkling stars, procedural lunar maria with phase-accurate halos & earthshine, **Lunar Silver Lining** clouds, and optional **Blood Moon / Solar Eclipse** events.
* **Playable Moonlight & Fireflies**: Balanced silvery-blue moonlight across all moon phases paired with glowing nocturnal fireflies and **Emissive Mob Eyes** (Enderman, Spider, Phantom, Dragon, Warden).

### Water, Weather & Surface Optics
* **Tropical Shallow Water & Caustics**: Crystal-clear turquoise coastal shallows, crisp sunlit seabed caustics, animated **Shore Foam**, and **Underwater Sun Shafts**.
* **Day & Night Water Glitter**: Diamond sun sparkles during the day and a shimmering **Silver Moonpath** across ocean waves at night.
* **Dynamic Weather & Wet Reflections**: Smooth, phase-continuous wind sway for plants and leaves during rain/storms, concentric **Rain Ripples** on water and puddles, wet night reflections, **Cloud Lightning Flashes**, optional **Screen-Space Raindrops**, and **Snowstorm Frost Lens Vignette**.

### Caves, Auto-PBR & Colored Lighting (LPV)
* **FloodFill Colored Block Lighting (LPV)**: Enabled out of the box for Iris — End Portal Frames cast emerald-mint light onto Stronghold stone bricks, Soul Fire/Lanterns cast vivid cyan, and colored candles & Respawn Anchors illuminate surrounding surfaces.
* **Dynamic Colored Handheld Lights**: Torches, Soul Lanterns, Sea Lanterns, Glowstone, Blaze Rods, and End Rods cast real-time colored light from your hand.
* **Auto-PBR Minerals & Architectural Sheen**: Automatic LabPBR smoothness, metallic reflectance, and subtle cave luminescence for ores (Diamond, Emerald, Gold, Iron, Copper, Redstone, Lapis, Quartz, Ancient Debris, Gilded Blackstone), pulsing Magma Blocks, volcanic-glass Obsidian, and subtle glossy stone/Nether bricks.

### The Nether Overhaul
* **Biome-Adaptive Volumetric Fog**: Plumes, haze, and ceiling smoke automatically shift across Crimson Forest, Warped Forest, Soul Sand Valley, Basalt Deltas, and Nether Wastes.
* **Animated Flowing Magma Crust**: Procedural cooling volcanic basalt plates and pulsing molten veins across lava seas.
* **Lava Sea Under-Lighting & Biome Particles**: Warm orange glow bouncing upward onto bridges and cliffs above `Y = 31`, paired with biome-reactive rising embers, Warped cyan spores, and Basalt volcanic ash.

### The End Overhaul
* **Gargantua Supermassive Black Hole**: Gravitational lensing Einstein arcs, Doppler-beamed accretion disk, and relativistic polar jets.
* **Giant Planetary Ring & Dimensional Space Rifts**: Sweeping ringed planet with a Cassini gap and pulsing violet-cyan space-time cracks across the End sky.
* **End Abyss Sea of Mist & Cosmic Sparks**: Thick billowing volumetric fog ocean swirling beneath the End islands (`Y = 18..54`) with weightless floating cosmic motes.

---

## Localization & Profiles

Orizon Shader ships with **100% English (`en_us`) and Thai (`th_th`)** shader menus, one-click **Color Look Presets** (`Cinematic`, `Warm Fantasy`, `Moody Atmospheric`, `Vibrant Crisp`), **Photo/Cinema Mode** (vignette & 2.35:1 letterbox), and five calibrated performance profiles:

| Profile | Shadow Map | Shadow Dist | LPV Colored Light | Best For |
| :--- | :---: | :---: | :---: | :--- |
| **LOW** | 1024 | 96 blocks | Off | Maximum FPS / integrated or older GPUs |
| **MEDIUM** | 1024 | 144 blocks | Off | Smooth everyday play with Aurora, Milky Way, Valley Mist & Lava Crust |
| **HIGH** *(Recommended)* | 2048 | 192 blocks | On (`128³`) | Full Orizon visual experience on RTX 2060 / RX 6600+ |
| **ULTRA** | 2048 | 256 blocks | On (`128³`) | High-end GPUs with shooting stars, rainbows & extended shadows |
| **CINEMATIC** | 4096 | 320 blocks | On (`256³`) | Screenshots, showcases, and video recording |

---

## Installation

1. Install **Minecraft Java Edition** with **Fabric** (or NeoForge), **Sodium**, and **Iris Shaders**.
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
