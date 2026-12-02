extends Node

enum Phase { SETUP, BATTLE, GAME_OVER }

@export var board: Board
@export var simulator: BattleSimulator
@export var drop_zone: BoardDropZone
@export var turn_order_ui: TurnOrderUI
@export var hand_container: HBoxContainer
@export var card_scene: PackedScene

@export var start_button: Button
@export var reset_button: Button
@export var status_label: Label

@export var starting_deck: Array[UnitData] = []
@export var enemy_pool: Array[UnitData] = []

var current_phase: Phase = Phase.SETUP

func _ready() -> void:
	drop_zone.card_dropped_on_board.connect(_on_card_dropped)
	drop_zone.piece_moved_on_board.connect(_on_piece_moved)
	drop_zone.piece_returned_to_hand.connect(_on_piece_returned)

	simulator.turn_order_updated.connect(turn_order_ui.update_slots)
	simulator.battle_ended.connect(_on_battle_ended)

	start_button.pressed.connect(_on_start_pressed)
	reset_button.pressed.connect(setup_new_battle)

	setup_new_battle()

func _unhandled_input(event: InputEvent) -> void:
	if current_phase == Phase.BATTLE and event.is_action_pressed("ui_accept"):
		simulator.step_turn()

func setup_new_battle() -> void:
	current_phase = Phase.SETUP
	board.clear_board()
	board.is_setup_phase = true
	drop_zone.can_accept_drops = true
	start_button.disabled = false
	status_label.text = "SETUP: Drag units to bottom half (drag off board to return)"

	# Rebuild player hand from starting_deck
	for child in hand_container.get_children():
		child.queue_free()
	for data in starting_deck:
		_add_card_to_hand(data)

	# Spawn semi-random enemies in the top half of the board
	_spawn_random_enemies(4)

	# Generate pre-battle turn order slots
	simulator.initialize_turn_order(starting_deck.size())

func _spawn_random_enemies(count: int) -> void:
	if enemy_pool.is_empty():
		return

	var valid_enemy_cells: Array[Vector2i] = []
	var max_enemy_row := floori(board.grid_size.y / 2.0) - 1
	for y in range(max_enemy_row + 1):
		for x in range(board.grid_size.x):
			valid_enemy_cells.append(Vector2i(x, y))

	valid_enemy_cells.shuffle()
	var spawn_count := mini(count, valid_enemy_cells.size())
	for i in range(spawn_count):
		var random_data: UnitData = enemy_pool.pick_random()
		board.try_place_unit(random_data, UnitData.Faction.ENEMY, valid_enemy_cells[i])

func _add_card_to_hand(data: UnitData) -> void:
	var card: CardUI = card_scene.instantiate()
	hand_container.add_child(card)
	card.setup(data)

func _on_card_dropped(card_node: CardUI, unit_data: UnitData, grid_pos: Vector2i) -> void:
	if current_phase != Phase.SETUP:
		return
	var piece := board.try_place_unit(unit_data, UnitData.Faction.PLAYER, grid_pos)
	if piece != null:
		card_node.queue_free()
		simulator.bind_player_unit(piece)

func _on_piece_moved(piece: UnitPiece, target_grid_pos: Vector2i) -> void:
	if current_phase != Phase.SETUP:
		return
	board.move_unit(piece.grid_pos, target_grid_pos)

func _on_piece_returned(piece: UnitPiece) -> void:
	if current_phase != Phase.SETUP:
		return
	var returned_data := piece.data
	simulator.unbind_player_unit(piece)
	board.remove_unit(piece.grid_pos, true)
	_add_card_to_hand(returned_data)

func _on_start_pressed() -> void:
	if current_phase != Phase.SETUP:
		return
	current_phase = Phase.BATTLE
	board.is_setup_phase = false
	drop_zone.can_accept_drops = false
	start_button.disabled = true
	status_label.text = "BATTLE: Press SPACE to advance turn"
	simulator.start_battle()

func _on_battle_ended(result: BattleSimulator.Result) -> void:
	current_phase = Phase.GAME_OVER
	match result:
		BattleSimulator.Result.PLAYER_WIN:
			status_label.text = "VICTORY! All enemies defeated."
		BattleSimulator.Result.ENEMY_WIN:
			status_label.text = "DEFEAT! Your forces were wiped out."
		BattleSimulator.Result.STALEMATE:
			status_label.text = "STALEMATE! 2 rounds with no movement or damage."
