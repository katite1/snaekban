class_name Snaek
extends Node2D

const snaek_parts = {
	"head": preload("res://assets/snaek/head.png"),
	"body": preload("res://assets/snaek/body.png"),
	"body_corner": preload("res://assets/snaek/body-corner.png"),
	"tail": preload("res://assets/snaek/tail.png"),
}


@onready var _sprite: Sprite2D = $SpriteRotationPoint/Sprite
@onready var _item_area: Area2D = $ItemArea
@export var is_head: bool
@export var child: Snaek
var parent: Snaek

var snaek_scene: PackedScene = preload("res://things/snaek.tscn")
var sprite_tween: Tween = null
var snaek_id: int = 0

var last_position: Vector2 = Vector2.ZERO
var movement_direction: Vector2 = Vector2.ZERO


func _ready() -> void:
	if child:
		child.parent = self
	
	if snaek_id == null:
		snaek_id = get_instance_id()
		child.snaek_id = snaek_id
	set_sprite(false)
	
func move(impulse: Vector2) -> void:
	if Game.in_undo:
		impulse *= -1
	
	last_position = position
	movement_direction = impulse.normalized()

	if child and Game.in_undo == false:
		child.move(child.position.direction_to(position))

	var delta: Vector2 = impulse * Game.CELL_SIZE
	position += delta
		
	# Only call set sprite for head as it will call it down the body itself
	if Game.in_undo:
		set_sprite(false)
	elif is_head:
		set_sprite(true)

	if Game.in_undo == false:
		Game.current_undo_step.append([move, [impulse]])	
	Animate.cellMove(self, _sprite, delta)

func is_body_corner() -> bool:
	var delta: Vector2 = Vector2(parent.position - child.position).normalized()
	
	return [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT].has(delta) == false

func do_flip_body_corner() -> bool:
	var parent_direction: Vector2 = Vector2(parent.position - position).normalized()
	var child_direction: Vector2 = Vector2(child.position - position).normalized()
	
	var flip_sprite: bool = (
		parent_direction == Vector2.UP and child_direction == Vector2.LEFT ||
		parent_direction == Vector2.LEFT and child_direction == Vector2.DOWN ||
		parent_direction == Vector2.DOWN and child_direction == Vector2.RIGHT ||
		parent_direction == Vector2.RIGHT and child_direction == Vector2.UP
	)
	return flip_sprite

func set_sprite(recursive: bool) -> void:
	if is_head:
		_sprite.texture = snaek_parts.head
		_sprite.rotation = movement_direction.rotated(deg_to_rad(90)).angle()
	else:
		_sprite.texture = snaek_parts.body
		_sprite.rotation = movement_direction.rotated(deg_to_rad(90)).angle()
	if is_head == false and child == null:
		_sprite.texture = snaek_parts.tail
		var parent_direction: Vector2 = Vector2(parent.position - position).normalized()
		_sprite.rotation = parent_direction.rotated(deg_to_rad(90)).angle()
	if is_head == false and child and is_body_corner():
		_sprite.texture = snaek_parts.body_corner
		_sprite.rotation = movement_direction.rotated(deg_to_rad(90)).angle()
		if do_flip_body_corner():
			_sprite.rotation = movement_direction.rotated(deg_to_rad(-180)).angle()

	if recursive and child:
		child.set_sprite(recursive)

func eat_frut() -> void:
	grow()
		
func grow() -> void:
		if child:
			child.grow()
		elif child == null:
			if Game.in_undo == false:
				var new_tail: Snaek = snaek_scene.instantiate()
				get_parent().add_child.call_deferred(new_tail)
				new_tail.position = last_position
				child = new_tail
				child.parent = self
				_sprite.texture = snaek_parts.body
				Game.current_undo_step.append([grow, []])
			else:
				parent.child = null
				queue_free()
		
