class_name Timeline extends PanelContainer


signal object_added(object: TimelineObject)

const TIMELINES_PATH: String = "user://Data/Timelines/"

var timeline_name: String:
	set(v):
		timeline_name = v
		if $V/H/Name.text != v:
			$V/H/Name.text = v

var is_active := false:
	set(v):
		$V/H/Active.disabled = v


func _init(t_name: String = "", start: String = Globals.ABSOLUTE_STARTING_ROOM, add_start := true) -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var v_box := VBoxContainer.new()
	v_box.name = &"V"
	add_child(v_box)
	
	var heading_box := HBoxContainer.new()
	heading_box.name = &"H"
	v_box.add_child(heading_box)
	
	var name_line := LineEdit.new()
	name_line.name = &"Name"
	name_line.custom_minimum_size.x = 180
	name_line.placeholder_text = "Timeline Name..."
	name_line.add_theme_font_size_override("font_size", 20)
	name_line.text_changed.connect(func(e): timeline_name = e)
	heading_box.add_child(name_line)
	
	var active_button := Button.new()
	active_button.name = &"Active"
	active_button.text = "Set as Active"
	active_button.add_theme_font_size_override("font_size", 20)
	active_button.pressed.connect(claim_active)
	heading_box.add_child(active_button)
	
	var save_button := Button.new()
	save_button.name = &"Save"
	save_button.text = "Save"
	save_button.add_theme_font_size_override("font_size", 20)
	save_button.pressed.connect(save)
	heading_box.add_child(save_button)
	
	if OS.has_feature("web"):
		var download_button := Button.new()
		download_button.name = &"Download"
		download_button.text = "Download"
		download_button.add_theme_font_size_override("font_size", 20)
		download_button.pressed.connect(download)
		heading_box.add_child(download_button)
	
	var saved_indicator := Label.new()
	saved_indicator.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	saved_indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	saved_indicator.add_theme_font_size_override("font_size", 20)
	heading_box.add_child(saved_indicator)
	
	var seperator := HSeparator.new()
	v_box.add_child(seperator)
	
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = 230
	scroll.name = &"S"
	v_box.add_child(scroll)
	
	var h_box := HBoxContainer.new()
	h_box.name = &"H"
	h_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	#h_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h_box.custom_minimum_size.y = 200
	h_box.custom_maximum_size.y = 200
	scroll.add_child(h_box)
	
	var adder := VBoxContainer.new()
	adder.name = &"A"
	adder.custom_minimum_size.x = 100
	adder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h_box.add_child(adder)
	
	var move_adder := Button.new()
	move_adder.name = &"MoveAdder"
	move_adder.text = "Go To..."
	move_adder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	move_adder.pressed.connect(func(): add_object(TimelineObject.TimelineMove.new()))
	adder.add_child(move_adder)
	
	var acquire_adder := Button.new()
	acquire_adder.name = &"AcquireAdder"
	acquire_adder.text = "Pick Up..."
	acquire_adder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	acquire_adder.pressed.connect(func(): add_object(TimelineObject.TimelineAcquire.new()))
	adder.add_child(acquire_adder)
	
	var checkpoint_adder := Button.new()
	checkpoint_adder.name = &"CheckpointAdder"
	checkpoint_adder.text = "Checkpoint At..."
	checkpoint_adder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	checkpoint_adder.pressed.connect(func(): add_object(TimelineObject.TimelineCheckpoint.new()))
	adder.add_child(checkpoint_adder)
	
	var teleport_adder := Button.new()
	teleport_adder.name = &"TeleportAdder"
	teleport_adder.text = "Teleport To..."
	teleport_adder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	teleport_adder.pressed.connect(func(): add_object(TimelineObject.TimelineTeleport.new()))
	adder.add_child(teleport_adder)
	
	var quitout_adder := Button.new()
	quitout_adder.name = &"QuitoutAdder"
	quitout_adder.text = "Quitout"
	quitout_adder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	quitout_adder.pressed.connect(func(): add_object(TimelineObject.TimelineQuitout.new()))
	adder.add_child(quitout_adder)
	
	var notes_adder := Button.new()
	notes_adder.name = &"NotesAdder"
	notes_adder.text = "Note..."
	notes_adder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	notes_adder.pressed.connect(func(): add_object(TimelineObject.TimelineNoteObject.new()))
	adder.add_child(notes_adder)
	
	if add_start:
		add_object(TimelineObject.TimelineStart.new(start))
	
	timeline_name = t_name


func add_object(obj: TimelineObject, insert_idx: int = -1) -> void:
	if not is_inside_tree():
		await tree_entered
	
	$V/S/H.add_child(obj)
	$V/S/H.move_child(obj, ($V/S/H.get_child_count() - 1 + insert_idx) if insert_idx < 0 else insert_idx)
	obj.update_arrows.call_deferred()
	object_added.emit(obj)


func get_objects() -> Array[TimelineObject]:
	var result: Array[TimelineObject]
	for i in $V/S/H.get_children():
		if i is TimelineObject:
			result.append(i)
	return result


func get_object(idx: int, skip_notes := false) -> TimelineObject:
	if idx < 0:
		return null
	
	var last_non_notes: TimelineObject = null
	for i in $V/S/H.get_children():
		if i is TimelineObject:
			if not i is TimelineObject.TimelineNoteObject:
				last_non_notes = i
			
			idx -= 1
			if idx == 0:
				if skip_notes and i is TimelineObject.TimelineNoteObject:
					return last_non_notes
				else:
					return i
	return null


func save() -> void:
	save_timeline(self)


func download() -> void:
	if OS.has_feature("web"):
		save()
		var stringified: String
		var file := FileAccess.open(TIMELINES_PATH + timeline_name + ".dat", FileAccess.READ)
		stringified = file.get_as_text()
		JavaScriptBridge.download_buffer(stringified.to_utf8_buffer(), timeline_name + ".dat")


static func save_timeline(line: Timeline) -> void:
	if not DirAccess.dir_exists_absolute(TIMELINES_PATH):
		DirAccess.make_dir_recursive_absolute(TIMELINES_PATH)
	
	var full_path: String = TIMELINES_PATH + line.timeline_name + ".dat"
	var file := FileAccess.open(full_path, FileAccess.WRITE)
	for obj: TimelineObject in line.get_objects():
		file.store_line(obj.save_entry())
	
	file.close()


static func load_timeline(t_name: String) -> Timeline:
	if not DirAccess.dir_exists_absolute(TIMELINES_PATH):
		DirAccess.make_dir_recursive_absolute(TIMELINES_PATH)
	
	var result := Timeline.new(t_name, "", false)
	var full_path: String = TIMELINES_PATH + t_name + ".dat"
	if not FileAccess.file_exists(full_path):
		return result
	var file := FileAccess.open(full_path, FileAccess.READ)
	var stringified := file.get_as_text()
	for part: String in stringified.split("\n"):
		var sections: Array[String]
		sections.assign(Array(part.split(" >| ")))
		match sections[0]:
			"note ":
				result.add_object(TimelineObject.TimelineNoteObject.from_entry(sections[1]))
			"start":
				result.add_object(TimelineObject.TimelineStart.from_entry(sections[1]))
			"get  ":
				result.add_object(TimelineObject.TimelineAcquire.from_entry(sections[1]))
			"go to":
				result.add_object(TimelineObject.TimelineMove.from_entry(sections[1]))
			"save ":
				result.add_object(TimelineObject.TimelineCheckpoint.from_entry(sections[1]))
			"quit ":
				result.add_object(TimelineObject.TimelineQuitout.from_entry(sections[1]))
			"warp ":
				result.add_object(TimelineObject.TimelineTeleport.from_entry(sections[1]))
	
	return result


func close() -> void:
	queue_free()


func claim_active() -> void:
	get_manager().active_timeline = self


func get_manager() -> TimelineManager:
	return get_node("../../../..")
