#!/usr/bin/env python3
"""Applies every V27.1 change to the working copy at /home/ubuntu/work/v271.

Idempotent: safe to run repeatedly. This file lives in the project directory,
which survives VM resets, so the build can always be reproduced.
"""
import os
import shutil
import subprocess
import sys

SRC = "/home/ubuntu/project/v271src"
DST = "/home/ubuntu/work/v271"
LIB = "/home/ubuntu/work/lib"


def step(name):
    print("[setup]", name)


def copy_sources():
    step("copying district builder and tools")
    shutil.copy(f"{SRC}/district_builder.gd", f"{DST}/scripts/district_builder.gd")
    for f in ("gameshot.gd", "vram_audit.gd"):
        if os.path.exists(f"{SRC}/{f}"):
            shutil.copy(f"{SRC}/{f}", f"{DST}/{f}")


def patch_main():
    step("patching main.gd")
    p = f"{DST}/scripts/main.gd"
    s = open(p).read()
    changed = False

    if "DISTRICT_BUILDER" not in s:
        s = s.replace(
            'const V26_SOCIAL_DASHBOARD = preload("res://scripts/systems/v26_social_dashboard.gd")',
            'const V26_SOCIAL_DASHBOARD = preload("res://scripts/systems/v26_social_dashboard.gd")\n'
            'const DISTRICT_BUILDER = preload("res://scripts/district_builder.gd")')
        changed = True

    if "var district: Node3D" not in s:
        s = s.replace("var buildings: Array[Node3D] = []",
                      "var buildings: Array[Node3D] = []\n"
                      "var district: Node3D\n"
                      "var district_night := false\n"
                      "## Screenshot/debug only: hides UI layers while a verification capture\n"
                      "## runs, then restores normal behaviour. Never on during play.\n"
                      "var capture_mode := false\n"
                      "var _hidden_for_capture: Array[CanvasLayer] = []")
        changed = True

    if "_build_district()" not in s:
        s = s.replace("    _build_environment()\n    _build_city()\n    _build_player()",
                      "    _build_environment()\n    _build_city()\n    _build_district()\n    _build_player()")
        changed = True

    old_loop = '''    for gx in range(-4, 5):
        for gz in range(-4, 5):
            if abs(gx) <= 1 or abs(gz) <= 1:
                continue
            var h := rng.randf_range(6.0, 20.0)
            var w := rng.randf_range(8.0, 14.0)
            var d := rng.randf_range(8.0, 14.0)
            var pos := Vector3(gx * 24.0 + rng.randf_range(-2.5, 2.5), h / 2.0, gz * 24.0 + rng.randf_range(-2.5, 2.5))
            var building := _box("Building", pos, Vector3(w, h, d), palettes[rng.randi_range(0, palettes.size() - 1)])
            buildings.append(building)
            # Front-facing window bands
            for floor_no in range(1, int(h / 3.2)):
                _box("WindowBand", Vector3(pos.x, floor_no * 3.0 + 0.4, pos.z - d / 2.0 - 0.025), Vector3(w * 0.68, 0.8, 0.05), Color(0.12, 0.22, 0.31))
'''
    new_loop = '''    # V27.1: the generic cube blocks that used to stand here are replaced by the
    # photoreal modular district (see _build_district). Every V26.2 landmark,
    # street, park, outer district and gameplay system below is unchanged.
    buildings.clear()
'''
    if old_loop in s:
        s = s.replace(old_loop, new_loop)
        changed = True

    if "func _build_district()" not in s:
        s = s.replace("func _add_city_details() -> void:", '''func _build_district() -> void:
    # The district is created exactly once, no matter how often this runs.
    if is_instance_valid(district):
        return
    district = Node3D.new()
    district.name = "RealisticDistrict"
    district.set_script(DISTRICT_BUILDER)
    add_child(district)
    # V26.2 already owns the terrain and the street grid, so the district adds
    # only the buildings, props and vegetation on top of it.
    district.build(Vector3.ZERO, false, _v26_occupied_spots())
    district.set_night(district_night)

## Every V26.2 landmark and feature position the district must not build on.
func _v26_occupied_spots() -> Array[Vector3]:
    return [
        Vector3(14, 0, 14), Vector3(-14, 0, 14), Vector3(14, 0, -14),
        Vector3(-14, 0, -14), Vector3(62, 0, 14), Vector3(-62, 0, 14),
        Vector3(62, 0, -14), Vector3(-62, 0, -14), Vector3(0, 0, 36),
        Vector3(82, 0, -48), Vector3(-82, 0, 48), Vector3(82, 0, 48),
        Vector3(-82, 0, -48), Vector3(165, 0, -225), Vector3(0, 0, 0),
    ]

func _set_district_night(on: bool) -> void:
    district_night = on
    if is_instance_valid(district):
        district.set_night(on)

## Applies capture hiding after _ready has built every layer.
func _apply_capture_hide() -> void:
    await get_tree().process_frame
    set_capture_mode(true)

## Hides or restores the HUD/overlay layers. Only used by the screenshot tool;
## nothing is freed or modified, so normal UI behaviour is untouched.
func set_capture_mode(on: bool) -> void:
    capture_mode = on
    if on:
        for node in get_children():
            if node is CanvasLayer and node.visible:
                node.visible = false
                _hidden_for_capture.append(node)
        print("[Capture] hidden UI layers: ", _hidden_for_capture.size())
    else:
        for layer in _hidden_for_capture:
            if is_instance_valid(layer):
                layer.visible = true
        _hidden_for_capture.clear()

func _add_city_details() -> void:''')
        changed = True

    if "_apply_capture_hide()" not in s.replace("func _apply_capture_hide", ""):
        marker = '    player.add_to_group("player")\n'
        if marker in s:
            s = s.replace(marker, marker +
                          '    # Applied after the HUD exists so every layer is included.\n'
                          '    if capture_mode:\n'
                          '        _apply_capture_hide()\n', 1)
            changed = True

    if "--capture" not in s:
        s = s.replace("func _ready() -> void:\n    _build_environment()",
                      '''func _ready() -> void:
    for arg in OS.get_cmdline_user_args():
        if arg == "--capture":
            capture_mode = true
    _build_environment()''')
        changed = True

    if "_set_district_night(daylight < 0.32)" not in s:
        s = s.replace("    if is_instance_valid(world_environment):\n        var weather_tint",
                      "    _set_district_night(daylight < 0.32)\n"
                      "    if is_instance_valid(world_environment):\n        var weather_tint")
        changed = True

    # Shared box materials: V26.2 created one material per box.
    if "_box_material" not in s:
        s = s.replace("func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:",
                      '''## V26.2 made a new material for every box. Materials are now shared per
## colour, which keeps pixels identical while avoiding needless allocations.
var _box_materials := {}


func _box_material(color: Color) -> StandardMaterial3D:
    var key := color.to_html()
    if _box_materials.has(key):
        return _box_materials[key]
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.84
    _box_materials[key] = material
    return material


func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:''')
        s = s.replace('''    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.84
    mesh_instance.material_override = material''',
                      "    mesh_instance.material_override = _box_material(color)")
        changed = True

    if changed:
        open(p, "w").write(s)
        print("[setup] main.gd patched")
    else:
        print("[setup] main.gd already patched")


def copy_assets():
    step("copying CC0 assets")
    ph = f"{LIB}/polyhaven"
    mapping = {
        "modular_urban_apartments_facade": "assets/models/buildings/apartments_facade",
        "street_lamp_01": "assets/models/props/street_lamp",
        "fire_hydrant": "assets/models/props/fire_hydrant",
        "planter_box_01": "assets/models/props/planter_box_01",
        "concrete_road_barrier": "assets/models/props/concrete_road_barrier",
        "utility_box_01": "assets/models/props/utility_box_01",
        "quiver_tree_01": "assets/models/vegetation/quiver_tree_01",
    }
    for asset, dest in mapping.items():
        src = os.path.join(ph, asset)
        if not os.path.isdir(src):
            print("[setup] WARNING missing asset:", asset)
            continue
        target = os.path.join(DST, dest)
        os.makedirs(target, exist_ok=True)
        for f in os.listdir(src):
            if f.endswith((".glb", ".jpg", ".png")):
                shutil.copy(os.path.join(src, f), os.path.join(target, f))
                if os.path.isdir(os.path.join(src, "textures")):
                    os.makedirs(os.path.join(target, "textures"), exist_ok=True)
                    for t in os.listdir(os.path.join(src, "textures")):
                        shutil.copy(os.path.join(src, "textures", t),
                                    os.path.join(target, "textures", t))
    filler_src = f"{LIB}/kenney/nature/Models/GLTF format/tree_default.glb"
    filler_dst = f"{DST}/assets/models/vegetation/filler_tree"
    if os.path.exists(filler_src):
        os.makedirs(filler_dst, exist_ok=True)
        shutil.copy(filler_src, f"{filler_dst}/low_poly_tree.glb")
        lic = f"{LIB}/kenney/nature/License.txt"
        if os.path.exists(lic):
            shutil.copy(lic, f"{filler_dst}/LICENSE_kenney.txt")

    pbr = f"{DST}/assets/textures/pbr"
    os.makedirs(pbr, exist_ok=True)
    for asset in ("Asphalt012", "PavingStones138", "Concrete034", "Grass004"):
        base = f"/home/ubuntu/work/acg/{asset}"
        for kind, out in (("Color", "Color"), ("NormalGL", "NormalGL"), ("Roughness", "Roughness")):
            src = f"{base}/{asset}_1K-JPG_{kind}.jpg"
            if os.path.exists(src):
                shutil.copy(src, f"{pbr}/{asset}_{out}.jpg")


def optimise_textures():
    step("downscaling textures and enabling VRAM compression")
    # Facade keeps 1024 for close-up quality; secondary assets go to 512.
    for root, _, files in os.walk(f"{DST}/assets"):
        for f in files:
            if not f.lower().endswith((".jpg", ".png")):
                continue
            p = os.path.join(root, f)
            target = 1024 if "apartments_facade" in p else 512
            try:
                w = int(subprocess.run(["identify", "-format", "%w", p],
                                       capture_output=True, text=True).stdout or 0)
            except Exception:
                continue
            if w and w > target:
                subprocess.run(["convert", p, "-resize", f"{target}x{target}",
                                "-quality", "88", p], check=False)
    for f in os.listdir(f"{DST}/assets/textures/pbr"):
        if not f.endswith(".jpg"):
            continue
        p = f"{DST}/assets/textures/pbr/{f}"
        if "NormalGL" in f or "Roughness" in f:
            subprocess.run(["convert", p, "-resize", "512x512", "-quality", "85", p], check=False)


def patch_imports():
    step("setting texture import options")
    import glob
    import re
    count = 0
    for imp in glob.glob(f"{DST}/assets/**/*.jpg.import", recursive=True) + \
            glob.glob(f"{DST}/assets/**/*.png.import", recursive=True):
        s = open(imp).read()
        s = s.replace('"vram_texture": false', '"vram_texture": true')
        s = re.sub(r"compress/mode=\d+", "compress/mode=2", s)
        s = re.sub(r"compress/high_quality=\w+", "compress/high_quality=true", s)
        open(imp, "w").write(s)
        count += 1
    print("[setup] import files updated:", count)
    p = f"{DST}/project.godot"
    s = open(p).read()
    if "import_etc2_astc" not in s:
        s = s.replace("[rendering]\n",
                      "[rendering]\n\ntextures/vram_compression/import_etc2_astc=true\n")
        open(p, "w").write(s)
        print("[setup] project.godot: ETC2/ASTC enabled")


def write_scenes():
    step("writing capture scenes")
    for name, root_type in (("gameshot", "Node"), ("vram_audit", "Node")):
        open(f"{DST}/{name}.tscn", "w").write(
            f'[gd_scene load_steps=2 format=3]\n\n'
            f'[ext_resource type="Script" path="res://{name}.gd" id="1"]\n\n'
            f'[node name="{root_type}Root" type="{root_type}"]\n'
            f'script = ExtResource("1")\n')


def main():
    if not os.path.isdir(DST):
        sys.exit(f"working copy missing: {DST}")
    copy_sources()
    patch_main()
    if not os.path.isdir(f"{DST}/assets/models/buildings/apartments_facade") or \
            not os.listdir(f"{DST}/assets/models/buildings/apartments_facade"):
        copy_assets()
        optimise_textures()
    else:
        print("[setup] assets already present")
    patch_imports()
    write_scenes()
    print("[setup] done")


if __name__ == "__main__":
    main()
