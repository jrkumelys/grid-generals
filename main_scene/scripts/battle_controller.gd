extends Node

@export var board: Board
@export var drop_zone: BoardDropZone
@export var enemy_unit_data: UnitData

func _ready() -> void:
	drop_zone.card_dropped_on_board.connect(_on_card_dropped)
	
	# Spawn starting enemy pieces
	if enemy_unit_data:
		board.try_place_unit(enemy_unit_data, UnitData.Faction.ENEMY, Vector2i(1, 0))
		board.try_place_unit(enemy_unit_data, UnitData.Faction.ENEMY, Vector2i(3, 1))

func _on_card_dropped(card_node: CardUI, unit_data: UnitData, screen_pos: Vector2) -> void:
	var grid_pos = board.world_to_grid(screen_pos)
	if board.try_place_unit(unit_data, UnitData.Faction.PLAYER, grid_pos):
		card_node.queue_free()
