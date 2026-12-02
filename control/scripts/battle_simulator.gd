class_name BattleSimulator
extends Node

enum Result { ONGOING, PLAYER_WIN, ENEMY_WIN, STALEMATE }

signal turn_order_updated(slots: Array[Dictionary], active_index: int)
signal battle_ended(result: Result)

@export var board: Board

var slots: Array[Dictionary] = []
var current_slot_index: int = -1
var is_running: bool = false

# Stalemate tracking: 2 consecutive full cycles with no movement and no damage
var steps_in_current_cycle: int = 0
var activity_in_current_cycle: bool = false
var inactive_cycles: int = 0

## Called at the start of Setup once initial enemies are placed on the board
func initialize_turn_order(player_slot_count: int) -> void:
	slots.clear()
	current_slot_index = -1
	is_running = false
	_reset_stalemate_counters()

	# Add slots for all enemies currently on the board
	for pos in board.grid_state:
		var unit: UnitPiece = board.grid_state[pos]
		if is_instance_valid(unit) and unit.faction == UnitData.Faction.ENEMY:
			slots.append({
				"label": "Enemy %s" % unit.data.unit_name,
				"faction": UnitData.Faction.ENEMY,
				"unit": unit,
				"dead": false
			})

	# Add player slots (bound sequentially as player places units)
	for i in range(player_slot_count):
		slots.append({
			"label": "Player Slot %d" % (i + 1),
			"faction": UnitData.Faction.PLAYER,
			"unit": null,
			"dead": false
		})

	slots.shuffle()
	turn_order_updated.emit(slots, current_slot_index)

## Binds a newly placed player unit to the next open Player Slot
func bind_player_unit(piece: UnitPiece) -> void:
	for slot in slots:
		if slot["faction"] == UnitData.Faction.PLAYER and slot["unit"] == null:
			slot["unit"] = piece
			break
	turn_order_updated.emit(slots, current_slot_index)

## Unbinds a player unit when dragged back to hand, compacting remaining player units in placement order
func unbind_player_unit(piece: UnitPiece) -> void:
	var active_player_units: Array[UnitPiece] = []
	for slot in slots:
		if slot["faction"] == UnitData.Faction.PLAYER:
			var u: UnitPiece = slot["unit"]
			if is_instance_valid(u) and u != piece:
				active_player_units.append(u)
			slot["unit"] = null

	# Re-assign in placement order (Player Slot 1, 2, ...)
	var idx := 0
	for slot in slots:
		if slot["faction"] == UnitData.Faction.PLAYER and idx < active_player_units.size():
			slot["unit"] = active_player_units[idx]
			idx += 1

	turn_order_updated.emit(slots, current_slot_index)

func start_battle() -> void:
	is_running = true
	current_slot_index = -1
	_reset_stalemate_counters()

	# Mark unassigned player slots as inactive for battle
	for slot in slots:
		if slot["faction"] == UnitData.Faction.PLAYER and not is_instance_valid(slot["unit"]):
			slot["dead"] = true

	# Check immediate win/loss (e.g., player started with 0 units placed)
	var immediate_result := _check_end_condition()
	if immediate_result != Result.ONGOING:
		is_running = false
		battle_ended.emit(immediate_result)
		return

	_advance_to_next_living_slot()
	turn_order_updated.emit(slots, current_slot_index)

## Advances one unit turn (triggered by Spacebar)
func step_turn() -> void:
	if not is_running or slots.is_empty():
		return

	_sync_dead_slots()
	if current_slot_index < 0 or current_slot_index >= slots.size():
		return

	var active_slot: Dictionary = slots[current_slot_index]
	var raw_actor = active_slot.get("unit")

	if is_instance_valid(raw_actor):
		var actor: UnitPiece = raw_actor
		if actor.data.behavior != null:
			var outcome := actor.data.behavior.execute_turn(actor, board)
			if outcome.get("moved", false) or outcome.get("damaged", false):
				activity_in_current_cycle = true

	_sync_dead_slots()

	# Check faction elimination first
	var result := _check_end_condition()
	if result != Result.ONGOING:
		is_running = false
		turn_order_updated.emit(slots, -1)
		battle_ended.emit(result)
		return

	# Track full-cycle stalemate (2 full loops with zero movement & zero damage)
	steps_in_current_cycle += 1
	if steps_in_current_cycle >= slots.size():
		if activity_in_current_cycle:
			inactive_cycles = 0
		else:
			inactive_cycles += 1
		steps_in_current_cycle = 0
		activity_in_current_cycle = false

		if inactive_cycles >= 2:
			is_running = false
			turn_order_updated.emit(slots, -1)
			battle_ended.emit(Result.STALEMATE)
			return

	_advance_to_next_living_slot()
	turn_order_updated.emit(slots, current_slot_index)

func _advance_to_next_living_slot() -> void:
	if slots.is_empty():
		current_slot_index = -1
		return

	for _i in range(slots.size()):
		current_slot_index = (current_slot_index + 1) % slots.size()
		var slot: Dictionary = slots[current_slot_index]
		if not slot["dead"] and is_instance_valid(slot["unit"]):
			return

func _sync_dead_slots() -> void:
	for slot in slots:
		if not slot["dead"] and not is_instance_valid(slot.get("unit")):
			slot["unit"] = null
			slot["dead"] = true

func _check_end_condition() -> Result:
	var player_alive := 0
	var enemy_alive := 0
	for pos in board.grid_state:
		var unit: UnitPiece = board.grid_state[pos]
		if is_instance_valid(unit):
			if unit.faction == UnitData.Faction.PLAYER:
				player_alive += 1
			else:
				enemy_alive += 1

	if enemy_alive == 0:
		return Result.PLAYER_WIN
	if player_alive == 0:
		return Result.ENEMY_WIN
	return Result.ONGOING

func _reset_stalemate_counters() -> void:
	steps_in_current_cycle = 0
	activity_in_current_cycle = false
	inactive_cycles = 0
