extends Node2D

# Room A. Reads input, moves the king, and shows every rule as it happens.
# The rules themselves live in scripts/rules.gd.

const Rules = preload("res://scripts/rules.gd")
const STRIDE_RATE := 120.0
# With the dash owned the king moves this much faster and leaves a trail.
const BURST := 1.7
const TRAIL_GAP := 0.045
const TRAIL_TINT := Color(0.8, 0.4, 1.0, 0.8)
const OPEN_TINT := Color(0.55, 1.0, 0.6)
const SHUT_TINT := Color(1.0, 0.45, 0.4)

const IDLE := preload("res://assets/pixelfrog_kings_and_pigs/king_idle.png")
const RUN := preload("res://assets/pixelfrog_kings_and_pigs/king_run.png")
const HOP := preload("res://assets/pixelfrog_kings_and_pigs/king_jump.png")
const ENTER := preload("res://assets/pixelfrog_kings_and_pigs/king_door_in.png")
const DOOR_OPENING := preload("res://assets/pixelfrog_kings_and_pigs/door_opening.png")

var rules = Rules.new()
var room := 0
var leaping := false
var trail_clock := 0.0
var quake := 0.0
# Seconds the king stays in the bump pose after a refused leap.
var stun := 0.0

@onready var gate: Sprite2D = $Gate
@onready var gate_sign: Label = $GateSign
@onready var room_a: NinePatchRect = $RoomA
@onready var runner: Sprite2D = $Runner
@onready var pickup: Sprite2D = $DashPickup
@onready var trail: Node2D = $Trail
@onready var lens: Camera2D = $SheetLens
@onready var hud = $Hud
@onready var hint: Label = $Hud/Hint

func _ready() -> void:
	lens.make_current()
	hint.text = "WASD moves. F or click takes the dash. Space leaps the gate. Esc pauses."
	runner.show_strip(IDLE, 11)
	gate.modulate = SHUT_TINT
	_bob(pickup)

func _process(delta: float) -> void:
	_settle_lens(delta)
	if leaping:
		return
	if stun > 0.0:
		stun -= delta
		return
	var step := Input.get_vector("stride_west", "stride_east", "stride_north", "stride_south")
	var rate := STRIDE_RATE * (BURST if rules.dash_owned else 1.0)
	var area := walk_area()
	runner.position = (runner.position + step * rate * delta).clamp(area.position, area.end)
	if step.x != 0.0:
		runner.flip_h = step.x < 0.0
	if step == Vector2.ZERO:
		runner.show_strip(IDLE, 11)
	else:
		runner.show_strip(RUN, 8)
		_leave_trail(delta)

func _unhandled_input(event: InputEvent) -> void:
	if leaping:
		return
	if event.is_action_pressed("primary") and room == 0:
		if rules.dash_owned:
			hud.tell("You already own the dash.", Color(0.8, 0.8, 0.9))
		else:
			_take_gem()
	if event.is_action_pressed("leap"):
		if rules.may_room_b():
			_leap_through()
		else:
			_refuse_leap()

# Where the king's feet may stand: the back wall of room A, inside the frame.
func walk_area() -> Rect2:
	var back: Control = room_a.get_node("Back")
	var area := Rect2(room_a.position + back.position, back.size)
	return area.grow_individual(-14.0, -36.0, -14.0, 0.0)

func _take_gem() -> void:
	rules.take_dash()
	rules.unpack_state({"dash_owned": true, "checkpoint": "room-a"})
	$Sfx/GemTaken.play()
	hud.light_slot("DashSlot")
	hud.tell("DASH gained! You move faster. The gate opens.", Color(0.55, 0.85, 1.0))
	hint.text = "Dash owned. The gate is open. Space leaps into room B."
	_fly_gem_to_king()
	_open_gate()

func _fly_gem_to_king() -> void:
	var fly := create_tween()
	fly.tween_property(pickup, "position", runner.position + Vector2(0, -22), 0.25).set_trans(Tween.TRANS_QUAD)
	fly.parallel().tween_property(pickup, "scale", Vector2(3, 3), 0.25)
	fly.tween_property(pickup, "modulate:a", 0.0, 0.15)
	fly.tween_callback(pickup.hide)
	fly.tween_callback(_sparkle.bind(runner.position + Vector2(0, -22)))

func _open_gate() -> void:
	var gate_open := create_tween()
	gate_open.tween_interval(0.3)
	gate_open.tween_callback(gate.show_strip.bind(DOOR_OPENING, 5, false))
	gate_open.tween_property(gate, "modulate", OPEN_TINT, 0.4)
	gate_sign.text = "OPEN"
	gate_sign.modulate = OPEN_TINT

func _refuse_leap() -> void:
	$Sfx/GateRefused.play()
	$Sfx/GateBump.play()
	hint.text = "The gate stays shut. Take the dash first (F or click)."
	hud.tell("LOCKED: the gate needs the DASH.", Color(1.0, 0.5, 0.45))
	quake = 5.0
	stun = 0.26
	runner.show_strip(HOP, 1)
	var hop := create_tween()
	hop.tween_property(runner, "position:y", runner.position.y - 14.0, 0.12).set_trans(Tween.TRANS_QUAD)
	hop.tween_property(runner, "position:y", runner.position.y, 0.12).set_trans(Tween.TRANS_QUAD)
	var shudder := create_tween()
	gate.modulate = Color(1.6, 0.4, 0.4)
	for side in [3.0, -3.0, 2.0, 0.0]:
		shudder.tween_property(gate, "offset:x", side, 0.05)
	shudder.tween_property(gate, "modulate", SHUT_TINT, 0.2)
	gate_sign.pivot_offset = gate_sign.size * 0.5
	gate_sign.scale = Vector2(1.6, 1.6)
	create_tween().tween_property(gate_sign, "scale", Vector2.ONE, 0.25)

# Dashes the king to the open gate, walks him through, then loads room B.
func _leap_through() -> void:
	leaping = true
	rules.stash_run()
	$Sfx/DashWhoosh.play()
	hud.tell("Leap!", OPEN_TINT, 0.6)
	var door_step := gate.position + Vector2(0, -2)
	runner.flip_h = door_step.x < runner.position.x
	runner.show_strip(RUN, 8)
	var dash_line := create_tween()
	dash_line.tween_method(_dash_along.bind(runner.position, door_step), 0.0, 1.0, 0.3)
	dash_line.tween_callback(runner.show_strip.bind(ENTER, 8, false))
	dash_line.tween_interval(0.5)
	dash_line.tween_callback(func(): hud.cover(0.25).finished.connect(_go.bind("res://scenes/room_b.tscn")))

func _dash_along(t: float, from: Vector2, to: Vector2) -> void:
	runner.position = from.lerp(to, t)
	_drop_ghost()

func _go(next_path: String) -> void:
	get_tree().change_scene_to_file(next_path)

func _leave_trail(delta: float) -> void:
	if not rules.dash_owned:
		return
	trail_clock += delta
	if trail_clock >= TRAIL_GAP:
		trail_clock = 0.0
		_drop_ghost()

# One fading copy of the king: the dash trail.
func _drop_ghost() -> void:
	var ghost := Sprite2D.new()
	ghost.texture = runner.texture
	ghost.hframes = runner.hframes
	ghost.frame = runner.frame
	ghost.offset = runner.offset
	ghost.flip_h = runner.flip_h
	ghost.position = runner.position
	ghost.modulate = TRAIL_TINT
	trail.add_child(ghost)
	var fade := ghost.create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, 0.3)
	fade.tween_callback(ghost.queue_free)

# A ring of small gems bursting out where the dash was taken.
func _sparkle(at: Vector2) -> void:
	for i in 8:
		var bit := Sprite2D.new()
		bit.texture = pickup.texture
		bit.hframes = pickup.hframes
		bit.position = at
		bit.scale = Vector2(0.6, 0.6)
		trail.add_child(bit)
		var out := bit.create_tween().set_parallel()
		out.tween_property(bit, "position", at + Vector2.from_angle(TAU * i / 8.0) * 34.0, 0.4)
		out.tween_property(bit, "modulate:a", 0.0, 0.4)
		out.chain().tween_callback(bit.queue_free)

func _bob(item: Node2D) -> void:
	var float_up := item.create_tween().set_loops()
	float_up.tween_property(item, "offset:y", -3.0, 0.6).set_trans(Tween.TRANS_SINE)
	float_up.tween_property(item, "offset:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE)

# Gentle screen shake that dies out on its own.
func _settle_lens(delta: float) -> void:
	quake = move_toward(quake, 0.0, 20.0 * delta)
	lens.offset = Vector2(randf_range(-quake, quake), randf_range(-quake, quake))
