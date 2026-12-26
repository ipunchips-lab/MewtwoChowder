# Mewtwo Cosmic Chowder — **Pink Stardust** & **Event Horizon** (Project+FR)

Collection de **2 skins cosmétiques 100 % co-installables côte à côte**, sans aucune modification de `FitMewtwo.pac` ni collision de matériaux :
- **Event Horizon** — **slot `04`** *(gris, `FitMewtwo04.pac`, `InfFace1355.brres`, CSP `.275`, matériaux **`*_EH`**)* : vide cosmique sombre, étoiles scintillantes `v33` et **contour externe orange/or Gargantua** réactif à la lumière (`LS=20`).
- **Pink Stardust** — **slot `05`** *(jaune, `FitMewtwo05.pac`, `InfFace1356.brres`, CSP `.276`, matériaux **`*_DS`**)* : nébuleuse FoD, étoiles allégées `v79`, yeux cobalt *Mewtwo Strikes Back*, oreilles/bulbe vin-crimson translucides, **`6` coques additives** et **`58+` animations chorégraphiées**.

> **Co-installation (GameBanana / drag-and-drop)** : les deux packs `Complete` embarquent le **même `FitMewtwoMotionEtc.pac` fusionné** (`*_DS` + `*_EH`, **`LOST = 0`**). Installer un skin après l'autre ne casse donc **jamais** les animations du premier. Si tu installes les **deux** skins en même temps, ajoute simplement le patch CSP combiné (`CSP-Patch-EventHorizon04-PinkStardust05.zip`) pour afficher **`.275` + `.276`** simultanément sur l'écran de sélection (ou utilise directement `Both-PinkStardust05-EventHorizon04.zip`).

## Téléchargements directs (1 clic)

| Pack | Slot | Complet *(modèle + `MotionEtc` fusionné + portraits)* | Minimal *(modèle seul, 0 fichier partagé)* |
| :--- | :---: | :---: | :---: |
| **Pink Stardust** *(finale `v100`/`v119`/`v83`)* | `05` (`.276`) | [PinkStardust-Complete.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/PinkStardust-Complete.zip) | [PinkStardust-Minimal.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/PinkStardust-Minimal.zip) |
| **Event Horizon** *(classique `v34`/`v33`/`v35`, `*_EH`)* | `04` (`.275`) | [EventHorizon-Complete.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/EventHorizon-Complete.zip) | [EventHorizon-Minimal.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/EventHorizon-Minimal.zip) |
| **Pack Duo (les 2 ensemble)** | `04` + `05` | [Both-PinkStardust05-EventHorizon04.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/Both-PinkStardust05-EventHorizon04.zip) | — |
| **Patch CSP combiné** *(`.275` + `.276` seuls)* | `04` + `05` | [CSP-Patch-EventHorizon04-PinkStardust05.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/CSP-Patch-EventHorizon04-PinkStardust05.zip) | — |

| Aperçu co-installation (Slot `04` **Event Horizon** + Slot `05` **Pink Stardust**) |
| :---: |
| ![Portraits slots 04 et 05](assets/previews/portraits_slots_04_05_preview.png) |

---

### Détails — **Pink Stardust** (`v100` / `v119` / `v83`, slot `05`, `*_DS`)
Skin cosmétique **100 % isolé au slot 5 (`FitMewtwo05.pac`)**, inspiré de **Cosmic Fear Garou × Fountain of Dreams**, exploitant le pipeline fixe **Nintendo Wii GX / NW4R** — **aucune modification de `FitMewtwo.pac`**, de PSA, de hitbox ou d'ASM.

- **Vide cosmique « Chowder » unlit (`fod_nebula_v63_256.png`, `RGB565`)** : nébuleuses saphir/indigo/violet + étoiles multicolores fines inspirées du ciel de **Fountain of Dreams** (`−131 Ko` vs `RGBA8`, erreur moyenne `1,54/255`), sans éclairage ni brouillard de stage et sans rayures d'os (`TM0 = TM1 = TM2 = PosMtx`).
- **Étoiles scintillantes allégées (`star_twinkle_v79_128.png`, `RGB565`)** : **−63 % de pixels** vs `v33` (`7` croix fines + `14` micro-points sur 3 canaux `RGB` indépendants déphasés de `120°`), utilisées en **hover (`Fuwafuwa`)**, **entrée (`EntryR`)**, **Down Taunt agitée (`AppealLw`)** et **aspiration Neutral B (`Special(Air)NStart`)**.
- **Yeux psychiques cobalt (*Mewtwo Strikes Back*, `EyeFlare_DS` + `eye_flare_v92_64.png`, `RGB565` `64×64`)** : anneau d'iris bleu cobalt `#6571D6` / `#8AA1F0` (`0` au repos et yeux fermés sur `AppealHi`).
- **Extrémités translucides vin-crimson / rubis (oreilles & bulbe de queue uniquement)** : brume `tail_bulb_v54_128.png` (`CMPR`, alpha plafonné à `104/255` ≈ `41 %`) calculée en **coordonnées monde de bind-pose** (`TailJ5` + les `96` coins `TailJ6` inclus ; pieds et mains restent en vide sombre au repos).
- **Contour externe uniquement (`BrdZOff` style Mr. Game & Watch, `3` shells)** : `BrdGlow_DS` (`+0.28`), `BrdAmber_DS` (`+0.135`), `BrdCore_DS` (`+0.068`), réactifs à la lumière du stage (`Shader 7` `LS=20`, éclat blanc `1,65×`).
- **`6` coques additives unifiées (`Shader 9`, rampe continue `v98` sans coupure, `KColor3` immunisé au `ColAnim`)** : `LHandFlare_DS`, `RHandFlare_DS`, `RFootFlare_DS`, `TailFlare_DS`, `EarsFlare_DS` et **`FingFlare_DS`** (bouts de doigts seuls `|wx| ≥ 6.60`), toutes en **vin-crimson → rubis** (`R=245·t^1.75`, `G=52·t^2.35`, `B=126·t^1.80`, alpha unique `156..255` contre la déduplication `MDL0ColorNode`).
- **Assombrissement `KColor2` immunisant oreilles & bulbe (`Shader 1` `Stage5`)** : le corps/nébuleuse/étoiles s'assombrissent (`AppealHi`, Neutral B `Hold`/`Max`, `DownBound`/`DownWait`/`DownDamage`) **avant** l'application des oreilles et du bulbe (`Stage6–7`), qui restent donc lumineux.
- **Portraits CSS & HUD assortis (`v83`)** : `MenSelchrFaceB270.brres` (`.276` isolé, **`19/20` autres CSP identiques pixel-à-pixel**) + `InfFace1356.brres` (`48×56` `CI8`).

| Portraits CSS & HUD (`v83`) | Comparatif étoiles (`v33` vs `v79`) | Iris cobalt (`eye_flare_v81`) |
| :---: | :---: | :---: |
| ![Portraits v83](assets/previews/portraits_v83_preview.png) | ![Étoiles v33 vs v79](assets/previews/twinkle_v33_vs_v79.png) | ![Iris cobalt v81](assets/previews/eye_flare_v81_preview.png) |

| Repos (FoD, `v63`) | Comparatif cosmique (`v9` → `v62` → `v63`) |
| :---: | :---: |
| ![Mewtwo repos v63](assets/previews/v63_ingame_idle.jpg) | ![Comparatif cosmique](assets/previews/v9_v62_v63_cosmos_compare.png) |

---

### Détails — **Event Horizon** (`v34` / `v33`, portraits `v35`, slot `04`, `*_EH`)
- Déplacé sur le **slot `04`** (`FitMewtwo04.pac`, `699 870 o` LZ11) avec renommage interne exact de longueur constante des 10 chaînes `*_DS → *_EH` + reconstruction vérifiée des arbres Patricia `ResDic` (`sec6` matériaux & `sec7` shaders) — **seulement `40` octets modifiés sur `1 450 912 o` décompressés, zéro changement GX/shader/vertex**.
- Animations `Fuwafuwa` (`SRT0` + `CLR0` `61f`) et `FuwafuwaEnd` (`CLR0` `14f`) copiées **frame par frame** (`0` diff RGB vs `v33`) sur `Body_EH` / `Head_EH`, avec **réinitialisations propres à `0`** sur les `190` autres animations `CLR0`.
- Portraits CSS `.275` (`MenSelchrFaceB270.brres`, **`19/20` autres CSP identiques pixel-à-pixel** dont `.276` vanilla) et HUD `InfFace1355.brres` (`48×56` `CI8`).

*(Note : le `FitMewtwoMotionEtc.pac` fusionné pèse **`3 642 592 o`**, soit `+22 272 o` vs `v119` (`3 620 320 o` testé en jeu) — toujours `~308 Ko` sous le plafond de crash observé à `3 950 432 o`. Pense à tester un lancement rapide en jeu après flash.)*

---

## Structure des packs (`dist/`)

```text
dist/
├── PinkStardust/
│   ├── Minimal/project+/pf/fighter/mewtwo/FitMewtwo05.pac        (745 766 o, *_DS)
│   └── Complete/project+/pf/
│       ├── fighter/mewtwo/FitMewtwo05.pac                        (745 766 o, *_DS)
│       ├── fighter/mewtwo/FitMewtwoMotionEtc.pac                 (3 642 592 o, fusionné *_DS + *_EH, LOST=0)
│       ├── info/portrite/InfFace1356.brres                       (3 584 o, v83)
│       └── menu/common/char_bust_tex/MenSelchrFaceB270.brres     (239 872 o, .276 seul, 19/20 intacts)
├── EventHorizon/
│   ├── Minimal/project+/pf/fighter/mewtwo/FitMewtwo04.pac        (699 870 o, *_EH)
│   └── Complete/project+/pf/
│       ├── fighter/mewtwo/FitMewtwo04.pac                        (699 870 o, *_EH)
│       ├── fighter/mewtwo/FitMewtwoMotionEtc.pac                 (3 642 592 o, fusionné *_DS + *_EH, LOST=0)
│       ├── info/portrite/InfFace1355.brres                       (3 584 o, v35)
│       └── menu/common/char_bust_tex/MenSelchrFaceB270.brres     (239 872 o, .275 seul, 19/20 intacts)
├── Both/project+/pf/                                             (tout-en-un : slots 04 + 05 + MotionEtc fusionné + CSP .275/.276)
└── CSP-Patch-Both/project+/pf/menu/common/char_bust_tex/
    └── MenSelchrFaceB270.brres                                   (239 872 o, .275 + .276, 18/20 intacts)
```

*(Les fichiers originaux du jeu — `FitMewtwo00..03.pac`, `FitMewtwo.pac`, sauvegardes, `sd.raw` — sont exclus du dépôt.)*

---

## Chorégraphie des animations (`FitMewtwoMotionEtc.pac` fusionné)

Toutes les pistes ajoutées ciblent uniquement les matériaux propres à chaque skin (`*_DS` pour **Pink Stardust** slot `05`, `Body_EH` / `Head_EH` pour **Event Horizon** slot `04`), **`LOST = 0`** vérifié contre la sauvegarde d'origine **et** contre `v119`, avec `EntryTarget` trié strictement en ordre croissant (`badSort = 0`, `badEHReset = 0`).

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
   # Les deux skins ensemble (slots 04 + 05 + MotionEtc fusionné + CSP .275/.276)
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin Both

   # Ou séparément (-Variant Minimal pour le modèle seul)
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin PinkStardust -Variant Complete
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin EventHorizon -Variant Complete

   # Patch CSP seul après installation séparée des deux packs Complete
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin CSPPatch
   ```
4. Sélectionne **Mewtwo slot `04`** (Event Horizon) et/ou **slot `05`** (Pink Stardust).

---

## Architecture technique (Wii GX / NW4R)

### `Shader 1` (`10` stages, sans collision `ColAnim` — Pink Stardust)
Les `ColAnim` globaux de Project+ écrivent dans **`Color0/1/2`**, **`KColor0`** et **`KColor1`** (par ex. Ball'Ombre chargée, Invincibilité, `NAir`). Seuls **`KColor2`** et **`KColor3`** sont 100 % propres :
- **`Stage0`** : `0` (neutralisé).
- **`Stage1`** : `Mewtwo_Body` (`fod_nebula_v63_256.png`, `RGB565`).
- **`Stages 2–4`** : `+ Swap1/2/3(star_twinkle_v79_128.png, RGB565) × Color1/Color0/Color2`.
- **`Stage5`** : `clamp(PREV × (1 − KColor2))` (`BP 0xca=0xcf0e0`, `kc5=14`) — **assombrit le corps avant les oreilles et le bulbe**.
- **`Stage6`** : `lerp(PREV, tail_bulb_v54_128.png, RasterAlpha)` (`CMPR`, `alpha ≤ 104/255`).
- **`Stage7`** : `clamp(PREV + RasterColor)` (pointe vin-crimson verrouillée, non assombrie).
- **`Stages 8–9`** : `clamp(PREV × (1 + KColor3)²)` (`BP 0xd0/0xd2=0x8f0e0`, `kc8/9=15`) — jusqu'à `4,0×`, noirs préservés.

### `Shader 8` (`EyeFlare_DS`) & `Shader 9` (`6` coques vin-crimson)
- **`Shader 8`** (`EyeFlare_DS`, `eyeF_polygon8/9`) : `Tex(Edge2) × Color0`, `Blend One/One`, `ZMode=0x7`, `eye_flare_v92_64.png` (`64×64 RGB565`).
- **`Shader 9`** (`LHandFlare_DS`, `RHandFlare_DS`, `RFootFlare_DS`, `TailFlare_DS`, `EarsFlare_DS`, `FingFlare_DS`) : sans texture, **`clamp(RasterColor × KColor3)`**, `Blend One/One`, `ZMode=0x7`, `DrawPriority=10`, **`KColor3=0` au repos**.

---

## Scripts inclus (`scripts/`)

| Script | Rôle |
| :--- | :--- |
| `make_fod_nebula.py` | Génère `fod_nebula_v63_256.png` (nébuleuse `v9` + étoiles multicolores FoD). |
| `make_tail_bulb.py` | Génère `tail_bulb_v54_128.png` (brume vin-crimson sans couture). |
| `make_star_twinkle_v79.py` | Génère `star_twinkle_v79_128.png` (`−63 %` de pixels vs `v33`). |
| `make_eye_flare_v81.py` | Génère `eye_flare_v81_128.png` (anneau iris cobalt *Mewtwo Strikes Back* ; réduit en `64×64` pour `eye_flare_v92_64.png`). |
| `build_model_v100.ps1` | Construit le `.pac` modèle Pink Stardust décompressé (`Shader 1/7/8/9`, `6` coques flares, gonflage en espace monde). |
| `patch_model_v100.py` | Patch binaire GX Display List (`TM0/1/2 = PosMtx`) + rampes `Clr0` par coin (`polygon1/3` + 6 coques). |
| `verify_model_v100_gx.py` | Vérifie les registres BP GX (`Shader 1`/`Shader 9`), `KColor2/3=0`, et `numEntries=101` sans déduplication. |
| `build_motionetc_v119.ps1` | Construit `FitMewtwoMotionEtc.pac` (`v119`, `EntryTarget` trié, `LOST=0`). |
| `install_to_sdraw.ps1` | Flash sécurisé dans `sd.raw` (`PinkStardust`, `EventHorizon`, `Both`, `CSPPatch` ; `WriteThrough` + `Flush` + `imdisk -D` + `7z l`). |

*(Voir [docs/ITERATIONS.md](docs/ITERATIONS.md) pour le journal complet `v1 → v100` / `v119` et tous les pièges Wii GX / BrawlLib.)*
