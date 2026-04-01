extends Node2D

var player_color;
var status;
var player_2_type;

var is_dragging: bool;
var selected_piece: Piece = null;
var previous_position = null;

@onready var board = $Board

func _ready():
	init_game()
	
func _input(event):
	if Input.is_action_just_pressed("left_click"):
		#Maybe get_local_mouse_position or get_viewport().get_mouse_position
		var pos = get_pos_under_mouse()
		selected_piece = board.get_piece(pos)
		if selected_piece == null or selected_piece.color != status:
			return
		is_dragging = true
		previous_position = selected_piece.position
		selected_piece.z_index = 100
	elif event is InputEventMouseMotion and is_dragging:
		selected_piece.position = get_global_mouse_position()
	elif Input.is_action_just_released("left_click") and is_dragging:
		var is_valid_move = drop_piece()
		if !is_valid_move:
			selected_piece.position = previous_position
		selected_piece.z_index = 1
		selected_piece = null
		is_dragging = false
		
	
func init_game():
	is_dragging = false
	player_color = Globals.COLORS.WHITE
	status = Globals.COLORS.WHITE
	player_2_type = Globals.PLAYER_2_TYPE.HUMAN
	
func get_pos_under_mouse():
	var pos = get_global_mouse_position()
	pos.x = int(pos.x / Globals.CELL_SIZE)
	pos.y = int(pos.y / Globals.CELL_SIZE)
	return pos
	
func drop_piece() -> bool:
	var to_move = get_pos_under_mouse()
	if valid_move(selected_piece.board_position, to_move):
		var dest_piece = board.get_piece(to_move)
		if dest_piece != null and dest_piece.color != selected_piece.color:
			board.delete_piece(dest_piece)
		selected_piece.move_position(to_move)
		status = Globals.COLORS.BLACK if status == Globals.COLORS.WHITE else Globals.COLORS.WHITE
		return true
	return false
	
func valid_move(from_pos, to_pos):
	var board_copy = board.clone()
	var src_piece = board_copy.get_piece(from_pos)
	if (
		to_pos not in src_piece.get_moveable_positions()
		and
		to_pos not in src_piece.get_threatened_positions()
	):
		return false
		
	var dst_piece = board_copy.get_piece(to_pos)
	if dst_piece != null:
		board_copy.delete_piece(dst_piece)
	src_piece.move_position(to_pos)
	
	for piece in board_copy.pieces:
		if status == Globals.COLORS.BLACK and board_copy.black_king_pos in piece.get_threatened_positions():
			return false
		if status == Globals.COLORS.WHITE and board_copy.white_king_pos in piece.get_threatened_positions():
			return false
	
	return true
