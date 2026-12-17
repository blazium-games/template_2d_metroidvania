extends Node

# Scripted demo for the preview video. Run it with:
#   blazium --path . res://tools/capture/capture.tscn
# It opens the main scene, then plays the loop with fake input:
# leap is refused, walk to the gem, click to take the dash, dash around the hall,
# leap through the open gate into room B. It prints DEMO lines so a run can be checked from stdout.
# Set DEMO_NO_CAPTIONS=1 to hide the captions (for a clean header frame).
# Opening this scene in the editor does nothing until you press Play.

const OPENER := "res://scenes/opener.tscn"
const DEMO_DEVICE := 77
const FONT := preload("res://assets/font_m5x7/m5x7.ttf")

var clock := 0.0
var beat := 0
var misses := 0
var start_spot := Vector2.ZERO
var caption: Label

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.get_environment("DEMO_NO_CAPTIONS") != "1":
		_make_caption()
	_hop_to_root.call_deferred()

func _hop_to_root() -> void:
	var tree := get_tree()
	get_parent().remove_child(self)
	tree.root.add_child(self)
	tree.change_scene_to_file(OPENER)

func _input(event: InputEvent) -> void:
	# Real mouse and keys are ignored so every recording plays the same.
	# The demo's own clicks carry device 77 (a made-up device id).
	if (event is InputEventMouse or event is InputEventKey) and event.device != DEMO_DEVICE:
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	clock += delta
	match beat:
		0:
			if clock > 0.4:
				start_spot = _runner_at()
				_say("The gate is LOCKED. Space tries to leap anyway...")
				_next()
		1:
			if clock > 1.6:
				_tap("leap")
				_next()
		2:
			if clock > 2.4:
				_note("leap before dash", _scene_name() == "Opener" and not _rules().may_room_b())
				_say("Walk to the blue gem (WASD)")
				_hold("stride_north", true)
				_next()
		3:
			if clock > 3.1:
				_hold("stride_north", false)
				_hold("stride_east", true)
				_next()
		4:
			if clock > 3.2:
				_hold("stride_east", false)
				_say("F or click takes the DASH")
				_next()
		5:
			if clock > 3.9:
				_click_on("DashPickup")
				_next()
		6:
			if clock > 4.6:
				_note("click takes the dash", _rules().dash_owned)
				_note("WASD walks the runner", _runner_at() != start_spot)
				_say("Dash owned: faster, with a trail. The gate opens.")
				_hold("stride_east", true)
				_next()
		7:
			if clock > 5.6:
				_hold("stride_east", false)
				_hold("stride_south", true)
				_hold("stride_west", true)
				_next()
		8:
			if clock > 6.3:
				_hold("stride_south", false)
				_hold("stride_west", false)
				_hold("stride_east", true)
				_next()
		9:
			if clock > 7.4:
				_hold("stride_east", false)
				_say("Space leaps through the open gate")
				_next()
		10:
			if clock > 8.2:
				_tap("leap")
				_next()
		11:
			if clock > 10.2:
				_note("leap after dash reaches room B", _scene_name() == "Follow")
				_note("room B grants the climb", _scene_name() == "Follow" and _rules().cross_ledge())
				_say("Room B: the dash came along, the climb is yours")
				_next()
		12:
			if clock > 14.5:
				print("DEMO done misses=%d" % misses)
				_next()

func _next() -> void:
	beat += 1

func _make_caption() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	caption = Label.new()
	caption.add_theme_font_override("font", FONT)
	caption.add_theme_font_size_override("font_size", 40)
	caption.add_theme_color_override("font_outline_color", Color(0.137, 0.11, 0.216))
	caption.add_theme_constant_override("outline_size", 10)
	caption.add_theme_color_override("font_color", Color(1.0, 0.92, 0.5))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.position = Vector2(0, 92)
	caption.size = Vector2(1280, 50)
	layer.add_child(caption)

func _say(text: String) -> void:
	if caption != null:
		caption.text = text

func _scene_name() -> String:
	var scene := get_tree().current_scene
	return scene.name if scene else ""

func _rules():
	return get_tree().current_scene.rules

func _runner_at() -> Vector2:
	return get_tree().current_scene.get_node("Runner").position

func _note(what: String, ok: bool) -> void:
	if not ok:
		misses += 1
	print("DEMO %s: %s" % [what, "ok" if ok else "MISS"])

func _hold(action: String, down: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = down
	Input.parse_input_event(ev)

func _tap(action: String) -> void:
	_hold(action, true)
	_hold.call_deferred(action, false)

func _click_on(node_name: String) -> void:
	# Click the node's spot on screen, like a real mouse would.
	var target: CanvasItem = get_tree().current_scene.get_node(node_name)
	var spot: Vector2 = target.get_global_transform_with_canvas().origin
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = spot
		ev.global_position = spot
		ev.device = DEMO_DEVICE
		Input.parse_input_event(ev)
