extends Node2D
class_name Piece

@onready var sprite = $Sprite2D


const SPRITE_SIZE = 16
const CELL_SIZE = 60

@export var piece_type: Globals.PIECE_TYPES
@export var color: Globals.COLORS
@export var board_position: Vector2

var board_handle;

@export var moved: bool;
const X_OFFSET = 30
const Y_OFFSET = 30

func init_piece(
	type: Globals.PIECE_TYPES,
	col: Globals.COLORS,
	board_pos: Vector2,
	board
):
	piece_type = type
	color = col
	board_position = board_pos
	board_handle = board
	moved = false
	
	update_sprite()
	position = update_position(board_position[0], board_position[1])

func update_position(x: float, y: float) -> Vector2:
	return Vector2(
		X_OFFSET + x * CELL_SIZE,
		Y_OFFSET + y * CELL_SIZE,
	)

func update_sprite():
	if sprite:
		var region_pos = Globals.SPRITE_MAPPING[color][piece_type]
		sprite.region_rect = Rect2(
			region_pos.y * SPRITE_SIZE,
			region_pos.x * SPRITE_SIZE,
			SPRITE_SIZE,
			SPRITE_SIZE
		)

func move_position(to_move: Vector2):
	moved = true
	board_position = to_move
	position = update_position(board_position[0], board_position[1])
	
	if piece_type == Globals.PIECE_TYPES.KING:
		board_handle.register_king(board_position, color)
		
	if piece_type == Globals.PIECE_TYPES.PAWN and (
		(color == Globals.COLORS.BLACK and to_move[1] == 7) or
		(color == Globals.COLORS.WHITE and to_move[1] == 0)
	):
		piece_type = Globals.PIECE_TYPES.QUEEN
		update_sprite()
		
func clone(_board):
	var piece = self.duplicate()
	piece.board_handle = _board
	return piece
	
func get_moveable_positions():
	match piece_type: 
		Globals.PIECE_TYPES.PAWN: return pawn_move_pos()
		_: return []
		
	
func get_threatened_positions():
	match piece_type: 
		Globals.PIECE_TYPES.PAWN: return pawn_threat_pos()
		_: return []
		
const PAWN_SPOT_INCREMENTS_MOVE = [[0,1]]
const PAWN_SPOT_INCREMENTS_MOVE_FIRST = [[0,1], [0,2]]
const PAWN_SPOT_INCREMENTS_TAKE = [[1,1], [-1,1]]


func pawn_threat_pos():
	var positions = []
	for inc in PAWN_SPOT_INCREMENTS_TAKE:
		var pos = board_handle.spot_search_threat(
			color,
			board_position[0],
			board_position[1],
			inc[0],
			inc[1] if color == Globals.COLORS.BLACK else -inc[1],
			true,
			false
		)
		if pos != null:
			positions.append(pos)
	return positions
	
func pawn_move_pos():
	var positions = []
	var increments = PAWN_SPOT_INCREMENTS_MOVE if moved else PAWN_SPOT_INCREMENTS_MOVE_FIRST
	for inc in increments:
		var pos = board_handle.spot_search_threat(
			color,
			board_position[0],
			board_position[1],
			inc[0],
			inc[1] if color == Globals.COLORS.BLACK else -inc[1],
			false,
			true
		)
		if pos != null:
			positions.append(pos)
		else:
			break
			
	for inc in PAWN_SPOT_INCREMENTS_TAKE:
		var pos = board_handle.spot_search_threat(
			color,
			board_position[0],
			board_position[1],
			inc[0],
			inc[1] if color == Globals.COLORS.BLACK else -inc[1],
			true,
			false
		)
		if pos != null:
			positions.append(pos)
	return positions
