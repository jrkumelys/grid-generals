class_name TurnOrderUI
extends VBoxContainer

func update_slots(slots: Array[Dictionary], active_index: int) -> void:
	for child in get_children():
		child.queue_free()

	var header := Label.new()
	header.text = "TURN ORDER"
	header.add_theme_font_size_override("font_size", 16)
	add_child(header)

	for i in range(slots.size()):
		var slot: Dictionary = slots[i]
		var panel := PanelContainer.new()
		var label := Label.new()

		var raw_unit = slot.get("unit")
		var slot_label: String = slot.get("label", "Slot")

		if is_instance_valid(raw_unit):
			var unit: UnitPiece = raw_unit
			label.text = "%d. %s (%s)" % [i + 1, slot_label, unit.data.unit_name]
		else:
			label.text = "%d. %s [Empty]" % [i + 1, slot_label]

		# Dim dead or unassigned slots during battle
		if slot.get("dead", false):
			label.text += " [DEAD]"
			panel.modulate = Color(0.5, 0.5, 0.5, 0.6)
		elif i == active_index:
			panel.modulate = Color(1.0, 0.9, 0.3, 1.0) # Highlight active turn
		elif slot.get("faction") == UnitData.Faction.PLAYER:
			panel.modulate = Color(0.6, 0.8, 1.0, 1.0)
		else:
			panel.modulate = Color(1.0, 0.6, 0.6, 1.0)

		panel.add_child(label)
		add_child(panel)
