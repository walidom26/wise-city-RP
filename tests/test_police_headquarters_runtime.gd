extends Node

const MAIN_SCENE = preload("res://scenes/main.tscn")

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	var main := MAIN_SCENE.instantiate()
	add_child(main)
	await get_tree().process_frame
	main.call("_enter_interior", "مركز الشرطة", "Police", Vector3(14, 0, 14))
	await get_tree().process_frame
	var points: Array = main.get("police_hq_points")
	assert(points.size() >= 18, "Expected at least 18 functional HQ interaction markers")
	var hq_root: Node3D = main.get("interior_root")
	assert(is_instance_valid(hq_root), "Police HQ interior root must exist")
	for floor_index in range(4):
		assert(hq_root.has_node("HQ_Floor_%d" % floor_index), "Missing physical floor %d" % floor_index)
	var has_elevator := false
	var has_missions := false
	var has_garage := false
	var has_exit := false
	for point in points:
		has_elevator = has_elevator or point.get("action") == "elevator"
		has_missions = has_missions or point.get("action") == "missions"
		has_garage = has_garage or point.get("action") == "garage"
		has_exit = has_exit or point.get("action") == "exit"
	assert(has_elevator, "Elevator interaction markers missing")
	assert(has_missions, "Police task interaction marker missing")
	assert(has_garage, "Vehicle garage interaction marker missing")
	assert(has_exit, "HQ exit interaction marker missing")
	print("PASS: runtime HQ build creates four floors, service markers, elevator and police garage")
	get_tree().quit(0)
