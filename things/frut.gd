class_name Frut
extends Node2D

@onready var sprite: Sprite2D = $SpriteOffset/Sprite
var sprite_tween: Tween = null
var exists: bool = true

func get_eaten() -> void:
	if Game.in_undo == false:
		exists = false
		visible = false
		Game.current_undo_step.append([self.get_eaten, []])
	else:
		exists = true
		visible = true

func move(impulse: Vector2) -> void:
	if Game.in_undo:
		impulse *= -1	

	var delta: Vector2 = impulse * Game.CELL_SIZE
	position += delta
	
	if Game.in_undo == false:
		Game.current_undo_step.append([move, [impulse]])
	Animate.cellMove(self, sprite, delta)
