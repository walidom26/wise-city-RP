# WISE CITY RP — CC0 Asset Manifest & Processing Guide

> **Budget: $0** — All assets sourced from CC0/royalty-free sources, processed via Blender in GitHub Codespaces.

---

## 📦 Asset Categories & Sources

### 1. Characters (Rigged, Metahuman/RPM Compatible)

| Asset | Source | License | Status | Target Rig |
|-------|--------|---------|--------|------------|
| **Base Human Male** | [Khronos glTF Sample Models](https://github.com/khronosgroup/gltf-sample-models) | CC0 | ✅ Available | Metahuman |
| **Base Human Female** | [Khronos glTF Sample Models](https://github.com/khronosgroup/gltf-sample-models) | CC0 | ✅ Available | Metahuman |
| **Rigged Character** | [attilah/rigged-character-cc0](https://github.com/attilah/rigged-character-cc0) | CC0 | ✅ Available | Metahuman |
| **Clothing Pack** | [Kenney Clothing](https://kenney.nl/assets/clothing) | CC0 | ✅ Available | Metahuman |
| **Armor/Uniforms** | [OpenGameArt Clothing](https://opengameart.org/content/clothing-set) | CC0 | ⬜ To fetch | Metahuman |

**Processing Pipeline**:
```bash
# In GitHub Codespaces (Blender 4.2+)
blender -b -P tools/blender_scripts/process_cc0_assets.py \
  --input-dir ./cc0_assets/characters \
  --output-dir ./assets/models/characters \
  --config tools/blender_scripts/character_config.json
```

**Character Config** (`tools/blender_scripts/character_config.json`):
```json
{
  "character": {
    "max_tris": 15000,
    "target_rig": "metahuman",
    "lod_ratios": [0.6, 0.3, 0.15],
    "materials": {
      "metallic": 0.0,
      "roughness": 0.6,
      "specular": 0.3
    }
  }
}
```

---

### 2. Vehicles (20+ Variants)

| Asset | Source | License | Status | Class |
|-------|--------|---------|--------|-------|
| **Car Pack** | [Kenney Vehicle Kit](https://kenney.nl/assets/vehicle-kit) | CC0 | ✅ Available | sedan/sports |
| **Truck/Van** | [Kenney Vehicle Kit](https://kenney.nl/assets/vehicle-kit) | CC0 | ✅ Available | truck/suv |
| **Motorcycle** | [Kenney Vehicle Kit](https://kenney.nl/assets/vehicle-kit) | CC0 | ✅ Available | motorcycle |
| **Emergency Vehicles** | [OpenGameArt](https://opengameart.org/content/emergency-vehicles) | CC0 | ⬜ To fetch | emergency |
| **Military Vehicles** | [Khronos glTF Samples](https://github.com/khronosgroup/gltf-sample-models) | CC0 | ✅ Available | truck/offroad |
| **Police Cars** | [Sketchfab CC0](https://sketchfab.com/tags/cc0) search "police car" | CC0 | ⬜ To fetch | emergency |

**Processing Pipeline**:
```bash
blender -b -P tools/blender_scripts/process_cc0_assets.py \
  --input-dir ./cc0_assets/vehicles \
  --output-dir ./assets/models/vehicles \
  --asset-type vehicle \
  --config tools/blender_scripts/vehicle_config.json
```

**Vehicle Config** (`tools/blender_scripts/vehicle_config.json`):
```json
{
  "vehicle": {
    "max_tris": 20000,
    "lod_ratios": [0.5, 0.25, 0.1],
    "collision_type": "convex_hull",
    "vehicle_type": "car",
    "materials": {
      "metallic": 0.3,
      "roughness": 0.4,
      "specular": 0.5
    }
  }
}
```

**Vehicle Variants to Create** (via material/color swaps in Godot):
| Variant | Base Model | Modifications |
|---------|------------|---------------|
| police_cruiser | sedan | Blue/white texture, lightbar, siren |
| police_interceptor | sports | Black/white, lightbar, pushbar |
| police_suv | suv | Police livery, roof rack |
| police_motorcycle | motorcycle | Police livery, siren |
| swat_bearcat | truck | Armored texture, turret |
| ambulance | van | Red/white, cross, lights |
| fire_truck | truck | Red, ladder, hose |
| army_jeep | suv | Camo, canvas top |
| apc | truck | Camo, turret |
| main_battle_tank | truck | Camo, cannon, tracks |
| taxi_sedan | sedan | Yellow, taxi sign |
| taxi_luxury | sports | Black, luxury trim |
| tow_truck | truck | Boom, yellow/black |
| civilian_sedan | sedan | Various colors |
| civilian_suv | suv | Various colors |
| civilian_hatchback | sedan | Compact, colors |
| civilian_pickup | truck | Bed, colors |
| civilian_motorcycle | motorcycle | Colors |
| civilian_van | van | Colors |

---

### 3. Buildings & Modular City Kit

| Asset | Source | License | Status |
|-------|--------|---------|--------|
| **City Kit** | [Kenney City Kit](https://kenney.nl/assets/city-kit) | CC0 | ✅ Available |
| **Modular Low Poly City** | [OpenGameArt](https://opengameart.org/content/modular-low-poly-city) | CC0 | ✅ Available |
| **Building Pack** | [Khronos glTF Samples](https://github.com/khronosgroup/gltf-sample-models) | CC0 | ✅ Available |
| **Industrial Pack** | [Sketchfab CC0](https://sketchfab.com/tags/cc0) search "industrial" | CC0 | ⬜ To fetch |

**Modular Pieces Needed**:
| Piece | Variants | Use |
|-------|----------|-----|
| **Wall** | 1m, 2m, 4m, 8m | Exterior walls |
| **Floor** | 4x4, 8x8, 16x16 | Floors/ceilings |
| **Window** | 1x1, 2x2, 4x4 | Windows |
| **Door** | Single, double, garage | Entrances |
| **Roof** | Flat, sloped, corner | Roofs |
| **Corner** | 90°, 45°, T-junction | Corners |
| **Stairs** | Straight, spiral | Vertical movement |
| **Column** | Round, square | Support |
| **Balcony** | Small, large | Apartments |
| **Fence** | Metal, concrete | Perimeters |

**Processing**:
```bash
blender -b -P tools/blender_scripts/process_cc0_assets.py \
  --input-dir ./cc0_assets/buildings \
  --output-dir ./assets/models/buildings \
  --asset-type building \
  --config tools/blender_scripts/building_config.json
```

---

### 4. Props & Furniture (200+ Pieces)

| Category | Source | License | Status |
|----------|--------|---------|--------|
| **Furniture** | [Kenney Furniture](https://kenney.nl/assets/furniture) | CC0 | ✅ Available |
| **Office Props** | [Kenney Office](https://kenney.nl/assets/office) | CC0 | ✅ Available |
| **Industrial Props** | [Kenney Industrial](https://kenney.nl/assets/industrial) | CC0 | ✅ Available |
| **Nature** | [Kenney Nature](https://kenney.nl/assets/nature-kit) | CC0 | ✅ Available |
| **Sci-Fi Props** | [Kenney Sci-Fi](https://kenney.nl/assets/sci-fi) | CC0 | ✅ Available |

**Key Props for Interiors**:
| Location | Props Needed |
|----------|--------------|
| **Police Station** | Desks, chairs, lockers, evidence boards, computers, filing cabinets, benches, cells, interrogation table, mirrors |
| **Hospital** | Beds, monitors, IV stands, stretchers, wheelchairs, medicine cabinets, desks, chairs, vending machines |
| **Apartments** | Sofas, beds, tables, chairs, TVs, kitchen counters, appliances, wardrobes, lamps, rugs |
| **Offices** | Desks, chairs, monitors, printers, filing cabinets, whiteboards, plants, water coolers |
| **Garages** | Tool chests, lifts, tire racks, oil drums, workbenches, jacks, compressors |
| **Streets** | Benches, trash cans, streetlights, signs, hydrants, mailboxes, planters, bike racks |

---

### 5. Audio (500+ Files)

| Category | Source | License | Count |
|----------|--------|---------|-------|
| **Vehicle Engines** | [Freesound](https://freesound.org) search "car engine CC0" | CC0 | 50+ |
| **Vehicle Horns/Sirens** | [Freesound](https://freesound.org) search "siren CC0" | CC0 | 20+ |
| **Footsteps** | [Kenney Audio](https://kenney.nl/assets/footsteps) | CC0 | 30+ |
| **Environment** | [Kenney Audio](https://kenney.nl/assets/ambient) | CC0 | 50+ |
| **UI** | [Kenney Audio](https://kenney.nl/assets/ui-sounds) | CC0 | 50+ |
| **Weapons** | [Freesound](https://freesound.org) search "gunshot CC0" | CC0 | 30+ |
| **Radio/Dispatch** | [Freesound](https://freesound.org) search "radio chatter CC0" | CC0 | 20+ |
| **Weather** | [Kenney Audio](https://kenney.nl/assets/weather) | CC0 | 20+ |
| **Impact/Physics** | [Kenney Audio](https://kenney.nl/assets/impact) | CC0 | 30+ |

**Naming Convention**: `assets/audio/{category}/{name}.ogg`
```
audio/
├── vehicles/
│   ├── engine/
│   │   ├── sedan_idle.ogg
│   │   ├── sedan_low.ogg
│   │   ├── sedan_mid.ogg
│   │   ├── sedan_high.ogg
│   │   ├── sports_idle.ogg
│   │   ├── truck_idle.ogg
│   │   ├── motorcycle_idle.ogg
│   │   └── electric_hum.ogg
│   ├── horn/
│   │   ├── car_horn_1.ogg
│   │   ├── truck_horn.ogg
│   │   └── police_siren.ogg
│   └── tires/
│       ├── skid_asphalt.ogg
│       ├── skid_dirt.ogg
│       └── gravel.ogg
├── footsteps/
│   ├── concrete_walk.ogg
│   ├── concrete_run.ogg
│   ├── grass_walk.ogg
│   ├── gravel_walk.ogg
│   ├── metal_walk.ogg
│   └── wood_walk.ogg
├── environment/
│   ├── city_ambience_day.ogg
│   ├── city_ambience_night.ogg
│   ├── wind_light.ogg
│   ├── wind_heavy.ogg
│   ├── rain_light.ogg
│   └── rain_heavy.ogg
├── ui/
│   ├── button_click.ogg
│   ├── button_hover.ogg
│   ├── notification.ogg
│   ├── error.ogg
│   ├── success.ogg
│   └── menu_open.ogg
├── weapons/
│   ├── pistol_shot.ogg
│   ├── rifle_shot.ogg
│   ├── shotgun_shot.ogg
│   ├── reload_pistol.ogg
│   ├── reload_rifle.ogg
│   ├── taser_zap.ogg
│   └── baton_hit.ogg
├── radio/
│   ├── dispatch_call.ogg
│   ├── radio_static.ogg
│   ├── radio_click_on.ogg
│   └── radio_click_off.ogg
└── weather/
    ├── thunder_close.ogg
    ├── thunder_far.ogg
    └── rain_on_roof.ogg
```

---

### 6. Animations (Mixamo + Custom)

| Animation Set | Source | License | Count |
|---------------|--------|---------|-------|
| **Locomotion** | [Mixamo](https://mixamo.com) (Free Adobe ID) | Royalty-free* | 30+ |
| **Combat** | [Mixamo](https://mixamo.com) | Royalty-free* | 20+ |
| **Vehicle** | [Mixamo](https://mixamo.com) driving poses | Royalty-free* | 10+ |
| **Interaction** | [Mixamo](https://mixamo.com) | Royalty-free* | 30+ |
| **Emotes** | [Mixamo](https://mixamo.com) | Royalty-free* | 20+ |
| **Facial** | [Ready Player Me](https://readyplayer.me) | Free tier | 10+ |

*Mixamo: Free for personal/commercial use with Adobe account. No redistribution of raw animations.

**Required Animations**:
```
animations/
├── locomotion/
│   ├── idle.tres
│   ├── walk.tres
│   ├── run.tres
│   ├── sprint.tres
│   ├── crouch_idle.tres
│   ├── crouch_walk.tres
│   ├── prone_idle.tres
│   ├── prone_crawl.tres
│   ├── jump_start.tres
│   ├── jump_loop.tres
│   ├── jump_land.tres
│   ├── fall.tres
│   ├── land_hard.tres
│   ├── turn_left.tres
│   ├── turn_right.tres
│   ├── lean_left.tres
│   └── lean_right.tres
├── combat/
│   ├── draw_pistol.tres
│   ├── holster_pistol.tres
│   ├── draw_rifle.tres
│   ├── holster_rifle.tres
│   ├── aim_pistol.tres
│   ├── aim_rifle.tres
│   ├── fire_pistol.tres
│   ├── fire_rifle.tres
│   ├── reload_pistol_tactical.tres
│   ├── reload_pistol_speed.tres
│   ├── reload_rifle_tactical.tres
│   ├── reload_rifle_speed.tres
│   ├── recoil_pistol.tres
│   ├── recoil_rifle.tres
│   ├── melee_slash.tres
│   ├── melee_stab.tres
│   ├── block.tres
│   ├── dodge.tres
│   ├── hit_front.tres
│   ├── hit_back.tres
│   ├── hit_left.tres
│   ├── hit_right.tres
│   ├── death_front.tres
│   ├── death_back.tres
│   └── downed_loop.tres
├── vehicle/
│   ├── drive_idle.tres
│   ├── drive_steer_left.tres
│   ├── drive_steer_right.tres
│   ├── drive_brake.tres
│   ├── drive_shift.tres
│   ├── enter_car_left.tres
│   ├── enter_car_right.tres
│   ├── exit_car_left.tres
│   ├── exit_car_right.tres
│   ├── motorcycle_idle.tres
│   ├── motorcycle_lean_left.tres
│   └── motorcycle_lean_right.tres
├── interaction/
│   ├── open_door.tres
│   ├── close_door.tres
│   ├── sit_chair.tres
│   ├── stand_up.tres
│   ├── pickup_item.tres
│   ├── use_computer.tres
│   ├── use_radio.tres
│   ├── handcuff_front.tres
│   ├── handcuff_back.tres
│   ├── search_person.tres
│   ├── write_notepad.tres
│   ├── drink.tres
│   ├── eat.tres
│   ├── smoke.tres
│   └── lean_wall.tres
├── emotes/
│   ├── wave.tres
│   ├── point.tres
│   ├── thumbs_up.tres
│   ├── salute.tres
│   ├── surrender.tres
│   ├── sit_ground.tres
│   ├── dance_1.tres
│   ├── dance_2.tres
│   ├── laugh.tres
│   └── cry.tres
└── facial/
    ├── blink.tres
    ├── look_left.tres
    ├── look_right.tres
    ├── look_up.tres
    ├── look_down.tres
    ├── mouth_open.tres
    ├── mouth_smile.tres
    ├── mouth_frown.tres
    └── brow_raise.tres
```

---

## 🔄 Processing Pipeline (GitHub Codespaces)

### 1. **Setup Codespace**
```yaml
# .devcontainer/devcontainer.json
{
  "name": "WISE CITY RP Asset Processing",
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu-22.04",
  "features": {
    "ghcr.io/devcontainers/features/docker-in-docker:1": {}
  },
  "postCreateCommand": "sudo apt-get update && sudo apt-get install -y blender python3-pip && pip3 install bpy"
}
```

### 2. **Run Processing**
```bash
# In Codespace terminal
cd /workspaces/WISE_CITY_RP

# Process characters
blender -b -P tools/blender_scripts/process_cc0_assets.py \
  --input-dir cc0_assets/characters \
  --output-dir assets/models/characters \
  --asset-type character \
  --config tools/blender_scripts/character_config.json

# Process vehicles
blender -b -P tools/blender_scripts/process_cc0_assets.py \
  --input-dir cc0_assets/vehicles \
  --output-dir assets/models/vehicles \
  --asset-type vehicle \
  --config tools/blender_scripts/vehicle_config.json

# Process buildings
blender -b -P tools/blender_scripts/process_cc0_assets.py \
  --input-dir cc0_assets/buildings \
  --output-dir assets/models/buildings \
  --asset-type building \
  --config tools/blender_scripts/building_config.json

# Retarget animations
blender -b -P tools/blender_scripts/retarget_animations.py \
  --input-dir cc0_assets/animations \
  --target-rig assets/models/characters/base_human_male.glb \
  --output-dir assets/animations
```

### 3. **Commit Results**
```bash
git add assets/models/ assets/animations/
git commit -m "assets: add processed CC0 assets"
git push
```

---

## 📋 Asset Checklist (Track Progress)

### Characters
- [ ] Base male (glTF Sample)
- [ ] Base female (glTF Sample)
- [ ] Rigged character (attilah)
- [ ] Clothing pack (Kenney)
- [ ] Police uniforms (10 variants)
- [ ] Army uniforms (8 variants)
- [ ] Guard uniforms (6 variants)
- [ ] EMS uniforms (5 variants)
- [ ] Civilian outfits (20 variants)
- [ ] Accessories (hats, glasses, vests, backpacks)

### Vehicles
- [ ] Sedan (civilian + police + taxi)
- [ ] Sports car (civilian + police interceptor)
- [ ] SUV (civilian + police + army)
- [ ] Pickup truck (civilian + army)
- [ ] Van (ambulance + taxi + SWAT)
- [ ] Motorcycle (civilian + police + army)
- [ ] Truck (army + tow + fire)
- [ ] APC (army)
- [ ] Tank (army)
- [ ] Helicopter (police + army + EMS)

### Buildings
- [ ] Modular walls (4 sizes)
- [ ] Modular floors (3 sizes)
- [ ] Windows (3 sizes)
- [ ] Doors (3 types)
- [ ] Roofs (3 types)
- [ ] Corners (3 angles)
- [ ] Stairs (2 types)
- [ ] Columns (2 types)
- [ ] Balconies (2 sizes)
- [ ] Fences (2 types)

### Props
- [ ] Furniture (50 pieces)
- [ ] Office (30 pieces)
- [ ] Medical (20 pieces)
- [ ] Industrial (30 pieces)
- [ ] Street (20 pieces)
- [ ] Nature (20 pieces)

### Audio
- [ ] Vehicle engines (50)
- [ ] Footsteps (30)
- [ ] Environment (50)
- [ ] UI (50)
- [ ] Weapons (30)
- [ ] Radio (20)
- [ ] Weather (20)
- [ ] Impacts (30)

### Animations
- [ ] Locomotion (17)
- [ ] Combat (24)
- [ ] Vehicle (10)
- [ ] Interaction (16)
- [ ] Emotes (10)
- [ ] Facial (8)

---

## 📁 Final Asset Structure

```
assets/
├── models/
│   ├── characters/
│   │   ├── base_male.glb
│   │   ├── base_female.glb
│   │   ├── clothing/
│   │   │   ├── police_recruit.glb
│   │   │   ├── police_officer.glb
│   │   │   ├── ...
│   │   ├── accessories/
│   │   └── rigs/
│   ├── vehicles/
│   │   ├── sedan.glb
│   │   ├── sports.glb
│   │   ├── suv.glb
│   │   ├── pickup.glb
│   │   ├── van.glb
│   │   ├── motorcycle.glb
│   │   ├── truck.glb
│   │   ├── apc.glb
│   │   ├── tank.glb
│   │   ├── helicopter.glb
│   │   └── variants/ (material overrides in Godot)
│   ├── buildings/
│   │   ├── modular/
│   │   │   ├── wall_1m.glb
│   │   │   ├── wall_2m.glb
│   │   │   ├── floor_4x4.glb
│   │   │   ├── window_1x1.glb
│   │   │   ├── door_single.glb
│   │   │   ├── roof_flat.glb
│   │   │   └── ...
│   │   ├── police_station.glb (assembled)
│   │   ├── army_base.glb
│   │   ├── guard_hq.glb
│   │   ├── hospital.glb
│   │   └── interiors/
│   └── props/
│       ├── furniture/
│       ├── office/
│       ├── medical/
│       ├── industrial/
│       ├── street/
│       └── nature/
├── animations/
│   ├── locomotion/
│   ├── combat/
│   ├── vehicle/
│   ├── interaction/
│   ├── emotes/
│   └── facial/
├── audio/
│   ├── vehicles/
│   ├── footsteps/
│   ├── environment/
│   ├── ui/
│   ├── weapons/
│   ├── radio/
│   └── weather/
├── textures/
│   ├── pbr/
│   ├── ui/
│   └── decals/
└── ui/
    ├── icon.png
    ├── fonts/
    └── themes/
```

---

## ⚖️ License Compliance

| Source | License | Attribution Required | Commercial Use | Redistribution |
|--------|---------|---------------------|----------------|----------------|
| Kenney.nl | CC0 | No | ✅ Yes | ✅ Yes |
| Khronos glTF Samples | CC0 | No | ✅ Yes | ✅ Yes |
| OpenGameArt | CC0 (mostly) | Check per asset | ✅ Yes | ✅ Yes |
| Sketchfab CC0 | CC0 | No | ✅ Yes | ✅ Yes |
| Freesound CC0 | CC0 | No | ✅ Yes | ✅ Yes |
| Mixamo | Royalty-free* | No | ✅ Yes | ❌ No (raw) |
| Ready Player Me | Free tier | No | ✅ Yes | ❌ No (raw) |

*Mixamo: Free with Adobe account. Can use in commercial games. Cannot redistribute raw FBX/animations.

**Action**: Create `LICENSES/CC0_SOURCES.md` with all source URLs and download dates.

---

## 🎯 Next Steps

1. **Download all CC0 assets** to `cc0_assets/` folder (gitignored)
2. **Run processing pipeline** in GitHub Codespaces
3. **Commit processed assets** to `assets/models/`, `assets/animations/`
4. **Update Godot** `vehicle_visual_factory.gd`, `character_visual.gd` to use new assets
5. **Test in Godot** on Android (APK build)
5. **Iterate** on quality/settings
