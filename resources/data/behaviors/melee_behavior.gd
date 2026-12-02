class_name MeleeBehavior
extends UnitBehavior

func _init() -> void:
	min_range = 1
	max_range = 1
	move_steps = 1

func execute_turn(piece: UnitPiece, board: Board) -> Dictionary:
	# 1. Check surrounding 8 squares in mirrored top-to-bottom, left-to-right order
	var adjacent_target := _find_adjacent_enemy(piece, board)
	if adjacent_target != null:
		adjacent_target.take_damage(piece.data.attack_damage)
		return { "moved": false, "damaged": true }

	# 2. Otherwise find target and step orthogonally toward them
	var enemies := get_enemies(board, piece.faction)
	var target := select_target(piece, enemies, false)
	if target == null or move_steps <= 0:
		return { "moved": false, "damaged": false }

	var moved := false
	for _step in range(move_steps):
		var next_cell := _get_next_orthogonal_step(piece.grid_pos, target.grid_pos, board)
		if next_cell == piece.grid_pos:
			break
		board.move_unit(piece.grid_pos, next_cell)
		moved = true

	return { "moved": moved, "damaged": false }

func _find_adjacent_enemy(piece: UnitPiece, board: Board) -> UnitPiece:
	# Ordered top-to-bottom, left-to-right in Player local space (Forward = -Y, Left = -X)
	var local_offsets: Array[Vector2i] = [
		Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
		Vector2i(-1,  0),                  Vector2i(1,  0),
		Vector2i(-1,  1), Vector2i(0,  1), Vector2i(1,  1)
	]
	var flip := 1 if piece.faction == UnitData.Faction.PLAYER else -1

	for offset in local_offsets:
		var check_pos := piece.grid_pos + (offset * flip)
		if board.grid_state.has(check_pos):
			var unit: UnitPiece = board.grid_state[check_pos]
			if is_instance_valid(unit) and unit.faction != piece.faction:
				return unit
	return null

func _get_next_orthogonal_step(from: Vector2i, to: Vector2i, board: Board) -> Vector2i:
	var diff := to - from
	var candidates: Array[Vector2i] = []

	# Vertical priority on equal distance
	if diff.y != 0:
		candidates.append(from + Vector2i(0, signi(diff.y)))
	if diff.x != 0:
		candidates.append(from + Vector2i(signi(diff.x), 0))

	for cell in candidates:
		if board.is_valid_and_empty(cell):
			return cell
	return from
