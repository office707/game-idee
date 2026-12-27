extends SceneTree
## Headless checks: plays the real scene through the same input actions as a person.

var _failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(1)
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _seconds(0.2)
	var player: Player = main.get_node("Player")
	var items: ItemFlow = main.get_node("Items")
	var pad: Node3D = main.get_node("DropPad")
	var backpack: Backpack = player.backpack
	var trees: Array[Node] = get_nodes_in_group(Harvestable.GROUP)
	_check(trees.size() == main.tree_count, "all trees placed (%d)" % trees.size())

	Input.action_press("move_right")
	await _seconds(0.5)
	Input.action_release("move_right")
	_check(player.position.x > 1.0, "player walks right")
	await _seconds(0.4)
	_check(player.velocity.is_zero_approx(), "player stops")

	var tree: Harvestable = trees[0]
	player.global_position = tree.global_position + Vector3(1.2, 0.0, 0.0)
	await _seconds(3.5)
	_check(backpack.count() >= tree.data.amount, "one tree fills %d slots" % backpack.count())
	_check(not tree.can_harvest(), "felled tree is gone")

	for node: Node in trees:
		if not backpack.has_space():
			break
		player.global_position = (node as Harvestable).global_position + Vector3(1.2, 0.0, 0.0)
		await _seconds(3.0)
	_check(backpack.count() == backpack.capacity(), "stack stops at capacity (%d)" % backpack.count())
	_check(items.ground_count() == 2, "surplus stays on the ground (%d)" % items.ground_count())

	var nodes_before: int = items.get_child_count()
	player.global_position = pad.global_position
	await _seconds(2.0)
	_check(backpack.count() == 0, "drop pad empties the stack")
	await _seconds(tree.data.regrow_seconds)
	_check(tree.can_harvest(), "tree grows back")

	player.global_position = tree.global_position + Vector3(1.2, 0.0, 0.0)
	await _seconds(3.0)
	_check(backpack.count() >= 3, "regrown tree can be harvested")
	_check(items.get_child_count() == nodes_before, "item nodes are reused")

	Input.action_press("move_left")
	await _seconds(8.0)
	Input.action_release("move_left")
	_check(player.position.length() < main.island_radius + 0.5, "player stays on the island")

	await _check_joystick(main.get_node("UI/Joystick"))
	print("%d Fehler" % _failures)
	main.free()
	quit(1 if _failures > 0 else 0)


func _check_joystick(joystick: ThumbJoystick) -> void:
	var touch: InputEventScreenTouch = InputEventScreenTouch.new()
	touch.position = Vector2(300, 900)
	touch.pressed = true
	joystick._input(touch)
	var drag: InputEventScreenDrag = InputEventScreenDrag.new()
	drag.position = Vector2(300, 700)
	joystick._input(drag)
	await process_frame
	_check(Input.get_vector("move_left", "move_right", "move_up", "move_down").y < -0.9, "joystick pushes up")
	touch.pressed = false
	joystick._input(touch)
	await process_frame
	_check(Input.get_vector("move_left", "move_right", "move_up", "move_down").is_zero_approx(), "joystick releases")


func _seconds(amount: float) -> void:
	await create_timer(amount).timeout


func _check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "ERROR: ") + what)
	if not ok:
		_failures += 1
