extends CanvasLayer
## Practice: the two speed readouts on the right (autoload SFSpeedHud).
##   blue    max_velocity       -- the horizontal speed cap
##   orange  max_fall_velocity  -- the fall speed cap gravity moves toward; holding
##           down grows it in the air / on a wall, touching the floor resets it
## Moved out of the TAS manager (they were part of it in the level editor build)
## so Practice works without TAS. Same places and colours: 75 and 100 px from
## the top. H (handled by Mod API, ModAPI.hud_hidden) hides them with the rest of
## the modded HUD; they also hide while the pause menu is open, where they
## would sit on its Gold counter (ModAPI.pause_menu_open).

var _speed: Label
var _fall: Label


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_speed = _label("SpeedOverlay", Color(0.3, 0.7, 1.0), 75)
	_fall = _label("FallSpeedOverlay", Color(1.0, 0.6, 0.15), 100)


func _label(node_name: String, colour: Color, top: float) -> Label:
	var l := Label.new()
	l.name = node_name
	l.add_theme_color_override("font_color", colour)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 2)
	l.anchor_left = 1.0
	l.anchor_right = 1.0
	l.anchor_top = 0.0
	l.anchor_bottom = 0.0
	l.offset_left = -200
	l.offset_right = -16
	l.offset_top = top
	l.offset_bottom = top + 25
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _physics_process(_delta: float) -> void:
	var show_hud := not ModAPI.hud_hidden and not ModAPI.pause_menu_open
	_speed.visible = show_hud
	_fall.visible = show_hud
	var p = _player()
	_speed.text = "%.2f" % p.max_velocity if p != null and "max_velocity" in p else ""
	_fall.text = "%.2f" % p.max_fall_velocity if p != null and "max_fall_velocity" in p else ""


# Same lookup as the TAS manager's _get_player(): the level knows its player
# (some levels nest it under player_and_start/), then a child named player,
# then the "local_player" group (player.gd never joins "player").
func _player() -> Node:
	var root := get_tree().current_scene
	if root == null:
		return null
	var resolved = root.get("player")
	if resolved is Node and is_instance_valid(resolved):
		return resolved
	if root.has_node("player"):
		return root.get_node("player")
	var nodes := get_tree().get_nodes_in_group("local_player")
	return nodes[0] if nodes.size() > 0 else null
