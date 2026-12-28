# Quick PS1 (`PPSA44486`)

**Quick PS1** is a dedicated, native PlayStation 1 emulator engineered specifically for jailbroken PlayStation 5 consoles. Built around a high-compatibility PS1 emulation core and an RDNA 2 Vulkan hardware graphics pipeline, it combines modern spatial upscaling, post-processing shaders, optical-flow frame generation, a custom Emerald XMB interface, and an integrated wireless FTP server into a self-contained console application.

> **Ready-to-Install Package (`fpkg`)**: Grab the latest pre-built `PPSA44486` `.pkg` directly from the **[Releases](../../releases)** tab—no manual asset setup required.

---

##  Key Capabilities

### Hardware Graphics, Shaders & Frame Generation
- **RDNA 2 Vulkan Hardware Renderer**: Native GPU acceleration utilizing Mesa RADV on PS5 hardware for sharp 3D polygon rasterization and low-latency presentation, paired with a cycle-accurate CPU software renderer fallback for edge-case titles.
- **Internal Resolution Multiplier (`1x` – `16x`)**: Scale classic 240p/480i PlayStation 1 3D geometry all the way up to crisp 4K UHD output.
- **AMD FidelityFX Super Resolution 1 (FSR 1) & Shader Pipeline**: Edge-adaptive spatial upscaling combined with CAS-style sharpening to preserve fine 3D details and keep 2D bitmap fonts readable without ringing artifacts.
- **AMD FSR 3 Frame Generation (`X2`)**: Motion-compensated frame interpolation with cadence-aware pacing (`30 FPS -> 60 FPS` / `60 FPS -> 120 FPS`) that automatically detects scene cuts and static UI overlays to prevent ghosting during FMV cutscenes.
- **PGXP Geometry Precision**: Sub-pixel vertex caching and perspective-correct texturing that eliminate the signature PS1 polygon jitter, affine texture warping, and seam cracks.
- **32-Bit True Colour & CPU Upscaling**: Removes 15-bit colour banding and ordered dithering grids for smooth gradients, alongside `2x`–`4x` CPU upscaling modes when running software rendering.

### Custom Emerald XMB & Live Pause Menu
- **7-Tab Emerald XMB Dashboard**: Instant navigation across **`GAMES`**, **`BIOS`**, **`SAVES`**, **`CHEATS`**, **`SETTINGS`**, **`ABOUT`**, and **`EXIT`** featuring self-contained embedded UI assets, multiple colour themes (`Emerald XMB`, `Cyber Blue`, `Crimson Red`, `Royal Gold`), and toggleable background audio (`WAV`).
- **Quick Pause & Live Graphics Overlay (`L1 + OPTIONS`)**: Open a translucent Emerald pause overlay mid-game to save/load states across 4 dedicated slots (`Slot 0–3`), switch between GPU/CPU renderers, adjust internal resolution, toggle PGXP, True Colour, FSR 1, and FSR 3 Frame Generation on the fly, apply cheats, or reset the console.
- **System & Game Inspector (`L3`)**: Press `L3` anywhere in the dashboard to inspect real-time SoC temperature, frame rate, CPU/GPU load, active BIOS image, disk cache usage, game serial ID, region, and full file path.
- **Toggleable Performance HUD**: Enable or disable the live `FPS / CPU / GPU / TEMP` telemetry bar directly from `SETTINGS` or the Pause Menu.

### Wireless FTP Server & Storage Management
- **Integrated FTP Server (Port `1229`)**: Start a multi-threaded FTP server directly from `SETTINGS` or the Pause Menu to transfer games, BIOS files, memory cards, and cheats wirelessly from any smartphone (Android/iOS) or PC (`FileZilla`, `Total Commander`, `Cx File Explorer`) straight into `/data/Quick`—supporting both Passive (`PASV`) and Active (`PORT`) modes with passwordless anonymous login.
- **Broad Disc Image & Cheat Support**: Loads `.chd`, `.bin/.cue`, `.iso`, `.img`, and multi-disc `.pbp` archives, plus GameShark / Action Replay `.cht` cheat databases.
- **Self-Contained Asset Pipeline**: Core fonts, dashboard icons, button glyphs, and branding are embedded directly into the executable so the interface renders reliably regardless of installation path.
- **Automatic Cache Ceiling**: Keeps shader and texture caches under `/data/Quick/cache/Quick` automatically trimmed within a 4 GB budget.

---

## DualSense Controller Mapping

| Button / Combo | Function |
| :--- | :--- |
| **`L1` / `R1`** | Switch between XMB tabs (`GAMES`, `BIOS`, `SAVES`, `CHEATS`, `SETTINGS`, `ABOUT`, `EXIT`) |
| **`D-Pad Up / Down`** | Navigate game list, BIOS files, or settings rows |
| **`D-Pad Left / Right`** | Change save/load state slot (`Slot 0–3`) inside the Pause Menu |
| **`Cross (X)`** | Launch selected game / Confirm action / Toggle setting |
| **`Circle (O)`** | Close overlay or resume gameplay from Pause Menu |
| **`Triangle (△)`** | Rescan `/data/Quick/games` library for newly added titles |
| **`Square (□)`** | Mute or unmute menu background music |
| **`L3`** | Open full System & Game Information overlay |
| **`L1 + OPTIONS`** | Open Quick Pause & Live Graphics Settings overlay during gameplay |

---

## PS5 Directory Layout (`/data/Quick`)

On first launch, **Quick PS1** initializes its workspace on the PS5 internal drive. Populate these folders via USB file manager or the built-in FTP server on port `1229`:

```text
/data/Quick/
├── games/      # PlayStation 1 disc images (.chd, .bin/.cue, .iso, .pbp)
├── bios/       # Official PS1 BIOS .bin dumps (falls back to built-in OpenBIOS if empty)
├── saves/      # Virtual PS1 Memory Cards (.mcd) and quick save states
├── cheats/     # GameShark / Action Replay .cht files
├── cache/      # RADV shader cache & texture packs (auto-trimmed at 4 GB)
└── Quick.ini   # Persistent user configuration
```

---

## Credits
- **PS5 Toolchain & Graphics**: Powered by `ps5-payload-sdk`, Mesa RADV Vulkan driver, and AMD FidelityFX Super Resolution (`FSR 1` & `FSR 3`).
