# Journal technique des itérations (`v1` → `v100` / `v119` / `v83`)

Résumé des étapes clés testées dans Dolphin / Project+FR, bugs rencontrés et solutions retenues.

| Version | Changement principal | Résultat / leçon apprise |
| :--- | :--- | :--- |
| **v1–v10** | Prototype *Chowder*, isolation `Body_DS`/`Head_DS` (+ `*_ExtMtl`), `ABC1/ST` unifié, `SRT0` boucle invisible (`-(N-1)/N`). | Élimine le bug `PAT0` en hover et le crash `v7` (4e `Ref`/`TM3` interdit). |
| **v25–v30** | Patch Display List `TM0/TM1/TM2 = PosMtx` + contour externe `BrdZOff` style Mr. Game & Watch (`prio=2..4`, `DT=1 DU=0`). | Fin des rayures d'os et zéro ligne interne ; 3 shells fins *Event Horizon*. |
| **v32–v33** | Scintillement indépendant d'étoiles (`Swap1/2/3`, `star_twinkle_v33_128.png`, `1 Hz`, `pow 3.2`, `120°`). | Rendu net ; remplacé plus tard par `v79` plus léger. |
| **v35 / v65 / v83** | Portraits CSS (`.276` détaché des buffers partagés `.271..276`) & HUD `48×56` `CI8`. | `19/20` autres CSP identiques pixel-à-pixel (SHA-256 PNG décodé). `v83` reflète `v63` + `v79` + `v54` + yeux cobalt `v81`. |
| **v40–v41** | `Shader 7` 3-stage réactif à la lumière (`LS=20`, `Color1=255`, `Color2=165`). | Contraste d'ombre profond + éclat blanc `1,65×` sous la lumière du stage. |
| **v42–v47** | Essais `SRT0` warp/stretch (`v45` `3 617 760 o` OK ; `v46` `3 950 432 o` → crash *beep-of-death*). | Limite mémoire `FitMewtwoMotionEtc.pac` comprise entre `3,62 Mo` et `3,95 Mo`. |
| **v48–v57** | Bulbe et oreilles via `Ref1` (`Edge`, `tail_bulb_v54_128.png`, `alpha ≤ 104/255`) + `VertexColor` en coordonnées monde. | **`TailJ5`/`TailJ6` mono-os stockés en repère local** → calcul en coordonnées monde bind-pose (`338` coins queue, `96/96 TailJ6 = 100`, `343` coins oreilles, `0` pieds/mains). |
| **v58–v66** | Nébuleuse FoD (`fod_nebula_v63_256.png`), essai `BrdHalo_DS` (`v64–v66`), `180` resets `CLR0`. | Abandon des contours de hover (`v67–v72`) et du changement de trails (`FitMewtwo.pac` laissé intact). |
| **v73–v76** | Intensification des couleurs pendant le hover (`×(1+K)²`). | `KColor0` entre en collision avec le `ColAnim` P+ (Ball'Ombre / Invincibilité) → bascule vers **`KColor3`** (`v75`), 100 % propre. |
| **v77–v79** | Retrait `BrdHalo_DS`, ajout **`EyeFlare_DS`** (`Shader 8`, `eyeF_polygon8/9`), étoiles allégées **`star_twinkle_v79_128.png`** (`−63 %` de pixels). | `MDL0ObjectNode.DrawCalls` retourne une `List` temporaire → utiliser le champ privé `_drawCalls` (`BindingList`). |
| **v80–v87** | Yeux iris cobalt (*Mewtwo Strikes Back*, `eye_flare_v81_128.png`), sync `EntryR` (`f24–f33`), `Win1/2/3(+Wait)`, `Attack*4` (galaxie up smash `f9–f39`). | `KEEP-CLR0: AttackAir*` (`v78`) ignoré par Brawl (reset au défaut matériau sans `CLR0`). |
| **v88–v93** | Vide abyssal **`KColor2`** (`AppealHi`), optimisation textures (`Mewtwo_Body` `RGBA8 → RGB565` `−131 Ko`, `Edge2` `128 → 64`), retrait **`KColor1`** (`v93`). | P+ `ColAnim` écrit aussi **`KColor1`** (blanchissait oreilles/bulbe sur Neutral B) ; `CLR0` exige l'ordre **croissant strict d'`EntryTarget`**. `MewtwoEyeBlue` conservé pour `PAT0`. |
| **v94–v97** (modèle) | Coques additives **`Shader 9`** (`clamp(RasColor × KColor3)`, `One/One`, `ZMode=0x7`) : `LHand`, `RFoot`, `Tail`, `RHand`, `Ears` unifiées vin-crimson / rubis. | Sommets mono-bind des doigts/orteils/bulbe en repère local → gonflage (`inflate=+0.068`) calculé à partir de `all_world_corners.txt`. |
| **v98** (modèle) | Correction du dégradé cassé sur les 5 coques : courbe exponentielle continue `R=245·t^1.75, G=52·t^2.35, B=126·t^1.80`. | **Piège BrawlLib intercepté** : `MDL0ColorNode` déduplique les RGBA identiques (`101 → 97` entrées, pointes `ci=97..100` lues à `0`) → alpha unique inutilisé `156..255`. |
| **v99** (modèle) | Déplacement de **`KColor2`** de `Stage9` à **`Stage5`** (avant `TailBulb` `Stage6` et pointe `Stage7`). | Oreilles et bulbe restent lumineux pendant tout assombrissement (`AppealHi`, Neutral B `Hold`/`Max`, miss-tech au sol). |
| **v100** (modèle) | Ajout **`FingFlare_DS`** (`fingF_polygon2`, **bouts de doigts seuls `|wx| ≥ 6.60`**, `690` corners, `1` coque fusionnée pour les 6 doigts). | **`FitMewtwo05_v100_final.pac` = `745 766 o` `LZ11` (`1 555 104 o` brut)**. |
| **v94–v119** (`MotionEtc`) | Neutral B étoiles `v79` + `Hold`/`Max` sombres + `FingFlare_DS` ; Fair long ; Dair/Bair/Uair/Ftilt/Dtilt/Utilt ; Jab/Rapid Jab/Dash ; Side B/Down B sans boost corps ; Throws (`F/B/Hi/Lw`) ; Pummel yeux cobalt ; oreilles calmées (`172,128,150`) ; respiration `K2` identique sur `DownWaitU/D` et `AppealHi` ; Nair (`Ears`+`Eye`). | **`FitMewtwoMotionEtc_v119.pac` = `3 620 320 o`, `LOST = 0`** (`v119` a économisé `768 o` vs `v118` grâce à la coque unique `FingFlare_DS`). |

## Pièges BrawlLib / Wii GX retenus

1. **Ne jamais rouvrir un `.pac` modifié de `>14` matériaux dans BrawlLib** (`Materials.Populate()` se fige) : export unique non compressé, patch binaire Python, vérification Python GX BP, puis `LZ77::Compact` (`0x11`).
2. **Collisions `ColAnim` Project+** : `Color0/1/2`, `KColor0` et `KColor1` sont écrits par le moteur (`Shadow Ball`, `Invincibility`, `NAir`). Utiliser exclusivement **`KColor2`** et **`KColor3`**.
3. **Ordre `CLR0` `EntryTarget`** : insérer les entrées dans l'ordre **strictement croissant** (`4, 5, 6, 9, 10`) pour éviter le décalage silencieux des pointeurs.
4. **Déduplication `MDL0ColorNode`** : des entrées RGBA identiques sont fusionnées à l'export. Sur un material `Blend One/One` qui ignore `srcAlpha`, attribuer un alpha unique (`156..255`) préserve exactement `numEntries = 101`.
5. **Sommets mono-bind en repère local** (`TailJ5/6`, doigts `1st/2nd/3rdNb`, orteils) : toujours calculer les masques *et* les distances de gonflage en coordonnées monde de bind-pose.
6. **`_drawCalls` vs `DrawCalls`** : `MDL0ObjectNode.DrawCalls` retourne une copie temporaire ; muter le champ privé `_drawCalls` (`BindingList`) via réflexion.
7. **`CullMode` inversé dans BrawlLib** : les faces avant (`Body_DS`) sont en **`Cull_Inside` (`2`)**.
8. **Ne jamais modifier `sd.raw` pendant que Dolphin tourne** : `WriteThrough` + `Flush($true)` + `imdisk -D` + vérification `7z l`.
