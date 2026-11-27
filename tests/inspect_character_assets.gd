extends SceneTree
const ASSETS := [
    "res://assets/models/player_humanoid.glb",
    "res://assets/models/characters/wise_realistic_citizen_rigged.glb",
    "res://assets/models/wise_city_patrol_officer_rigged.glb"
]
func _init() -> void:
    for path in ASSETS:
        var scene := load(path) as PackedScene
        print("ASSET ", path, " loaded=", scene != null)
        if scene:
            var root := scene.instantiate()
            var skeleton := root.find_child("Skeleton3D", true, false) as Skeleton3D
            var animation_player := root.find_child("AnimationPlayer", true, false) as AnimationPlayer
            print("  meshes=", root.find_children("MeshInstance3D", "", true, false).size(), " skeleton=", skeleton != null, " anim_player=", animation_player != null)
            if skeleton:
                var bone_names: Array[String] = []
                for bone_index in range(skeleton.get_bone_count()):
                    bone_names.append(str(skeleton.get_bone_name(bone_index)))
                print("  bones=", skeleton.get_bone_count(), " names=", bone_names)
            if animation_player:
                print("  libraries=", animation_player.get_animation_library_list())
                for lib_name in animation_player.get_animation_library_list():
                    var lib := animation_player.get_animation_library(lib_name)
                    print("  animations=", lib.get_animation_list())
            root.queue_free()
    quit()
