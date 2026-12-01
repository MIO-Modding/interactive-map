class_name LocationPanel extends FeaturePanel


const BASE_WIKITEXT: String = """
# Location: %s: %s (%s)

This location is in %s (%s), found %s.
Its type is %s, and it usually has %s.
It is %sscoutable.

### Vanilla Item
Item Name: %s
Save Flag: %s
Type: %s

### Logic
Intended: %s
Simple Skips: %s
Advanced Skips: %s
#### Computerized Logic
Intended: %s
Simple Skips: %s
Advanced Skips: %s

### Collected
%s

### Coordinates
Position: %s

### Notes
%s
"""

const SCOUTABLE_LOCS: Array[String] = [
	"HUB_hub_central: Acquired from Shii after donating enough Nacre",
	"GA_bou_center_F1: Buy from Xelato for 10k Nacre",
	"ST_cuves_goo_P9: Left Crucible",
	"ST_cuves_hook_P9: Right Crucible",
	"ST_cuves_main_P1: Talk to samsk in the Tube after both Data Reports",
	"HUB_hub_asma_P1: Talk to the Eye after 12 Candles",
	"ST_tube_vanilla_S1: Next to the Elevator",
]


var region_name: String:
	set(v):
		region_name = v
		$HBoxContainer/Region.text = v
var room_id: String:
	set(v):
		room_id = v
		$HBoxContainer/Room.text = v
var loc_description: String:
	set(v):
		loc_description = v
		$HBoxContainer/LocationDescription.text = v
var coords: Vector2i:
	set(v):
		coords = v
		$HBoxContainer/LocationCoords.text = str(v)
var vanilla_item: String:
	set(v):
		vanilla_item = v
		$HBoxContainer/Item.text = v
var save_flag: String:
	set(v):
		save_flag = v
		$HBoxContainer/Flag.text = v

var intended_string: String:
	set(v):
		intended_string = v
		intended_logic = await LogicLevel.string_to_logic(v, LogicLevel.LogicLevels.INTENDED_LOGIC, self)
		$HBoxContainer/Intended.text = v
var simple_string: String:
	set(v):
		simple_string = v
		simple_logic = await LogicLevel.string_to_logic(v, LogicLevel.LogicLevels.SIMPLE_SKIPS, self)
		$HBoxContainer/Simple.text = v
var advanced_string: String:
	set(v):
		advanced_string = v
		advanced_logic = await LogicLevel.string_to_logic(v, LogicLevel.LogicLevels.ADVANCED_SKIPS, self)
		$HBoxContainer/Advanced.text = v

var intended_logic: Callable
var simple_logic: Callable
var advanced_logic: Callable

var notes: String:
	set(v):
		notes = v
		$HBoxContainer/Notes.text = v
var type: String:
	set(v):
		type = v
		$HBoxContainer/Type.text = v

var checked := false:
	set(v):
		checked = v
		$HBoxContainer/Checked.button_pressed = v

var point_node: LocationIcon

var original_color: Color


func _init() -> void:
	await tree_entered
	for i in get_child(0).get_children():
		if i is Label:
			i.add_theme_color_override("font_color", Color.WHITE)


func update() -> void:
	if Main.player_state.checked_locations.has(self):
		modulate = Globals.main.color_mappings["checked"]
		point_node.is_checked = true
	elif $/root/Main.highlight_rows_in_logic:
		point_node.is_checked = false
		await get_tree().process_frame
		if $/root/Main.reachable_locations.has(self):
			modulate = Globals.main.color_mappings["intended"]
		elif $/root/Main.simple_reachable_locations.has(self):
			modulate = Globals.main.color_mappings["simple"]
		elif $/root/Main.advanced_reachable_locations.has(self):
			modulate = Globals.main.color_mappings["advanced"]
		else:
			modulate = Color.WHITE
	checked = Main.player_state.checked_locations.has(self)
	$HBoxContainer/Scout.visible = Archipelago.is_ap_connected() and (
		loc_description.contains("Buy from Mel's Shop") or SCOUTABLE_LOCS.has(serialize()))


func reset_logic() -> void:
	intended_string = intended_string
	simple_string = simple_string
	advanced_string = advanced_string


func serialize() -> String:
	return Main.PlayerState.serialize_location(self)


func get_wikitext() -> String:
	@warning_ignore("static_called_on_instance")
	return BASE_WIKITEXT % [
		Globals.fix_underscores(room_id), loc_description, region_name,
		Globals.fix_underscores(room_id), region_name, decapitalize(loc_description),
		type, vanilla_item,
		("" if SCOUTABLE_LOCS.has(serialize()) else "not "),
		vanilla_item, Globals.fix_underscores(save_flag), type,
		Globals.fix_underscores(intended_string), Globals.fix_underscores(simple_string), Globals.fix_underscores(advanced_string),
		TransitionPanel.comp_info_string(intended_string), TransitionPanel.comp_info_string(simple_string), TransitionPanel.comp_info_string(advanced_string),
		("Yes" if checked else "No"),
		str(coords),
		notes
	]


func get_pagename() -> String:
	return serialize()


func decapitalize(string: String) -> String:
	string[0] = string[0].to_lower()
	return string


func hint_popup(item: NetworkItem) -> void:
	var player_name = Archipelago.conn.get_player_name(item.dest_player_id)
	var item_name = item.get_name()
	var full_text = "Archipelago Item: " + player_name + "'s " + item_name
	if player_name == Archipelago.conn.get_player_name():
		full_text = "Your " + item_name
	Globals.trigger_popup(full_text, Globals.main.color_mappings["scout_popup"])


func add_to_timeline(obj: TimelineObject) -> void:
	Globals.main.get_node("TabContainer/Map/MapSettings/H/TimelinePlayback").insert_new_object(obj)


func _on_checked_toggled(toggled_on: bool) -> void:
	if serialize() == ": ":
		return
	var panel := Globals.main.get_location_panel(serialize())
	checked = toggled_on
	if Archipelago.is_ap_connected():
		Globals.check_location(panel, toggled_on)
	elif Globals.is_solo_rando and not Main.player_state.checked_locations.has(panel):
		print(serialize())
		var item: String = Main.player_state.rando_assignments[serialize()]
		Main.player_state.rando_prog_items.append(item)
		Globals.trigger_popup("Received item: %s" % item, Globals.main.color_mappings["default_popup"], false, true)
	elif Globals.main.get_preference("CTRL_PANEL>CHECKED_EVENT_LOCATIONS_GIVE_ITEMS") or Globals.main.get_preference("CTRL_PANEL>CHECKED_REGULAR_LOCATIONS_GIVE_ITEMS"):
		var setting: String = "CTRL_PANEL>CHECKED_%s_LOCATIONS_GIVE_ITEMS" % ("EVENT" if Globals.main.is_location_event(panel) else "REGULAR")
		if Globals.main.get_preference(setting):
			if toggled_on:
				Main.player_state.ap_prog_items.append(panel.vanilla_item)
			else:
				Main.player_state.ap_prog_items.erase(panel.vanilla_item)
			Globals.main.update_itempool.emit()
	if point_node == null:
		modulate = Globals.main.color_mappings["checked"] if toggled_on else original_color
	Main.player_state.check_location_serialized(serialize(), not toggled_on)
	Globals.main.get_node("TabContainer/Map").update_filter()


func _on_link_pressed() -> void:
	Globals.main.get_node("TabContainer/Info").add_page(Globals.main.get_location_panel(serialize()))


func _on_scout_pressed() -> void:
	Archipelago.conn.scout(Globals.get_location_id(Globals.main.get_location_panel(serialize())), 2, hint_popup)


func _on_timeline_pressed() -> void:
	add_to_timeline(TimelineObject.TimelineAcquire.new(serialize()))
