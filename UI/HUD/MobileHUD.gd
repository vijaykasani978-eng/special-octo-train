extends CanvasLayer

@onready var stats_label: Label = $TopBar/StatsLabel
@onready var notify_label: Label = $NotifyLabel
@onready var profile_panel: Panel = $ProfilePanel
@onready var profile_text: Label = $ProfilePanel/ProfileText

var farm_manager: Node = null
var player: Node = null

func _ready() -> void:
	profile_panel.visible = false
	farm_manager = get_parent()
	if farm_manager:
		farm_manager.stats_updated.connect(_on_stats_updated)
		farm_manager.chicken_inspected.connect(_on_chicken_inspected)
		farm_manager.notification_sent.connect(_on_notification)
		player = farm_manager.get_node_or_null("Player")

func _on_stats_updated(money_val: int, feed_val: int, eggs_val: int, time_str: String) -> void:
	stats_label.text = "₹%d  |  Feed: %d  |  Eggs: %d  |  Time: %s" % [money_val, feed_val, eggs_val, time_str]

func _on_notification(msg: String) -> void:
	notify_label.text = msg

func _on_chicken_inspected(chicken_node: Node) -> void:
	if chicken_node == null or chicken_node.data == null:
		profile_panel.visible = false
		return
	var d = chicken_node.data
	var egg_status = "Ready!" if chicken_node.has_egg else "None"
	profile_text.text = "%s (%s)\nBreed: %s | Grade: %s\nHeight: %.1f cm | Weight: %.1f kg\nHunger: %d%% | Egg: %s" % [
		d.chicken_name, d.id, d.breed, d.grade, d.height_cm, d.weight_kg, int(d.hunger), egg_status
	]
	profile_panel.visible = true

func _set_move(vec: Vector2) -> void:
	if player:
		player.move_input = vec

func _on_up_down() -> void: _set_move(Vector2(0, -1))
func _on_down_down() -> void: _set_move(Vector2(0, 1))
func _on_left_down() -> void: _set_move(Vector2(-1, 0))
func _on_right_down() -> void: _set_move(Vector2(1, 0))
func _on_dir_up() -> void: _set_move(Vector2.ZERO)

func _on_feed_pressed() -> void:
	if farm_manager: farm_manager.feed_selected_chicken()

func _on_egg_pressed() -> void:
	if farm_manager: farm_manager.collect_egg_from_selected()

func _on_buy_feed_pressed() -> void:
	if farm_manager: farm_manager.buy_feed_bag()

func _on_sell_eggs_pressed() -> void:
	if farm_manager: farm_manager.sell_all_eggs()

func _on_save_pressed() -> void:
	if farm_manager: farm_manager.save_game()

