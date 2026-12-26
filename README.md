# Mewtwo Cosmic Chowder — **Event Horizon**, **Pink Stardust** & **Deep Space** (Project+FR)

Collection de **3 skins cosmétiques 100 % co-installables côte à côte**, sans aucune modification de `FitMewtwo.pac` ni collision de matériaux :
- **Event Horizon** — **slot `04`** *(gris, `FitMewtwo04.pac`, `InfFace1355.brres`, CSP `.275`, matériaux **`*_EH`**)* : nébuleuse enrichie sans croix et **contour externe ambre/or Gargantua** (`#FF862A` / `#FFA23C` / `#FFE098` en Minimal `v40`).
- **Pink Stardust** — **slot `05`** *(jaune, `FitMewtwo05.pac`, `InfFace1356.brres`, CSP `.276`, matériaux **`*_DS`**)* : nébuleuse FoD sans couture (`v101` / `v106`), étoiles allégées `v79`, yeux cobalt *Mewtwo Strikes Back*, oreilles/bulbe vin-crimson translucides — déclinée en **Minimal (spécial Brawl Online)** et **Full / Complete (`58+` animations)**.
- **Deep Space** — **slot `06`** *(vert, `FitMewtwo06.pac`, `InfFace1357.brres`, CSP `.277`, matériaux **`*_DP`**)* : dérivé d'Event Horizon avec **contour noir obsidienne net** (`BrdAmber_DP` / `BrdCore_DP` `#000000` `A=255`, `BrdGlow_DP` retiré) et portraits assortis.

> **Co-installation (GameBanana / drag-and-drop)** : tous les packs **Complete** (`EventHorizon-Complete-v36`, `PinkStardust-Complete-v103`, `DeepSpace-Complete-v1`) et **`All3`** embarquent désormais le **`FitMewtwoMotionEtc.pac` fusionné 3 skins** (`*_DS` incl. `Tail_DS` + `*_EH` + `*_DP`, **`3 686 624 o`**, **`LOST = 0`**). Pour afficher **`.275` + `.276` + `.277`** simultanément, utilise `CSP-Patch-EH04-PS05-DP06.zip` (ou directement `All3-EH04-v36-PS05-v103-DP06-v1.zip`).

## Téléchargements directs (1 clic)

| Pack | Slot | Complet / Full *(modèle + `MotionEtc` + portraits)* | Minimal *(modèle seul + 3 PNG — Brawl Online)* |
| :--- | :---: | :---: | :---: |
| **Event Horizon** *(Full `v36` / Minimal `v40`, `*_EH`)* | `04` (`.275`) | [EventHorizon-Complete-v36.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/EventHorizon-Complete-v36.zip) (`2,46 Mio`) | [EventHorizon-Minimal-v40.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/EventHorizon-Minimal-v40.zip) (`714 Ko`, `ZIP_STORED` + 3 PNG BO) · [FitMewtwo04.pac](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/EventHorizon/Minimal/project+/pf/fighter/mewtwo/FitMewtwo04.pac) |
| **Pink Stardust** *(Full `v103` / Minimal `v107`, `*_DS`)* | `05` (`.276`) | [PinkStardust-Complete-v103.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/PinkStardust-Complete-v103.zip) (`2,46 Mio`) | [PinkStardust-Minimal-v107.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/PinkStardust-Minimal-v107.zip) (`631 Ko`, `ZIP_STORED` + 3 PNG BO) · [FitMewtwo05.pac](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/PinkStardust/Minimal/project+/pf/fighter/mewtwo/FitMewtwo05.pac) |
| **Deep Space** *(Full `v1` / Minimal `v1`, `*_DP`)* | `06` (`.277`) | [DeepSpace-Complete-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/DeepSpace-Complete-v1.zip) (`2,44 Mio`) | [DeepSpace-Minimal-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/DeepSpace-Minimal-v1.zip) (`710 Ko`, `ZIP_STORED` + 3 PNG BO) · [FitMewtwo06.pac](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/DeepSpace/Minimal/project+/pf/fighter/mewtwo/FitMewtwo06.pac) |
| **Pack Trio (les 3 ensemble)** | `04` + `05` + `06` | [All3-EH04-v36-PS05-v103-DP06-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/All3-EH04-v36-PS05-v103-DP06-v1.zip) (`3,67 Mio`) | — |
| **Patch CSP Trio** *(`.275` + `.276` + `.277` seuls)* | `04` + `05` + `06` | [CSP-Patch-EH04-PS05-DP06.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/CSP-Patch-EH04-PS05-DP06.zip) (`89 Ko`, `17/20` intacts) | — |

---

## Comparatif **Minimal** vs **Full (`Complete`)** — Pink Stardust (`v107` / `v103`)

L'importateur automatique de **Brawl Online** n'importe que `Fit[Char][XX].pac` (+ portraits) et ignore `FitMewtwoMotionEtc.pac` (et le moteur Brawl/P+ ne lit les `CLR0`/`SRT0` par coup que depuis `MotionEtc`). La version **Minimal** a donc été spécialement affinée pour rendre au mieux **sans `MotionEtc`**.

| Critère | **Minimal** *(`v107`, Brawl Online)* | **Full / Complete** *(`v103` + `MotionEtc`)* |
| :--- | :---: | :---: |
| **Fichiers requis** | `FitMewtwo05.pac` + `csp.png` / `bp.png` / `stc.png` (`0` fichier partagé) | `FitMewtwo05.pac` + `FitMewtwoMotionEtc.pac` + CSP/HUD |
| **Importateur auto Brawl Online** | ✅ **Compatible 100 %** (rendu autonome + 3 PNG importés) | ⚠️ **Via Brawl Online seul** : `MotionEtc` n'est pas importé (effets dynamiques inactifs) — **100 % actif en installation manuelle `sd.raw` / Dolphin** |
| **Taille `FitMewtwo05.pac` (LZ11 / brut)** | **`605 171 o` / `1 292 704 o`** *(−19 %)* | `736 180 o` / `1 572 256 o` |
| **Taille ZIP** | **`646 318 o`** *(`ZIP_STORED` + `README.txt` + 3 PNG)* | `2 583 767 o` |
| **Nébuleuse FoD & étoiles** | ✅ **`fod_nebula_v106_rich_256.png`** (enrichie sans croix, `0` point rouge/vert) | ✅ `fod_nebula_v101` + étoiles `v79` |
| **Oreilles & bulbe vin-crimson translucides** | ✅ **UV0 pur lissé** (`ears_glow_uv_v106` / `tail_glow_uv_v106`, `0` ligne sur le front) | ✅ **UV0 pur lissé** (`ears_glow_uv_v106` / `tail_glow_uv_v106`, `Stage 6` sans `RASA`/`RASC`, `0` ligne sur Emissary/BO) |
| **Contour externe (`Cull_Outside` inverted hull)** | ✅ `PS`: rose · `EH v40`: ambre-or `#FF862A` → `#FFA23C` → `#FFE098` · `DP v1`: noir `#000000` (`2` shells) | ✅ `PS`/`EH`: `3` shells · `DP`: `2` shells `#000000` |
| **Yeux iris cobalt (*Mewtwo Strikes Back*)** | ✅ **Allumés en permanence** (halo discret `118,134,178`) | ✅ **Dynamiques** (éteints au repos & `AppealHi`, forts sur hover/attaques) |
| **Coques additives `Shader 9` (mains/pied/queue/oreilles/doigts)** | ❌ Retirées (`24` mats, `30` objs — zéro poids mort) | ✅ **`6` coques** (`34` mats, `36` objs, rampe continue `101` entrées) |
| **Intensification / réactivité dynamique** | ⚠️ **ColAnim natifs P+** uniquement : `K0` doux sur corps (`×2 max`, avant oreilles/bulbe) | ✅ **`58+` animations chorégraphiées** (`K3` immunisé aux `ColAnim`, hover, smashs, taunts, aerials, Neutral/Side/Down B, throws, pummel) |
| **Assombrissement abyssal (`AppealHi`, Neutral B, miss-tech)** | ❌ Non disponible sans `MotionEtc` | ✅ **`KColor2` (`Stage5`)** — oreilles & bulbe restent lumineux |
| **Étoiles scintillantes en hover / `AppealLw` / Neutral B** | ❌ Retirées (`Stage 2/3/4` supprimés pour zéro fuite rouge/vert) | ✅ `star_twinkle_v79_128.png` (`SRT0` + `CLR0`) |
| **Portraits CSS / BP / Stock** | ✅ **3 PNG inclus** (`csp.png` `128×160`, `bp.png` `48×56`, `stc.png` `32×32` recadré `CSP y=6..78`) | ✅ Inclus (`.276` isolé `19/20` intacts + `InfFace1356`) |

| Aperçu co-installation (Slot `04` **Event Horizon** + Slot `05` **Pink Stardust**) |
| :---: |
| ![Portraits slots 04 et 05](assets/previews/portraits_slots_04_05_preview.png) |

---

### Détails — **Pink Stardust** (`v103` Full / `v107` Minimal, `v119` / `v83`, slot `05`, `*_DS`)
Skin cosmétique **100 % isolé au slot 5 (`FitMewtwo05.pac`)**, inspiré de **Cosmic Fear Garou × Fountain of Dreams**, exploitant le pipeline fixe **Nintendo Wii GX / NW4R** — **aucune modification de `FitMewtwo.pac`**, de PSA, de hitbox ou d'ASM.

- **Vide cosmique « Chowder » unlit (`fod_nebula_v101_256.png`, `RGB565`)** : nébuleuses saphir/indigo/violet à wrap périodique lissé (`seam_diff_X avg=1,39 max=15`, aucune étoile coupée sur le bord `x=0/255` ou `y=0/255`) + étoiles multicolores fines FoD.
- **Étoiles scintillantes allégées (`star_twinkle_v79_128.png`, `RGB565`)** : **−63 % de pixels** vs `v33` (`7` croix fines + `14` micro-points sur 3 canaux `RGB` indépendants déphasés de `120°`).
- **Yeux psychiques cobalt (*Mewtwo Strikes Back*, `EyeFlare_DS` + `eye_flare_v92_64.png`, `RGB565` `64×64`)** : anneau d'iris bleu cobalt `#6571D6` / `#8AA1F0` (halo discret fixe en **Minimal**, dynamique en **Full**).
- **Extrémités translucides vin-crimson / rubis (oreilles & bulbe de queue uniquement)** : brume `tail_bulb_v54_128.png` (`CMPR`, alpha plafonné à `104/255` ≈ `41 %`) calculée en **coordonnées monde de bind-pose** (`TailJ5` + les `96` coins `TailJ6`).
- **Contour externe uniquement (`BrdZOff` style Mr. Game & Watch, `3` shells)** : `BrdGlow_DS` (`+0.28`), `BrdAmber_DS` (`+0.135`), `BrdCore_DS` (`+0.068`), réactifs à la lumière du stage (`Shader 7` `LS=20`, éclat blanc `1,65×`).
- **`6` coques additives unifiées *(Full uniquement, `Shader 9`)* ** : `LHandFlare_DS`, `RHandFlare_DS`, `RFootFlare_DS`, `TailFlare_DS`, `EarsFlare_DS` et **`FingFlare_DS`** (bouts de doigts seuls `|wx| ≥ 6.60`), toutes en **vin-crimson → rubis** (`R=245·t^1.75`, `G=52·t^2.35`, `B=126·t^1.80`, alpha unique `156..255`).
- **Portraits CSS & HUD assortis (`v83`)** : `MenSelchrFaceB270.brres` (`.276` isolé, **`19/20` autres CSP identiques pixel-à-pixel**) + `InfFace1356.brres` (`48×56` `CI8`).

| Portraits CSS & HUD (`v83`) | Comparatif étoiles (`v33` vs `v79`) | Iris cobalt (`eye_flare_v81`) |
| :---: | :---: | :---: |
| ![Portraits v83](assets/previews/portraits_v83_preview.png) | ![Étoiles v33 vs v79](assets/previews/twinkle_v33_vs_v79.png) | ![Iris cobalt v81](assets/previews/eye_flare_v81_preview.png) |

| Repos (FoD, `v63`) | Comparatif cosmique (`v9` → `v62` → `v63`) |
| :---: | :---: |
| ![Mewtwo repos v63](assets/previews/v63_ingame_idle.jpg) | ![Comparatif cosmique](assets/previews/v9_v62_v63_cosmos_compare.png) |

---

### Détails — **Event Horizon** (`v36` Full / `v40` Minimal, portraits `v35`, slot `04`, `*_EH`)
- Déplacé sur le **slot `04`** (`FitMewtwo04.pac`, `699 875 o` LZ11 en Full / **`689 176 o`** en Minimal `v40`) avec renommage interne exact de longueur constante des 10 chaînes `*_DS → *_EH` + reconstruction vérifiée des arbres Patricia `ResDic` (`sec6` matériaux & `sec7` shaders) + **`Cull_Outside` (`v36`) sur les 3 shells `Brd*_EH`** (corrige les miniatures CSP blanches dans Brawl Online).
- **Minimal `v40` (spécial Brawl Online)** : `Stage 2/3/4` neutralisés (`0x08FFF0`, zéro fuite rouge/vert), nébuleuse enrichie sans croix (`eh_nebula_v38_rich_256.png`), contour recalibré en **ambre/or Gargantua** (`#FF862A` / `#FFA23C` / `#FFE098`) et 3 PNG (`csp.png`, `bp.png`, `stc.png`).
- Animations `Fuwafuwa` (`SRT0` + `CLR0` `61f`) et `FuwafuwaEnd` (`CLR0` `14f`) copiées **frame par frame** (`0` diff RGB vs `v33`) sur `Body_EH` / `Head_EH`, avec **réinitialisations propres à `0`** sur les `190` autres animations `CLR0`.
- Portraits CSS `.275` (`MenSelchrFaceB270.brres`, **`19/20` autres CSP identiques pixel-à-pixel** dont `.276` vanilla) et HUD `InfFace1355.brres` (`48×56` `CI8`).

---

### Détails — **Deep Space** (`v1` Full & Minimal, slot `06`, `*_DP`)
- Dérivé d'**Event Horizon** sur le **slot `06`** (`FitMewtwo06.pac` : **`689 069 o`** en Minimal `v1` / **`699 767 o`** en Full `v1`) avec renommage interne exact `*_EH → *_DP` + arbres Patricia `sec6`/`sec7` reconstruits (`0` reste `_EH` / `_DS`).
- **Contour noir obsidienne net** : `BrdGlow_DP` (`+0.28`) retiré de `DrawOpa` (`8` entrées) pour une silhouette affûtée, et `BrdAmber_DP` (`+0.135`) / `BrdCore_DP` (`+0.068`) réglés en **`#000000` opaque (`A=255`)** avec `Cull_Outside`.
- Animations `Fuwafuwa` / `FuwafuwaEnd` dupliquées à l'identique (`0` diff RGB vs `*_EH`) sur `Body_DP` / `Head_DP` + `190` resets propres dans **`FitMewtwoMotionEtc.pac` fusionné 3 skins (`3 686 624 o`, `LOST = 0`, `Tail_DS` cloné)** — `~264 Ko` sous le plafond de crash observé à `3 950 432 o`.
- Portraits CSS `.277` détachés du buffer partagé `.277/.278` (**`19/20` intacts** en solo, **`17/20` intacts** en patch trio `.275+.276+.277`), HUD `InfFace1357.brres` (`48×56` `CI8`) et 3 PNG BO (`csp.png` / `bp.png` / `stc.png` avec bordure noire nette).

| Portraits **Deep Space** (slot `06`, `.277` / `InfFace1357`) |
| :---: |
| ![Portraits Deep Space](assets/previews/deepspace_portraits_preview.png) |

---

## Structure des packs (`dist/`)

```text
dist/
├── PinkStardust/
│   ├── Minimal/
│   │   ├── project+/pf/fighter/mewtwo/FitMewtwo05.pac            (605 171 o, v107 Brawl Online)
│   │   └── csp.png / bp.png / stc.png                            (128×160 / 48×56 / 32×32 BO)
│   └── Complete/project+/pf/
│       ├── fighter/mewtwo/FitMewtwo05.pac                        (736 180 o, v103 Full *_DS, UV0 glow sans RASA/RASC)
│       ├── fighter/mewtwo/FitMewtwoMotionEtc.pac                 (3 686 624 o, fusionné 3 skins + Tail_DS, LOST=0)
│       ├── info/portrite/InfFace1356.brres                       (3 584 o, v83)
│       └── menu/common/char_bust_tex/MenSelchrFaceB270.brres     (280 960 o, .276 seul, 19/20 intacts, NW4R 0x0C OK)
├── EventHorizon/
│   ├── Minimal/
│   │   ├── project+/pf/fighter/mewtwo/FitMewtwo04.pac            (689 176 o, v40 Brawl Online *_EH)
│   │   └── csp.png / bp.png / stc.png                            (128×160 / 48×56 / 32×32 BO)
│   └── Complete/project+/pf/
│       ├── fighter/mewtwo/FitMewtwo04.pac                        (699 875 o, v36 Full *_EH)
│       ├── fighter/mewtwo/FitMewtwoMotionEtc.pac                 (3 686 624 o, fusionné 3 skins + Tail_DS, LOST=0)
│       ├── info/portrite/InfFace1355.brres                       (3 584 o, v35)
│       └── menu/common/char_bust_tex/MenSelchrFaceB270.brres     (280 960 o, .275 seul, 19/20 intacts, NW4R 0x0C OK)
├── DeepSpace/
│   ├── Minimal/
│   │   ├── project+/pf/fighter/mewtwo/FitMewtwo06.pac            (689 069 o, v1 Brawl Online *_DP)
│   │   └── csp.png / bp.png / stc.png                            (128×160 / 48×56 / 32×32 BO bordure noire)
│   └── Complete/project+/pf/
│       ├── fighter/mewtwo/FitMewtwo06.pac                        (699 767 o, v1 Full *_DP)
│       ├── fighter/mewtwo/FitMewtwoMotionEtc.pac                 (3 686 624 o, fusionné 3 skins + Tail_DS, LOST=0)
│       ├── info/portrite/InfFace1357.brres                       (3 584 o, bordure noire CI8)
│       └── menu/common/char_bust_tex/MenSelchrFaceB270.brres     (280 960 o, .277 seul, 19/20 intacts, NW4R 0x0C OK)
├── All3/project+/pf/                                             (tout-en-un : slots 04 + 05 v103 + 06 + MotionEtc 3 skins + CSP .275/.276/.277)
└── CSP-Patch-All3/project+/pf/menu/common/char_bust_tex/
    └── MenSelchrFaceB270.brres                                   (280 960 o, .275 + .276 + .277, 17/20 intacts, NW4R 0x0C OK)
```

*(Les fichiers originaux du jeu — `FitMewtwo00..03.pac`, `FitMewtwo.pac`, sauvegardes, `sd.raw` — sont exclus du dépôt.)*

---

## Chorégraphie des animations (`FitMewtwoMotionEtc.pac` fusionné, pack Full)

| Skin / Matériaux | Catégorie | Animations | Effets |
| :--- | :--- | :--- | :--- |
| **Event Horizon** (`*_EH`) | **Hover** | `Fuwafuwa` (`61f`), `FuwafuwaEnd` (`14f`) | Étoiles scintillantes `v33` (`Color0/1/2`) + `190` resets propres à `0` |
| **Pink Stardust** (`*_DS`) | **Hover** | `Fuwafuwa` (`61f`), `FuwafuwaEnd` (`14f`) | Étoiles `v79` + intensification `K3` vin-crimson `(46,12,36) ↔ (98,34,76)` + yeux cobalt |
| **Pink Stardust** (`*_DS`) | **Smashs & Up B** | `AttackS4S`, `AttackLw4`, `AttackHi4`, `*Hold`, `Special(Air)Hi*` | Boost corps `K3=(172,42,108)` + yeux cobalt (synchronisé sur les frames d'impact et la galaxie de l'up smash `f9–f39`) |
| **Pink Stardust** (`*_DS`) | **Entrée & Victoires** | `EntryR` (`121f`), `Win1/2/3`, `Win1/2/3Wait` | Boost + étoiles (`EntryR` à partir du bras tendu `f24–f33`) ; lueur sereine `0,55×` sur `Win*Wait` |
| **Pink Stardust** (`*_DS`) | **Up Taunt** | `AppealHi` (`126f`) | Yeux fermés (`0`), **respiration sombre `K2` `(118,126,106) ↔ (172,182,154)`** ; oreilles et bulbe restent lumineux |
| **Pink Stardust** (`*_DS`) | **Down Taunt** | `AppealLw` (`120f`) | Différée à la rotation (`f20–f41`) : étoiles agitées (`3,5` cycles) + `K3=(212,54,132)` + yeux cobalt |
| **Pink Stardust** (`*_DS`) | **Neutral B (Shadow Ball)** | `Special(Air)NStart/Hold/Max/Shoot/Cancel` | `Start` clair avec étoiles `v79` qui s'éteignent ; `Hold` sombre `(142,152,128)` ; `Max` abyssal `(210,220,194)` ; **bouts de doigts seuls (`FingFlare_DS`)** + flash de tir `Shoot` |
| **Pink Stardust** (`*_DS`) | **Side B & Down B** | `Special(Air)S`, `Special(Air)SThrow`, `Special(Air)Lw` | Zéro boost corps/bulbe : **`RHandFlare_DS` + yeux cobalt** (Side B) ; **`EarsFlare_DS` (adouci `172,128,150`) + yeux cobalt** (Down B) |
| **Pink Stardust** (`*_DS`) | **Aerials** | `AttackAirN`, `F`, `B`, `Hi`, `Lw` | Nair (`Ears`+`Eye` pulse) ; Fair (`LHand` long `f2–f16`) ; Bair/Uair (`TailFlare`) ; Dair (`RFoot` stomp `f17–f22`) |
| **Pink Stardust** (`*_DS`) | **Tilts, Jab & Dash** | `AttackS3*`, `AttackLw3`, `AttackHi3`, `Attack11`, `Attack100*`, `AttackDash` | Ftilt/Dtilt/Utilt (`TailFlare`) ; Jab (`RHand`) ; Rapid Jab (`LHand` pulse `7f`) ; Dash Attack (2 mains `f9–f28`) |
| **Pink Stardust** (`*_DS`) | **Grab / Pummel / Throws** | `CatchAttack`, `ThrowF`, `ThrowB`, `ThrowHi`, `ThrowLw` | Pummel (`Eye` cobalt + `RHand` cloche) ; Fthrow (`Eye`+`Ears`+`RHand`) ; Bthrow (`Eye`+`Ears`+`LHand`) ; Uthrow (`Ears` tout du long + boost corps/yeux `f41`) ; Dthrow (`TailFlare` impact sol `f14–f24`) |
| **Pink Stardust** (`*_DS`) | **Miss-tech au sol** | `DownBoundU/D`, `DownWaitU/D`, `DownDamageU/D` | Chute dans l'ombre puis **respiration lente `K2` `(118,126,106) ↔ (172,182,154)`** ; oreilles et bulbe restent lumineux |

---

## Installation rapide (Project+FR / Dolphin)

1. **Ferme Dolphin** avant d'écrire sur `sd.raw`.
2. Sauvegarde tes fichiers originaux (`FitMewtwo04.pac`, `FitMewtwo05.pac`, `FitMewtwoMotionEtc.pac`, `MenSelchrFaceB270.brres`, `InfFace1355.brres`, `InfFace1356.brres`).
3. Avec **ImDisk** (et optionnellement **7-Zip** pour vérifier) :
   ```powershell
   # Les trois skins ensemble (slots 04 + 05 + 06 + MotionEtc 3 skins + CSP .275/.276/.277)
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin All3

   # Ou séparément (-Variant Minimal pour importateur Brawl Online / modèle seul)
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin EventHorizon -Variant Complete
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin PinkStardust -Variant Complete
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin DeepSpace -Variant Complete

   # Patch CSP seul (.275 + .276 + .277)
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin CSPPatchAll3
   ```

---

## Architecture technique (Wii GX / NW4R)

### `Shader 1` — **Full `v103`** (`10` stages, sans collision `ColAnim` ni `RASA`/`RASC`)
- **`Stage0`** : `0` · **`Stage1`** : `fod_nebula_v101_256.png` (`RGB565`) · **`Stages 2–4`** : étoiles `v79` (`Color1/0/2`).
- **`Stage5`** : `clamp(PREV × (1 − KColor2))` (`0xCF0E0`, `kc5=14`) — assombrit le corps **avant** oreilles et bulbe.
- **`Stage6–7`** : `Stage 6 = 0x088FF0` UV0 pur (`ears_glow_uv_v106_128.png` / `tail_glow_uv_v106_128.png` / `black_8.png`, zéro `RASA`/`RASC` → zéro ligne pointillée sur Emissary/Brawl Online) + `Stage 7 = 0x08FFF0`.
- **`Stage8–9`** : `clamp(PREV × (1 + KColor3)²)` (`0x8F0E0`, `kc8/9=15`) — jusqu'à `4,0×`.

### `Shader 9` — **Minimal `v107`** (`4` stages UV0 pur, sans `MotionEtc` — Brawl Online)
- Partagé à l'identique par **`Body_DS`**, **`Head_DS`** (`polygon1`) et **`Tail_DS`** (`polygon3`) — `polygon4` (bouche/langue) réassigné à `Body_DS`.
- **`Stage0`** : `0` · **`Stage1`** : `fod_nebula_v106_rich_256.png` (`RGB565`, `EnvCamera`, zéro croix).
- **`Stage2`** : `clamp(PREV × (1 + KColor0))` (`0x8F0E0`, `kc2=12`) — **`1` passe douce (`max 2,0×`)** avant oreilles et bulbe.
- **`Stage3`** : `clamp(PREV + TEXC[tc1])` (`0x88FF0`, `tref=0x3C9`, **`XF 0x1041 = 0x0280` UV0 pur**, `Clamp/Clamp`, zéro `Color0`/`RASA`/`RASC`) : `ears_glow_uv_v106_128.png` (`Head_DS`), `tail_glow_uv_v106_128.png` (`Tail_DS`, `T1M=0`), `black_8.png` (`Body_DS`).
- **`Stage 2/3/4` étoiles retirés** (`0` point rouge/vert sans `MotionEtc`).

---

## Scripts inclus (`scripts/`)

| Script | Rôle |
| :--- | :--- |
| `make_fod_nebula.py` | Génère `fod_nebula_v63_256.png`. |
| `make_fod_nebula_v101.py` | Génère `fod_nebula_v101_256.png` (wrap périodique sans étoile coupée au bord). |
| `make_tail_bulb.py` | Génère `tail_bulb_v54_128.png` (brume vin-crimson sans couture). |
| `make_star_twinkle_v79.py` | Génère `star_twinkle_v79_128.png` (`−63 %` de pixels vs `v33`). |
| `make_eye_flare_v81.py` | Génère `eye_flare_v81_128.png` (anneau iris cobalt). |
| `build_model_v107_minimal.ps1` | Construit **Minimal `v107`** (Brawl Online, `Shader 9` 4 stages UV0 pur partagé `Body/Head/Tail_DS`, `Black8`, `24` mats, `30` objs, halo cobalt fixe). |
| `build_model_v100.ps1` | Construit **Full `v101`** (`Shader 1/7/8/9`, `6` coques flares, gonflage en espace monde). |
| `patch_model_v100.py` | Patch binaire GX Display List (`TM0/1/2 = PosMtx`) + rampes `Clr0` par coin. |
| `verify_model_v100_gx.py` | Vérifie les registres BP GX (`Shader 1`/`Shader 9`), `KColor2/3=0`, et `numEntries=101`. |
| `build_motionetc_v119.ps1` | Construit `FitMewtwoMotionEtc.pac` (`v119`, `EntryTarget` trié, `LOST=0`). |
| `build_deepspace.py` | Construit **Deep Space** (`slot 06`, `*_DP`) depuis Event Horizon (`*_EH → *_DP`, `BrdGlow` retiré, contour noir `#000000` `A=255`). |
| `install_to_sdraw.ps1` | Flash sécurisé dans `sd.raw` (`EventHorizon`, `PinkStardust`, `DeepSpace`, `All3`, `CSPPatchAll3`). |

*(Voir [docs/ITERATIONS.md](docs/ITERATIONS.md) pour le journal complet `v1 → v100` / `v119` et tous les pièges Wii GX / BrawlLib.)*
