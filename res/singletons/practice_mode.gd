extends Node

# Practice Mode
# Toggle with ` (tilde key)
# Scroll wheel up/down: adjust the selected speed cap (+/- 0.5)
# V: switch which cap the scroll wheel adjusts (horizontal <-> fall)
# C: place a practice checkpoint at current position with current speeds
# M: remove the current checkpoint, stay in practice mode
# Ctrl: instantly respawn at checkpoint (no death animation)
# On respawn: teleports to practice checkpoint and restores its saved speeds

const DEFAULT_MAX_VELOCITY := 65.0
# Fallback only -- the real floor is read off the player, since levels override
# it (sir_downwell runs 200).
const DEFAULT_MAX_FALL_VELOCITY := 128.0
const SPEED_INCREMENT := 0.5

# CUSTOM BUILD: which cap the scroll wheel drives.
enum ScrollTarget {HORIZONTAL, FALL}
var scroll_target: int = ScrollTarget.HORIZONTAL

var enabled := false
var checkpoint_position := Vector2.ZERO
var checkpoint_speed := DEFAULT_MAX_VELOCITY
var checkpoint_fall_speed := DEFAULT_MAX_FALL_VELOCITY
var checkpoint_in_space := false
var checkpoint_double_jump := true
var has_checkpoint := false

var _prev_tilde := false
var _prev_c := false
var _prev_m := false
var _prev_v := false
var _prev_ctrl := false
var _prev_alt := false
var _prev_left := false
var _prev_right := false
var _prev_tas_enabled := false
var _checkpoint_index := 0
var _overlay: Label
var _dev_overlay: Label
var _checkpoint_marker: Node2D = null


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    process_priority = 100  # run after player physics
    _create_overlay()
    # Public version: Practice tells Sir Fallen Mod API what it does, through the
    # SF API: a mode (runs with it on are assisted, it owns the keyboard) and
    # the respawn handler that puts you on your practice checkpoint.
    ModAPI.register_mode("practice", self)
    ModAPI.register_respawn_handler("practice", self)


# --- SF API (SPEC 3.5, 3.6) ---------------------------------------------------

# Practice mode is on, and no full-screen mod screen (the level editor) has
# the keyboard. Teleport mode (Stats.dev_mode) counts as assisted in Mod API itself.
# No stop_mode(): practice mode is kept while the level editor is open (it
# stands down there instead), as before.
func mode_active() -> bool:
    return enabled and not _exclusive_open()


# Mod API asks this on every respawn (first true wins).
func place_on_respawn(_level: Node, player: Node, camera) -> bool:
    if not mode_active():
        return false
    return apply_to_respawn(player, camera)


func _exclusive_open() -> bool:
    return ModAPI.exclusive_owner() != ""


func _physics_process(_delta: float) -> void:
    _update_hotkeys()
    _apply_overlay_visibility()
    _update_overlay()
    if has_checkpoint and not is_instance_valid(_checkpoint_marker) and not _exclusive_open():
        _refresh_checkpoint_marker()


func _input(event: InputEvent) -> void:
    # (mode_active: the scroll wheel is the level editor's zoom while it is open)
    if not mode_active():
        return
    if event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_WHEEL_UP:
            _nudge_scroll_target(SPEED_INCREMENT)
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            _nudge_scroll_target(-SPEED_INCREMENT)


func _update_hotkeys() -> void:
    # Public version: an input provider (the TAS) drives the player.
    var tas_now := ModAPI.input_active()
    if tas_now and not _prev_tas_enabled:
        if enabled:
            _clear_checkpoint()
            enabled = false
        Stats.dev_mode = false
    _prev_tas_enabled = tas_now
    if tas_now:
        return
    # Public version: no practice keys while the level editor (an exclusive
    # mod screen) is open: the backtick key is its quick Play there.
    if _exclusive_open():
        _prev_tilde = Input.is_physical_key_pressed(KEY_QUOTELEFT)
        _prev_alt = Input.is_physical_key_pressed(KEY_ALT)
        return
    # CUSTOM BUILD: no practice or dev mode in a public level (it has a
    # shared leaderboard); your own levels are fine.
    var cs := get_tree().current_scene
    if cs != null and str(cs.scene_file_path).begins_with("user://le_cache/"):
        if enabled:
            _clear_checkpoint()
            enabled = false
        Stats.dev_mode = false
        return


    var alt_now := Input.is_physical_key_pressed(KEY_ALT)
    if alt_now and not _prev_alt:
        Stats.dev_mode = not Stats.dev_mode
    _prev_alt = alt_now

    var tilde_now := Input.is_physical_key_pressed(KEY_QUOTELEFT)
    if tilde_now and not _prev_tilde:
        enabled = not enabled
        # Nothing to seed on enable any more -- the scroll wheel reads the
        # player's live value, so there is no cached target to prime.
        if not enabled:
            _clear_checkpoint()
    _prev_tilde = tilde_now

    if enabled:
        var c_now := Input.is_physical_key_pressed(KEY_C)
        if c_now and not _prev_c:
            _place_checkpoint()
        _prev_c = c_now

        var m_now := Input.is_physical_key_pressed(KEY_M)
        if m_now and not _prev_m:
            _clear_checkpoint()
        _prev_m = m_now

        # CUSTOM BUILD: V swaps which cap the scroll wheel drives.
        var v_now := Input.is_physical_key_pressed(KEY_V)
        if v_now and not _prev_v:
            if scroll_target == ScrollTarget.HORIZONTAL:
                scroll_target = ScrollTarget.FALL
            else:
                scroll_target = ScrollTarget.HORIZONTAL
        _prev_v = v_now

        var ctrl_now := Input.is_physical_key_pressed(KEY_CTRL)
        if ctrl_now and not _prev_ctrl:
            _instant_respawn()
        _prev_ctrl = ctrl_now
    else:
        _prev_c = false
        _prev_m = false
        _prev_v = false
        _prev_ctrl = false

    if Stats.dev_mode:
        var left_now := Input.is_physical_key_pressed(KEY_LEFT)
        if left_now and not _prev_left:
            _cycle_checkpoint(-1)
        _prev_left = left_now

        var right_now := Input.is_physical_key_pressed(KEY_RIGHT)
        if right_now and not _prev_right:
            _cycle_checkpoint(1)
        _prev_right = right_now
    else:
        _prev_left = false
        _prev_right = false


func _clear_checkpoint() -> void:
    has_checkpoint = false
    checkpoint_speed = DEFAULT_MAX_VELOCITY
    checkpoint_fall_speed = DEFAULT_MAX_FALL_VELOCITY
    if is_instance_valid(_checkpoint_marker):
        _checkpoint_marker.queue_free()
    _checkpoint_marker = null


func _instant_respawn() -> void:
    var p := _get_player()
    if p == null or not p.has_method("check_death"):
        return
    for spring in get_tree().get_nodes_in_group("springs"):
        if spring.has_method("reset_spring"):
            spring.reset_spring()
    p.check_death()


func _place_checkpoint() -> void:
    var p := _get_player()
    if p == null:
        return
    checkpoint_position = p.global_position
    checkpoint_speed = p.max_velocity
    # CUSTOM BUILD: the fall cap is saved alongside the horizontal one, so a
    # checkpoint restores the full speed state rather than half of it.
    checkpoint_fall_speed = p.max_fall_velocity if "max_fall_velocity" in p else DEFAULT_MAX_FALL_VELOCITY
    checkpoint_in_space = p.in_space if "in_space" in p else false
    checkpoint_double_jump = p.double_jump if "double_jump" in p else true
    has_checkpoint = true
    _refresh_checkpoint_marker()


func _cycle_checkpoint(dir: int) -> void:
    var scene_root := get_tree().current_scene
    if scene_root == null:
        return
    var checkpoints_node := scene_root.get_node_or_null("checkpoints")
    if checkpoints_node == null:
        return
    var children := checkpoints_node.get_children()
    if children.is_empty():
        return
    _checkpoint_index = (_checkpoint_index + dir + children.size()) % children.size()
    var p := _get_player()
    if p != null:
        p.global_position = children[_checkpoint_index].global_position


func _refresh_checkpoint_marker() -> void:
    if is_instance_valid(_checkpoint_marker):
        _checkpoint_marker.queue_free()
    _checkpoint_marker = null
    var scene_root := get_tree().current_scene
    if scene_root == null:
        return
    var marker := Node2D.new()
    marker.position = checkpoint_position
    marker.z_index = 10

    var pole := Line2D.new()
    pole.add_point(Vector2(0, 0))
    pole.add_point(Vector2(0, -10))
    pole.width = 1.0
    pole.default_color = Color(1, 1, 0)
    marker.add_child(pole)

    var flag := Polygon2D.new()
    flag.polygon = PackedVector2Array([Vector2(0, -10), Vector2(4, -8), Vector2(0, -6)])
    flag.color = Color(1, 1, 0)
    marker.add_child(flag)

    scene_root.add_child(marker)
    _checkpoint_marker = marker


# CUSTOM BUILD: adjusts the player's CURRENT value rather than a cached target.
#
# This was the long-standing scroll bug. The old code kept its own
# practice_speed and wrote that to the player on every click. But both caps
# decay in normal play -- max_velocity loses ground_friction per frame on the
# floor, max_fall_velocity snaps back to default the moment you land -- so once
# you'd lost the speed, practice_speed still held the old number and a single
# click jumped straight back to it instead of nudging what you actually had.
#
# Reading the live value each time means one click is always one increment from
# where you are now, and there is no stale target to resync.
func _nudge_scroll_target(step: float) -> void:
    var p := _get_player()
    if p == null:
        return
    var prop := _scroll_property()
    if not (prop in p):
        return
    p.set(prop, maxf(_scroll_floor(p), float(p.get(prop)) + step))


func _scroll_property() -> String:
    return "max_fall_velocity" if scroll_target == ScrollTarget.FALL else "max_velocity"


func _scroll_target_label() -> String:
    return "Fall" if scroll_target == ScrollTarget.FALL else "Horizontal"


# The game's own floor for the selected cap, read off the player so per-level
# overrides are respected.
func _scroll_floor(p: Node) -> float:
    if scroll_target == ScrollTarget.FALL:
        if "default_max_fall_velocity" in p:
            return float(p.default_max_fall_velocity)
        return DEFAULT_MAX_FALL_VELOCITY
    if "default_max_velocity" in p:
        return float(p.default_max_velocity)
    return DEFAULT_MAX_VELOCITY


func _current_scroll_value() -> float:
    var p := _get_player()
    if p == null:
        return 0.0
    var prop := _scroll_property()
    if not (prop in p):
        return 0.0
    return float(p.get(prop))


# Called by place_on_respawn (Mod API asks it from level_base _on_player_respawn).
func apply_to_respawn(player: Node, camera: Camera2D) -> bool:
    if not enabled or not has_checkpoint:
        return false
    player.position = checkpoint_position
    player.max_velocity = checkpoint_speed
    # CUSTOM BUILD: restore the fall cap too. Note the player is placed without
    # touching the floor, so nothing resets this back to default afterwards.
    if "max_fall_velocity" in player:
        player.max_fall_velocity = checkpoint_fall_speed
    if "double_jump" in player:
        player.double_jump = checkpoint_double_jump
    if player.has_method("apply_space"):
        player.apply_space(checkpoint_in_space)
    camera.position_smoothing_enabled = false
    camera.position = checkpoint_position
    return true


func _get_player() -> Node:
    var root := get_tree().current_scene
    if root == null:
        return null
    # CUSTOM BUILD: ask the level first -- some levels nest the player under
    # player_and_start/, and player.gd joins "local_player", never "player".
    var resolved = root.get("player")
    if resolved != null and is_instance_valid(resolved):
        return resolved
    if root.has_node("player"):
        return root.get_node("player")
    var nodes := get_tree().get_nodes_in_group("local_player")
    if nodes.size() > 0:
        return nodes[0]
    return null


func _create_overlay() -> void:
    var canvas := CanvasLayer.new()
    canvas.layer = 99

    # Practice mode info 
    _overlay = Label.new()
    _overlay.name = "PracticeModeOverlay"
    _overlay.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
    _overlay.add_theme_color_override("font_outline_color", Color.BLACK)
    _overlay.add_theme_constant_override("outline_size", 2)
    _overlay.anchor_left = 1.0
    _overlay.anchor_right = 1.0
    _overlay.anchor_top = 0.0
    _overlay.anchor_bottom = 0.0
    _overlay.offset_left = -300
    _overlay.offset_right = -16
    _overlay.offset_top = 125
    _overlay.offset_bottom = 225
    _overlay.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(_overlay)

    # Dev mode indicator 
    _dev_overlay = Label.new()
    _dev_overlay.name = "DevModeOverlay"
    _dev_overlay.add_theme_color_override("font_color", Color(0.4, 1.0, 0.4))
    _dev_overlay.add_theme_color_override("font_outline_color", Color.BLACK)
    _dev_overlay.add_theme_constant_override("outline_size", 2)
    _dev_overlay.anchor_left = 1.0
    _dev_overlay.anchor_right = 1.0
    _dev_overlay.anchor_top = 0.0
    _dev_overlay.anchor_bottom = 0.0
    _dev_overlay.offset_left = -200
    _dev_overlay.offset_right = -16
    _dev_overlay.offset_top = 150
    _dev_overlay.offset_bottom = 175
    _dev_overlay.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _dev_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    canvas.add_child(_dev_overlay)

    add_child(canvas)


# CUSTOM BUILD: follow the modded-HUD toggle (H, ModAPI.hud_hidden); hidden
# too while the pause menu is open (ModAPI.pause_menu_open).
func _apply_overlay_visibility() -> void:
    var show_hud := not ModAPI.hud_hidden and not ModAPI.pause_menu_open
    if _dev_overlay != null:
        _dev_overlay.visible = show_hud
    if _overlay != null:
        _overlay.visible = show_hud


func _update_overlay() -> void:
    if ModAPI.input_active() or _exclusive_open():
        if _dev_overlay != null: _dev_overlay.text = ""
        if _overlay != null: _overlay.text = ""
        return

    # Dev mode
    if _dev_overlay != null:
        _dev_overlay.text = "[TELEPORT MODE]" if Stats.dev_mode else ""
        _dev_overlay.offset_top = 150
        _dev_overlay.offset_bottom = 175

    # Practice mode panel shares the same slot as dev, shifts down if both active
    if _overlay == null:
        return
    if not enabled:
        _overlay.text = ""
        return

    var practice_top := 178 if Stats.dev_mode else 150
    _overlay.offset_top = practice_top
    # Room for up to four lines now that the scroll target and fall checkpoint
    # are shown.
    _overlay.offset_bottom = practice_top + 130

    var lines: PackedStringArray = []
    lines.append("[PRACTICE MODE]")
    # CUSTOM BUILD: which cap the wheel is driving (V swaps), and its live value
    # -- the same number scrolling nudges, so there is no hidden target.
    lines.append("Scroll: %s  %.2f" % [_scroll_target_label(), _current_scroll_value()])
    if has_checkpoint:
        lines.append("Checkpoint speed: %.2f" % checkpoint_speed)
        lines.append("Checkpoint fall:  %.2f" % checkpoint_fall_speed)
    _overlay.text = "\n".join(lines)
