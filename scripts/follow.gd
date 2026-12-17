extends Node2D

# Room B. The run carried over from room A, and this room grants the climb.

const Rules = preload("res://scripts/rules.gd")
const IDLE := preload("res://assets/pixelfrog_kings_and_pigs/king_idle.png")
const EXIT := preload("res://assets/pixelfrog_kings_and_pigs/king_door_out.png")

var rules = Rules.new()

func _ready() -> void:
	$SheetLens.make_current()
	if not Rules.saved_run.is_empty():
		rules.unpack_state(Rules.saved_run)
	rules.take_climb()
	$Hud/Hint.text = "Room B. The dash came with you and the climb is yours. Build the next ledge here."
	if rules.dash_owned:
		$Hud.light_slot("DashSlot")
	$Hud.light_slot("ClimbSlot")
	$Hud.tell("CLIMB gained! Room B reached.", Color(0.6, 1.0, 0.65), 2.5)
	$RoomReached.play()
	var runner: Sprite2D = $Runner
	runner.show_strip(EXIT, 8, false)
	get_tree().create_timer(0.8).timeout.connect(runner.show_strip.bind(IDLE, 11))
