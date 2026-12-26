# Mewtwo Cosmic Chowder

Trois skins cosmiques **co-installables** pour **Project+FR** et **Brawl Online** — zéro modification de `FitMewtwo.pac`, matériaux isolés (`*_EH`, `*_DS`, `*_DP`) et portraits CSS dédiés.

![Aperçu des 3 skins Event Horizon, Pink Stardust et Deep Space](assets/previews/trio_showcase.png)

---

## Téléchargements directs

| Skin | Slot | Complete / Full *(modèle + animations + portraits)* | Minimal *(modèle seul + 3 PNG — Brawl Online)* |
| :--- | :---: | :---: | :---: |
| **Event Horizon** *(ambre-or)* | `04` (`.275`) | [EventHorizon-Complete-v36.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/EventHorizon-Complete-v36.zip) (`2,45 Mio`) | [EventHorizon-Minimal-v40.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/EventHorizon-Minimal-v40.zip) (`714 Ko`) |
| **Pink Stardust** *(rose, `v104-A`)* | `05` (`.276`) | [PinkStardust-Complete-v104.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/PinkStardust-Complete-v104.zip) (`2,45 Mio`) | [PinkStardust-Minimal-v107.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/PinkStardust-Minimal-v107.zip) (`631 Ko`) |
| **Deep Space** *(contour noir)* | `06` (`.277`) | [DeepSpace-Complete-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/DeepSpace-Complete-v1.zip) (`2,44 Mio`) | [DeepSpace-Minimal-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/DeepSpace-Minimal-v1.zip) (`710 Ko`) |
| **Pack Trio** *(les 3 ensemble)* | `04 + 05 + 06` | [All3-EH04-v36-PS05-v104-DP06-v1.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/All3-EH04-v36-PS05-v104-DP06-v1.zip) (`3,66 Mio`) | — |
| **Patch CSP Trio** *(`.275/.276/.277` seuls)* | `04 + 05 + 06` | [CSP-Patch-EH04-PS05-DP06.zip](https://github.com/ipunchips-lab/MewtwoChowder/raw/main/dist/downloads/CSP-Patch-EH04-PS05-DP06.zip) (`89 Ko`) | — |

> **Quel pack choisir ?**
> - **Brawl Online (importateur auto)** : prends **`Minimal`** (les 3 PNG `csp.png` / `bp.png` / `stc.png` sont inclus et `ZIP_STORED` passe Defender sans alerte).
> - **Project+FR / Dolphin / `sd.raw`** : prends **`All3`** pour installer les 3 skins d'un coup avec le `FitMewtwoMotionEtc.pac` fusionné (`3 663 072 o`, stable, `0` freeze).

---

## Les 3 skins en un coup d'œil

| **Event Horizon** (`04`, `*_EH`) | **Pink Stardust** (`05`, `*_DS`) | **Deep Space** (`06`, `*_DP`) |
| :---: | :---: | :---: |
| ![Event Horizon portraits](assets/previews/event-horizon/portraits_event_horizon_preview.png) | ![Pink Stardust portraits](assets/previews/pink-stardust/portraits_v83_preview.png) | ![Deep Space portraits](assets/previews/deep-space/deepspace_portraits_preview.png) |
| Contour **ambre-or Gargantua** (`#FF862A` → `#FFE098` en Minimal `v40`), nébuleuse riche sans croix, étoiles hover `v33`. | Nébuleuse épurée **`v104-A`** (`46` étoiles, vide noir profond), oreilles & bulbe vin-crimson translucides, iris cobalt, **animations dynamiques** en Full. | Dérivé d'Event Horizon à **contour noir obsidienne `#000000`** net (`2` coques, `BrdGlow_DP` retiré), portraits noirs assortis. |

---

## Minimal vs Full *(Pink Stardust)*

L'importateur auto de **Brawl Online** ignore `FitMewtwoMotionEtc.pac`. La version **Minimal** est donc autonome (pas besoin de `MotionEtc`).

| Critère | **Minimal** (`v107`) | **Full / Complete** (`v104-A`) |
| :--- | :---: | :---: |
| **Usage recommandé** | **Brawl Online** (importateur auto) | **Project+FR / Dolphin / `sd.raw`** |
| **Fichiers** | `FitMewtwo05.pac` + 3 PNG (`csp`/`bp`/`stc`) | `FitMewtwo05.pac` + `FitMewtwoMotionEtc.pac` + CSP/HUD |
| **Taille `.pac` (LZ11 / brut)** | `605 171 o` / `1 292 704 o` | `723 339 o` / `1 572 256 o` |
| **Nébuleuse & étoiles** | `v106` sans croix (`0` point rouge/vert) | **`v104-A`** épurée (`46` étoiles, `4` glints fins) |
| **Oreilles & bulbe translucides** | ✅ UV0 pur (zéro ligne sur le front) | ✅ UV0 pur (zéro ligne sur Emissary / BO) |
| **Yeux cobalt** | Allumés en permanence (halo discret) | Dynamiques (éteints au repos / `AppealHi`) |
| **Coques d'énergie (mains, pied, queue, oreilles, doigts)** | ❌ | ✅ `6` coques additives |
| **Assombrissement & animations par coup** | ❌ (ColAnim P+ uniquement) | ✅ `58+` animations (`Hover`, smashs, Neutral/Side/Down B, throws, taunts, miss-tech) |

---

## Installation rapide

### Brawl Online — versions **Full** *(via `sd.raw`, avec animations dynamiques)*

L'importateur auto de Brawl Online ignore `MotionEtc`. Pour activer les **animations dynamiques complètes**, ferme **Brawl Online / WiiCompiled** puis lance [scripts/install_brawl_online_sd.ps1](scripts/install_brawl_online_sd.ps1) *(ImDisk requis ; sauvegarde auto dans `%APPDATA%\Brawl Online\netplay\User\Wii\backup_mewtwochowder\` + patch sûr des portraits natifs BO & icônes stock si Python/Pillow/numpy sont installés)* :

```powershell
# Les 3 skins Full (EH slot 04, PS slot 05, DP remplace temporairement slot 03)
.\scripts\install_brawl_online_sd.ps1 -Mode All3

# Event Horizon (04) + Pink Stardust (05) uniquement (slot 03 intact)
.\scripts\install_brawl_online_sd.ps1 -Mode EH_PS

# Tout restaurer d'origine
.\scripts\install_brawl_online_sd.ps1 -Mode Restore
```

### Project+FR / Dolphin (`sd.raw`)

1. **Ferme Dolphin** et sauvegarde tes originaux (`FitMewtwo04..06.pac`, `FitMewtwoMotionEtc.pac`, `MenSelchrFaceB270.brres`, `InfFace1355..1357.brres`).
2. Lance [scripts/install_to_sdraw.ps1](scripts/install_to_sdraw.ps1) (avec **ImDisk** installé) :

```powershell
# Les 3 skins ensemble (recommandé)
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin All3

# Ou individuellement (-Variant Complete ou Minimal)
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin EventHorizon -Variant Complete
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin PinkStardust -Variant Complete
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin DeepSpace -Variant Complete

# Patch portraits CSS trio seul (.275 + .276 + .277)
.\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw" -Skin CSPPatchAll3
```

---

## Détails & documentation technique

<details>
<summary><b>Galerie Pink Stardust</b> (avant/après nébuleuse <code>v104-A</code>, en jeu, iris cobalt, étoiles <code>v79</code>)</summary>

| Nébuleuse `v101` vs **`v104-A`** | En jeu — repos (FoD) | En jeu — hover (FoD) |
| :---: | :---: | :---: |
| ![Comparatif nébuleuse v101 vs v104-A](assets/previews/pink-stardust/nebula_v101_vs_v104_A.png) | ![Mewtwo repos](assets/previews/pink-stardust/v63_ingame_idle.jpg) | ![Mewtwo hover](assets/previews/pink-stardust/v63_ingame_hover.jpg) |

| Étoiles scintillantes (`v33` vs `v79`) | Iris cobalt (*Mewtwo Strikes Back*) | Historique cosmique (`v9` → `v62` → `v63`) |
| :---: | :---: | :---: |
| ![Étoiles v33 vs v79](assets/previews/pink-stardust/twinkle_v33_vs_v79.png) | ![Iris cobalt v81](assets/previews/pink-stardust/eye_flare_v81_preview.png) | ![Comparatif cosmique](assets/previews/pink-stardust/v9_v62_v63_cosmos_compare.png) |

</details>

<details>
<summary><b>Chorégraphie des animations</b> (<code>FitMewtwoMotionEtc.pac</code> fusionné — <code>3 663 072 o</code>, <code>LOST = 0</code>)</summary>

| Skin | Catégorie | Animations | Effets |
| :--- | :--- | :--- | :--- |
| **Event Horizon** (`*_EH`) | Hover | `Fuwafuwa` (`61f`), `FuwafuwaEnd` (`14f`) | Étoiles scintillantes `v33` + `190` resets propres à `0` |
| **Deep Space** (`*_DP`) | Hover | `Fuwafuwa` (`61f`), `FuwafuwaEnd` (`14f`) | Étoiles scintillantes dupliquées + `190` resets propres à `0` |
| **Pink Stardust** (`*_DS`) | Hover | `Fuwafuwa` (`61f`), `FuwafuwaEnd` (`14f`) | Étoiles `v79` + boost `K3` vin-crimson + yeux cobalt |
| **Pink Stardust** (`*_DS`) | Smashs & Up B | `AttackS4/Lw4/Hi4*`, `Special(Air)Hi*` | Boost corps `K3` + yeux cobalt |
| **Pink Stardust** (`*_DS`) | Entrée & Victoires | `EntryR`, `Win1/2/3`, `Win1/2/3Wait` | Boost + étoiles (lueur sereine `0,55×` sur `Win*Wait`) |
| **Pink Stardust** (`*_DS`) | Taunts | `AppealHi`, `AppealLw` | Up Taunt : respiration sombre `K2` (yeux fermés) · Down Taunt : étoiles agitées + boost `K3` |
| **Pink Stardust** (`*_DS`) | Neutral B | `Special(Air)N*` | `Start` clair + étoiles · `Hold`/`Max` assombrissement abyssal `K2` + bouts de doigts (`FingFlare_DS`) |
| **Pink Stardust** (`*_DS`) | Side B & Down B | `Special(Air)S*`, `Special(Air)Lw` | Side B : `RHandFlare_DS` + yeux · Down B : `EarsFlare_DS` adouci + yeux |
| **Pink Stardust** (`*_DS`) | Aerials, Tilts, Jab, Dash | `AttackAir*`, `AttackS3/Lw3/Hi3`, `Attack11/100*`, `AttackDash` | Coque ciblée selon le membre (`LHand`, `RHand`, `RFoot`, `Tail`, `Ears`) |
| **Pink Stardust** (`*_DS`) | Grab & Throws | `CatchAttack`, `ThrowF/B/Hi/Lw` | Pummel (yeux + main), F/Bthrow (yeux + oreilles + main), Uthrow (oreilles + boost), Dthrow (queue à l'impact) |
| **Pink Stardust** (`*_DS`) | Miss-tech au sol | `DownBound/Wait/Damage*` | Respiration sombre `K2` — oreilles & bulbe restent lumineux |

*(Note de stabilité : tous les packs Complete et All3 embarquent la version stable `FitMewtwoMotionEtc.pac` à `3 663 072 o`, validée sans crash ni freeze sur 12 spawns `Color[5]` d'affilée sous Emissary/Brawl Online. La synchronisation séparée `Tail_DS` dans `MotionEtc` est en cours de test allégé.)*

</details>

<details>
<summary><b>Architecture Wii GX / NW4R, correctifs & structure du dépôt</b></summary>

### Correctifs majeurs intégrés
- **En-têtes NW4R `TEX0`/`PLT0` (`0x0C` vs `0x08`)** : `version` (`0x08 = 1`) préservé et `bresOffset` écrit à `0x0C` dans tous les `MenSelchrFaceB270.brres` (`40/40` entrées valides, `19/20` CSP intacts en solo, `17/20` en trio).
- **Ligne pointillée sur le front (Brawl Online / Emissary)** : `Stage 6` passé en UV0 pur (`0x088FF0`, zéro `RASA`/`RASC`) sur **Minimal `v107`** et **Full `v103`/`v104-A`**.
- **Stabilité `MotionEtc`** : taille maintenue à `3 663 072 o` (les builds à `3 686 624 o` déclenchaient des écritures NULL `0xD4` puis un freeze au 2e match sous Emissary).

### Pipelines shaders
- **Full `v104-A` (`Shader 1`, `10` stages)** : `Stage1` nébuleuse `fod_nebula_v104_A_256.png` (`RGB565`) → `Stages 2–4` étoiles `v79` (`Color1/0/2`) → `Stage5` assombrissement `KColor2` (`0xCF0E0`) → `Stages 6–7` glow UV0 pur (`0x088FF0`/`0x08FFF0`) → `Stages 8–9` boost `(1 + KColor3)²` (`0x8F0E0`).
- **Minimal `v107` (`Shader 9`, `4` stages)** : nébuleuse sans croix → `Stage2` boost `KColor0` doux → `Stage3` glow UV0 pur (`ears_glow_uv_v106` / `tail_glow_uv_v106` / `black_8.png`).

### Organisation du dépôt
```text
assets/
├── previews/
│   ├── trio_showcase.png       (bannière des 3 skins)
│   ├── event-horizon/          (portraits Event Horizon)
│   ├── pink-stardust/          (portraits, comparatif v101/v104-A, captures en jeu)
│   ├── deep-space/             (portraits Deep Space)
│   └── archive/                (anciennes itérations & démo HTML)
└── textures/                   (nébuleuses, étoiles, glow UV0, iris, PNG portraits)
dist/
├── EventHorizon/               (Complete + Minimal)
├── PinkStardust/               (Complete v104-A + Minimal v107)
├── DeepSpace/                  (Complete + Minimal)
├── All3/                       (pack tout-en-un slots 04 + 05 + 06)
├── CSP-Patch-All3/             (MenSelchrFaceB270.brres .275/.276/.277 seul)
└── downloads/                  (8 archives ZIP prêtes à télécharger)
docs/ITERATIONS.md              (journal complet v1 → v100+)
scripts/                        (générateurs Python, builds BrawlLib, install_to_sdraw.ps1)
```

*(Les fichiers originaux du jeu — `FitMewtwo00..03.pac`, `FitMewtwo.pac`, sauvegardes, `sd.raw` — sont exclus du dépôt.)*

</details>
