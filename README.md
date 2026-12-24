# Mewtwo Cosmic Chowder (`v65` / `v66`) — Project+FR (Wii / Dolphin)

Skin cosmétique **100 % isolé au slot 5 (`FitMewtwo05.pac`)**, inspiré de **Cosmic Fear Garou × Gargantua × Fountain of Dreams**, exploitant le pipeline fixe **Nintendo Wii GX / NW4R** :

- **Vide cosmique « Chowder » unlit (`fod_nebula_v63_256.png`)** : nébuleuses saphir/indigo/violet + étoiles multicolores fines inspirées du ciel de **Fountain of Dreams** (blanc, cyan, menthe/émeraude, or, magenta-orchidée, violet, corail), sans éclairage ni brouillard de stage et sans rayures d'os (`TM0 = TM1 = TM2 = PosMtx`).
- **Yeux blancs cosmiques** : amande blanche douce avec anneau d'iris bleu cosmique (`eye_cosmic_iris_rgba_128.png`), fondue proprement sans cadre noir.
- **Extrémités translucides (oreilles & bout de la queue uniquement)** : brume bordeaux/cramoisi sombre (`tail_bulb_v54_128.png`, alpha plafonné à `104/255` ≈ `41 %` d'opacité pour laisser transparaître le vide et les étoiles) appliquée en **coordonnées monde** (`TailJ5` + les `96` coins `TailJ6` inclus !). Pieds et mains restent en vide sombre pur.
- **Contour externe uniquement (`BrdZOff` style Mr. Game & Watch, zéro ligne interne)** :
  - **Au repos** : 3 shells fins réactifs à la lumière du stage (`Shader 7` 3-stage `LS=20`, base bordeaux/cramoisi `BrdGlow_DS` / `BrdAmber_DS` / `BrdCore_DS`, éclat blanc `1,65×` sous les projecteurs).
  - **En hover (`Fuwafuwa`)** : vide cosmique pur intact à l'intérieur + étoiles indépendantes `v33` scintillantes (`Swap1/2/3`, `1 Hz`, `120°`) + **4e shell additif `BrdHalo_DS` (`+0.520`, invisible `ARGB=0` au repos et hors hover)** créant un halo externe rose → blanc éclatant.
- **Portraits CSS & HUD assortis** (`MenSelchrFaceB270.brres` entrée `.276` uniquement + `InfFace1356.brres` `48×56`), avec **`19/20` autres portraits strictement identiques pixel-à-pixel** à l'original.
- **Isolation & Netplay** : aucun fichier PSA/hitbox/ASM modifié. Les `180` animations combat/aériennes/spéciales (`NAir`, `SpecialNShoot`, etc.) réinitialisent proprement `BrdHalo_DS` à `(0,0,0,0)` pour éviter tout voile blanc résiduel.

| Repos (FoD) | Hover (FoD) | Portraits CSS & HUD |
| :---: | :---: | :---: |
| ![Mewtwo repos v63](assets/previews/v63_ingame_idle.jpg) | ![Mewtwo hover v63](assets/previews/v63_ingame_hover.jpg) | ![Portraits v65](assets/previews/portraits_v65_preview.png) |

| Évolution du fond spatial (`v9` → `v62` → `v63`) |
| :---: |
| ![Comparatif cosmique v9 v62 v63](assets/previews/v9_v62_v63_cosmos_compare.png) |

---

## Deux packs disponibles (`dist/`)

### 1. `dist/Minimal/` *(recommandé pour partage simple / BrawlOnline)*
```text
dist/Minimal/project+/pf/fighter/mewtwo/FitMewtwo05.pac   (801 982 o, LZ11)
```
Contient tout le skin (vide cosmique FoD + nébuleuses, yeux blancs, oreilles/queue cramoisies translucides, contour externe cramoisi réactif à la lumière). **Ne touche aucun fichier partagé.**

### 2. `dist/Complete/` *(expérience complète Project+FR)*
```text
dist/Complete/project+/pf/
├── fighter/mewtwo/
│   ├── FitMewtwo05.pac            # Modele + textures + shaders TEV (v65, 801 982 o)
│   └── FitMewtwoMotionEtc.pac     # Scintillement v33 + bloom Hover + 180 resets CLR0 (v66, 3 579 872 o)
├── info/portrite/
│   └── InfFace1356.brres          # Portrait HUD en match (CI8 48x56, v65)
└── menu/common/char_bust_tex/
    └── MenSelchrFaceB270.brres    # CSP selection (.276 detache, 19/20 intacts, v65)
```

*(Les fichiers originaux du jeu — `FitMewtwo00..04.pac`, `FitMewtwo.pac`, sauvegardes, `sd.raw` — sont exclus du dépôt.)*

---

## Compatibilité BrawlOnline / Netplay

- **100 % cosmétique** : aucune modification de moveset, hitbox, frame data ou ASM → sans risque de désync.
- **Attention à `FitMewtwoMotionEtc.pac`** : fichier partagé entre les costumes de Mewtwo. Les pistes ajoutées ne ciblent que `Body_DS`, `Head_DS` et `Brd*_DS` (`LOST = 0` vérifié contre la sauvegarde d'origine), mais si ton build possède déjà des animations custom dans `FitMewtwoMotionEtc.pac`, utilise `dist/Minimal/` ou régénère via `scripts/build_motionetc_v66.ps1`.
- **Testé sur Project+FR / Dolphin** : `FitMewtwo05.pac` fait **`1 601 568 o`** décompressé (compressé **`801 982 o`** en `LZ11`), calibré sous `FitMewtwo44.pac` (`1 602 304 o`). Non testé sur Brawl vanilla / Wii réelle.

---

## Installation rapide (Project+FR / Dolphin)

1. **Ferme Dolphin** avant d'écrire sur `sd.raw`.
2. Sauvegarde tes fichiers originaux (`FitMewtwo05.pac`, et si pack complet `FitMewtwoMotionEtc.pac`, `MenSelchrFaceB270.brres`, `InfFace1356.brres`).
3. Avec **ImDisk** (et optionnellement **7-Zip** pour vérifier) :
   ```powershell
   # Pack complet
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Variant Complete

   # Ou slot 5 autonome uniquement
   .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Variant Minimal
   ```
4. Sélectionne **Mewtwo costume slot 5**.

---

## Architecture technique (Wii GX / NW4R)

### 1. Corps cosmique unlit sans couture d'os
- Renommage `Body` → **`Body_DS`** et `Head` → **`Head_DS`** (avec `*_ExtMtl` obligatoires pour éviter le blocage BrawlLib `Materials.Populate()`).
- Correction du Display List GX : les polygones de base encodent nativement `TM0..TM2 = PosMtx + 0x1E` (matrice 3×3 sans translation), ce qui crée des rayures zébrées aux joints d'os sous `EnvCamera`. Patch binaire direct : **`TM0 = TM1 = TM2 = PosMtx`** sur `polygon0..7` (`8 211` coins patchés).
- `LightSetIndex = -1`, `FogIndex = -1`, `LightChannel0` en `MatSrc = Vertex` (non éclairé) pour lire le vertex color brut (`0..1`).

### 2. Pipeline TEV `Shader 1` (`Stages 0..7`, `3` refs natives `TM0..TM2`)
| Ref / Texture | Format | Rôle | Mapping |
| :--- | :--- | :--- | :--- |
| `Ref0` / `Mewtwo_Body` | `RGBA8` `256×256` | `fod_nebula_v63_256.png` (nébuleuse + étoiles FoD) | `EnvCamera / Geometry / ABC1 / ST` (`0.28`) |
| `Ref1` / `Edge` | `CMPR` `128×128` | `tail_bulb_v54_128.png` (brume bordeaux/cramoisi) | `EnvCamera / Geometry / ABC1 / ST` (`0.32`) |
| `Ref2` / `Mewtwo_Head` | `RGB565` `128×128` | `star_twinkle_v33_128.png` (`R/G/B` indépendants) | `EnvCamera / Geometry / ABC1 / ST` (`0.28`) |

- **`Stage0`** : neutralisé (`0`).
- **`Stage1`** : `Mewtwo_Body` (vide cosmique FoD + nébuleuses).
- **`Stages 2..4`** : `+ Swap1/2/3(star_twinkle_v33) * Color1/Color0/Color2` (3 couches d'étoiles déphasées de `120°`, `1 Hz`, `pow 3.2` — saphir, or champagne, argent-violet — activées en hover et naturellement lors d'une Ball'Ombre chargée).
- **`Stage5`** : `lerp(OutputColor, TailBulb(Ref1), RasterAlpha)` (alpha `0..104/255` ≈ `41 %` max pour laisser transparaître le vide et les étoiles).
- **`Stage6`** : `clamp(OutputColor + RasterColor)` (lueur cramoisie verrouillée jusqu'au bout des oreilles et de la queue).
- **`Stage7`** : `clamp(OutputColor + KColor0)` (`0` au repos et en `v65` ; réservé pour teintes `CLR0`).

> **Piège des os mono-bind (`TailJ5` / `TailJ6`)** : dans `polygon3`, les sommets mono-os sont stockés dans le **repère local de l'os** (`TailJ6`, `96` coins du bout arrondi de la queue : `rawZ ∈ [-1.00, 0.73]` alors que `worldZ ∈ [-20.75, -19.57]`). Le dégradé est calculé en **coordonnées monde de bind-pose** (`bone._frameMatrix * v` pour os seuls, position directe pour `Influence`).

### 3. Contour externe uniquement (`BrdZOff` style Mr. Game & Watch)
- 4 shells gonflés le long des normales lissées (`+0.520 / +0.280 / +0.135 / +0.068`, `prio = 1..4`, `DepthTest = True`, `DepthUpdate = False`), dessinés **avant** le corps (`prio = 8`) : toute partie superposée masque automatiquement les lignes internes.
- `BrdGlow_DS` / `BrdAmber_DS` / `BrdCore_DS` utilisent **`Shader 7` (3 étages)** : `Output = clamp(Color0 + RasterColor * (Color1 + Color2))` (`LS=20`, `Color1=255`, `Color2=165` → éclat blanc `1,65×` sous la lumière du stage).
- `BrdHalo_DS` (`+0.520`, additif) est **non éclairé (`LS=-1`)** et à **`ARGB=(0,0,0,0)`** hors hover (masque `CLR0` `ARGB=0` animant les 4 canaux) pour empêcher tout voile blanc sous les overlays de `Shadow Ball` ou de `NAir`.

### 4. Isolation stricte des portraits `CI8`
Dans `MenSelchrFaceB270.brres`, les cartes `.271..276` partagent le même buffer pixels (`len=64` sur les cartes sœurs). Les 6 cartes ont été détachées en blocs `TEX0` contigus indépendants (`dataOff=0x40`, palette dédiée), permettant de modifier uniquement `.276` (`19/20` portraits vérifiés identiques par SHA-256 PNG décodé).

---

## Scripts inclus (`scripts/`)

| Script | Rôle |
| :--- | :--- |
| `make_fod_nebula.py` | Génère `assets/textures/fod_nebula_v63_256.png` à partir de la nébuleuse `v9` + étoiles multicolores FoD. |
| `make_tail_bulb.py` | Génère `assets/textures/tail_bulb_v54_128.png` (brume bordeaux/cramoisi sans couture). |
| `build_motionetc_v66.ps1` | Construit `FitMewtwoMotionEtc.pac` (`v66`, scintillement `v33`, bloom hover `BrdHalo_DS`, `180` resets `CLR0`, vérification `LOST=0`). |
| `install_to_sdraw.ps1` | Flash sécurisé dans `sd.raw` (`WriteThrough` + `Flush` + `imdisk -D` + `7z l`). |

*(Voir [docs/ITERATIONS.md](docs/ITERATIONS.md) pour le détail complet des itérations `v1 → v66` et des pièges BrawlLib / Wii GX.)*
