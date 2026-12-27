extends SceneTree
## A simple bot plays from the start and prints when buildings and upgrades are reached.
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
	var sites: Array[BuildSite] = [world.get_node("StallSite"), world.get_node("SellerSite"), world.get_node("FlowerSite"), world.get_node("SmithySite")]
	for each: BuildSite in sites:
		each.raised.connect(func(done: BuildSite, _node: Node3D, _now: bool) -> void: print("%s nach %.0f s" % [done.data.id, _time]))
	var shop: Shop = world.get_node("Shop")
	var pile: MoneyPile = world.get_node("MoneyPile")
	var upgrades: Upgrades = world.get_node("Upgrades")
	var working: bool = false
	while _time < LIMIT:
		var backpack: Backpack = player.backpack
		var next: BuildSite = null
		for each: BuildSite in sites:
			if next == null and not each.is_built:
				next = each
		var goods: int = 0
		for type: ResourceType in world.resource_types:
			goods += shop.stock(type)
		if not backpack.has_space():
			working = true
		elif backpack.count() == 0 and (goods == 0 or shop.staffed):
			working = false
		var goal: Vector3 = shop.global_position
		var near: float = 0.4
		if next and wallet.coins >= next.data.cost - next.paid_coins:
			goal = next.global_position
		elif pile.amount >= 6:
			goal = pile.global_position
		elif not working:
			goal = _nearest_plant(player.global_position, shop, world.resource_types)
			near = 1.3
		_steer(player.global_position, goal, near)
		if next == null:
			for upgrade: UpgradeData in upgrades.available:
				if upgrades.buy(upgrade):
					print("%s Stufe %d nach %.0f s" % [upgrade.id, upgrades.level(upgrade), _time])
			if upgrades.available.all(upgrades.is_maxed):
				break
		await process_frame
		_time += 1.0 / 60.0
	_steer(Vector3.ZERO, Vector3.ZERO, 1.0)
	SaveGame.erase()
	quit()


## Prefers the goods that are running out.
func _nearest_plant(from: Vector3, shop: Shop, types: Array[ResourceType]) -> Vector3:
	var best: Vector3 = from
	var best_score: float = INF
	for node: Node in get_nodes_in_group(Harvestable.GROUP):
		var plant: Harvestable = node as Harvestable
		var score: float = plant.global_position.distance_to(from) + shop.stock(plant.data.resource) * 0.8
		if plant.can_harvest() and score < best_score:
			best = plant.global_position
			best_score = score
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
