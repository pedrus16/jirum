class_name Column

extends PanelContainer

signal ticket_completed(ticket: Ticket)

@export var label: String:
	set(value):
		label = value

var tickets: Array[Node] = []
	
func add_ticket(node: Node, index = 0) -> void:
	%Tickets.add_child(node)
	%Tickets.move_child(node, index)
	
func remove_ticket(node: Node) -> void:
	%Tickets.remove_child(node)
	
func clear_tickets() -> void:
	for ticket in tickets:
		ticket.queue_free()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tickets = find_children("", "Ticket")
	
	for ticket in tickets:
		ticket.completed.connect(_on_ticket_completed)

	%Label.text = label

func _on_ticket_completed(ticket: Ticket):
	ticket.completed.disconnect(_on_ticket_completed)
	ticket_completed.emit(ticket)

func _on_tickets_child_entered_tree(node: Node) -> void:
	if (node is not Ticket or tickets.find(node) != -1):
		return
	
	node.completed.connect(_on_ticket_completed)
	tickets.append(node)


func _on_tickets_child_exiting_tree(node: Node) -> void:
	if (node is Ticket and node.completed.is_connected(_on_ticket_completed)):
		node.completed.disconnect(_on_ticket_completed)
	tickets.erase(node)
