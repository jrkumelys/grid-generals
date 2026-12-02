class_name RangedBehavior
extends UnitBehavior

func _init() -> void:
	min_range = 2
	max_range = 99
	move_steps = 0

func execute_turn(piece: UnitPiece, board: Board) -> Dictionary:
	var valid_targets: Array[UnitPiece] = []
	for enemy in get_enemies(board, piece.faction):
		var dist := chebyshev_distance(piece.grid_pos, enemy.grid_pos)
		if dist >= min_range and dist <= max_range:
			valid_targets.append(enemy)

	var target := select_target(piece, valid_targets, true)
	if target == null:
		return { "moved": false, "damaged": false }

	target.take_damage(piece.data.attack_damage)
	return { "moved": false, "damaged": true }
