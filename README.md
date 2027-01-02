# Project+ & Brawl Online — Custom Skins Collection

A curated collection of custom **Project+FR** and **Brawl Online** fighter skins built with custom **Wii GX / TEV** shaders, isolated materials, **zero `FitMewtwo.pac` edits**, and matching Wii + HD portraits.

![Custom Skins Showcase — Rainbow Rare GX, Event Horizon, Pink Stardust, Deep Space](assets/previews/skins_showcase.png)

---

## Direct Downloads

| Collection | Skin | Slot | Complete / Full *(model + portraits / HD / anims)* | Minimal *(standalone — Brawl Online auto-importer)* |
| :--- | :--- | :---: | :---: | :---: |
| **Pokémon TCG Foil** | **Mewtwo — Rainbow Rare GX** *(`v9`, asymmetric)* | `21` (`.278`) | [RainbowGX-Complete-v9.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/RainbowGX-Complete-v9.zip) (`684 KiB` — *+ 7 HD BC7 `.dds`*) | [RainbowGX-Minimal-v9.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/RainbowGX-Minimal-v9.zip) (`562 KiB`) |
| **Cosmic Chowder** | **Mewtwo — Event Horizon** *(amber-gold)* | `04` (`.275`) | [EventHorizon-Complete-v36.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/EventHorizon-Complete-v36.zip) (`2.45 MiB`) | [EventHorizon-Minimal-v40.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/EventHorizon-Minimal-v40.zip) (`714 KiB`) |
| **Cosmic Chowder** | **Mewtwo — Pink Stardust** *(pink, `v104-A`)* | `05` (`.276`) | [PinkStardust-Complete-v104.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/PinkStardust-Complete-v104.zip) (`2.45 MiB`) | [PinkStardust-Minimal-v107.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/PinkStardust-Minimal-v107.zip) (`631 KiB`) |
| **Cosmic Chowder** | **Mewtwo — Deep Space** *(black rim)* | `06` (`.277`) | [DeepSpace-Complete-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/DeepSpace-Complete-v1.zip) (`2.44 MiB`) | [DeepSpace-Minimal-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/DeepSpace-Minimal-v1.zip) (`710 KiB`) |
| **Cosmic Chowder** | **Cosmic Trio Pack** *(all 3 together)* | `04 + 05 + 06` | [All3-EH04-v36-PS05-v104-DP06-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/All3-EH04-v36-PS05-v104-DP06-v1.zip) (`3.66 MiB`) | — |
| **Cosmic Chowder** | **Cosmic Trio CSP Patch** *(`.275/.276/.277`)* | `04 + 05 + 06` | [CSP-Patch-EH04-PS05-DP06.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/CSP-Patch-EH04-PS05-DP06.zip) (`89 KiB`) | — |

> **Which pack should I grab?**
> - **Brawl Online auto-importer (fastest)**: grab **`Minimal`** (`ZIP_STORED` so Windows Defender stays clean; includes `csp.png` / `bp.png` / `stc.png`). **Rainbow Rare GX** requires **zero `MotionEtc` edits**, so its `Minimal` pack already delivers the full visual effect!
> - **Brawl Online 1-click full setup (incl. HD portraits & Cosmic `MotionEtc`)**: download the repo ZIP and run **[Install-BrawlOnline-Full.bat](Install-BrawlOnline-Full.bat)**.
> - **Project+FR / Dolphin / `sd.raw`**: grab **`Complete`** or **`All3`** (co-installable across slots `04`, `05`, `06`, and `21`).

---

## Featured Release — Mewtwo Rainbow Rare GX (`v9`, Slot `21`)

Inspired by Pokémon TCG Rainbow Rare / Hyper Rare cards (*Mewtwo GX 76/73*, *Mewtwo & Mew GX 242/236*, *Mewtwo VSTAR 079/078*).

- **100% Left-Right Asymmetric Pastel Body**: bypasses Mewtwo's mirrored vanilla UVs using a dedicated 256-entry hardware vertex-color table (`Color0` / `Colors_RainbowPastel`) mapped in 3D — warm coral-orange / lemon right arm & right ear vs cool ice-cyan / sky / lilac left arm & left ear, pearlescent chest/forehead, soft lavender belly, and sweeping rainbow tail.
- **2D Cel Body + Shifting Holographic Foil Contours Only**: completely unlit matte 2D body (no Chowder glare on body textures), while shiny screen-space Chowder foil (`EnvCamera + Geometry`, broad extended `Scale = 0.085`) runs **exclusively on the slim outlines** (`BrdPrism_RGX` `inflate = 0.105` + grazing rim + fine chest/brow ink lines).
- **100% Standalone & Online-Safe**: `542 KiB` LZ11, `71/71` vanilla bones (`0` diffs), **zero `FitMewtwoMotionEtc.pac` edits**, plus matching **Wii CI8** and **native HD `DX10 BC7`** official-pose portraits (`.278` / `1358`).

| **Live Contour Shift (3D GX Preview)** | **4-Angle Asymmetric Turnaround (`v9`)** |
| :---: | :---: |
| ![Rainbow Rare GX shifting foil contour animation](assets/previews/rainbow-gx/turnaround_v9_asym.gif) | ![Rainbow Rare GX 4-angle asymmetric turnaround](assets/previews/rainbow-gx/turnaround_v9_asym.png) |

| **Wii Portraits (`.278` / `1358`)** | **Native HD `DX10 BC7` Portraits (Brawl Online)** |
| :---: | :---: |
| ![Rainbow Rare GX Wii portraits](assets/previews/rainbow-gx/portraits_current.png) | ![Rainbow Rare GX HD BC7 portraits comparison](assets/previews/rainbow-gx/portraits_hd_compare.png) |

---

## Mewtwo — Cosmic Chowder Series (`04` / `05` / `06`)

Three co-installable cosmic Chowder skins with isolated materials (`*_EH`, `*_DS`, `*_DP`) and dynamic `FitMewtwoMotionEtc.pac` animation choreography (`3,663,072 B`, `0` freezes).

| **Event Horizon `v36`** *(pose — amber-gold rim)* | **Event Horizon `v36`** *(airborne)* |
| :---: | :---: |
| ![Event Horizon pose](assets/previews/event-horizon/ingame_pose.jpg) | ![Event Horizon action](assets/previews/event-horizon/ingame_action.jpg) |

| **Pink Stardust `v104-A`** *(idle — sparse void + crimson bulb)* | **Pink Stardust `v104-A`** *(action — void effect)* |
| :---: | :---: |
| ![Pink Stardust idle](assets/previews/pink-stardust/ingame_idle.jpg) | ![Pink Stardust action](assets/previews/pink-stardust/ingame_shadowball.jpg) |

| **Deep Space `v1`** *(pose — jet-black rim)* | **Deep Space `v1`** *(airborne)* |
| :---: | :---: |
| ![Deep Space pose](assets/previews/deep-space/ingame_pose.jpg) | ![Deep Space action](assets/previews/deep-space/ingame_action.jpg) |

| **Event Horizon Minimal `v40`** *(Brawl Online)* | **Brawl Online 3D Preview** *(`PS v107` & `EH v40`)* |
| :---: | :---: |
| ![Event Horizon Minimal](assets/previews/event-horizon/ingame_stadium.jpg) | ![Brawl Online 3D preview](assets/previews/bo_3d_preview_ps_eh.png) |

---

## All Skins at a Glance

| **Rainbow Rare GX** (`21`, `*_RGX`) | **Event Horizon** (`04`, `*_EH`) | **Pink Stardust** (`05`, `*_DS`) | **Deep Space** (`06`, `*_DP`) |
| :---: | :---: | :---: | :---: |
| ![Rainbow Rare GX portraits](assets/previews/rainbow-gx/portraits_current.png) | ![Event Horizon portraits](assets/previews/event-horizon/portraits_current.png) | ![Pink Stardust portraits](assets/previews/pink-stardust/portraits_current.png) | ![Deep Space portraits](assets/previews/deep-space/portraits_current.png) |
| **Asymmetric TCG pastel body** (`Color0` 256-entry RGBA8), flat 2D cel look, **shiny shifting Chowder foil contours only**, Wii + HD `BC7` portraits, **no `MotionEtc` needed**. | **Amber-gold Gargantua** rim (`#FF862A` → `#FFE098` in Minimal `v40`), rich cross-free nebula, `v33` hover twinkle stars. | Sparse **`v104-A`** nebula (`46` stars, deep black void), translucent wine-crimson ears & tail bulb, cobalt eyes, **dynamic animations** in Full. | Derived from Event Horizon with a crisp **jet-black `#000000` ink rim** (`2` shells, `BrdGlow_DP` stripped) and matching black-rimmed portraits. |

---

## Quick Install

### Brawl Online — Choose one

#### Option A: **Minimal** *(easiest — 30 seconds, no tools needed)*
1. Download the **`Minimal`** ZIP you want from the table above (`RainbowGX-Minimal-v9.zip`, `EventHorizon-Minimal-v40.zip`, `PinkStardust-Minimal-v107.zip`, or `DeepSpace-Minimal-v1.zip`).
2. Import it straight into the **Brawl Online** launcher. Done.

#### Option B: **1-Click Full Installer** *(installs HD `BC7` portraits for Rainbow GX & dynamic `MotionEtc` for Cosmic Chowder)*
1. Install **[ImDisk Toolkit](https://sourceforge.net/projects/imdisk-toolkit/)** *(once, free — or run `winget install -e --id ImDisk.ImDiskToolkit`)*.
2. **[Download this repository as ZIP](https://github.com/ipunchips-lab/MewtwoChowder/archive/refs/heads/main.zip)** and extract it anywhere.
3. **Close Brawl Online / WiiCompiled**, double-click **[Install-BrawlOnline-Full.bat](Install-BrawlOnline-Full.bat)**, and pick:
   - **`1`** — Install **ALL 4** Mewtwo skins *(Rainbow Rare GX `21 + HD`, Event Horizon `04`, Pink Stardust `05`, Deep Space replaces `03`)*
   - **`2`** — Install **Rainbow Rare GX (`21`)** only *(standalone + Wii & HD portraits, keeps every other costume untouched)*
   - **`3`** — Install **Cosmic Chowder Trio** *(EH `04`, PS `05`, Deep Space replaces `03`)*
   - **`4`** — Install **EH (`04`) + PS (`05`)** only *(keeps slots `03` & `21` untouched)*
   - **`5`** — **Restore** original Brawl Online files & remove HD `.dds` overrides anytime

> **Good to know**: originals are backed up automatically on the first run to `%APPDATA%\Brawl Online\netplay\User\Wii\backup_mewtwochowder\`. If **Python** is installed with `pip install pillow numpy`, the installer surgically patches Brawl Online's native CSS portraits & stock icons without touching any other fighter or costume. *(If ImDisk reports access denied, right-click the `.bat` → **Run as administrator**.)*

<details>
<summary>Advanced: PowerShell CLI usage (Brawl Online)</summary>

```powershell
.\scripts\install_brawl_online_sd.ps1 -Mode All4
.\scripts\install_brawl_online_sd.ps1 -Mode RainbowGX
.\scripts\install_brawl_online_sd.ps1 -Mode All3
.\scripts\install_brawl_online_sd.ps1 -Mode EH_PS
.\scripts\install_brawl_online_sd.ps1 -Mode Restore
```

</details>

### Project+FR / Dolphin (`sd.raw`)

1. **Close Dolphin** and back up your originals (`FitMewtwo04..06.pac`, `FitMewtwo21.pac`, `FitMewtwoMotionEtc.pac`, `MenSelchrFaceB270.brres`, `InfFace1355..1358.brres`).
2. Run [scripts/install_to_sdraw.ps1](scripts/install_to_sdraw.ps1) *(requires ImDisk; optional 7-Zip verification)*:

```powershell
# Rainbow Rare GX standalone (slot 21)
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin RainbowGX -Variant Complete

# All 3 Cosmic Chowder skins together (slots 04 + 05 + 06)
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin All3

# Or individually (-Variant Complete or Minimal)
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin EventHorizon -Variant Complete
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin PinkStardust -Variant Complete
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin DeepSpace -Variant Complete

# Cosmic Trio CSS portrait patch only (.275 + .276 + .277)
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin CSPPatchAll3
```

---

## Details & Technical Reference

<details>
<summary><b>Rainbow Rare GX (`v9`) — Wii GX / TEV & Asymmetric `Color0` Architecture</b></summary>

- **Asymmetric Vertex Colors (`Colors_RainbowPastel`)**: `256`-entry `RGBA8` `MDL0ColorNode` (`64` pastel spectrum hues × `4` pearl-white lift tiers, unique unused `A = 0..255` to guarantee `0` BrawlLib deduplication) bound to `polygon0..5` with `LightSetIndex = -1`, `NumLightChannels = 1`, `LightChan0 = 0x00000601` (raw unlit Vertex `Color0` pass-through).
- **Inverted-Alpha 3-Stage Shader (`Shader 1`, `Body_RGX` & `Head_RGX`)**:
  - `Stage 0`: `PREV.RGB = Tex0.RGB * Color0.RGB` (fixed asymmetric pastel body, `Alpha = 1` on body / `0` on fine chest & brow lines).
  - `Stage 1`: `PREV.RGB = PREV.RGB * Tex1.RGB` (clean matte 2D cel shade from `Edge` `EnvCamera + Normals`), `PREV.A = Tex0.A * Tex1.A` (`0` on internal lines OR fine grazing rim `r = 0.925..0.975`).
  - `Stage 2`: `OUT.RGB = lerp(A = Tex2 [Shiny Chowder Foil, Edge2 EnvCamera+Geometry Scale=0.085], B = PREV [Asymmetric Pastel Body], C = PREV.A)`, `OUT.A = 1.0`.
- **Outer Holographic Contour Shell (`BrdPrism_RGX`, `Shader 7`)**: `Cull_Outside` inverted shell inflated by `+0.105`, `DrawPriority = 11` behind body Z-buffer (`DrawPriority = 8`), sampling `RimRainbow` (`EnvCamera + Geometry`, `Scale = 0.085`, `TM1 = PosMtx` patched on all `8,211` corners for zero bone seams).
- **Binary Verification**: `1,291,040 B` raw / `542,118 B` LZ11, `71/71` vanilla bones (`0` diffs), `16` materials (`8/8` `*_ExtMtl` pairs), `TM3 = 0`, `256/256` palette entries byte-verified.

</details>

<details>
<summary><b>Minimal vs Full <i>(Cosmic Chowder — Pink Stardust)</i></b></summary>

Brawl Online's auto-importer ignores `FitMewtwoMotionEtc.pac`. The **Minimal** edition is built to look great **standalone** without `MotionEtc`.

| Feature | **Minimal** (`v107`) | **Full / Complete** (`v104-A`) |
| :--- | :---: | :---: |
| **Recommended for** | **Brawl Online** (auto-importer) | **Project+FR / Dolphin / `sd.raw`** |
| **Files** | `FitMewtwo05.pac` + 3 PNGs (`csp`/`bp`/`stc`) | `FitMewtwo05.pac` + `FitMewtwoMotionEtc.pac` + CSP/HUD |
| **`.pac` size (LZ11 / raw)** | `605,171 B` / `1,292,704 B` | `723,339 B` / `1,572,256 B` |
| **Nebula & stars** | `v106` cross-free (`0` red/green dots) | **`v104-A`** sparse (`46` stars, `4` fine glints) |
| **Translucent ears & tail bulb** | ✅ Pure UV0 (zero forehead line) | ✅ Pure UV0 (zero Emissary / BO seam line) |
| **Cobalt eyes** | Always on (subtle halo) | Dynamic (off at rest / `AppealHi`) |
| **Additive flare shells (hands, foot, tail, ears, fingertips)** | ❌ | ✅ `6` additive shells |
| **Void darkening & per-move animations** | ❌ (native P+ ColAnim only) | ✅ `58+` animations (hover, smashes, Neutral/Side/Down B, throws, taunts, miss-tech) |

</details>

<details>
<summary><b>Pink Stardust Gallery</b> (<code>v104-A</code> nebula comparison, in-game shots, cobalt iris, <code>v79</code> stars)</summary>

| Nebula `v101` vs **`v104-A`** | In-game — idle (`v63` archive) | In-game — hover (`v63` archive) |
| :---: | :---: | :---: |
| ![Nebula v101 vs v104-A](assets/previews/pink-stardust/nebula_v101_vs_v104_A.png) | ![Mewtwo idle](assets/previews/pink-stardust/v63_ingame_idle.jpg) | ![Mewtwo hover](assets/previews/pink-stardust/v63_ingame_hover.jpg) |

| Twinkle stars (`v33` vs `v79`) | Cobalt iris (*Mewtwo Strikes Back*) | Cosmos history (`v9` → `v62` → `v63`) |
| :---: | :---: | :---: |
| ![Stars v33 vs v79](assets/previews/pink-stardust/twinkle_v33_vs_v79.png) | ![Cobalt iris v81](assets/previews/pink-stardust/eye_flare_v81_preview.png) | ![Cosmos comparison](assets/previews/pink-stardust/v9_v62_v63_cosmos_compare.png) |

</details>

<details>
<summary><b>Animation Choreography</b> (Cosmic Chowder merged <code>FitMewtwoMotionEtc.pac</code> — <code>3,663,072 B</code>, <code>LOST = 0</code>)</summary>

| Skin | Category | Animations | Effects |
| :--- | :--- | :--- | :--- |
| **Event Horizon** (`*_EH`) | Hover | `Fuwafuwa` (`61f`), `FuwafuwaEnd` (`14f`) | `v33` twinkle stars + `190` clean resets to `0` |
| **Deep Space** (`*_DP`) | Hover | `Fuwafuwa` (`61f`), `FuwafuwaEnd` (`14f`) | Cloned twinkle stars + `190` clean resets to `0` |
| **Pink Stardust** (`*_DS`) | Hover | `Fuwafuwa` (`61f`), `FuwafuwaEnd` (`14f`) | `v79` stars + wine-crimson `K3` boost + cobalt eyes |
| **Pink Stardust** (`*_DS`) | Smashes & Up B | `AttackS4/Lw4/Hi4*`, `Special(Air)Hi*` | Body `K3` boost + cobalt eyes |
| **Pink Stardust** (`*_DS`) | Entry & Victories | `EntryR`, `Win1/2/3`, `Win1/2/3Wait` | Boost + stars (`0.55×` calm glow on `Win*Wait`) |
| **Pink Stardust** (`*_DS`) | Taunts | `AppealHi`, `AppealLw` | Up Taunt: `K2` void breathing (eyes off) · Down Taunt: lively stars + `K3` boost |
| **Pink Stardust** (`*_DS`) | Neutral B | `Special(Air)N*` | `Start` bright + stars · `Hold`/`Max` abyssal `K2` darkening + fingertip glow (`FingFlare_DS`) |
| **Pink Stardust** (`*_DS`) | Side B & Down B | `Special(Air)S*`, `Special(Air)Lw` | Side B: `RHandFlare_DS` + eyes · Down B: softened `EarsFlare_DS` + eyes |
| **Pink Stardust** (`*_DS`) | Aerials, Tilts, Jab, Dash | `AttackAir*`, `AttackS3/Lw3/Hi3`, `Attack11/100*`, `AttackDash` | Limb-matched additive shell (`LHand`, `RHand`, `RFoot`, `Tail`, `Ears`) |
| **Pink Stardust** (`*_DS`) | Grab & Throws | `CatchAttack`, `ThrowF/B/Hi/Lw` | Pummel (eyes + hand), F/Bthrow (eyes + ears + hand), Uthrow (ears + boost), Dthrow (tail bulb on impact) |
| **Pink Stardust** (`*_DS`) | Missed tech on ground | `DownBound/Wait/Damage*` | `K2` breathing pulse — ears & tail bulb stay lit |

*(Stability note: all Cosmic Complete and All3 packs ship the stable `3,663,072 B` `FitMewtwoMotionEtc.pac`, verified crash- and freeze-free across 12 consecutive spawns on Emissary / Brawl Online. Rainbow Rare GX does not touch `MotionEtc`.)*

</details>

<details>
<summary><b>Wii GX / NW4R Fixes & Repository Layout</b></summary>

### Key Fixes Included
- **NW4R `TEX0`/`PLT0` header offsets (`0x0C` vs `0x08`)**: preserves `version` (`0x08 = 1`) and writes signed `bresOffset` at `0x0C` across every `MenSelchrFaceB270.brres` and `StockFaceTex.brres` patch, detaching shared buffers so sibling portraits remain pixel-identical.
- **Forehead dotted line (Brawl Online / Emissary)**: Cosmic Chowder `Stage 6` uses pure UV0 (`0x088FF0`, zero `RASA`/`RASC`) on both **Minimal `v107`** and **Full `v104-A`**.
- **GX Display List `TM` bone-seam fix**: patches `TM2 = PosMtx` (body) and `TM1 = PosMtx` (rim shell) per corner while preserving `TM1 = PosMtx + 0x1E` for `EnvCamera + Normals`, keeping `TextureMatrix3Enabled = False`.

### Repository Layout
```text
assets/
├── previews/
│   ├── skins_showcase.png      (multi-skin overview banner)
│   ├── trio_showcase.png       (Cosmic Chowder 3-skin banner)
│   ├── rainbow-gx/             (Rainbow Rare GX GIF, 3D turnaround, Wii & HD portraits)
│   ├── event-horizon/          (Event Horizon portraits & in-game shots)
│   ├── pink-stardust/          (portraits, v101/v104-A comparison, in-game shots)
│   ├── deep-space/             (Deep Space portraits & in-game shots)
│   └── archive/                (older iterations & HTML demo)
└── textures/
    ├── rainbow-gx/             (Rainbow Rare GX textures, 256-entry palette, portrait PNGs)
    └── ...                     (Cosmic Chowder nebulae, stars, UV0 glow, iris, portraits)
dist/
├── RainbowGX/                  (Complete + HD DX10 BC7 portraits + Minimal v9)
├── EventHorizon/               (Complete + Minimal)
├── PinkStardust/               (Complete v104-A + Minimal v107)
├── DeepSpace/                  (Complete + Minimal)
├── All3/                       (Cosmic Trio all-in-one pack for slots 04 + 05 + 06)
├── CSP-Patch-All3/             (MenSelchrFaceB270.brres .275/.276/.277 only)
└── downloads/                  (10 ready-to-download ZIP archives)
docs/ITERATIONS.md              (full Cosmic Chowder v1 -> v104-A / v119 iteration log)
scripts/
├── rainbow-gx/                 (Rainbow Rare GX palette, texture, BrawlLib, and GX audit scripts)
└── ...                         (Cosmic Chowder generators, BrawlLib builders, sd.raw installers)
```

*(Original game files — `FitMewtwo00..03.pac`, `FitMewtwo.pac`, backups, `sd.raw` — are excluded from this repository.)*

</details>
