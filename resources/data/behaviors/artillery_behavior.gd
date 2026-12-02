class_name ArtilleryBehavior
extends UnitBehavior

@export var splash_damage: int = 1
@export var splash_radius: int = 1
@export var side_column_reach: int = 1

func _init() -> void:
	min_range = 2
	max_range = 99
	move_steps = 0

func execute_turn(piece: UnitPiece, board: Board) -> Dictionary:
	var forward := get_forward_dir(piece.faction)
	var left_dir := -1 if piece.faction == UnitData.Faction.PLAYER else 1
	var right_dir := -left_dir

	# Build column check order: center (0), then alternating left, right
	var col_offsets: Array[int] = [0]
	for i in range(1, side_column_reach + 1):
		col_offsets.append(left_dir * i)
		col_offsets.append(right_dir * i)

	var target_enemy: UnitPiece = null
	var chosen_col_offset: int = 0

	for offset in col_offsets:
		var check_x := piece.grid_pos.x + offset
		if check_x < 0 or check_x >= board.grid_size.x:
			continue

		var nearest_in_col := _find_nearest_enemy_in_column(piece, check_x, forward, board)
		if nearest_in_col != null:
			target_enemy = nearest_in_col
			chosen_col_offset = offset
			break

	if target_enemy == null:
		return { "moved": false, "damaged": false }

	# Impact lands in the Cannon's column at the enemy's row (on the enemy if center, beside them if side column)
	var impact_pos := Vector2i(piece.grid_pos.x, target_enemy.grid_pos.y)
	var damaged_any := false

	# Direct hit if enemy is in the Cannon's own column
	if chosen_col_offset == 0:
		target_enemy.take_damage(piece.data.attack_damage)
		damaged_any = true

	# Splash damage to all 8 tiles surrounding impact_pos (including friendlies)
	for dx in range(-splash_radius, splash_radius + 1):
		for dy in range(-splash_radius, splash_radius + 1):
			if dx == 0 and dy == 0:
				continue
			var splash_cell := impact_pos + Vector2i(dx, dy)
			if board.grid_state.has(splash_cell):
				var victim: UnitPiece = board.grid_state[splash_cell]
				if is_instance_valid(victim):
					victim.take_damage(splash_damage)
					damaged_any = true

	return { "moved": false, "damaged": damaged_any }

func _find_nearest_enemy_in_column(piece: UnitPiece, col_x: int, forward: int, board: Board) -> UnitPiece:
	var dist := min_range
	while true:
		var check_y := piece.grid_pos.y + (forward * dist)
		if check_y < 0 or check_y >= board.grid_size.y:
			break
		var pos := Vector2i(col_x, check_y)
		if board.grid_state.has(pos):
			var unit: UnitPiece = board.grid_state[pos]
			if is_instance_valid(unit) and unit.faction != piece.faction:
				return unit
		dist += 1
	return null
