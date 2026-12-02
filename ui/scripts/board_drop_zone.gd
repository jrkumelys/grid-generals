class_name BoardDropZone
extends Control

signal card_dropped_on_board(card_node: CardUI, unit_data: UnitData, grid_pos: Vector2i)
signal piece_moved_on_board(piece: UnitPiece, target_grid_pos: Vector2i)
signal piece_returned_to_hand(piece: UnitPiece)

@export var board: Board
var can_accept_drops: bool = true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN:
		mouse_filter = Control.MOUSE_FILTER_STOP
	elif what == NOTIFICATION_DRAG_END:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if not can_accept_drops or board == null or typeof(data) != TYPE_DICTIONARY:
		return false

	var source: String = data.get("source", "")
	var grid_pos := board.world_to_grid(at_position)

	if source == "hand":
		return data.has("unit_data") and board.is_valid_player_deploy(grid_pos)

	if source == "board":
		# Valid either on an empty bottom-half cell (reposition) OR outside the board (return to hand)
		if not board.is_in_bounds(grid_pos):
			return true
		return board.is_valid_player_deploy(grid_pos)

	return false

func _drop_data(at_position: Vector2, data: Variant) -> void:
	var source: String = data.get("source", "")
	var grid_pos := board.world_to_grid(at_position)

	if source == "hand":
		card_dropped_on_board.emit(data["card_node"], data["unit_data"], grid_pos)
	elif source == "board":
		var piece: UnitPiece = data["unit_piece"]
		if not is_instance_valid(piece):
			return
		if board.is_in_bounds(grid_pos) and board.is_valid_player_deploy(grid_pos):
			piece_moved_on_board.emit(piece, grid_pos)
		else:
			piece_returned_to_hand.emit(piece)
