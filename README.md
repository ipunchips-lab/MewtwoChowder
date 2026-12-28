# Mewtwo Cosmic Chowder

Three **co-installable** cosmic skins for **Project+FR** and **Brawl Online** — zero edits to `FitMewtwo.pac`, fully isolated materials (`*_EH`, `*_DS`, `*_DP`), and dedicated CSS/HUD/stock portraits.

![Preview of Event Horizon, Pink Stardust, and Deep Space](assets/previews/trio_showcase.png)

---

## Direct Downloads

| Skin | Slot | Complete / Full *(model + animations + portraits)* | Minimal *(model only + 3 PNGs — Brawl Online)* |
| :--- | :---: | :---: | :---: |
| **Event Horizon** *(amber-gold)* | `04` (`.275`) | [EventHorizon-Complete-v36.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/EventHorizon-Complete-v36.zip) (`2.45 MiB`) | [EventHorizon-Minimal-v40.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/EventHorizon-Minimal-v40.zip) (`714 KiB`) |
| **Pink Stardust** *(pink, `v104-A`)* | `05` (`.276`) | [PinkStardust-Complete-v104.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/PinkStardust-Complete-v104.zip) (`2.45 MiB`) | [PinkStardust-Minimal-v107.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/PinkStardust-Minimal-v107.zip) (`631 KiB`) |
| **Deep Space** *(black rim)* | `06` (`.277`) | [DeepSpace-Complete-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/DeepSpace-Complete-v1.zip) (`2.44 MiB`) | [DeepSpace-Minimal-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/DeepSpace-Minimal-v1.zip) (`710 KiB`) |
| **Trio Pack** *(all 3 together)* | `04 + 05 + 06` | [All3-EH04-v36-PS05-v104-DP06-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/All3-EH04-v36-PS05-v104-DP06-v1.zip) (`3.66 MiB`) | — |
| **Trio CSP Patch** *(`.275/.276/.277` only)* | `04 + 05 + 06` | [CSP-Patch-EH04-PS05-DP06.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/CSP-Patch-EH04-PS05-DP06.zip) (`89 KiB`) | — |

> **Which pack should I grab?**
> - **Brawl Online auto-importer**: grab **`Minimal`** (includes `csp.png` / `bp.png` / `stc.png`, packed `ZIP_STORED` so Windows Defender stays clean).
> - **Project+FR / Dolphin / `sd.raw`**: grab **`All3`** to install all 3 skins at once with the merged `FitMewtwoMotionEtc.pac` (`3,663,072 B`, stable, `0` freezes).

---

## In-Game Screenshots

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

## The 3 Skins at a Glance

| **Event Horizon** (`04`, `*_EH`) | **Pink Stardust** (`05`, `*_DS`) | **Deep Space** (`06`, `*_DP`) |
| :---: | :---: | :---: |
| ![Event Horizon portraits](assets/previews/event-horizon/portraits_current.png) | ![Pink Stardust portraits](assets/previews/pink-stardust/portraits_current.png) | ![Deep Space portraits](assets/previews/deep-space/portraits_current.png) |
| **Amber-gold Gargantua** rim (`#FF862A` → `#FFE098` in Minimal `v40`), rich cross-free nebula, `v33` hover twinkle stars. | Sparse **`v104-A`** nebula (`46` stars, deep black void), translucent wine-crimson ears & tail bulb, cobalt eyes, **dynamic animations** in Full. | Derived from Event Horizon with a crisp **jet-black `#000000` ink rim** (`2` shells, `BrdGlow_DP` stripped) and matching black-rimmed portraits. |

---

## Minimal vs Full *(Pink Stardust)*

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

---

## Quick Install

### Brawl Online — Choose one

#### Option A: **Minimal** *(easiest — 30 seconds, no tools needed)*
1. Download the **`Minimal`** ZIP you want from the table above.
2. Import it straight into the **Brawl Online** launcher. Done.

#### Option B: **Full** *(1-click installer — enables dynamic animations)*
1. Install **[ImDisk Toolkit](https://sourceforge.net/projects/imdisk-toolkit/)** *(once, free — or run `winget install -e --id ImDisk.ImDiskToolkit`)*.
2. **[Download this repository as ZIP](https://github.com/ipunchips-lab/MewtwoChowder/archive/refs/heads/main.zip)** and extract it anywhere.
3. **Close Brawl Online / WiiCompiled**, double-click **[Install-BrawlOnline-Full.bat](Install-BrawlOnline-Full.bat)**, and pick:
   - **`1`** — Install **all 3** Full skins *(EH `04`, PS `05`, Deep Space replaces `03`)*
   - **`2`** — Install **EH (`04`) + PS (`05`)** only *(keeps slot `03` untouched)*
   - **`3`** — **Restore** original Brawl Online files anytime

> **Good to know**: originals are backed up automatically on the first run to `%APPDATA%\Brawl Online\netplay\User\Wii\backup_mewtwochowder\`. If **Python** is installed with `pip install pillow numpy`, the installer also updates the native Brawl Online CSS portraits & stock icons without touching Armored Mewtwo (`.277`). *(If ImDisk reports access denied, right-click the `.bat` → **Run as administrator**.)*

<details>
<summary>Advanced: PowerShell CLI usage (Brawl Online)</summary>

```powershell
.\scripts\install_brawl_online_sd.ps1 -Mode All3
.\scripts\install_brawl_online_sd.ps1 -Mode EH_PS
.\scripts\install_brawl_online_sd.ps1 -Mode Restore
```

</details>

### Project+FR / Dolphin (`sd.raw`)

1. **Close Dolphin** and back up your originals (`FitMewtwo04..06.pac`, `FitMewtwoMotionEtc.pac`, `MenSelchrFaceB270.brres`, `InfFace1355..1357.brres`).
2. Run [scripts/install_to_sdraw.ps1](scripts/install_to_sdraw.ps1) *(requires ImDisk; optional 7-Zip verification)*:

```powershell
# All 3 skins together (recommended)
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin All3

# Or individually (-Variant Complete or Minimal)
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin EventHorizon -Variant Complete
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin PinkStardust -Variant Complete
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin DeepSpace -Variant Complete

# Trio CSS portrait patch only (.275 + .276 + .277)
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\path\to\sd.raw" -Skin CSPPatchAll3
```

---

## Details & Technical Reference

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
<summary><b>Animation Choreography</b> (merged <code>FitMewtwoMotionEtc.pac</code> — <code>3,663,072 B</code>, <code>LOST = 0</code>)</summary>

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

*(Stability note: all Complete and All3 packs ship the stable `3,663,072 B` `FitMewtwoMotionEtc.pac`, verified crash- and freeze-free across 12 consecutive `Color[5]` spawns on Emissary / Brawl Online. Separate `Tail_DS` animation sync is being tested in a slimmed build before release.)*

</details>

<details>
<summary><b>Wii GX / NW4R Architecture, Fixes & Repository Layout</b></summary>

### Key Fixes Included
- **NW4R `TEX0`/`PLT0` header offsets (`0x0C` vs `0x08`)**: preserves `version` (`0x08 = 1`) and writes signed `bresOffset` at `0x0C` across every `MenSelchrFaceB270.brres` (`40/40` valid entries, `19/20` untouched CSPs in solo packs, `17/20` in trio).
- **Forehead dotted line (Brawl Online / Emissary)**: `Stage 6` switched to pure UV0 (`0x088FF0`, zero `RASA`/`RASC`) on both **Minimal `v107`** and **Full `v103`/`v104-A`**.
- **`MotionEtc` stability**: kept at `3,663,072 B` (a `3,686,624 B` build triggered null writes at `0xD4` and a second-match hang under Emissary).

### Shader Pipelines
- **Full `v104-A` (`Shader 1`, `10` stages)**: `Stage1` `fod_nebula_v104_A_256.png` (`RGB565`) → `Stages 2–4` `v79` stars (`Color1/0/2`) → `Stage5` `KColor2` void darkening (`0xCF0E0`) → `Stages 6–7` pure UV0 glow (`0x088FF0`/`0x08FFF0`) → `Stages 8–9` `(1 + KColor3)²` boost (`0x8F0E0`).
- **Minimal `v107` (`Shader 9`, `4` stages)**: cross-free nebula → `Stage2` soft `KColor0` boost → `Stage3` pure UV0 glow (`ears_glow_uv_v106` / `tail_glow_uv_v106` / `black_8.png`).

### Repository Layout
```text
assets/
├── previews/
│   ├── trio_showcase.png       (3-skin overview banner)
│   ├── event-horizon/          (Event Horizon portraits)
│   ├── pink-stardust/          (portraits, v101/v104-A comparison, in-game shots)
│   ├── deep-space/             (Deep Space portraits)
│   └── archive/                (older iterations & HTML demo)
└── textures/                   (nebulae, stars, UV0 glow, iris, portrait PNGs)
dist/
├── EventHorizon/               (Complete + Minimal)
├── PinkStardust/               (Complete v104-A + Minimal v107)
├── DeepSpace/                  (Complete + Minimal)
├── All3/                       (all-in-one pack for slots 04 + 05 + 06)
├── CSP-Patch-All3/             (MenSelchrFaceB270.brres .275/.276/.277 only)
└── downloads/                  (8 ready-to-download ZIP archives)
docs/ITERATIONS.md              (full v1 -> v104-A / v119 iteration log)
scripts/                        (Python generators, BrawlLib builders, sd.raw installers)
```

*(Original game files — `FitMewtwo00..03.pac`, `FitMewtwo.pac`, backups, `sd.raw` — are excluded from this repository.)*

</details>
