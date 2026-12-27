extends SceneTree
## Headless checks: plays the real scene through the same input actions as a person.

var _failures: int = 0
var _saved_coins: int
var _saved_stock: int
var _saved_stack: Array


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(1)
	# Without an argument everything runs, tests/check.sh runs both parts side by side.
	var parts: PackedStringArray = OS.get_cmdline_user_args()
	SaveGame.path = "user://test_save_%d.json" % OS.get_process_id()
	SaveGame.erase()
	if parts.is_empty() or parts.has("collecting"):
		await _test_collecting()
	if parts.is_empty() or parts.has("economy"):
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
	var shop: Shop = world.get_node("Shop")
	_check(backpack.count() == 0 and shop.stock(tree.data.resource) == 10, "goods lie on the counter")
	_check(wallet.coins == 0, "no money without customers")

	await _seconds(tree.data.regrow_seconds)
	_check(tree.can_harvest(), "tree grows back")
	player.global_position = tree.global_position + Vector3(1.2, 0.0, 0.0)
	await _seconds(3.0)
	_check(backpack.count() >= 3, "regrown tree can be harvested")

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
	var shop: Shop = world.get_node("Shop")
	var pile: MoneyPile = world.get_node("MoneyPile")
	var upgrades: Upgrades = world.get_node("Upgrades")
	var panel: UpgradePanel = world.get_node("UI/UpgradePanel")
	var wood: ResourceType = world.resource_types[0]
	var flower: ResourceType = world.resource_types[1]
	var stall: BuildSite = world.get_node("StallSite")
	var seller: BuildSite = world.get_node("SellerSite")
	var flowers: BuildSite = world.get_node("FlowerSite")
	var smithy: BuildSite = world.get_node("SmithySite")
	_check(stall.is_open and not seller.is_open and not flowers.is_open and not smithy.is_open, "only the stall can be built at first")

	await _seconds(12.0)
	var customer: Customer = customers.current_buyer()
	var bills: Array[int] = []
	customers.paid.connect(func(amount: int, _from: Vector3) -> void: bills.append(amount))
	_check(customer != null and customer.wanted == wood, "a customer waits and wants wood")
	for i: int in 10:
		player.backpack.restore(wood, items.spawn(wood))
	player.global_position = shop.global_position
	await _seconds(1.6)
	player.global_position = Vector3(0.0, 0.0, 4.5)
	await _seconds(1.0)
	var left: int = shop.stock(wood)
	await _seconds(3.0)
	_check(shop.stock(wood) == left and left > 0, "nobody serves while the player is away")
	customers.set_process(false)
	var wanted: int = customer.amount
	player.global_position = shop.global_position
	await _seconds(4.0)
	_check(bills.size() > 0 and bills[0] == wanted * wood.price, "customer pays %d coins for %d wood" % [bills[0] if bills else 0, wanted])
	var earned: int = 0
	for bill: int in bills:
		earned += bill
	_check(pile.amount == earned, "all payments lie on the pile (%d)" % earned)
	player.global_position = pile.global_position
	await _seconds(1.5)
	_check(pile.amount == 0 and wallet.coins == earned, "player picks up the money")
	await _seconds(6.0)
	_check(not is_instance_valid(customer), "served customer leaves")
	var nodes_before: int = items.get_child_count()
	for i: int in wanted:
		items.release(wood, items.spawn(wood))
	var again: Array[Node3D] = []
	for i: int in wanted:
		again.append(items.spawn(wood))
	_check(items.get_child_count() == nodes_before, "sold item nodes are reused")
	for node: Node3D in again:
		items.release(wood, node)
	pile.add(100, pile.global_position)
	await _seconds(9.0)
	_check(wallet.coins == earned + 100 and pile.amount == 0, "a big pile loses no coins (%d)" % wallet.coins)

	wallet.coins = 5
	player.global_position = stall.global_position
	await _seconds(2.0)
	_check(not stall.is_built and stall.paid_coins == 5 and wallet.coins == 0, "part payment stays on the field")
	for site: BuildSite in [stall, seller, flowers, smithy]:
		player.global_position = Vector3(0.0, 0.0, 4.5)
		await _seconds(0.6)
		_check(site.is_open, "field for %s appears" % site.data.id)
		wallet.coins = site.data.cost - site.paid_coins + 40
		player.global_position = site.global_position
		await _seconds(4.0)
		_check(site.is_built, "%s is built" % site.data.id)
	_check(wallet.coins == 40, "rest of the money stays (%d)" % wallet.coins)
	_check(panel.visible, "upgrade panel opens at the smithy")
	_check(shop.staffed, "seller works")

	var speed: UpgradeData = upgrades.available[0]
	var capacity: UpgradeData = upgrades.available[1]
	_check(upgrades.buy(speed) and is_equal_approx(player.stats.move_speed, speed.values[0]), "speed upgrade works")
	_check(not upgrades.buy(capacity), "no upgrade without money")
	wallet.coins = 100
	_check(upgrades.buy(capacity) and player.backpack.capacity() == int(capacity.values[0]), "capacity upgrade works")
	_check((load("res://data/player_stats.tres") as PlayerStats).capacity == 10, "data files stay untouched")

	customers.set_process(true)
	# The next customer may want either of the two goods.
	for i: int in 8:
		shop.restore(wood)
		shop.restore(flower)
	var bills_before: int = bills.size()
	player.global_position = flowers.global_position + flowers.place
	await _seconds(9.0)
	_check(not panel.visible, "upgrade panel closes when leaving")
	_check(player.backpack.contents().has(flower), "flowers can be picked")
	await _seconds(6.0)
	_check(bills.size() > bills_before, "seller serves without the player")

	while player.backpack.take_top(func(_type: ResourceType) -> bool: return true):
		pass
	for i: int in 3:
		player.backpack.restore(wood, items.spawn(wood))
	player.global_position = Vector3(0.0, 0.0, 4.5)
	customers.set_process(false)
	await _seconds(1.0)
	_saved_coins = wallet.coins + pile.amount
	_saved_stock = shop.stock(wood)
	_saved_stack = player.backpack.contents()
	world.save()
	world.free()


func _test_saving() -> void:
	var world: World = _open_world(false)
	await _seconds(0.2)
	var player: Player = world.get_node("Player")
	var shop: Shop = world.get_node("Shop")
	_check((world.get_node("Wallet") as Wallet).coins == _saved_coins, "coins are loaded")
	_check((world.get_node("SmithySite") as BuildSite).is_built and shop.staffed, "buildings and seller are loaded")
	_check(shop.stock(world.resource_types[0]) == _saved_stock, "goods on the counter are loaded")
	_check(_saved_stack.size() >= 3 and player.backpack.contents() == _saved_stack and player.backpack.capacity() == 14, "stack and upgrades are loaded")
	world.free()
	_write_save("{ broken")
	_check(SaveGame.read().is_empty(), "broken save file is ignored")
	_write_save('{"version": 1, "coins": 7, "buildings": {"smithy": {"paid": 100, "built": true}}}')
	world = _open_world(false)
	await _seconds(0.2)
	_check((world.get_node("Wallet") as Wallet).coins == 7 and (world.get_node("Shop") as Shop).staffed, "save files of the first version still load")
	_check((world.get_node("FlowerSite") as BuildSite).is_open, "old save files can go on building")
	world.free()


func _write_save(text: String) -> void:
	var file: FileAccess = FileAccess.open(SaveGame.path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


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
