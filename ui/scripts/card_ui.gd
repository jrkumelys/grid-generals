class_name CardUI
extends PanelContainer

@export var unit_data: UnitData
@onready var name_label: Label = $NameLabel

func _ready() -> void:
	if unit_data:
		name_label.text = unit_data.unit_name

func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview = duplicate()
	preview.modulate.a = 0.7
	set_drag_preview(preview)
	return { "card_node": self, "unit_data": unit_data }
