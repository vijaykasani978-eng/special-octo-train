extends Node3D

# Economy & Resources (Indian Rupees ₹)
var money: int = 5000
var feed_bags: int = 5
var eggs_collected: int = 0
var farm_level: int = 1
var farm_reputation: int = 10

# Environment & Day/Night Cycle
@export var day_duration_seconds: float = 300.0 # 5 minutes per full day
var time_of_day: float = 0.25 # Starts at morning (0.0 = midnight, 0.25 = 6 AM, 0.5 = noon)

@onready var sun_light: DirectionalLight3D = $SunLight
@onready var chickens_container: Node3D = $ChickensContainer

var selected_chicken: Node = null
const SAVE_PATH: String = "user://poultry_farm_save.json"

signal stats_updated(money_val: int, feed_val: int, eggs_val: int, time_str: String)
signal chicken_inspected(chicken_node: Node)
signal notification_sent(message: String)

func _ready() -> void:
	load_game()
	_emit_ui_update()

func _process(delta: float) -> void:
	# Advance Day/Night Cycle
	time_of_day += delta / day_duration_seconds
	if time_of_day >= 1.0:
		time_of_day -= 1.0
	_update_sun_lighting()

func _update_sun_lighting() -> void:
	if sun_light:
		# Rotate sun smoothly across the sky
		var sun_angle = (time_of_day - 0.25) * TAU
		sun_light.rotation.x = -sin(sun_angle) * (PI * 0.45)
		sun_light.rotation.y = cos(sun_angle) * 0.5
		
		# Dim light at night
		var daylight = clamp(sin(sun_angle) * 1.5, 0.05, 1.2)
		sun_light.light_energy = daylight

func get_formatted_time() -> String:
	var total_minutes = int(time_of_day * 24.0 * 60.0)
	var hours = (total_minutes / 60) % 24
	var minutes = total_minutes % 60
	return "%02d:%02d" % [hours, minutes]

# --- FARM ACTIONS ---

func buy_feed_bag() -> void:
	var cost = 250
	if money >= cost:
		money -= cost
		feed_bags += 5
		emit_signal("notification_sent", "Bought 5 Feed Bags for ₹250")
		_emit_ui_update()
	else:
		emit_signal("notification_sent", "Not enough ₹! Need ₹250.")

func feed_selected_chicken() -> void:
	if selected_chicken == null:
		emit_signal("notification_sent", "Tap a chicken first to select it.")
		return
	if feed_bags <= 0:
		emit_signal("notification_sent", "Out of feed! Buy more feed.")
		return
	
	feed_bags -= 1
	selected_chicken.feed(40.0)
	emit_signal("notification_sent", "Fed " + selected_chicken.data.chicken_name + "!")
	emit_signal("chicken_inspected", selected_chicken)
	_emit_ui_update()

func collect_egg_from_selected() -> void:
	if selected_chicken == null:
		emit_signal("notification_sent", "Select a chicken to check for eggs.")
		return
	if selected_chicken.has_egg:
		selected_chicken.has_egg = false
		eggs_collected += 1
		emit_signal("notification_sent", "Collected 1 fresh egg from " + selected_chicken.data.chicken_name + "!")
		emit_signal("chicken_inspected", selected_chicken)
		_emit_ui_update()
	else:
		emit_signal("notification_sent", selected_chicken.data.chicken_name + " has no egg right now.")

func sell_all_eggs() -> void:
	if eggs_collected <= 0:
		emit_signal("notification_sent", "No eggs to sell.")
		return
	var earnings = eggs_collected * 15 # ₹15 per farm egg
	money += earnings
	emit_signal("notification_sent", "Sold " + str(eggs_collected) + " eggs for ₹" + str(earnings) + "!")
	eggs_collected = 0
	_emit_ui_update()

func select_chicken(chicken_node: Node) -> void:
	selected_chicken = chicken_node
	emit_signal("chicken_inspected", chicken_node)

func _emit_ui_update() -> void:
	emit_signal("stats_updated", money, feed_bags, eggs_collected, get_formatted_time())

# --- SAVE & LOAD SYSTEM ---

func save_game() -> void:
	var chickens_data = []
	if chickens_container:
		for child in chickens_container.get_children():
			if child.has_method("to_dict"):
				chickens_data.append(child.to_dict())

	var save_dict = {
		"money": money,
		"feed_bags": feed_bags,
		"eggs_collected": eggs_collected,
		"time_of_day": time_of_day,
		"chickens": chickens_data
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_dict))
		emit_signal("notification_sent", "Game Saved Successfully!")

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			money = parsed.get("money", 5000)
			feed_bags = parsed.get("feed_bags", 5)
			eggs_collected = parsed.get("eggs_collected", 0)
			time_of_day = parsed.get("time_of_day", 0.25)

