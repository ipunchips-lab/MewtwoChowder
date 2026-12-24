# Mewtwo Chowder / Dark Star — Project+FR (Wii / Dolphin)

Skin custom pour **Mewtwo (slot 5 uniquement — `FitMewtwo05.pac`)** reproduisant un effet **« fenêtre vers le vide cosmique »** (style *Chowder* / *Dark Star* / *Path of Exile Shaper*) sur le pipeline graphique fixe **Nintendo Wii GX / NW4R**, avec :

- **Vide cosmique abyssal + étoiles nettes (`RGBA8`)**, sans lumière, sans ombre et sans brouillard du stage (*100 % unlit*).
- **Zéro contour interne au repos** : les membres qui se superposent (bras/torse, doigts/ventre, cuisse/queue) fusionnent en une seule découpe plate.
- **Aura plasma rose néon montante** uniquement pendant le **Hover (`Fuwafuwa`)**, avec crêtes blanc-rosé animées en boucle continue de bas en haut.
- **Transitions sans saut + boucle Hover invisible (`v10`)** : aucun reset brutal entre `Wait`, `Squat`, `Run`, `Jump`, `Attack` et `Hover`, et boucle plasma `SRT0` linéaire exacte (`-(N-1)/N`) sur `Fuwafuwa`.
- **Portraits assortis** : écran de sélection ([MenSelchrFaceB270.brres](dist/project+/pf/menu/common/char_bust_tex/MenSelchrFaceB270.brres), `MenSelchrFaceB.276` avec yeux blancs) et HUD en match ([InfFace1356.brres](dist/project+/pf/info/portrite/InfFace1356.brres)).
- **Isolation complète** : `FitMewtwo00.pac`..`04.pac` et `FitMewtwo.pac` (PSA/effets partagés) restent **100 % intacts**.

> Démo interactive du principe *Screen-Space UV / effet Chowder* : ouvre [assets/previews/chowder_effect_demo.html](assets/previews/chowder_effect_demo.html) dans un navigateur.

| Vide cosmique + étoiles (`v8`) | Vague plasma du Hover (`v7/v8`) |
| :---: | :---: |
| ![Apercu vide cosmique v8](assets/previews/dark_star_void_v8_preview.png) | ![Apercu vague plasma Hover](assets/previews/aura_wave_v7_preview.png) |

---

## Contenu du dépôt

```text
dist/project+/pf/                 # Fichiers prets a copier dans la carte SD / sd.raw (slot 5)
├── fighter/mewtwo/
│   ├── FitMewtwo05.pac           # Modele + textures + shader TEV modifie (v9, ABC1/ST)
│   └── FitMewtwoMotionEtc.pac    # SRT0 (Hover invisible) + CLR0 (aura rose) isoles (v10)
├── info/portrite/
│   └── InfFace1356.brres         # Portrait HUD en match (slot 5)
└── menu/common/char_bust_tex/
    └── MenSelchrFaceB270.brres   # CSP de selection de personnage (276 = slot 5)

assets/
├── textures/                     # Textures PNG finales (void, rim, wave, CSP, HUD)
└── previews/                     # Planches d'apercu (v4, v5, v8, wave) + demo HTML

scripts/
├── make_void_v8.py               # Generateur procedural sans couture (vide + etoiles)
├── make_aura_wave_v7.py          # Generateur procedural de la vague plasma rose
├── build_darkstar_v10.ps1        # Patch complet BrawlLib.dll (32 bits) -> .pac (v9/v10)
└── install_to_sdraw.ps1          # Installation sure dans sd.raw (ImDisk + WriteThrough + 7z)

docs/
└── ITERATIONS.md                 # Historique technique v1 -> v8, bugs et solutions
```

*(Les fichiers originaux non modifiés du jeu — `FitMewtwo00.pac`, `FitMewtwo.pac`, `backup_05/`, `sd.raw` — sont volontairement exclus du dépôt.)*

---

## Installation rapide (Project+FR / Dolphin)

1. **Ferme Dolphin** (ne jamais écrire dans `sd.raw` pendant qu’il tourne).
2. Copie le contenu de **`dist/project+/`** dans le dossier `project+/` de ta carte SD ou de ton `sd.raw` (en écrasant uniquement ces 4 fichiers).
   - Sous Windows avec **ImDisk** et **7-Zip** :
     ```powershell
     .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw"
     ```
3. Lance le jeu et sélectionne **Mewtwo costume slot 5** (`FitMewtwo05`).
   - *Pense à faire une sauvegarde de tes fichiers `FitMewtwo05.pac`, `FitMewtwoMotionEtc.pac`, `InfFace1356.brres` et `MenSelchrFaceB270.brres` originaux avant de remplacer.*

---

## Comment ça fonctionne techniquement (Wii GX / NW4R)

Sur un moteur moderne (Unity, Unreal, League of Legends), un effet Chowder lit directement la position du pixel à l’écran (`SV_Position` / `gl_FragCoord`). Sur **Wii (GX)**, il n’y a pas de pixel shader programmable : tout passe par des **matrices de génération de coordonnées (`TexGen`)** et des **étages de mélange fixes (`TEV Stages`)**.

### 1. Isolation du slot 5 (sans casser le Hover ni la Metal Box)
Dans `FitMewtwoMotionEtc.pac`, l’animation `Fuwafuwa` (`PAT0`) cible les matériaux nommés `Body` et `Head`. Au départ, le Hover réaffichait la texture grise originale de la tête !
- Renommer `Body` → **`Body_DS`** et `Head` → **`Head_DS`** dans `FitMewtwo05.pac` coupe ce remplacement.
- **Piège critique BrawlLib** : il faut **impérativement** renommer aussi `Body_ExtMtl` → **`Body_DS_ExtMtl`** et `Head_ExtMtl` → **`Head_DS_ExtMtl`**, sinon `BrawlLib` se bloque au rechargement (`AutoMetalMaterials`).
- Toutes les pistes `SRT0` et `CLR0` ajoutées dans `FitMewtwoMotionEtc.pac` ciblent uniquement `Body_DS` et `Head_DS` : les costumes `00..04` ne sont jamais affectés.

### 2. Rendu 100 % « unlit » (vraie fenêtre vers l’espace)
Pour supprimer toute sensation de volume 3D / plastique éclairé par les projecteurs du stage :
- `LightSetIndex = -1`, `FogIndex = -1`
- `C1ColorEnabled = false`, `C1AlphaEnabled = false`, `DiffuseFunction = Disabled`
- `RasterColor = Zero` sur les stages TEV actifs (`Alpha` pur issu de `TextureAlpha`).

### 3. Pipeline TEV `Shader 1` (3 textures natives `TM0..TM2` uniquement)
On réutilise uniquement les **3 slots `TexMtx` natifs** de `polygon0..5` (pas de `TM3`, pas de registre temporaire `Color0` — voir [docs/ITERATIONS.md](docs/ITERATIONS.md) pour le bug de la v7 tout noir !) :

| Slot / Texture | Format | Rôle | Mapping |
| :--- | :--- | :--- | :--- |
| `Ref0` / `Mewtwo_Body` | `RGBA8` `256×256` | Vide noir + brume indigo douce + étoiles nettes | `EnvCamera / Geometry / ST / ABC1` (`Scale 0,28`) |
| `Ref1` / `Edge` | `CMPR` `128×128` | Masque de silhouette Fresnel (fin) | `EnvCamera / Normals / STQ / ABC1` (natif) |
| `Ref2` / `Mewtwo_Head` | `RGB565` `128×128` | Vague plasma magenta → blanc-rosé (Hover) | `EnvCamera / Geometry / ST / ABC1` (`Scale 0,38`) |

L’astuce consiste à calculer **d’abord** l’aura de Hover, **puis** à additionner l’espace par-dessus :
1. **`Stage0` (`TexMap1` = `Edge`)** : `OutputColor = Edge × Color1`
   *(au repos `Color1 = (0, 0, 0)` → `0` : zéro contour interne entre membres !)*
2. **`Stage1` (`TexMap2` = `AuraWave`)** : `OutputColor = OutputColor × Wave`
   *(au repos `0 × Wave = 0` ; en Hover → plasma rose/blanc sur le contour uniquement !)*
3. **`Stage2` (`TexMap0` = `Space+Stars`)** : `OutputColor = clamp(OutputColor + Space)`
4. **`Stage3`** : désactivé (`TexMap7`, passe-plat). `Stage4` est laissé intact pour les flashs de dégâts.

> **Pourquoi `ABC1 / ST` (et pas `AB11`) ?** Sur un personnage de profil dans Smash, `Z` est l’axe **horizontal** du crâne (du nez à l’arrière de la tête). En `AB11`, `Z` est jeté et les étoiles s’étirent en traits laser horizontaux sur la tête ! `ABC1 / ST` garde `(X, Y, Z)` pour projeter des étoiles rondes identiques sur la tête, le corps, les membres et la queue (tout en évitant la division perspective `Q`), et la texture `dark_star_void_v8_256.png` isotrope supprime les anciennes rayures directionnelles sur la queue.

### 4. Animations `SRT0` (0-pop + boucle Hover invisible) et `CLR0` (aura Hover)
- **`SRT0` (`102` entrées — `v10`)** :
  - **Pourquoi ne plus scroller `Texture0` par animation ?** Dans Brawl, chaque changement d’animation (`Wait1 → Wait2`, `Wait1 → Squat`, `SquatWait → Wait1`) réinitialise le `SRT0` à la frame `0`, ce qui provoquait des sauts brutaux. En laissant `Texture0` ancré à `(0, 0)`, les transitions deviennent **100 % invisibles** tout en gardant le glissement *Chowder* naturel dès que Mewtwo bouge, respire, s’accroupit ou saute.
  - **Sur `Fuwafuwa` (Hover, `61` frames en boucle)** : `Texture2` (`AuraWave`) va exactement de `0` à **`-60/61` (`-0,9836`)** avec tangente linéaire constante **`-1/61` (`-0,0164`)** → zéro frame dupliquée, boucle mathématiquement invisible.
- **`CLR0` (`37` entrées)** :
  - `ColorMask = A:255, R:0, G:0, B:0` (même masque que le `CLR0` officiel `Dark` : préserve l’Alpha et anime uniquement RGB).
  - `Fuwafuwa` pulse `Color1` de façon périodique sur `61` frames entre `(255, 205, 232)` et `(255, 255, 255)`.
  - `FuwafuwaEnd` redescend doucement (fade ease-out) vers `(0, 0, 0)` + **34 animations de reset** garantissent le retour immédiat à un contour nul dès la fin du Hover.

---

## Reproduire le build depuis tes propres fichiers originaux

Prérequis : Windows, **Python 3** (`numpy`, `pillow`), **BrawlCrate** (`BrawlLib.dll` 32 bits, ex. v0.42h1), et tes copies originales `FitMewtwo05.pac` + `FitMewtwoMotionEtc.pac` dans un dossier `backup_05/`.

```powershell
# 1. (Optionnel) Regenerer les textures procedurales
python .\scripts\make_void_v8.py
python .\scripts\make_aura_wave_v7.py

# 2. Compiler les .pac (imperativement en PowerShell 32 bits / SysWOW64)
C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass `
  -File .\scripts\build_darkstar_v10.ps1 `
  -BackupDir "C:\chemin\vers\backup_05" `
  -OutDir ".\out"
```

---

## Limites connues du moteur Wii GX

- Sans code Gecko / shader custom moderne, **`EnvCamera + Geometry`** ne remplace pas totalement un vrai `gl_FragCoord` pixel-par-pixel : il peut subsister une légère dérive entre deux parties de la silhouette selon la pose et l’angle caméra.
- La texture de fond est volontairement sobre et isotrope (peu de bandes directionnelles) pour éviter l’effet « verre courbé » autour de la queue et des chevilles.
- Les particules (étoiles / rubans) ne sont pas ajoutées afin de ne pas toucher à `FitMewtwo.pac` (partagé avec tous les autres costumes).

## Références
- [Screen space Cosmic shader breakdown (Garrexus — Real Time VFX)](https://realtimevfx.com/t/screen-space-cosmic-shader-breakdown-unity-ase-shaders-textures-included/9753)
- [BrawlCrate](https://github.com/soopercool101/BrawlCrate)
