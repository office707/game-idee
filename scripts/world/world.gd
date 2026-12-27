class_name World
extends Node3D
## Places the trees, connects the systems and saves the game.

const AUTOSAVE_SECONDS: float = 5.0

@export var tree_scene: PackedScene
@export var tree_count: int = 24
@export var island_radius: float = 13.0
@export var tree_spacing: float = 2.75
@export var layout_seed: int = 7
## Middle line of the cobbled path, as x and z.
@export var path: PackedVector2Array
## Every resource that can lie on the stack, needed for loading.
@export var resource_types: Array[ResourceType] = []

@onready var _player: Player = $Player
@onready var _camera: FollowCamera = $Camera
@onready var _items: ItemFlow = $Items
@onready var _wallet: Wallet = $Wallet
@onready var _coins: CoinFlow = $Coins
@onready var _upgrades: Upgrades = $Upgrades
@onready var _feedback: Feedback = $Feedback
@onready var _shop: Shop = $Shop
@onready var _pile: MoneyPile = $MoneyPile
@onready var _table: Node3D = $Shop/Table
@onready var _customers: CustomerQueue = $Customers
@onready var _sites: Array[BuildSite] = [$StallSite, $SellerSite, $FlowerSite, $SmithySite]
@onready var _ground: MeshInstance3D = $Ground
@onready var _decor: GardenDecor = $Decor
@onready var _hud: Hud = $UI/Hud
@onready var _upgrade_panel: UpgradePanel = $UI/UpgradePanel
@onready var _settings: SettingsPanel = $UI/Settings

var _save_wait: float = AUTOSAVE_SECONDS
var _restarting: bool = false


func _ready() -> void:
	_items.setup(_player, _player.backpack, _player.stats.pickup_range)
	_coins.setup(_items, _wallet, _player)
	_pile.setup(_items, _coins, _player)
	_customers.setup(_items, _route_in(), _route_out())
	_shop.setup(_player.backpack, _items, _customers, resource_types)
	_upgrades.setup(_player.stats, _wallet)
	_upgrade_panel.setup(_upgrades, _wallet)
	for site: BuildSite in _sites:
		site.setup(_player, _wallet, _coins)

	_connect_ui()
	_connect_feedback()
	_build_border()
	_build_garden()
	_load()
	_open_sites(false)
	_hud.show_stack(_player.backpack.count(), _player.backpack.capacity())
	_hud.show_coins(_wallet.coins)


func _process(delta: float) -> void:
	_save_wait -= delta
	if _save_wait <= 0.0:
		save()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST] and is_node_ready():
		save()


func save() -> void:
	if _restarting:
		return
	_save_wait = AUTOSAVE_SECONDS
	var stack: Array[String] = []
	for type: ResourceType in _player.backpack.contents():
		stack.append(String(type.id))
	var stock: Dictionary = {}
	for type: ResourceType in resource_types:
		stock[String(type.id)] = _shop.stock(type)
	var buildings: Dictionary = {}
	for site: BuildSite in _sites:
		buildings[String(site.data.id)] = {"paid": site.paid_coins, "built": site.is_built}
	var levels: Dictionary = {}
	for id: StringName in _upgrades.levels:
		levels[String(id)] = _upgrades.levels[id]
	SaveGame.write({
		"coins": _wallet.coins + _coins.pending + _pile.amount,
		"stock": stock,
		"stack": stack,
		"buildings": buildings,
		"upgrades": levels,
		"sound": _feedback.sound_on,
		"vibration": _feedback.vibration_on,
	})


func _load() -> void:
	var data: Dictionary = SaveGame.read()
	if data.is_empty():
		return
	_wallet.coins = int(data.get("coins", 0))
	_upgrades.restore(data.get("upgrades", {}))
	_feedback.sound_on = bool(data.get("sound", true))
	_feedback.vibration_on = bool(data.get("vibration", true))
	var buildings: Dictionary = data.get("buildings", {})
	for site: BuildSite in _sites:
		var saved: Dictionary = buildings.get(String(site.data.id), {})
		site.restore(int(saved.get("paid", 0)), bool(saved.get("built", false)))
	var stock: Dictionary = data.get("stock", {})
	for type: ResourceType in resource_types:
		for i: int in int(stock.get(String(type.id), 0)):
			_shop.restore(type)
	for id: String in data.get("stack", []):
		for type: ResourceType in resource_types:
			if type.id == StringName(id) and _player.backpack.has_space():
				_player.backpack.restore(type, _items.spawn(type))


func _restart() -> void:
	_restarting = true
	SaveGame.erase()
	get_tree().reload_current_scene()


func _connect_ui() -> void:
	_player.backpack.changed.connect(_hud.show_stack)
	_player.backpack.changed.connect(_camera.set_stack)
	_wallet.changed.connect(_hud.show_coins)
	_upgrades.changed.connect(_player.backpack.refresh)
	_upgrades.bought.connect(func(_upgrade: UpgradeData) -> void: save())
	for site: BuildSite in _sites:
		site.raised.connect(_on_raised)
		site.visited.connect(func(_data: BuildingData, inside: bool) -> void: _upgrade_panel.set_open(inside))
	_hud.settings_pressed.connect(func() -> void: _settings.open(_feedback.sound_on, _feedback.vibration_on))
	_settings.changed.connect(_on_settings_changed)
	_settings.restart_confirmed.connect(_restart)


func _connect_feedback() -> void:
	_items.picked_up.connect(func() -> void: _feedback.play(&"pickup", 1.0 + _player.backpack.count() * 0.03))
	_player.harvester.blocked.connect(func() -> void: _feedback.play(&"full"))
	_shop.stocked.connect(func(number: int) -> void: _feedback.play(&"sell", minf(1.0 + number * 0.05, 2.2)))
	_shop.handed_over.connect(func() -> void: _feedback.play(&"pickup", 1.3))
	_coins.coin_arrived.connect(func() -> void: _feedback.play(&"coin", randf_range(0.95, 1.1)))
	_customers.paid.connect(func(_amount: int, _from: Vector3) -> void: _feedback.play(&"happy"))
	_customers.paid.connect(_pile.add)
	_upgrade_panel.refused.connect(func() -> void: _feedback.play(&"full"))
	_upgrades.bought.connect(func(_upgrade: UpgradeData) -> void: _celebrate(&"upgrade"))
	for site: BuildSite in _sites:
		site.paid.connect(func(left: int) -> void: _feedback.play(&"pay", 1.8 - 0.8 * left / site.data.cost))


func _celebrate(sound: StringName) -> void:
	_feedback.play(sound)
	_feedback.vibrate(60)


## Applies what a building changes, both when built and when loaded.
func _on_raised(site: BuildSite, building: Node3D, just_now: bool) -> void:
	var data: BuildingData = site.data
	_customers.speed_up(data.customer_factor)
	if data.new_ware:
		_customers.add_ware(data.new_ware)
	if data.staffs_shop:
		_shop.staffed = true
	if data.id == &"stall":
		_table.hide()
	for node: Node in building.find_children("*", "Harvestable", true, false):
		_connect_harvestable(node as Harvestable)
	if just_now:
		_celebrate(&"build")
		_open_sites(true)
		save()


## Shows every field whose required building stands.
func _open_sites(animated: bool) -> void:
	for site: BuildSite in _sites:
		var ready: bool = site.data.requires.is_empty()
		for other: BuildSite in _sites:
			ready = ready or (other.is_built and other.data.id == site.data.requires)
		if ready or site.is_built:
			site.open(animated)


func _connect_harvestable(harvestable: Harvestable) -> void:
	harvestable.harvested.connect(_items.drop)
	harvestable.struck.connect(_on_struck.bind(harvestable.data.hits > 1))


func _on_struck(felled: bool, heavy: bool) -> void:
	if not heavy:
		_feedback.play(&"pickup", randf_range(0.8, 0.95))
		return
	_feedback.play(&"chop", randf_range(0.92, 1.08))
	_feedback.vibrate(12)
	if felled:
		_feedback.play(&"fall", randf_range(0.95, 1.1))


func _on_settings_changed(sound: bool, vibration: bool) -> void:
	_feedback.sound_on = sound
	_feedback.vibration_on = vibration
	_feedback.play(&"tap")
	save()


func _build_garden() -> void:
	var material: ShaderMaterial = _ground.material_override
	material.set_shader_parameter(&"path", path)
	material.set_shader_parameter(&"path_points", path.size())
	material.set_shader_parameter(&"plaza", Vector3(_shop.position.x + 0.6, _shop.position.z - 0.9, 3.9))
	var reserved: Array[Vector3] = [
		Vector3(_player.position.x, _player.position.z + 1.6, 2.4),
		Vector3(_shop.position.x, _shop.position.z - 1.0, 2.7),
	]
	for i: int in _customers.places:
		var place: Vector3 = _customers.position + _customers.spacing * i
		reserved.append(Vector3(place.x, place.z, 0.8))
	reserved.append(Vector3(_pile.position.x, _pile.position.z, 1.2))
	for site: BuildSite in _sites:
		# Also in front of the field, where a tree would hide it from the camera.
		reserved.append(Vector3(site.position.x, site.position.z + 0.9, 2.3))
		var middle: Vector3 = site.position + site.place
		reserved.append(Vector3(middle.x, middle.z, site.keep_free))
	reserved.append_array(_decor.line_path(path, reserved))
	reserved.append_array(_place_trees(reserved))
	_decor.build(island_radius, reserved, _path_distance, layout_seed)


## Returns the taken places as x, z and radius.
func _place_trees(reserved: Array[Vector3]) -> Array[Vector3]:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = layout_seed
	var spots: Array[Vector3] = []
	for attempt: int in 4000:
		if spots.size() >= tree_count:
			break
		var angle: float = rng.randf() * TAU
		var spot: Vector3 = Vector3(cos(angle), 0.0, sin(angle)) * sqrt(rng.randf()) * (island_radius - 1.8)
		if _path_distance(spot) < 1.7:
			continue
		if reserved.any(func(r: Vector3) -> bool: return Vector2(spot.x - r.x, spot.z - r.y).length() < r.z + 1.0):
			continue
		if spots.any(func(other: Vector3) -> bool: return other.distance_to(spot) < tree_spacing):
			continue
		spots.append(spot)
		var tree: Harvestable = tree_scene.instantiate() as Harvestable
		tree.position = spot
		tree.rotation.y = rng.randf() * TAU
		tree.scale = Vector3.ONE * rng.randf_range(0.9, 1.15)
		add_child(tree)
		_connect_harvestable(tree)
	var taken: Array[Vector3] = []
	for spot: Vector3 in spots:
		taken.append(Vector3(spot.x, spot.z, 0.75))
	return taken


func _path_distance(at: Vector3) -> float:
	var spot: Vector2 = Vector2(at.x, at.z)
	var best: float = INF
	for i: int in path.size() - 1:
		best = minf(best, spot.distance_to(Geometry2D.get_closest_point_to_segment(spot, path[i], path[i + 1])))
	return best


## Customers come along the path from the left as far as the stall ...
func _route_in() -> Array[Vector3]:
	var route: Array[Vector3] = []
	for point: Vector2 in path:
		if point.x < _customers.position.x:
			route.append(Vector3(point.x, 0.0, point.y))
	return route


## ... and leave to the same side, so they do not cross the selling field.
func _route_out() -> Array[Vector3]:
	var route: Array[Vector3] = _route_in()
	route.reverse()
	for i: int in route.size():
		route[i] += Vector3(0.0, 0.0, 0.55)
	return route


## Invisible walls keep the player on the island.
func _build_border() -> void:
	var body: StaticBody3D = StaticBody3D.new()
	const SIDES: int = 28
	var width: float = TAU * (island_radius + 0.5) / SIDES * 1.1
	for i: int in SIDES:
		var angle: float = TAU * i / SIDES
		var box: BoxShape3D = BoxShape3D.new()
		box.size = Vector3(width, 3.0, 1.0)
		var shape: CollisionShape3D = CollisionShape3D.new()
		shape.shape = box
		shape.position = Vector3(sin(angle), 0.0, cos(angle)) * (island_radius + 0.3) + Vector3.UP
		shape.rotation.y = angle
		body.add_child(shape)
	add_child(body)
