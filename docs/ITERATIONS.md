# Journal technique des itérations (`v1` → `v66`)

Résumé des étapes clés testées dans Dolphin / Project+FR, bugs rencontrés et solutions retenues.

| Version | Changement principal | Résultat / leçon apprise |
| :--- | :--- | :--- |
| **v1–v10** | Prototype *Chowder*, isolation `Body_DS`/`Head_DS` (+ `*_ExtMtl`), `ABC1/ST` unifié, `SRT0` boucle invisible (`-(N-1)/N`). | Élimine le bug `PAT0` en hover et le crash `v7` (4e `Ref`/`TM3` interdit). Base propre `v25_pure` (`10/14/7`). |
| **v25–v30** | Patch Display List `TM0/TM1/TM2 = PosMtx` + **contour externe `BrdZOff` style Mr. Game & Watch** (`prio=1..3`, `DT=1 DU=0`). | Fin des rayures d'os et **zéro ligne interne** sur les membres superposés ; 3 shells fins façon *Event Horizon*. |
| **v32–v33** | Scintillement indépendant d'étoiles (`Swap1/2/3`, `star_twinkle_v33_128.png`, `1 Hz`, `pow 3.2`, déphasage `120°`). | Sweet spot visuel : étoiles saphir, or champagne et argent-violet. Bonus naturel sur la charge de Ball'Ombre. |
| **v35** | Portraits CSS (`.276` détaché des buffers partagés `.271..276`) & HUD `48×56` `CI8`. | `19/20` autres CSP vérifiés identiques par SHA-256 PNG décodé (halo orange remplacé en `v65`). |
| **v40–v41** | `Shader 7` 3-stage réactif à la lumière (`LS=20`, `Color1=255`, `Color2=165`). | Contraste d'ombre profond + éclat blanc `1,65×` sous la lumière du stage. |
| **v42–v47** | Essais `SRT0` warp/stretch/explosions (`v46` `3,95 Mo` → crash *beep-of-death*). | Limite RAM `FitMewtwoMotionEtc.pac` ≈ `3,62 Mo` ; effets `SRT0` abandonnés au profit d'un rendu sobre `v47`. |
| **v48–v51** | Bulbe de queue via `Ref1` (`Edge`) + `VertexColor` (`Stage5` lerp + `Stage6` add). | **`TailJ5`/`TailJ6` mono-os stockés en coordonnées locales** → capuchon noir sur le bout jusqu'au calcul en coordonnées monde (`v51`, `338` coins non nuls, `96/96 TailJ6 = 100`). |
| **v52–v57** | Palette mauve → cramoisi sombre translucide (`alpha=104/255` ≈ `41 %`), oreilles (`343` coins), pieds/mains sombres (`0`). | Rendu cohérent, étoiles visibles à travers la brume cramoisie des oreilles et de la queue. |
| **v58–v60** | Essai aura Fresnel 3D (`Aura_DS`, `EnvCamera + Normals`) + ciel FoD (`fod_cosmos_v60_256.png`). | `Cull_Outside` cachait `Aura_DS` (`v58`) ; une fois corrigé en `Cull_Inside` (`v59/v60`), le Fresnel soulignait les plis 3D internes (torse/mâchoire/épaules) au lieu du seul contour externe. |
| **v61–v63** | Retrait d'`Aura_DS`, retour à `BrdZOff` externe uniquement + **mélange nébuleuse `v9` + étoiles multicolores FoD (`fod_nebula_v63_256.png`)**. | Vide cosmique 100 % continu à l'intérieur en hover, étoiles bijou multicolores très nettes. |
| **v64–v65** | Ajout du **4e shell additif `BrdHalo_DS` (`+0.520`, `prio=1`)** pour un vrai halo externe de hover. | En `v64` (`A=255, LS=20`), le flash post-Shadow Ball provoquait un voile blanc → corrigé en `v65` (`ARGB=0, LS=-1`, `ColorMask=ARGB(0)`). |
| **v65–v66 (actuelle)** | Portraits CSS/HUD `v65` assortis (nébuleuse + étoiles FoD + oreilles/queue cramoisies + halo bordeaux/rose) + **`180` resets `CLR0`** (`NAir`, `SpecialNShoot`, etc.). | Empêche tout halo blanc résiduel en sortie de hover (`FitMewtwoMotionEtc_v66.pac` = `3 579 872 o`, `LOST=0` ; `FitMewtwo05_v65` = `801 982 o` `LZ11`). |

## Pièges BrawlLib / Wii GX retenus

1. **Ne jamais rouvrir un `.pac` modifié de `>14` matériaux dans BrawlLib** (`Materials.Populate()` se fige) : export unique non compressé depuis `v25_pure`, patch binaire Python, puis `LZ77::Compact` avec un `ARCNode` factice (`0x11`).
2. **`CullMode` inversé dans BrawlLib** : les faces avant (`Body_DS`) sont en **`Cull_Inside` (`2`)**, pas `Cull_Outside`.
3. **`ColorMask` `CLR0`** : `0` = animer/écraser, `255` = protéger. Pour garantir `A=0` au repos et en sortie de hover, animer explicitement `ARGB` avec `ColorMask=(0,0,0,0)`.
4. **Limites mémoire vérifiées** : `FitMewtwo05.pac` non compressé `<= 1 602 304 o` (`FitMewtwo44.pac`) ; `FitMewtwoMotionEtc.pac` `<= ~3 617 760 o`.
5. **Brawl `CLR0` boucle sur `CHR0.FrameCount`** : ne jamais supposer qu'un `CLR0` plus long que la `CHR0` bouclera sans reset.
6. **`Color0` vs `KColor0` dans `MDL0Material`** : les registres `KColor` ont le bit `23` (`0x800000`) activé ; `Color0` est le premier `E2/E3` sans ce bit, `KColor0` est en `E0/E1` avec ce bit.
7. **Ne jamais modifier `sd.raw` pendant que Dolphin tourne** : utiliser `WriteThrough` + `Flush($true)` + `imdisk -D` + vérification `7z l`.
