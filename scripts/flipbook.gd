extends Sprite2D

# Steps through a horizontal strip of frames. Kings and Pigs strips are drawn for about 10 frames per second.

@export var fps := 10.0
@export var loop := true

var clock := 0.0

# Swaps to a new strip. A strip that is already showing keeps its frame.
func show_strip(strip: Texture2D, count: int, looping: bool = true) -> void:
	if texture == strip:
		return
	texture = strip
	hframes = count
	frame = 0
	clock = 0.0
	loop = looping

func _process(delta: float) -> void:
	if hframes <= 1:
		return
	clock += delta
	var step := int(clock * fps)
	frame = step % hframes if loop else mini(step, hframes - 1)
