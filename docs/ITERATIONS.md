# Journal technique des itérations (v1 → v10)

Ce document résume ce qui a été testé en jeu dans Dolphin / Project+FR, les bugs rencontrés et les solutions retenues.

| Version | Changement principal | Résultat observé / leçon apprise |
| :--- | :--- | :--- |
| **v1–v2** | Prototype *Chowder / Cosmic* sur `FitMewtwo00`, puis migration vers slot 5 (`FitMewtwo05`) + CSP (`MenSelchrFaceB270.brres`, entrée `276`). | `Fuwafuwa` (`PAT0`) réappliquait la texture grise originale sur la tête ; `Coordinates = Normals` donnait un rendu métallique/chrome rejeté → retour à `Geometry`. |
| **v3** | Renommage `Body_DS` / `Head_DS` (+ `_ExtMtl`), `SRT0` continu (`186` pistes), `CLR0` rose néon sur `Fuwafuwa`, HUD `InfFace1356.brres`. | Aura rose Hover superbe, mais **une seule texture `CMPR` à `Scale=0,24`** paraissait trop légère et **les offsets `SRT0` fractionnaires** (`1,89 ; 1,15`) faisaient sauter la couleur au bouclage. |
| **v4** | Inspiration *RealTimeVFX / Garrexus* : 2 couches (`Nébuleuse + Étoiles`) en `Add` (`RGB565`), bruit fBM périodique équilibré dans les 4 quadrants, multiples entiers `SRT0`, `34` resets `CLR0`. | **Boucles ultra-fluides** et étoiles nettes, mais palette encore trop rose/violette (`mean = 59,5`) et modèle toujours éclairé par les spots du stage. |
| **v5** | Vide abyssal (`mean = 17,0`, `RGBA8` pour éviter le banding 5-bit dans les noirs), `LightSetIndex = -1`, `FogIndex = -1`, `C1ColorEnabled = false`, `Stage3` neutralisé, rim affiné. | Vrai effet **vide cosmique unlit** très convaincant. Le contour repos `(62, 74, 108)` traçait encore des lignes 3D entre bras/torse/queue. |
| **v6** | `Color1 = (0, 0, 0)` hors Hover (zéro contour interne), échelle `0,28 / 0,45`. | Les membres superposés fusionnent beaucoup mieux. En zoomant, la **queue (`polygon3`, `21,3` unités en `Z`)** gardait **6 bandes bleu/noir** dues à `EnvCamera + ABC1` et aux volutes bleues directionnelles. |
| **v7** | Ajout d’une **4ᵉ couche (`Ref3` / `Edge2`)** pour la vague plasma montante + registre temporaire `Color0`. | **Mewtwo tout noir en jeu** : ajouter un 4ᵉ `Ref` avec `HasTextureMatrix = true` force `BrawlLib` à activer `TM3Enabled = true` (`polygon0` passe de `25 408` à `27 456` o), ce qui ne passe pas proprement sur ce modèle. |
| **v8** | Retour à **3 refs natives (`TM0..TM2`, `polygon0 = 25 408` o)** + pipeline **100 % `OutputColor`** (`Stage0` Edge×Color1 → `Stage1` ×AuraWave → `Stage2` +Vide/Étoiles) + `AB11 / ST` + texture `dark_star_void_v8_256.png` sans bandes directionnelles. | **Rayures de la queue disparues et vague Hover plasma fonctionnelle**, mais `AB11` jetait l’axe `Z` (horizontal du crâne de profil) → traits laser horizontaux sur la tête et le genou. |
| **v9** | Passage en **`ABC1 / ST`** + échelle unifiée `0,28` + parité stricte `Body_DS == Head_DS` (en gardant la texture v8 isotrope). | **Rendu unifié validé en vidéo** : étoiles rondes identiques sur tête, corps, membres et queue, zéro rayure. Seuls les changements d’animation (`Wait1 → Wait2` à `3,7 s`, `Wait1 → Squat` à `11,6 s`) provoquaient un saut `SRT0`. |
| **v10 (finale)** | Suppression du scroll `Texture0` par animation (0 reset entre animations, glissement *Chowder* naturel via `ABC1/ST`) + boucle `Fuwafuwa` `Texture2` exacte **`0 → -60/61`** à tangente linéaire `-1/61` (`SRT0 = 102`, `3 525 216` o) + fade-out ease-out sur `FuwafuwaEnd`. | Transitions propres sans téléportation d’étoiles, boucle Hover mathématiquement sans couture, 100 % compatible Netplay. |

## Pièges BrawlLib / ImDisk rencontrés

1. **`BrawlLib.dll` est en 32 bits** : il faut impérativement passer par `C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe`.
2. **Blocage au `Populate()` après renommage d’un matériau** : renommer `Body` → `Body_DS` sans renommer `Body_ExtMtl` → `Body_DS_ExtMtl` provoque un blocage de `BrawlLib` au rechargement.
3. **`GXColorS10` a l’ordre `(A, R, G, B)`**, pas `(R, G, B, A)`.
4. **`SRT0Node.FindOrCreateEntry(mat, 2, false)`** peut écraser `Texture0` : créer explicitement `SRT0EntryNode` + `SRT0TextureNode(texIndex, false)` résout le problème.
5. **Ne jamais réécrire sur place un `.pac` ouvert avec `Export()`** : toujours lire depuis la sauvegarde (`backup_05/`), exporter vers un nouveau chemin, disposer le nœud source, puis vérifier par round-trip (`FromFile` + `Populate`).
6. **`imdisk -d -m Z:` échoue souvent sur FAT32** (`Fonction incorrecte`) : utiliser `FileOptions::WriteThrough` + `$fs.Flush($true)`, puis `imdisk -D -m Z:` (majuscule), et **toujours** vérifier avec `7z l`.
7. **Locale française dans BrawlCrate** : les champs `Vector2` dans l’UI attendent des virgules (`0,26 0,26`).
8. **`TEX0Node.Replace($bmp)`** ne prend qu’1 argument ; pour changer de format pixel (ex. `CMPR` → `RGBA8` / `RGB565`), utiliser `TextureConverter::Get($fmt).EncodeTEX0Texture($bmp, 1)` puis `ReplaceRaw($map)` et restaurer `$texNode.Name`.
9. **Ne jamais écrire dans `sd.raw` pendant que Dolphin est ouvert**.
