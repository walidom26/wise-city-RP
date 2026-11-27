# WISE CITY RP V27.1 — Asset License Manifest

All imported assets were verified against the provider's own license page (not assumed).
Verification date: 2026-11-21.

## Verification sources

| Provider | License page | Result |
|---|---|---|
| Poly Haven | https://polyhaven.com/license | "Our assets are all licensed as CC0, which is effectively Public Domain" |
| ambientCG | https://ambientcg.com/view?id=Asphalt012 (license FAQ block) | "All assets are released under the Creative Commons CC0 license" |
| Kenney | License.txt bundled inside the download (`nature/License.txt`) | CC0 1.0 Universal |

---

## 1. Poly Haven models (CC0)

License: **CC0 1.0 Universal (Public Domain)** — https://polyhaven.com/license

| Asset name | Source URL | Creator | License | Local project path | Modifications |
|---|---|---|---|---|---|
| Modular Urban Apartments Facade | https://polyhaven.com/a/modular_urban_apartments_facade | James Ray Cock | CC0 | `assets/models/buildings/apartments_facade/modular_urban_apartments_facade.glb` | Modules re-centred on X and merged into shell meshes at runtime; textures resized to 1024 px |
| Street Lamp 01 | https://polyhaven.com/a/street_lamp_01 | Josh Dean | CC0 | `assets/models/props/street_lamp/street_lamp_01.glb` | Textures resized to 512 px; instanced via MultiMesh |
| Fire Hydrant | https://polyhaven.com/a/fire_hydrant | Gonçalo Felício | CC0 | `assets/models/props/fire_hydrant/fire_hydrant.glb` | Textures resized to 512 px; instanced via MultiMesh |
| Planter Box 01 | https://polyhaven.com/a/planter_box_01 | James Ray Cock | CC0 | `assets/models/props/planter_box_01/planter_box_01.glb` | Textures resized to 512 px; instanced via MultiMesh |
| Concrete Road Barrier | https://polyhaven.com/a/concrete_road_barrier | Amal Kumar | CC0 | `assets/models/props/concrete_road_barrier/concrete_road_barrier.glb` | Textures resized to 512 px; instanced via MultiMesh |
| Utility Box 01 | https://polyhaven.com/a/utility_box_01 | James Ray Cock | CC0 | `assets/models/props/utility_box_01/utility_box_01.glb` | Textures resized to 512 px; instanced via MultiMesh |
| Quiver Tree 01 | https://polyhaven.com/a/quiver_tree_01 | James Ray Cock, Dario Barresi, Rico Cilliers | CC0 | `assets/models/vegetation/quiver_tree_01/quiver_tree_01.glb` | Textures resized to 512 px; limited to the near-field LOD ring |

## 2. ambientCG PBR material sets (CC0)

License: **CC0 1.0 Universal** — https://ambientcg.com/license

| Asset name | Source URL | Creator | License | Local project path | Modifications |
|---|---|---|---|---|---|
| Asphalt012 | https://ambientcg.com/view?id=Asphalt012 | ambientCG (Lennart Demes) | CC0 | `assets/textures/pbr/Asphalt012_{Color,NormalGL,Roughness}.jpg` | Colour resized to 1024 px, normal/roughness to 512 px |
| PavingStones138 | https://ambientcg.com/view?id=PavingStones138 | ambientCG (Lennart Demes) | CC0 | `assets/textures/pbr/PavingStones138_{Color,NormalGL,Roughness}.jpg` | Same as above |
| Concrete034 | https://ambientcg.com/view?id=Concrete034 | ambientCG (Lennart Demes) | CC0 | `assets/textures/pbr/Concrete034_{Color,NormalGL,Roughness}.jpg` | Same as above |
| Grass004 | https://ambientcg.com/view?id=Grass004 | ambientCG (Lennart Demes) | CC0 | `assets/textures/pbr/Grass004_{Color,NormalGL,Roughness}.jpg` | Same as above |

## 3. Kenney kit (CC0) — background filler only

License: **CC0 1.0 Universal** — https://kenney.nl/assets/nature-kit (License.txt bundled in download)

| Asset name | Source URL | Creator | License | Local project path | Modifications |
|---|---|---|---|---|---|
| Nature Kit — `tree_default.glb` | https://kenney.nl/assets/nature-kit | Kenney (www.kenney.nl) | CC0 | `assets/models/vegetation/filler_tree/low_poly_tree.glb` | Renamed. Used **only** as distant background filler beyond 66 m from the city centre; never for player-facing buildings, vehicles or characters |

The original `LICENSE_kenney.txt` is shipped alongside the model at
`assets/models/vegetation/filler_tree/LICENSE_kenney.txt`.

---

## 4. Pre-existing V26.2 assets

All assets that shipped with the V26.2 archive are unchanged in V27.1
(`assets/textures/*.png`, `assets/ui/*.png`, `assets/asset_manifest.json`).
They were restored byte-for-byte from the original archive and retain their
original licensing/attribution as recorded in `assets/asset_manifest.json`.

## 5. Notes and exclusions

- **Quaternius** assets were **not** used. The provider returned HTTP 429 during
  retrieval and the restriction was not bypassed.
- No paid third-party marketplace asset was added. One original 3D bench was created through a paid generation operation with explicit user approval on 2026-11-24; it is not labeled CC0 and no external license is asserted for it.
- Poly Haven's `jacaranda_tree` was reviewed and **rejected** (199 MB download,
  unsuitable for an Android target) and is not present in this build.
- Asset files shipped include only the `.glb` model plus the texture `.jpg` files
  actually referenced by it. The intermediate `.gltf`/`.bin` sources were removed
  because Godot imports the `.glb`.

## 6. Original generated prop

- `assets/models/props/urban_bench/wise_city_modern_park_bench.glb` is an original
  AI-generated, static game prop created at the user's request on 2026-11-24.
- The model has no brand marks and is integrated into the central park. It is not
  represented as an externally sourced CC0 asset; no third-party license is asserted.
