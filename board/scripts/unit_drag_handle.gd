extends Control

@onready var unit_piece: UnitPiece = get_parent()

func _get_drag_data(_at_position: Vector2) -> Variant:
	if not unit_piece.can_drag():
		return null

	var preview := PanelContainer.new()
	preview.custom_minimum_size = Vector2(70, 70)
	var label := Label.new()
	label.text = unit_piece.data.unit_name
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	preview.add_child(label)
	set_drag_preview(preview)

	return {
		"source": "board",
		"unit_piece": unit_piece,
		"unit_data": unit_piece.data
	}
