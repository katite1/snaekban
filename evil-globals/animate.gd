extends Node

func cellMove(entity: Node2D, sprite: Sprite2D, delta: Vector2) -> void:
	if entity.sprite_tween:
		entity.sprite_tween.kill()
	
	sprite.position = -delta
	entity.sprite_tween = create_tween()
	entity.sprite_tween.tween_property(sprite, "position", Vector2.ZERO, Game.turn_animation_length)
