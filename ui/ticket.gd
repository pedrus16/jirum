class_name Ticket
extends Button

signal clicked(ticket: Ticket)
signal completed(ticket: Ticket)

@export var valid_color: Color

var is_active := false:
	set(value):
		is_active = value
		if (not is_active):
			%EnterKeyIcon.hide()

var label: String:
	set(value):
		label = value
		update_rich_text()

var input: String:
	set(value):
		input = value
		update_rich_text()
		
func update_rich_text():
	%Label.text = "[bgcolor=#" + valid_color.to_html() + "]" + input + "[/bgcolor]" + label.substr(input.length(), -1)

func set_label(_label: String) -> void:
	label = _label
	%Label.text = _label
	
func complete() -> void:
	var dummy = duplicate()
	get_tree().root.add_child(dummy)
	dummy.size = Vector2(size)
	dummy.position = Vector2(position)
	dummy.pivot_offset = dummy.size / 2
	dummy.top_level = true
	var tween = create_tween()
	tween.tween_property(dummy, "scale", Vector2(1.2, 1.2), 0.1).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)

	tween.parallel().tween_property(dummy.get_node("GreenPanel"), "modulate", Color(1.0, 1.0, 1.0), 0.1)
	tween.tween_property(dummy, "scale", Vector2(1, 1), 0.15).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
	tween.tween_callback(
		func():
			%GreenPanel.modulate.a = 1.0
			dummy.queue_free()
	)
	
func _input(event: InputEvent) -> void:
	if (event is not InputEventKey or not event.is_pressed()):
		return
		
	if (event.keycode == KEY_ENTER and label == input):
		completed.emit(self)
		input = ""
		return
	
	var key_label = event.as_text_key_label()
	if (key_label.length() > 1):
		return
	
	if (not is_active):
		return
		
	input += key_label.to_lower()
	
	if (label.find(input) != 0):
		input = ""
		
	%EnterKeyIcon.visible = is_active && label == input


func _on_pressed() -> void:
	clicked.emit(self)
