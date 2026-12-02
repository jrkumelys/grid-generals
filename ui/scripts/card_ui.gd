class_name CardUI
extends PanelContainer

@export var unit_data: UnitData
@onready var name_label: Label = $NameLabel

func setup(data: UnitData) -> void:
	unit_data = data
	if is_node_ready():
		_refresh()

func _ready() -> void:
	_refresh()

func _refresh() -> void:
	if unit_data and is_instance_valid(name_label):
		name_label.text = "%s\nHP:%d ATK:%d" % [unit_data.unit_name, unit_data.max_hp, unit_data.attack_damage]

func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview := duplicate()
	preview.modulate.a = 0.7
	set_drag_preview(preview)
	return {
		"source": "hand",
		"card_node": self,
		"unit_data": unit_data
	}
