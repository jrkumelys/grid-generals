class_name UnitBehavior
extends Resource

enum TargetPriority {
	NEAREST,
	DEEPEST_ENEMY,
	HIGHEST_ATK,
	LOWEST_HP
}

@export var target_priority: TargetPriority = TargetPriority.NEAREST
@export var move_steps: int = 0
@export var min_range: int = 1
@export var max_range: int = 1

## Override in subclasses. Returns { "moved": bool, "damaged": bool }
func execute_turn(_piece: UnitPiece, _board: Board) -> Dictionary:
	return { "moved": false, "damaged": false }

## Hook for future movement rules (e.g., cavalry leaping over friendlies)
func can_pass_through(_mover: UnitPiece, _occupant: UnitPiece) -> bool:
	return false

# --- Shared Grid & Deterministic Tie-Breaker Helpers ---

## Player faces up (-1 Y), Enemy faces down (+1 Y)
func get_forward_dir(faction: UnitData.Faction) -> int:
	return -1 if faction == UnitData.Faction.PLAYER else 1

# Distance along axis with highest distance
func chebyshev_distance(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))

# Step by step distance, orthogonally
func manhattan_distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)

func get_enemies(board: Board, my_faction: UnitData.Faction) -> Array[UnitPiece]:
	var enemies: Array[UnitPiece] = []
	for cell in board.grid_state:
		var unit: UnitPiece = board.grid_state[cell]
		if is_instance_valid(unit) and unit.faction != my_faction:
			enemies.append(unit)
	return enemies

## Deterministic top-to-bottom, left-to-right comparison, mirrored for Enemy faction
func is_better_tie_break(candidate: Vector2i, current_best: Vector2i, faction: UnitData.Faction) -> bool:
	if faction == UnitData.Faction.PLAYER:
		# Top-to-bottom (smaller Y wins), then left-to-right (smaller X wins)
		if candidate.y != current_best.y:
			return candidate.y < current_best.y
		return candidate.x < current_best.x
	else:
		# Mirrored for Enemy: bottom-to-top (larger Y wins), then right-to-left (larger X wins)
		if candidate.y != current_best.y:
			return candidate.y > current_best.y
		return candidate.x > current_best.x

## Selects the best target from a pre-filtered list using TargetPriority + tie-breakers
func select_target(piece: UnitPiece, candidates: Array[UnitPiece], use_chebyshev: bool = false) -> UnitPiece:
	if candidates.is_empty():
		return null

	var best_unit: UnitPiece = candidates[0]
	var best_score: int = _score_target(piece, best_unit, use_chebyshev)

	for i in range(1, candidates.size()):
		var candidate: UnitPiece = candidates[i]
		var score: int = _score_target(piece, candidate, use_chebyshev)
		if score < best_score:
			best_score = score
			best_unit = candidate
		elif score == best_score:
			if is_better_tie_break(candidate.grid_pos, best_unit.grid_pos, piece.faction):
				best_unit = candidate

	return best_unit

## Lower score = higher priority
func _score_target(piece: UnitPiece, target: UnitPiece, use_chebyshev: bool) -> int:
	match target_priority:
		TargetPriority.NEAREST:
			return chebyshev_distance(piece.grid_pos, target.grid_pos) if use_chebyshev else manhattan_distance(piece.grid_pos, target.grid_pos)
		TargetPriority.DEEPEST_ENEMY:
			# Player wants smallest Y; Enemy wants largest Y
			return target.grid_pos.y if piece.faction == UnitData.Faction.PLAYER else -target.grid_pos.y
		TargetPriority.HIGHEST_ATK:
			return -target.data.attack_damage
		TargetPriority.LOWEST_HP:
			return target.current_hp
	return 0
