extends Button

@export var container: Container

var shop_panel: Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pressed() -> void:
	if (shop_panel):
		return
	
	shop_panel = preload("res://ui/shop.tscn").instantiate()
	shop_panel.closed.connect(clear_shop)
	container.add_child(shop_panel)
	

func clear_shop():
	shop_panel = null
