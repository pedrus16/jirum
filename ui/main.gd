extends Control

@export_range(1, 20) var sprint_size := 5
@export var ticket_reward := 1

var WORDS := [
	"theme",
	"sugar",
	"campaign",
	"gregarious",
	"sleep",
	"fortune",
	"angel",
	"diamond",
	"option",
	"season",
	"exclusive",
	"premature",
	"context",
	"battlefield",
	"cash",
	"aid",
	"cabin",
	"wrap",
	"arrest",
	"jaw"
]

var money := 0
var sprint_completed_tickets = 0
var stats := {
	"sprints": 0,
	"tickets": 0
}

var rng := RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass

func _on_column_to_do_ticket_clicked(ticket: Ticket) -> void:
	move_ticket_to_column(ticket, %ColumnInProgress)
	ticket.is_active = true
	ticket.clicked.disconnect(_on_column_to_do_ticket_clicked)

func _on_column_in_progress_ticket_completed(ticket: Ticket) -> void:
	move_ticket_to_column(ticket, %ColumnDone, 0.2, ticket.complete)
	ticket.is_active = false
	
	sprint_completed_tickets += 1
	var tween = create_tween()
	tween.tween_property(%ProgressBar, "value",  sprint_completed_tickets, 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_callback(
		func ():
			if (%ProgressBar.value >= sprint_size):
				complete_sprint()
	)


func move_ticket_to_column(ticket: Ticket, column: Column, duration := 0.2, callback: Callable = Callable()) -> void:
	var start_position = Vector2(ticket.global_position)
	var start_placeholder = Container.new()
	start_placeholder.custom_minimum_size = ticket.size
	var origin_column = ticket.get_parent()
	origin_column.add_child(start_placeholder)
	origin_column.move_child(start_placeholder, ticket.get_index())
	
	origin_column.remove_child(ticket)
	add_child(ticket)
	ticket.global_position = start_position
	
	var end_placeholder = Container.new()
	column.add_ticket(end_placeholder)
	
	var tween = create_tween()
	var origin = ticket.global_position
	tween.tween_property(start_placeholder, "custom_minimum_size", Vector2(0, 0), duration).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(end_placeholder, "custom_minimum_size", Vector2(0, ticket.size.y), duration).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_method(
		func (value: float):
			ticket.global_position = origin + (end_placeholder.global_position - origin) * value
			ticket.size.x = end_placeholder.size.x
	, 0.0, 1.0, duration).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)

	
	tween.tween_callback(
		func ():
		ticket.get_parent().remove_child(ticket)
		origin_column.remove_child(start_placeholder)
		start_placeholder.queue_free()
		column.add_ticket(ticket, end_placeholder.get_index())
		column.remove_ticket(end_placeholder)
		end_placeholder.queue_free()

		if callback.is_valid():
			callback.call()
	)

func start_sprint() -> void:
	%ColumnDone.clear_tickets()
	%ProgressBar.value = 0
	%ProgressBar.max_value = sprint_size
	%Backdrop.hide()
	%StartSprintButton.hide()

	sprint_completed_tickets = 0
	
	var words = WORDS.duplicate()
	for index in range(sprint_size):
		var ticketScene = preload("res://ui/ticket.tscn")
		var ticket = ticketScene.instantiate()
		ticket.set_label(words.pop_at(randi_range(0, words.size() - 1)))
		ticket.clicked.connect(_on_column_to_do_ticket_clicked)
		%ColumnToDo.add_ticket(ticket)


func complete_sprint() -> void:
	stats.tickets += sprint_completed_tickets
	%TicketCountLabel.text = str(stats.tickets)
			
	stats.sprints += 1
	%SprintCountLabel.text = str(stats.sprints)
	
	money += sprint_size * ticket_reward
	%MoneyLabel.text = str(money) + "€"
	
	%Backdrop.show()
	%StartSprintButton.show()


func _on_start_sprint_button_pressed() -> void:
	start_sprint()
	
	
