class_name Shop

extends PanelContainer

signal closed

func _on_button_close_pressed() -> void:
	closed.emit()
	self.queue_free()
	
