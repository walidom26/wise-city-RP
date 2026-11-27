extends Node

const CHARACTER_VISUAL_SCRIPT = preload("res://scripts/character_visual.gd")
const UNIFORM_REGISTRY = preload("res://scripts/systems/police_uniform_registry.gd")

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	var expected_teams := ["recruit", "patrol", "patrol", "patrol", "fto", "fto", "swat", "swat", "ufs", "command", "command", "command", "command", "command"]
	for rank in range(14):
		var config: Dictionary = UNIFORM_REGISTRY.get_uniform(rank, "", true)
		assert(int(config.rank) == rank, "Rank data was not preserved")
		assert(str(config.team) == expected_teams[rank], "Unexpected team mapping for rank %d" % rank)
		assert(str(config.rank_patch) == "rank_%02d.svg" % rank, "Missing rank badge mapping")
		assert(FileAccess.file_exists("res://assets/police/patches/ranks/" + str(config.rank_patch)), "Rank badge asset missing for rank %d" % rank)
	assert(UNIFORM_REGISTRY.leadership_star_count(13, "") == 3, "Chief must have three stars")
	assert(UNIFORM_REGISTRY.leadership_star_count(12, "") == 2, "First deputy must have two stars")
	assert(UNIFORM_REGISTRY.leadership_star_count(11, "") == 1, "Second deputy must have one star")
	assert(UNIFORM_REGISTRY.team_for_rank(4, "patrol") == "patrol", "A command-assigned patrol member must keep patrol uniform")
	assert(UNIFORM_REGISTRY.team_for_rank(4, "general") == "fto", "General/unassigned rank 4 must keep the default FTO mapping")
	assert(UNIFORM_REGISTRY.team_for_rank(6, "general") == "swat", "General/unassigned rank 6 must keep the default SWAT mapping")
	assert(UNIFORM_REGISTRY.team_for_rank(8, "general") == "ufs", "General/unassigned rank 8 must keep the default UFS mapping")
	assert(UNIFORM_REGISTRY.team_for_rank(4, "fto") == "fto", "Eligible FTO assignment must select FTO uniform")
	assert(UNIFORM_REGISTRY.team_for_rank(6, "swat") == "swat", "Eligible SWAT assignment must select SWAT uniform")
	assert(UNIFORM_REGISTRY.team_for_rank(8, "ufs") == "ufs", "Eligible UFS assignment must select UFS uniform")
	assert(UNIFORM_REGISTRY.team_for_rank(4, "swat") == "fto", "Ineligible specialist assignment must fall back safely")
	assert(str(UNIFORM_REGISTRY.get_uniform(4, "fto", true, "", "light_green").irc_badge) == "lime", "Light-green IRC badge alias must normalize")
	var actor := Node3D.new()
	get_tree().root.add_child(actor)
	var visual := Node3D.new()
	visual.set_script(CHARACTER_VISUAL_SCRIPT)
	actor.add_child(visual)
	await get_tree().process_frame
	assert(bool(visual.get("external_model_active")), "Runtime character GLB did not load")
	var skeleton: Skeleton3D = visual.get("external_skeleton")
	assert(is_instance_valid(skeleton) and skeleton.get_bone_count() >= 40, "Expected the skinned humanoid skeleton")
	for rank in range(14):
		visual.call("apply_police_uniform", rank, "", true, "", "lime" if rank == 4 else "")
		await get_tree().process_frame
		var attachments: Array = visual.get("police_uniform_nodes")
		assert(not attachments.is_empty(), "Uniform attachments missing for rank %d" % rank)
		var chest_found := false
		var sleeve_found := false
		for item in attachments:
			if str(item.name).begins_with("PoliceUniformChestAttachment"):
				chest_found = true
			if str(item.name).begins_with("PoliceUniformLeftSleeveAttachment"):
				sleeve_found = true
		assert(chest_found, "Chest attachment missing for rank %d" % rank)
		assert(sleeve_found, "Moving sleeve attachment missing for rank %d" % rank)
	visual.call("apply_police_uniform", 6, "", true, "", "")
	await get_tree().process_frame
	var helmet := visual.find_child("TacticalHelmet", true, false) as MeshInstance3D
	assert(is_instance_valid(helmet), "SWAT helmet is missing")
	assert(helmet.get_parent() is BoneAttachment3D, "Helmet must follow a skeleton bone, not float in world space")
	assert(str((helmet.get_parent() as BoneAttachment3D).bone_name) == "Head", "Helmet must be attached to the head bone")
	visual.call("set_motion", 7.0, true)
	await get_tree().create_timer(0.35).timeout
	assert(visual.get("police_uniform_nodes").size() >= 7, "Tactical equipment missing during movement")
	visual.call("apply_police_uniform", 6, "", false, "", "")
	await get_tree().process_frame
	assert(visual.get("police_uniform_nodes").is_empty(), "Off-duty gear must be removed from the rig")
	visual.call("clear_police_uniform")
	await get_tree().process_frame
	assert(visual.get("police_uniform_nodes").is_empty(), "Uniform attachments were not cleared")
	visual.call("use_police_generated_model", true)
	await get_tree().process_frame
	assert(bool(visual.get("generated_police_model_active")), "Generated patrol model did not activate")
	var generated_skeleton: Skeleton3D = visual.get("external_skeleton")
	assert(is_instance_valid(generated_skeleton) and generated_skeleton.get_bone_count() >= 40, "Rigged patrol model skeleton is missing")
	assert(generated_skeleton.find_bone("L_Upperarm") >= 0 and generated_skeleton.find_bone("Spine02") >= 0, "Patrol model bones do not match the uniform attachment map")
	visual.call("apply_police_uniform", 1, "", true, "", "")
	await get_tree().process_frame
	assert(visual.find_child("PoliceChestUnitPatch", true, false) != null, "Generated patrol chest insignia is missing")
	assert(visual.find_child("PoliceSleeveRankPatch", true, false) != null, "Generated patrol sleeve rank patch is missing")
	assert(visual.find_child("DutyBelt", true, false) == null, "Generated model must not receive a duplicate duty belt")
	visual.call("set_motion", 7.0, true)
	var thigh_bone := generated_skeleton.find_bone("L_Thigh")
	var pose_before: Quaternion = generated_skeleton.get_bone_pose_rotation(thigh_bone)
	await get_tree().create_timer(0.18).timeout
	var pose_after: Quaternion = generated_skeleton.get_bone_pose_rotation(thigh_bone)
	assert(pose_before.angle_to(pose_after) > 0.005, "Generated model did not follow the existing movement animation")
	visual.call("use_police_generated_model", false)
	await get_tree().process_frame
	assert(not bool(visual.get("generated_police_model_active")), "Generated patrol model did not restore the default character")
	assert(is_instance_valid(visual.get("external_skeleton")), "Default character was not restored")
	print("PASS: rank/team mapping 0–13, badges, rigged patrol model swap, compatible bones, patch attachment, no duplicate gear, and restoration")
	get_tree().quit(0)
