extends Node2D

var snakes: Array[Snaek] = []
var snake_heads: Array[Snaek] = []
var turn_consumed: bool = false


func undo() -> void:
	var undo_state: Array[Variant] = Game.undo_stack.pop_back()

	for undo_action: Array[Variant] in undo_state:
		undo_action[0].callv(undo_action[1])

func queryAtPosition(pos: Vector2) -> Array[Variant]:
	pos = round(pos)
	var results: Array[Variant] = []
	for child in get_children():
		if child is TileMapLayer:
			var cell_position: Vector2 = child.local_to_map(child.to_local(pos))
			var tile: TileData = child.get_cell_tile_data(cell_position)
			if tile != null:
				results.append(child)
		else:
			if round(child.position) == round(pos):
				if child.get("exists") == null or child.exists == true:
					results.append(child)
	return results

func tile_map_has_collision_bit(tilemap: TileMapLayer, bit: int) -> bool:
	var layers: int = tilemap.tile_set.get_physics_layer_collision_layer(0)
	return layers & (1 << (bit - 1))

func get_cell(pos: Vector2) -> Variant:
	for thing: Variant in queryAtPosition(pos):
		if thing is TileMapLayer:
			#TODO: add global collision layer enum
			if tile_map_has_collision_bit(thing, 2):
				return thing
		elif thing is Snaek:
			return thing
		elif thing is Box:
			return thing
		elif thing is Frut and thing.exists:
			return thing
	return null

func cell_has_frut(pos: Vector2) -> Frut:
	for thing: Variant in queryAtPosition(pos):
		if thing is Frut:
			return thing
	return null

func push_frut(frut: Frut, movement: Vector2) -> bool:
	var target_position: Vector2 = frut.position + movement
	var target_cell: Node2D = get_cell(target_position)
	if target_cell == null:
		frut.move(movement.normalized())
		return true
	if target_cell is Frut:
		if push_frut(target_cell, movement):
			frut.move(movement.normalized())
			return true
	return false

func push_box(box: Box, movement: Vector2) -> bool:
	var target_position: Vector2 = box.position + movement
	var target_cell: Node2D = get_cell(target_position)
	if target_cell == null:
		box.move(movement.normalized())
		return true
	if target_cell is Frut:
		if push_frut(target_cell, movement):
			box.move(movement.normalized())
			return true

	return false
	
func move_snakes(direction: Vector2) -> void:
	var movement: Vector2 = direction * Game.CELL_SIZE
	for snake_head in snake_heads:
		var target_position: Vector2 = snake_head.position + movement
		var target_cell: Node2D = get_cell(target_position)

		if target_cell == null || target_cell is Frut:
			snake_head.move(direction)
			turn_consumed = true
		
		if target_cell is Box:
			if push_box(target_cell, movement):
				snake_head.move(direction)
				turn_consumed = true
			
		#TODO: fix functionality for going into into own tails cell
		#if target_cell is Snaek and target_cell.child == null and target_cell.snaek_id == snake_head.snaek_id:
			#snake_head.move(direction)

func check_win() -> void:
	if get_children().all(
		func(e: Node) -> bool:
			return (not e is Frut) or (e is Frut and e.exists == false)
	):
		Game.won()

func eat_frut() -> void:
	for snake_head in snake_heads:
		var frut: Frut = cell_has_frut(snake_head.position)
		if frut:
			snake_head.eat_frut()
			frut.get_eaten()

func _process(_delta: float) -> void:
	if Game.turnReady() == false:
		return
	Game.current_undo_step = []
	turn_consumed = false

	#TODO: track child relative addition/removal instead of refetching every frame
	snakes = []
	for child in get_children():
		if child is Snaek:
			snakes.append(child)
	snake_heads = []
	for snake in snakes:
		if snake.is_head:
			snake_heads.append(snake)

	if Input.is_action_pressed("up"):
		move_snakes(Vector2.UP)
		eat_frut()
		check_win()
	elif Input.is_action_pressed("right"):
		move_snakes(Vector2.RIGHT)
		eat_frut()
		check_win()
	elif Input.is_action_pressed("down"):
		move_snakes(Vector2.DOWN)
		eat_frut()
		check_win()
	elif Input.is_action_pressed("left"):
		move_snakes(Vector2.LEFT)
		eat_frut()
		check_win()
	elif Input.is_action_pressed("undo"):
		if Game.undo_stack.size() > 0:
			Game.in_undo = true
			undo()
			Game.in_undo = false
			turn_consumed = true
		
	if turn_consumed:
		if Game.current_undo_step.size() > 0:
			Game.undo_stack.append(Game.current_undo_step)
		Game.doTurn()
