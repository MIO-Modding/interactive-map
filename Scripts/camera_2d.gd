class_name MapCamera extends Camera2D


signal zoom_changed(value: float)

var pos_last_frame: Vector2

@onready var map_node: Control = get_parent().get_parent().get_parent().get_parent()
@onready var draw_node: Node2D = $"../DrawNode"


func _ready() -> void:
	pos_last_frame = get_viewport().get_mouse_position()
	get_viewport().size_changed.connect(set_mouse_label)
	set_mouse_label()
	draw_node.draw.connect(update_shape_visualization)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		set_mouse_label()
		if not Input.is_action_pressed("mouse1"):
			return
	if event is InputEventJoypadMotion:
		return
	
	var previous_zoom: Vector2 = zoom
	
	if get_parent().get_parent().get_parent().is_visible_in_tree():
		if get_viewport().get_mouse_position().y < get_viewport_rect().size.y - 130: # and not in_settings_box(get_viewport().get_mouse_position()):
			if Input.is_action_just_released("scroll_up"):
				zoom *= 1.1
			if Input.is_action_just_released("scroll_down"):
				zoom /= 1.1
			clamp_zoom()
			if Input.is_action_just_pressed("scroll_down") or Input.is_action_just_pressed("scroll_up"):
				if ceilf(zoom.x / 3) != ceilf(previous_zoom.x / 3):
					zoom_changed.emit(zoom.x)
			
			if zoom != previous_zoom:
				position = get_global_mouse_position() - ((get_global_mouse_position() - position) * (previous_zoom / zoom))
			
			if Input.is_action_just_pressed("mouse1") and event.is_action("mouse1"):
				if Input.is_action_pressed("f"):
					make_new_marker()
				else:
					run_click(event.double_click)
				pos_last_frame = get_viewport().get_mouse_position()
			if Input.is_action_pressed("mouse1"):
				position = position + ((pos_last_frame - get_viewport().get_mouse_position()) / zoom.x)
				pos_last_frame = get_viewport().get_mouse_position()
			
			if Input.is_action_just_pressed("copy"):
				DisplayServer.clipboard_set(get_mouse_pos_string())


func in_settings_box(pos: Vector2) -> bool:
	var box: Control = map_node.get_node("MapSettings/H")
	var result: bool = Rect2i(box.global_position, box.size).has_point(pos)
	return result


func clamp_zoom() -> void:
	zoom = zoom.clamp(Vector2(0.5, 0.5), Vector2(30, 30))


func set_mouse_label() -> void:
	map_node.get_node("MousePos").text = get_mouse_pos_string() + "\nCtrl+Shift+C to copy"


func get_mouse_pos_string() -> String:
	@warning_ignore("static_called_on_instance")
	var coords := Globals.get_coords(get_global_mouse_position())
	if Input.is_action_pressed("f"):
		return str(coords)
	else:
		return str(Vector2i(coords))


func update_shape_visualization() -> void:
	var shape: String = map_node.shape_option.get_item_text(map_node.shape_option.selected)
	
	match shape:
		"Shape...":
			pass
		"Circle":
			var center = map_node.get_node("MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/PositionContainer/VBoxContainer/Circle/CirclePosition").values
			center = Vector2(center) / 5
			@warning_ignore("integer_division")
			draw_node.draw_circle(center * Vector2(1, -1), 
			map_node.get_node("MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/PositionContainer/VBoxContainer/Circle/CircleRadius").value / 5, Color(0.0, 0.795, 1.0, 0.543))


func make_new_marker(at := Vector2.ZERO) -> void:
	if at.is_zero_approx():
		@warning_ignore("static_called_on_instance")
		at = Globals.get_coords(get_global_mouse_position())
	var marker_panel: MarkerPanel = preload("res://Scenes/marker_panel.tscn").instantiate()
	var marker := Marker.make_new_marker()
	marker_panel.point = marker
	marker.panel = marker_panel
	$"../Markers".add_child(marker)
	@warning_ignore("static_called_on_instance")
	marker.position = Globals.get_pos(at)
	marker_panel.get_node("HBoxContainer/Vector2iBox").tree_entered.emit()
	marker_panel.get_node("HBoxContainer/Vector2iBox").values = Vector2i(at)
	marker_panel._ready()
	await get_tree().process_frame
	Globals.main.marker_set.markers.append(marker_panel)
	Globals.main.marker_set.save()


func run_click(double := false) -> void:
	var closest_point := find_closest_point()
	if closest_point != null:
		Globals.main.point_clicked(closest_point, double)
		return
	var closest_line := find_closest_line()
	if closest_line != null:
		Globals.main.line_clicked(closest_line)
		return


func find_closest_point() -> Node2D:
	var mouse_pos := get_global_mouse_position()
	var closest_point: Node2D = null
	var closest_dist: float = -1.0
	
	for i: Node2D in $"../Points".get_children() + $"../LocPoints".get_children() + $"../Markers".get_children():
		if not i.is_visible_in_tree():
			continue
		
		var dist: float = i.position.distance_to(mouse_pos)
		if dist < 2 and (dist < closest_dist or closest_dist == -1.0):
			closest_point = i
			closest_dist = dist
	
	return closest_point


func find_closest_line() -> TransitionLine:
	var mouse_pos := get_global_mouse_position()
	var closest_line: TransitionLine = null
	var closest_dist: float = -1.0
	
	for i: TransitionLine in $"../Lines".get_children():
		if not i.is_visible_in_tree():
			continue
		if i.points.size() < 2:
			continue
		if i.points[0] == i.points[1]:
			printerr("Equal transition line points (%s)" % str(i.points[0]))
			continue
		var dist = distance_to_line(mouse_pos, i.points[0], i.points[1])
		if dist > 2:
			continue
		if dist < closest_dist or closest_dist == -1.0:
			closest_dist = dist
			closest_line = i
	return closest_line


static func distance_to_line(point: Vector2, end1: Vector2, end2: Vector2) -> float:
	return point.distance_to(Geometry2D.get_closest_point_to_segment(point, end1, end2))
