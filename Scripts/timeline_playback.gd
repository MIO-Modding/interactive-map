class_name TimelinePlayback extends FoldableContainer


signal updated


var playing: bool = false:
	set(v):
		playing = v
		if v:
			$Timer.start()
		else:
			$Timer.stop()
		$VBoxContainer/PlaybackBox/Play.icon = preload("res://Sprites/ui/pause.svg") if v else preload("res://Sprites/ui/play.svg")

@onready var manager: TimelineManager = $"../../../../Timelines"


func _ready() -> void:
	manager.active_changed.connect(setup)
	$Timer.timeout.connect(advance_one)
	$VBoxContainer/Progress.value_changed.connect(func(_f): updated.emit())
	updated.connect(update)
	setup(manager.active_timeline, null)


func setup(line: Timeline, old_line: Timeline) -> void:
	if old_line != null:
		if old_line.object_added.is_connected(update_max_value):
			old_line.object_added.disconnect(update_max_value)
		deliver_items($VBoxContainer/Progress.max_value, 0, old_line)
	
	$VBoxContainer/Progress.value = 1
	$VBoxContainer/Progress.max_value = 1
	$VBoxContainer/Notes.text = ""
	$VBoxContainer/Description.text = "None Selected"
	playing = false
	
	if line != null:
		$VBoxContainer/Active.text = line.timeline_name
		if line.get_object(0) != null:
			$VBoxContainer/Description.text = line.get_object(0).get_description()
		update_max_value(null, line)
		line.object_added.connect(update_max_value)
	else:
		$VBoxContainer/Active.text = "None"


func update() -> void:
	if manager.active_timeline == null:
		return
	
	var previous_obj: TimelineObject = get_current_object(-1)
	var current_obj: TimelineObject = get_current_object()
	
	if current_obj is TimelineObject.TimelineNoteObject:
		$VBoxContainer/Notes.text = current_obj.notes
	$VBoxContainer/Description.text = current_obj.get_description()
	
	var from: String = get_room(previous_obj, true)
	var to_room: String = get_room(current_obj)
	
	if not (from.is_empty() or to_room.is_empty()):
		var to_loc: String
		if current_obj is TimelineObject.TimelineAcquire:
			to_loc = current_obj.serialized_location
		
		if RoomPanel.are_rooms_connected(from, to_room) and not (current_obj is TimelineObject.TimelineTeleport or current_obj is TimelineObject.TimelineQuitout):
			RoomPanel.highlight_route(from, to_room, Globals.main.color_mappings["timeline_path"], updated, true)
		else:
			RoomPanel.highlight_warp(from, to_room, Globals.main.color_mappings["timeline_path"], updated)
		await get_tree().process_frame
		if not to_loc.is_empty():
			var loc_panel := Globals.main.get_location_panel(to_loc)
			var line: LocationLine = loc_panel.point_node.get_meta("line")
			if line != null:
				line.highlight(Globals.main.color_mappings["timeline_path"], updated)
	
	var point_current_room := get_room(current_obj, true)
	if not point_current_room.is_empty():
		Globals.main.get_room_panel(point_current_room).point_node.highlight(Globals.main.color_mappings["timeline_path"] + Color(0.2, 0.2, 0.2), updated)


func get_current_object(deviation: int = 0, skip_notes := false) -> TimelineObject:
	return manager.active_timeline.get_object(roundi($VBoxContainer/Progress.value) + deviation, skip_notes)


func deliver_items(from: int, to: int, line := manager.active_timeline):
	if from < 0 or to < 0:
		return
	var remove: bool = to < from
	
	var queued_refresh: bool = false
	var list: Array[TimelineObject] = line.get_objects().slice(min(to, from), max(to, from))
	for obj: TimelineObject in list:
		if obj is TimelineObject.TimelineAcquire:
			if obj.location != null:
				queued_refresh = true
				if remove:
					obj.location.checked = false
					Globals.main.player_state.prog_items.erase(obj.location.vanilla_item)
				else:
					obj.location.checked = true
					Globals.main.player_state.prog_items.append(obj.location.vanilla_item)
	if queued_refresh:
		Globals.main.update_itempool.emit()


func get_room(obj: TimelineObject, want_past := true) -> String:
	if obj is TimelineObject.TimelineRoomObject:
		return obj.room_id
	elif obj is TimelineObject.TimelineQuitout:
		if want_past:
			var all := manager.active_timeline.get_objects()
			var sublist: Array[TimelineObject] = all.slice(0, all.find(obj))
			sublist.reverse()
			for i: TimelineObject in sublist:
				if i is TimelineObject.TimelineCheckpoint:
					return i.room_id
	elif obj is TimelineObject.TimelineAcquire:
		return obj.serialized_location.get_slice(":", 0)
	return ""


func update_max_value(_from_obj: TimelineObject = null, timeline: Timeline = manager.active_timeline) -> void:
	$VBoxContainer/Progress.max_value = timeline.get_objects().size()


func insert_new_object(obj: TimelineObject, jump_to_it := true) -> void:
	if manager.active_timeline == null:
		return
	manager.active_timeline.add_object(obj, $VBoxContainer/Progress.value)
	if jump_to_it:
		await get_tree().process_frame
		advance_one(1)


func go_to_start() -> void:
	deliver_items($VBoxContainer/Progress.value, 0)
	$VBoxContainer/Progress.value = 0
	$VBoxContainer/Notes.text = ""


func retreat_one() -> void:
	deliver_items($VBoxContainer/Progress.value, $VBoxContainer/Progress.value - 1)
	$VBoxContainer/Progress.value -= 1


func toggle_play() -> void:
	playing = not playing


func advance_one(advance_amount := -1) -> void:
	if advance_amount == -1:
		advance_amount = get_advance_amount()
	deliver_items($VBoxContainer/Progress.value, $VBoxContainer/Progress.value + advance_amount)
	$VBoxContainer/Progress.value += advance_amount
	if $VBoxContainer/Progress.value >= $VBoxContainer/Progress.max_value:
		playing = false


func get_advance_amount() -> int:
	var result: int = 1
	if $VBoxContainer/SkipNotes.button_pressed:
		while get_current_object(result) is TimelineObject.TimelineNoteObject:
			if result + $VBoxContainer/Progress.value >= $VBoxContainer/Progress.max_value:
				return result
			result += 1
	return result


func go_to_end() -> void:
	deliver_items(0, $VBoxContainer/Progress.max_value)
	$VBoxContainer/Progress.value = $VBoxContainer/Progress.max_value


func _on_h_slider_drag_ended(value_changed: bool) -> void:
	if value_changed:
		$Timer.wait_time = 1 / $VBoxContainer/HSlider.value


func _on_disable_pressed() -> void:
	manager.active_timeline = null


func _on_quitout_pressed() -> void:
	manager.active_timeline.add_object(TimelineObject.TimelineQuitout.new())
