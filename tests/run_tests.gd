extends SceneTree
## Headless checks: plays the real scene through the same input actions as a person.

var _failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(1)
	SaveGame.path = "user://test_save.json"
	SaveGame.erase()
	await _test_collecting()
	await _test_economy()
	await _test_saving()
	SaveGame.erase()
	# The audio thread runs in real time and needs a moment to let go of the last sounds.
	OS.delay_msec(300)
	await process_frame
	print("%d Fehler" % _failures)
	quit(1 if _failures > 0 else 0)


func _open_world(with_customers: bool) -> World:
	var world: World = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	if not with_customers:
		(world.get_node("Customers") as CustomerQueue).process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(world)
	return world


func _test_collecting() -> void:
	var world: World = _open_world(false)
	await _seconds(0.2)
	var player: Player = world.get_node("Player")
	var items: ItemFlow = world.get_node("Items")
	var wallet: Wallet = world.get_node("Wallet")
	var backpack: Backpack = player.backpack
	var trees: Array[Node] = get_nodes_in_group(Harvestable.GROUP)
	_check(trees.size() == world.tree_count, "all trees placed (%d)" % trees.size())

	var start: float = player.position.x
	Input.action_press("move_right")
	await _seconds(0.5)
	Input.action_release("move_right")
	_check(player.position.x > start + 1.0, "player walks right")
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

	player.global_position = (world.get_node("Shop") as Node3D).global_position
	await _seconds(3.5)
	_check(backpack.count() == 0, "shop takes the whole stack")
	_check(wallet.coins == 10, "merchant pays 1 coin per wood (%d)" % wallet.coins)

	await _seconds(tree.data.regrow_seconds)
	_check(tree.can_harvest(), "tree grows back")
	var nodes_before: int = items.get_child_count()
	player.global_position = tree.global_position + Vector3(1.2, 0.0, 0.0)
	await _seconds(3.0)
	_check(backpack.count() >= 3, "regrown tree can be harvested")
	_check(items.get_child_count() == nodes_before, "item nodes are reused")

	Input.action_press("move_left")
	await _seconds(8.0)
	Input.action_release("move_left")
	_check(player.position.length() < world.island_radius + 0.5, "player stays on the island")
	await _check_joystick(world.get_node("UI/Joystick"))
	world.free()
	SaveGame.erase()


func _test_economy() -> void:
	var world: World = _open_world(true)
	var player: Player = world.get_node("Player")
	var items: ItemFlow = world.get_node("Items")
	var wallet: Wallet = world.get_node("Wallet")
	var customers: CustomerQueue = world.get_node("Customers")
	var site: BuildSite = world.get_node("SmithySite")
	var upgrades: Upgrades = world.get_node("Upgrades")
	var panel: UpgradePanel = world.get_node("UI/UpgradePanel")
	await _seconds(12.0)
	var customer: Customer = customers.find_buyer(world.resource_types[0])
	_check(customer != null, "a customer waits with an order")
	if customer:
		var wanted: int = customer.amount
		for i: int in 10:
			player.backpack.restore(world.resource_types[0], items.spawn(world.resource_types[0]))
		customers.set_process(false)
		player.global_position = (world.get_node("Shop") as Node3D).global_position
		await _seconds(4.5)
		var expected: int = wanted * customers.data.price + 10 - wanted
		_check(wallet.coins == expected, "customer pays more: %d coins for 10 wood" % wallet.coins)
		await _seconds(8.0)
		_check(not is_instance_valid(customer), "served customer leaves")

	wallet.coins = 40
	player.global_position = site.global_position
	await _seconds(3.0)
	_check(not site.is_built and site.paid_coins == 40 and wallet.coins == 0, "part payment stays on the site")
	wallet.coins = site.data.cost
	await _seconds(3.5)
	_check(site.is_built and wallet.coins == 40, "smithy is built, rest of the money stays")
	_check(panel.visible, "upgrade panel opens at the smithy")

	var speed: UpgradeData = upgrades.available[0]
	var capacity: UpgradeData = upgrades.available[1]
	_check(upgrades.buy(speed) and is_equal_approx(player.stats.move_speed, speed.values[0]), "speed upgrade works")
	_check(not upgrades.buy(capacity), "no upgrade without money")
	wallet.coins = 100
	_check(upgrades.buy(capacity) and player.backpack.capacity() == int(capacity.values[0]), "capacity upgrade works")
	_check((load("res://data/player_stats.tres") as PlayerStats).capacity == 10, "data files stay untouched")
	player.global_position = Vector3(0.0, 0.0, 2.7)
	await _seconds(0.6)
	_check(not panel.visible, "upgrade panel closes when leaving")
	for i: int in 3:
		player.backpack.restore(world.resource_types[0], items.spawn(world.resource_types[0]))
	world.save()
	world.free()


func _test_saving() -> void:
	var world: World = _open_world(false)
	await _seconds(0.2)
	var player: Player = world.get_node("Player")
	_check((world.get_node("Wallet") as Wallet).coins == 70, "coins are loaded")
	_check((world.get_node("SmithySite") as BuildSite).is_built, "building is loaded")
	_check(player.backpack.count() == 3 and player.backpack.capacity() == 14, "stack and upgrades are loaded")
	world.free()
	var file: FileAccess = FileAccess.open(SaveGame.path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	_check(SaveGame.read().is_empty(), "broken save file is ignored")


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
