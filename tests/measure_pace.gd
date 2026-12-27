extends SceneTree
## A simple bot plays from the start and prints when the smithy and the upgrades are reached.
## Run: godot --headless --fixed-fps 60 --script res://tests/measure_pace.gd

const LIMIT: float = 1500.0

var _time: float = 0.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(4)
	SaveGame.path = "user://pace_save.json"
	SaveGame.erase()
	var world: World = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	var player: Player = world.get_node("Player")
	var wallet: Wallet = world.get_node("Wallet")
	var site: BuildSite = world.get_node("SmithySite")
	var shop: Node3D = world.get_node("Shop")
	var upgrades: Upgrades = world.get_node("Upgrades")
	var selling: bool = false
	var reported: bool = false
	while _time < LIMIT:
		var backpack: Backpack = player.backpack
		if not backpack.has_space():
			selling = true
		elif backpack.count() == 0 and (world.get_node("Coins") as CoinFlow).pending == 0:
			selling = false
		var goal: Vector3 = player.global_position
		if selling:
			goal = shop.global_position
		elif not site.is_built and wallet.coins >= site.data.cost - site.paid_coins:
			goal = site.global_position
		else:
			goal = _nearest_tree(player.global_position)
		_steer(player.global_position, goal, 0.4 if selling or goal == site.global_position else 1.3)
		if site.is_built:
			if not reported:
				reported = true
				print("Schmiede nach %.0f s" % _time)
			for upgrade: UpgradeData in upgrades.available:
				if not selling and upgrades.buy(upgrade):
					print("%s Stufe %d nach %.0f s" % [upgrade.id, upgrades.level(upgrade), _time])
			if upgrades.available.all(upgrades.is_maxed):
				break
		await process_frame
		_time += 1.0 / 60.0
	_steer(Vector3.ZERO, Vector3.ZERO, 1.0)
	SaveGame.erase()
	quit()


func _nearest_tree(from: Vector3) -> Vector3:
	var best: Vector3 = from
	var best_distance: float = INF
	for node: Node in get_nodes_in_group(Harvestable.GROUP):
		var tree: Harvestable = node as Harvestable
		if tree.can_harvest() and tree.global_position.distance_to(from) < best_distance:
			best = tree.global_position
			best_distance = tree.global_position.distance_to(from)
	return best


func _steer(from: Vector3, to: Vector3, stop_at: float) -> void:
	var way: Vector3 = to - from
	var move: Vector2 = Vector2(way.x, way.z)
	move = Vector2.ZERO if move.length() < stop_at else move.normalized()
	# A slow circle helps to slip past trunks and bushes.
	move = move.rotated(sin(_time * 1.3) * 0.7)
	for pair: Array in [["move_left", -move.x], ["move_right", move.x], ["move_up", -move.y], ["move_down", move.y]]:
		if pair[1] > 0.0:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])
