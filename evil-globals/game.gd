extends Node

var current_level_id: int = 1
var current_level: Node = null

enum STATE {IDLE, TURN_READY, TURN_ANIMATING}
var state := STATE.TURN_READY
var _pending_state: STATE = STATE.IDLE
var turn_animation_length: float = 0.1
var in_undo: bool = false
var undo_stack: Array[Variant] = []
var current_undo_step: Array[Variant] = []
const CELL_SIZE = 8

func load_level(level_id: int) -> void:
	current_level = load("res://levels/" + str(level_id) + ".tscn").instantiate()
	get_tree().current_scene.add_child(current_level)

func clear_level() -> void:
	current_level.queue_free()

func cleanup() -> void:
	undo_stack = []
	current_undo_step = []

func turnReady() -> bool:
	return state == STATE.TURN_READY

func doTurn() -> void:
	_pending_state = STATE.TURN_ANIMATING
	await get_tree().create_timer(turn_animation_length).timeout
	state = STATE.TURN_READY

func _process(_delta: float) -> void:
	if _pending_state:
		state = _pending_state
		_pending_state = STATE.IDLE

func won() -> void:
	current_level_id += 1
	clear_level()
	cleanup()
	load_level(current_level_id)
