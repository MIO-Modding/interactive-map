class_name WarpLine extends CurvedMapLine


var from_room: RoomPanel:
	set(v):
		from_room = v
		if v != null:
			from = Vector2(v.coords) / 5 * Vector2(1, -1)
var to_room: RoomPanel:
	set(v):
		to_room = v
		if v != null:
			to = Vector2(v.coords) / 5 * Vector2(1, -1)


func _init(from_room_v: RoomPanel = null, to_room_v: RoomPanel = null) -> void:
	width = 1.0
	texture = preload("res://Sprites/dotted_further.png")
	texture_mode = Line2D.LINE_TEXTURE_TILE
	sharp_limit = 0.0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	
	from_room = from_room_v
	to_room = to_room_v
