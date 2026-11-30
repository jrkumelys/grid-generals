@tool
class_name Board
extends Node2D

@export var grid_size: Vector2i = Vector2i(5, 7):
	set(value):
		grid_size = value
		queue_redraw()

@export var cell_size: int = 80:
	set(value):
		cell_size = value
		queue_redraw()

@export var unit_piece_scene: PackedScene
@export var units_container: Node2D

var grid_state: Dictionary = {} 

func _draw() -> void:
	for x in range(grid_size.x + 1):
		draw_line(Vector2(x * cell_size, 0), Vector2(x * cell_size, grid_size.y * cell_size), Color.DIM_GRAY, 2.0)
	for y in range(grid_size.y + 1):
		draw_line(Vector2(0, y * cell_size), Vector2(grid_size.x * cell_size, y * cell_size), Color.DIM_GRAY, 2.0)

func world_to_grid(world_pos: Vector2) -> Vector2i:
	var local_pos = to_local(world_pos)
	return Vector2i(floori(local_pos.x / cell_size), floori(local_pos.y / cell_size))

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(grid_pos.x * cell_size + cell_size / 2.0, grid_pos.y * cell_size + cell_size / 2.0)

func is_valid_and_empty(grid_pos: Vector2i) -> bool:
	var in_bounds = grid_pos.x >= 0 and grid_pos.x < grid_size.x and grid_pos.y >= 0 and grid_pos.y < grid_size.y
	return in_bounds and not grid_state.has(grid_pos)

func try_place_unit(data: UnitData, faction: UnitData.Faction, grid_pos: Vector2i) -> bool:
	if not is_valid_and_empty(grid_pos):
		return false

	var piece: UnitPiece = unit_piece_scene.instantiate()
	units_container.add_child(piece)
	piece.setup(data, faction)
	piece.grid_pos = grid_pos
	piece.position = grid_to_world(grid_pos)

	grid_state[grid_pos] = piece
	return true
