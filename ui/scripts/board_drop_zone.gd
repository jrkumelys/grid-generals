class_name BoardDropZone
extends Control

signal card_dropped_on_board(card_node: CardUI, unit_data: UnitData, screen_pos: Vector2)

@export var board: Board
var can_accept_drops: bool = true

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if not can_accept_drops or board == null:
		return false
	if typeof(data) != TYPE_DICTIONARY or not data.has("unit_data"):
		return false

	var grid_pos = board.world_to_grid(at_position)
	return board.is_valid_and_empty(grid_pos)

func _drop_data(at_position: Vector2, data: Variant) -> void:
	card_dropped_on_board.emit(data["card_node"], data["unit_data"], at_position)
