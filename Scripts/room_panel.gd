class_name RoomPanel extends FeaturePanel


var region_name: String:
	set(v):
		region_name = v
		$HBoxContainer/Region.text = v
var room_id: String:
	set(v):
		room_id = v
		$HBoxContainer/ID.text = v
var connected_rooms: Array[String]:
	set(v):
		connected_rooms.assign(v)
		for i in $HBoxContainer/Connected/VBoxContainer.get_children():
			i.queue_free()
		for i in v:
			var label := Label.new()
			label.text = i
			$HBoxContainer/Connected/VBoxContainer.add_child(label)
var logical_coords: Vector2i:
	set(v):
		logical_coords = v
		$HBoxContainer/LogicalCoords.text = str(v)
var logical_coords_description: String:
	set(v):
		logical_coords_description = v
		$HBoxContainer/LogicalCoordsNotes.text = v
var notes: String:
	set(v):
		notes = v
		$HBoxContainer/Notes.text = v
var coords: Vector2i:
	set(v):
		coords = v
		$HBoxContainer/Coords.text = str(v)

var point_node: RoomPoint

var astar_id: int


const BASE_WIKITEXT: String = """
# Room: %s (%s)

### Connected Rooms
- %s

### Coordinates
Position: %s
Logical Center: %s

### Notes
%s
"""


func _init() -> void:
	await tree_entered
	for i in get_child(0).get_children():
		if i is Label:
			i.add_theme_color_override("font_color", Color.WHITE)


func update() -> void:
	var main: Main = $/root/Main
	if main.highlight_reachable_rows:
		if main.reachable_rooms.has(room_id):
			modulate = Globals.main.color_mappings.intended
		elif main.simple_reachable_rooms.has(room_id):
			modulate = Globals.main.color_mappings.simple
		elif main.advanced_reachable_rooms.has(room_id):
			modulate = Globals.main.color_mappings.advanced
		else:
			modulate = Color.WHITE


func get_wikitext() -> String:
	@warning_ignore("static_called_on_instance")
	return BASE_WIKITEXT % [
		Globals.fix_underscores(room_id), 
		region_name, 
		get_connected_markdown(), 
		str(coords), 
		("%s (%s)" % [str(logical_coords), logical_coords_description]) if logical_coords != Vector2i.ZERO else "N/A",
		Globals.fix_underscores(notes),
	]


func get_pagename() -> String:
	return room_id


func get_connected_markdown() -> String:
	return "\n- ".join(connected_rooms.map(Globals.fix_underscores))


func highlight_path() -> void:
	if room_id.is_empty():
		return
	var timer := get_tree().create_timer(5)
	highlight_route(Globals.main.starting_room, room_id, Globals.main.color_mappings["route_path"], timer.timeout)


static func highlight_route(from: String, to: String, color := Globals.main.color_mappings["route_path"], end := Signal(), defer := false, result: Array[TransitionLine] = []):
	var defer_list: Array[TransitionPanel]
	
	var path_string: String
	var path: Array[String]
	path.assign(Array(Globals.main.astar_web.get_id_path(Globals.main.room_order.find(from), Globals.main.room_order.find(to))).map(func(e): return Globals.main.room_order[e]))
	path_string = "->".join(path)
	for i: TransitionPanel in Globals.main.get_node("TabContainer/TransitionRequirements/VBoxContainer").get_children():
		if (i.from + "->" + i.to) in path_string or (i.to + "->" + i.from) in path_string:
			result.append(i.transition_line)
			if defer:
				defer_list.append(i)
			else:
				i.transition_line.highlight(color, end)
	
	await Globals.get_tree().process_frame
	
	if defer:
		for i in defer_list:
			i.transition_line.highlight(color, end)


static func highlight_warp(from: String, to: String, color := Globals.main.color_mappings["route_path"], end := Signal()):
	var line := WarpLine.new(Globals.main.get_room_panel(from), Globals.main.get_room_panel(to))
	Globals.main.get_node("TabContainer/Map").map_node.get_node("WarpLines").add_child(line)
	line.highlight(color, end)
	await end
	line.queue_free()


static func are_rooms_connected(from: String, to: String) -> bool:
	return not Globals.main.astar_web.get_point_path(Globals.main.room_order.find(from), Globals.main.room_order.find(to)).is_empty()


func add_to_timeline(obj: TimelineObject) -> void:
	Globals.main.get_node("TabContainer/Map/MapSettings/H/TimelinePlayback").insert_new_object(obj)


func _on_link_pressed() -> void:
	Globals.main.get_node("TabContainer/Info").add_page(Globals.main.get_room_panel($HBoxContainer/ID.text))


func _on_timeline_pressed() -> void:
	add_to_timeline(TimelineObject.TimelineMove.new(room_id))


func _on_timeline_c_pressed() -> void:
	add_to_timeline(TimelineObject.TimelineCheckpoint.new(room_id))


func _on_timeline_w_pressed() -> void:
	add_to_timeline(TimelineObject.TimelineTeleport.new(room_id))


class RoomPoint extends Polygon2D:
	
	
	var base_color: Color:
		set(v):
			base_color = v
			override_color = override_color
	var override_color := Color.TRANSPARENT:
		set(v):
			override_color = v
			if v == Color.TRANSPARENT:
				self_modulate = base_color
			else:
				self_modulate = override_color
	
	var id: String
	
	
	func highlight(h_color := Globals.main.color_mappings["route_path"], end := Signal()) -> void:
		override_color = h_color
		if not end.is_null():
			await end
		override_color = Color.TRANSPARENT
