extends Node

const CHARACTER_VISUAL_SCRIPT = preload("res://scripts/character_visual.gd")
const REGISTRY = preload("res://scripts/systems/faction_uniform_registry.gd")

func _ready() -> void:
    _run.call_deferred()

func _run() -> void:
    var police := REGISTRY.resolve({"faction_id":"police", "rank":4, "unit_id":"fto", "on_duty":true})
    var army := REGISTRY.resolve({"faction_id":"army", "rank":5, "unit_id":"infantry", "mission_profile":"field", "on_duty":true})
    var ems := REGISTRY.resolve({"faction_id":"ems", "rank":2, "unit_id":"ambulance", "on_duty":true})
    var guard := REGISTRY.resolve({"faction_id":"republican_guard", "rank":10, "unit_id":"ceremonial", "assignment":"state_ceremony", "on_duty":true})
    assert(police.official and army.official and ems.official and guard.official, "All four factions need official duty uniforms")
    assert(police.id != army.id and army.id != ems.id and ems.id != guard.id, "Factions must not share uniform identity")
    assert(str(army.mission_profile) == "field", "Army mission profile must be preserved")
    assert(str(guard.assignment) == "state_ceremony", "Assignment must remain separate from rank and unit")
    var civilian := REGISTRY.resolve({"faction_id":"ems", "rank":2, "unit_id":"ambulance", "on_duty":false})
    assert(not civilian.official and civilian.id == "civilian", "Off-duty faction member must use civilian appearance")
    var leave := REGISTRY.resolve({"faction_id":"army", "rank":5, "unit_id":"infantry", "on_duty":true, "on_leave":true})
    assert(not leave.official and leave.on_leave, "Approved leave must suppress official uniform")

    var actor := Node3D.new()
    get_tree().root.add_child(actor)
    var visual := Node3D.new()
    visual.name = "CharacterVisual"
    visual.set_script(CHARACTER_VISUAL_SCRIPT)
    actor.add_child(visual)
    await get_tree().process_frame
    assert(bool(visual.get("external_model_active")), "Shared humanoid model must load")
    visual.call("apply_official_uniform", army)
    await get_tree().process_frame
    assert(bool(visual.get("official_uniform_active")), "Army uniform must attach to the shared rig")
    assert(visual.find_child("MissionVest", true, false) != null, "Army field mission must have a visible mission vest")
    visual.call("apply_official_uniform", civilian)
    await get_tree().process_frame
    assert(not bool(visual.get("official_uniform_active")), "Civilian transition must remove official layers")
    visual.call("apply_official_uniform", guard)
    await get_tree().process_frame
    assert(bool(visual.get("official_uniform_active")), "Guard uniform must restore after civilian transition")
    print("PASS: faction-specific uniforms, rank/unit/assignment/mission separation, duty/leave transitions, and rig attachment")
    get_tree().quit(0)
