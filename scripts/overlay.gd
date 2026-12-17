extends CanvasLayer

# Text on top of a room: title, the hint line, ability slots, one rule notice at a time,
# the pause veil, a fade for room changes, and the quiet music loop.

const DIM := Color(1, 1, 1, 0.3)
const TUNE_DB := -24.0

# Where the music was when the last room closed, so the next room carries on from there.
static var tune_at := 0.0

@onready var notice: Label = $Frame/Notice
@onready var veil: Control = $Veil
@onready var fade: ColorRect = $Fade
@onready var tune: AudioStreamPlayer = $Tune

var notice_fade: Tween

func _ready() -> void:
	for slot in $Frame/Slots.get_children():
		slot.modulate = DIM
	notice.modulate.a = 0.0
	fade.modulate.a = 1.0
	create_tween().tween_property(fade, "modulate:a", 0.0, 0.35)
	tune.volume_db = TUNE_DB
	tune.stream.loop = true
	tune.play(tune_at)

func _exit_tree() -> void:
	tune_at = tune.get_playback_position()

func _process(_delta: float) -> void:
	# BootGuard owns pausing; the veil only mirrors it.
	veil.visible = get_tree().paused

# Shows one notice. A hold of 0 keeps it up until the next notice.
func tell(text: String, tint: Color = Color.WHITE, hold: float = 1.8) -> void:
	notice.text = text
	notice.modulate = tint
	notice.pivot_offset = notice.size * 0.5
	notice.scale = Vector2(1.25, 1.25)
	if notice_fade != null:
		notice_fade.kill()
	notice_fade = create_tween()
	notice_fade.tween_property(notice, "scale", Vector2.ONE, 0.15)
	if hold > 0.0:
		notice_fade.tween_interval(hold)
		notice_fade.tween_property(notice, "modulate:a", 0.0, 0.4)

# Lights an ability slot (DashSlot, ClimbSlot) with a small pop.
func light_slot(slot_name: String) -> void:
	var slot: Control = $Frame/Slots.get_node(slot_name)
	slot.pivot_offset = slot.size * 0.5
	slot.modulate = Color.WHITE
	slot.scale = Vector2(1.5, 1.5)
	create_tween().tween_property(slot, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)

# Fades the screen to black. Await the returned tween before changing rooms.
func cover(seconds: float = 0.3) -> Tween:
	var dim := create_tween()
	dim.tween_property(fade, "modulate:a", 1.0, seconds)
	return dim
