extends StaticBody2D

signal roll_done()
signal select_done()



@onready var faces: Node2D = $faces

var is_rolling = false
var is_selected = false
var currentFaceIndex = 0
var dieFaces = []
var currentIndex = 0
var originalY: float

func _ready() -> void:
	_set_start_face()
	originalY = position.y
	dieFaces = [DiceFace.new(diceData.FaceValue.ONE, diceData.FaceType.NONE),
	DiceFace.new(diceData.FaceValue.TWO, diceData.FaceType.NONE),
	DiceFace.new(diceData.FaceValue.THREE, diceData.FaceType.NONE),
	DiceFace.new(diceData.FaceValue.FOUR, diceData.FaceType.NONE),
	DiceFace.new(diceData.FaceValue.FIVE, diceData.FaceType.NONE),
	DiceFace.new(diceData.FaceValue.SIX, diceData.FaceType.NONE)
	]
	
func _on_input_event(_viewport: Node, _event: InputEvent, _shape_idx: int) -> void:
	if Input.is_action_just_pressed("leftClick"):
		toggle_selection()

func toggle_selection() -> void:
	var tween = create_tween()
	var target_y = 0
	if is_selected == false:
		is_selected = true
		add_to_group("selectedDice")
		target_y = -20
		position.y -= 20
	else:
		is_selected = false
		remove_from_group("selectedDice")
		target_y = 20
		position.y += 20
	# TODO? use tween animation
	#tween.tween_property(self, "position:y", target_y, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	select_done.emit()
	
	
func _set_start_face():
	for face in faces.get_children():
		face.hide()
	faces.get_child(0).show()
	currentFaceIndex = 0
	
func get_face():
	return dieFaces[currentFaceIndex]
	
func _roll_dice():
	if is_rolling:
		return
	# TODO: random duration
	var duration := 1.0 # apparently this 1.0 is very much needed
	is_rolling = true
	
	while duration > 0:
		# TODO: use actual dice faces instead of from a hardcoded list
		var newIndex = faces.get_children().pick_random().get_index()
		faces.get_child(currentIndex).hide()
		faces.get_child(newIndex).show()
		
		await get_tree().create_timer(0.1).timeout
		
		currentIndex = newIndex
		duration -= 0.1
	is_rolling = false
	currentFaceIndex = currentIndex
	roll_done.emit()
	
func spawn_floating_text(amount: float):
	var label = Label.new()
	label.text = "+" + str(amount)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.z_index = 10 # Make sure it's on top of everything
		
		# Position it at the center of the die
	label.position = Vector2(-20, -40) # Adjust based on your die's size
	add_child(label)

	# The Animation
	var t = create_tween()
	# Move up 50 pixels while fading to invisible
	t.tween_property(label, "position:y", label.position.y - 50, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(label, "modulate:a", 0.0, 0.6)

	# Clean up: Remove the label from memory once the animation is done
	t.tween_callback(label.queue_free)

func highlight_as_scoring():
	var t = create_tween()
	t.tween_property(self, "modulate", Color.GOLD, 0.2)
	t.parallel().tween_property(self, "scale", Vector2(1.1, 1.1), 0.2)
	
	spawn_floating_text(diceData.faceValue_to_num[dieFaces[currentFaceIndex].getFaceValue()])
	t.tween_interval(0.3)
	t.tween_property(self, "modulate", Color.WHITE, 0.2)
	t.parallel().tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)
	
func fade_out_non_scoring():
	var t = create_tween()
	t.tween_property(self, "modulate", Color(0.3, 0.3, 0.3, 0.8), 0.2)
	t.tween_interval(0.3)
	t.tween_property(self, "modulate", Color.WHITE, 0.2)
	t.parallel().tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)
