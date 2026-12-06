class_name TimelineObject extends PanelContainer


var main_display: String:
	set(v):
		main_display = v
		$V/Display.text = main_display

var icon: Texture2D:
	set(v):
		icon = v
		$V/Icon.texture = v


func _init() -> void:
	custom_minimum_size = Vector2.ONE * 200
	
	var v_box := VBoxContainer.new()
	v_box.name = &"V"
	add_child(v_box)
	
	var label := Label.new()
	label.text = main_display
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	label.name = &"Display"
	v_box.add_child(label)
	
	var texture := TextureRect.new()
	texture.name = &"Icon"
	texture.custom_minimum_size.y = 130
	texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v_box.add_child(texture)
	
	var overlay := Control.new()
	overlay.name = &"O"
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	
	var left_arrow := Button.new()
	left_arrow.name = &"LeftArrow"
	left_arrow.text = "<"
	left_arrow.add_theme_font_size_override("font_size", 40)
	left_arrow.set_anchors_and_offsets_preset.call_deferred(Control.PRESET_BOTTOM_LEFT)
	left_arrow.pressed.connect(func(): get_parent().move_child(self, get_index() - 1))
	overlay.add_child(left_arrow)
	
	var right_arrow := Button.new()
	right_arrow.name = &"RightArrow"
	right_arrow.text = ">"
	right_arrow.add_theme_font_size_override("font_size", 40)
	right_arrow.set_anchors_and_offsets_preset.call_deferred(Control.PRESET_BOTTOM_RIGHT)
	right_arrow.pressed.connect(func(): get_parent().move_child(self, get_index() + 1))
	overlay.add_child(right_arrow)
	
	var delete := Button.new()
	delete.name = &"Delete"
	delete.text = "Remove"
	delete.add_theme_font_size_override("font_size", 20)
	delete.set_anchors_and_offsets_preset.call_deferred(Control.PRESET_CENTER_BOTTOM)
	delete.pressed.connect(queue_free)
	overlay.add_child(delete)
	
	tree_entered.connect(func(): get_parent().child_order_changed.connect(update_arrows))
	
	main_display = main_display


func update_arrows() -> void:
	var idx := get_index()
	if get_parent() == null:
		return
	$O/LeftArrow.disabled = idx < 2
	$O/RightArrow.disabled = idx >= get_parent().get_child_count() - 2


static func from_entry(entry: String) -> TimelineObject:
	return TimelineObject.new.callv(get_entry_values(entry))


static func get_entry_values(_entry: String) -> Array[String]:
	return []


func save_entry() -> String:
	return assemble_entry(save_header(), "")


static func save_header() -> String:
	return ""


static func assemble_entry(header: String, value: String) -> String:
	while header.length() < 5:
		header += " "
	return header + " >| " + value


func get_description() -> String:
	return ""


class TimelineNoteObject extends TimelineObject:
	var notes: String:
		set(v):
			notes = v
			if $V/Notes.text != v:
				$V/Notes.text = v
	
	
	func _init(notes_value: String = "") -> void:
		super()
		
		var line_edit := LineEdit.new()
		line_edit.text_changed.connect(func(e: String): notes = e)
		line_edit.add_theme_font_size_override("font_size", 12)
		line_edit.name = &"Notes"
		$V.add_child(line_edit)
		$V.move_child(line_edit, 1)
		
		notes = notes_value
		main_display = "Notes:"
	
	
	static func from_entry(entry: String) -> TimelineNoteObject:
		return TimelineNoteObject.new.callv(get_entry_values(entry))
	
	
	static func get_entry_values(entry: String) -> Array[String]:
		return [entry]
	
	
	func save_entry() -> String:
		return assemble_entry(save_header(), notes)
	
	
	static func save_header() -> String:
		return "note"
	
	
	func get_description() -> String:
		return "Note \\/"


class TimelineRoomObject extends TimelineObject:
	var room_id: String:
		set(v):
			room_id = v
			if $V/Room.get_item_text($V/Room.selected) != v:
				for i in range($V/Room.item_count):
					if $V/Room.get_item_text(i) == v:
						$V/Room.select(i)
						break
	
	
	func _init(room: String = Globals.ABSOLUTE_STARTING_ROOM):
		super()
		
		var option := OptionButton.new()
		var ref_option: OptionButton = Globals.main.get_node("TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/HBoxContainer/StartingLocation")
		for i in range(ref_option.item_count):
			if i == 0:
				continue
			var current_text = ref_option.get_item_text(i)
			option.add_item(current_text)
			if current_text == room:
				option.select(i - 1)
		option.item_selected.connect(func(idx: int): room_id = option.get_item_text(idx))
		option.add_theme_font_size_override("font_size", 12)
		option.name = &"Room"
		option.search_bar_enabled = true
		$V.add_child(option)
		$V.move_child(option, 1)
		
		room_id = room
	
	
	static func from_entry(entry: String) -> TimelineRoomObject:
		return TimelineRoomObject.new.callv(get_entry_values(entry))
	
	
	static func get_entry_values(entry: String) -> Array[String]:
		return [entry]
	
	
	func save_entry() -> String:
		return assemble_entry(save_header(), room_id)
	
	
	func get_description() -> String:
		return main_display + " " + room_id


class TimelineStart extends TimelineRoomObject:
	
	
	func _init(room: String = Globals.ABSOLUTE_STARTING_ROOM):
		super(room)
		
		$O/LeftArrow.hide()
		$O/RightArrow.hide()
		$O/Delete.hide()
		
		main_display = "Start In:"
		icon = preload("res://Sprites/map-icons/MAP_CHECKPOINT.png")
	
	
	static func from_entry(entry: String) -> TimelineStart:
		return TimelineStart.new.callv(get_entry_values(entry))
	
	
	static func save_header() -> String:
		return "start"


class TimelineMove extends TimelineRoomObject:
	
	
	func _init(room: String = Globals.ABSOLUTE_STARTING_ROOM):
		super(room)
		
		main_display = "Move To:"
	
	
	static func from_entry(entry: String) -> TimelineMove:
		return TimelineMove.new.callv(get_entry_values(entry))
	
	
	static func save_header() -> String:
		return "go to"


class TimelineAcquire extends TimelineObject:
	
	
	var location: LocationPanel:
		get():
			if location == null:
				location = Globals.main.get_location_panel(serialized_location)
			return location
	
	var serialized_location: String:
		set(v):
			if serialized_location != v:
				serialized_location = v
				location = null
	
	
	func _init(target_loc: String = "") -> void:
		super()
		
		var option := OptionButton.new()
		for loc: LocationPanel in Globals.main.get_node("TabContainer/LocationRequirements/VBoxContainer").get_children():
			var serial := loc.serialize()
			option.add_item(serial.replace(": ", ": \n"))
			if serial == target_loc:
				option.select(option.item_count - 1)
		option.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		option.item_selected.connect(func(idx: int): serialized_location = option.get_item_text(idx).replace(": \n", ": "))
		option.add_theme_font_size_override("font_size", 12)
		option.name = &"Loc"
		option.search_bar_enabled = true
		$V.add_child(option)
		$V.move_child(option, 1)
		
		serialized_location = target_loc
		main_display = "Pick Up:"
	
	
	static func from_entry(entry: String) -> TimelineAcquire:
		return TimelineAcquire.new.callv(get_entry_values(entry))
	
	
	static func get_entry_values(entry: String) -> Array[String]:
		return [entry.get_slice(" {", 0)]
	
	
	func save_entry() -> String:
		return assemble_entry(save_header(), serialized_location + " {%s}" % location.vanilla_item)
	
	
	static func save_header() -> String:
		return "get"
	
	
	func get_description() -> String:
		return main_display + " " + serialized_location


class TimelineCheckpoint extends TimelineRoomObject:
	
	
	func _init(room: String = Globals.ABSOLUTE_STARTING_ROOM):
		super(room)
		
		main_display = "Checkpoint At:"
	
	
	static func from_entry(entry: String) -> TimelineCheckpoint:
		return TimelineCheckpoint.new.callv(get_entry_values(entry))
	
	
	static func save_header() -> String:
		return "save"


class TimelineQuitout extends TimelineObject:
	
	
	func _init() -> void:
		super()
		
		main_display = "Quit Out"
	
	
	static func from_entry(entry: String) -> TimelineQuitout:
		return TimelineQuitout.new.callv(get_entry_values(entry))
	
	
	func save_entry() -> String:
		return assemble_entry(save_header(), ":)")
	
	
	static func save_header() -> String:
		return "quit"
	
	
	func get_description() -> String:
		return main_display


class TimelineTeleport extends TimelineRoomObject:
	
	
	func _init(room: String = Globals.ABSOLUTE_STARTING_ROOM):
		super(room)
		
		main_display = "Teleport To:"
	
	
	static func from_entry(entry: String) -> TimelineTeleport:
		return TimelineTeleport.new.callv(get_entry_values(entry))
	
	
	static func save_header() -> String:
		return "warp"
