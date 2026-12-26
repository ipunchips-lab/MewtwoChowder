# Iteration Log (`v1` → `v104-A` / `v119` / `v83`)

Summary of key milestones tested in Dolphin / Project+FR and Brawl Online (EmissaryRecomp), bugs hit, and fixes kept.

| Version | Main change | Result / lesson learned |
| :--- | :--- | :--- |
| **v1–v10** | *Chowder* prototype, `Body_DS`/`Head_DS` (+ `*_ExtMtl`) isolation, unified `ABC1/ST`, seamless `SRT0` loop (`-(N-1)/N`). | Eliminates the hover `PAT0` bug and the `v7` crash (4th `Ref`/`TM3` disallowed). |
| **v25–v30** | Display List patch `TM0/TM1/TM2 = PosMtx` + Mr. Game & Watch-style `BrdZOff` outer rim (`prio=2..4`, `DT=1 DU=0`). | Zero bone-seam stripes and zero internal lines; 3 thin *Event Horizon* shells. |
| **v32–v33** | Independent star twinkling (`Swap1/2/3`, `star_twinkle_v33_128.png`, `1 Hz`, `pow 3.2`, `120°`). | Clean result; later replaced by lighter `v79`. |
| **v35 / v65 / v83** | CSS portraits (`.276` detached from shared `.271..276` buffers) & `48×56` `CI8` HUD. | `19/20` other CSPs pixel-identical (decoded PNG SHA-256). `v83` matches `v63` + `v79` + `v54` + cobalt eyes `v81`. |
| **v40–v41** | Light-reactive 3-stage `Shader 7` (`LS=20`, `Color1=255`, `Color2=165`). | Deep shadow contrast + `1.65×` white rim highlight under stage lighting. |
| **v42–v47** | `SRT0` warp/stretch tests (`v45` `3,617,760 B` OK; `v46` `3,950,432 B` → *beep-of-death* crash). | `FitMewtwoMotionEtc.pac` memory ceiling sits between `3.62 MiB` and `3.95 MiB`. |
| **v48–v57** | Tail bulb & ears via `Ref1` (`Edge`, `tail_bulb_v54_128.png`, `alpha ≤ 104/255`) + world-space `VertexColor`. | **Single-bind `TailJ5`/`TailJ6` stored in bone-local space** → compute in bind-pose world space (`338` tail corners, `96/96 TailJ6 = 100`, `343` ear corners, `0` hands/feet). |
| **v58–v66** | FoD nebula (`fod_nebula_v63_256.png`), `BrdHalo_DS` tests (`v64–v66`), `180` `CLR0` resets. | Dropped hover outlines (`v67–v72`) and trail swaps (`FitMewtwo.pac` kept vanilla). |
| **v73–v76** | Hover color boost (`×(1+K)²`). | `KColor0` collides with P+ `ColAnim` (Shadow Ball / Invincibility) → switched to **`KColor3`** (`v75`), 100% clean. |
| **v77–v79** | Removed `BrdHalo_DS`, added **`EyeFlare_DS`** (`Shader 8`, `eyeF_polygon8/9`), lighter **`star_twinkle_v79_128.png`** (`−63%` pixels). | `MDL0ObjectNode.DrawCalls` returns a temporary `List` → mutate private `_drawCalls` (`BindingList`). |
| **v80–v87** | Cobalt iris eyes (*Mewtwo Strikes Back*, `eye_flare_v81_128.png`), `EntryR` (`f24–f33`), `Win1/2/3(+Wait)`, `Attack*4` (up-smash galaxy `f9–f39`). | `KEEP-CLR0: AttackAir*` (`v78`) ignored by Brawl (missing `CLR0` resets to material default). |
| **v88–v93** | Abyssal **`KColor2`** (`AppealHi`), texture compression (`Mewtwo_Body` `RGBA8 → RGB565` `−131 KiB`, `Edge2` `128 → 64`), dropped **`KColor1`** (`v93`). | P+ `ColAnim` also writes **`KColor1`** (bleached ears/bulb on Neutral B); `CLR0` requires **strictly ascending `EntryTarget`** order. `MewtwoEyeBlue` kept for `PAT0`. |
| **v94–v97** (model) | Additive **`Shader 9`** shells (`clamp(RasColor × KColor3)`, `One/One`, `ZMode=0x7`): unified wine-crimson/ruby `LHand`, `RFoot`, `Tail`, `RHand`, `Ears`. | Single-bind finger/toe/bulb vertices are bone-local → inflation (`+0.068`) computed from `all_world_corners.txt`. |
| **v98** (model) | Fixed stepped gradient on all 5 shells via continuous curve `R=245·t^1.75, G=52·t^2.35, B=126·t^1.80`. | **BrawlLib trap caught**: `MDL0ColorNode` deduplicates identical RGBA entries (`101 → 97`, tips `ci=97..100` read `0`) → unique unused alpha `156..255`. |
| **v99** (model) | Moved **`KColor2`** from `Stage9` to **`Stage5`** (before `TailBulb` `Stage6` and tip `Stage7`). | Ears and tail bulb stay lit throughout darkening (`AppealHi`, Neutral B `Hold`/`Max`, missed tech). |
| **v100** (model) | Added **`FingFlare_DS`** (`fingF_polygon2`, **fingertips only `|wx| ≥ 6.60`**, `690` corners, `1` merged shell for all 6 fingers). | `FitMewtwo05_v100_final.pac` = `745,766 B` `LZ11` (`1,555,104 B` raw). |
| **v94–v119** (`MotionEtc`) | Neutral B `v79` stars + dark `Hold`/`Max` + `FingFlare_DS`; long Fair; Dair/Bair/Uair/Ftilt/Dtilt/Utilt; Jab/Rapid Jab/Dash; Side B/Down B without body boost; Throws (`F/B/Hi/Lw`); cobalt-eye Pummel; softened ears (`172,128,150`); matching `K2` pulse on `DownWaitU/D` and `AppealHi`; Nair (`Ears`+`Eye`). | `FitMewtwoMotionEtc_v119.pac` = `3,620,320 B`, `LOST = 0`. |
| **v103–v104-A / v107** | Replaced `RASA`/`RASC` in `Stage 6` with pure UV0 glow (`0x088FF0`), fixed NW4R `TEX0`/`PLT0` `bresOffset` (`0x0C` vs `0x08`), toned Pink Stardust Full down from `193` stars (`v101`) to **`46` stars + `4` fine glints (`v104-A`)**. | Removes forehead dotted line on Emissary/Brawl Online, fixes `StockFaceTex` boot crash (`0x08` version corruption), restores deep cosmic void. Kept `MotionEtc` at **`3,663,072 B`** after a `3,686,624 B` build triggered null writes at `0xD4` and second-match hangs (`0xD4=0`, `hang=0` across 12 `Color[5]` spawns). |

## Key BrawlLib / Wii GX Pitfalls

1. **Never reopen modified `>14`-material `.pac` files in BrawlLib** (`Materials.Populate()` hangs): single uncompressed export, pure-Python binary patch, Python GX BP check, then `LZ77::Compact` (`0x11`).
2. **Project+ `ColAnim` collisions**: `Color0/1/2`, `KColor0`, and `KColor1` are overwritten by the engine (`Shadow Ball`, `Invincibility`, `NAir`). Use **`KColor2`** and **`KColor3`** exclusively.
3. **`CLR0` `EntryTarget` order**: insert entries in **strictly ascending** order (`4, 5, 6, 9, 10`) to prevent silently scrambled data pointers.
4. **`MDL0ColorNode` deduplication**: identical RGBA entries merge on export. On `Blend One/One` shaders that ignore `srcAlpha`, assign unique alpha values (`156..255`) to preserve `numEntries = 101`.
5. **Single-bind vertices are bone-local** (`TailJ5/6`, fingers `1st/2nd/3rdNb`, toes): always compute masks *and* inflation offsets from bind-pose world coordinates.
6. **`_drawCalls` vs `DrawCalls`**: `MDL0ObjectNode.DrawCalls` returns a temporary copy; mutate the private `_drawCalls` (`BindingList`) field via reflection.
7. **Inverted `CullMode` in BrawlLib**: front faces (`Body_DS`) use **`Cull_Inside` (`2`)**.
8. **NW4R `TEX0`/`PLT0` v1 headers**: offset **`0x08`** is **`version` (`1`)** — never overwrite it. Signed **`bresOffset`** back to `0x0` lives at **`0x0C`**. Always verify `ver == 1`, `ao + bresOff == 0`, `ao + strOff` matches entry name, and `bres_size == len(file)`.
9. **Never write `sd.raw` while Dolphin / WiiCompiled is running**: use `WriteThrough` + `Flush($true)` + `imdisk -D` + read-only SHA-256 verification.
