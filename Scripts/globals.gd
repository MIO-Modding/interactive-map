extends Node


const ABSOLUTE_STARTING_ROOM = "ST_security_fall_P1"


var starting_loc_list: Array[String] = [ABSOLUTE_STARTING_ROOM]

var main: Main

var LOCATION_NAME_TO_ID: Dictionary[String, int]
var ITEM_NAME_TO_ID: Dictionary[String, int]

var ap_items_recieved_this_session: Array[String]

var queued_refresh := false:
	set(v):
		if queued_refresh and v:
			return
		queued_refresh = v
		if v:
			await get_tree().process_frame
			main.update_itempool.emit()
			queued_refresh = false

var is_manual := false

var is_solo_rando := false


func _ready() -> void:
	if not has_node("/root/Main"):
		return
	main = get_node("/root/Main")
	Archipelago.connected.connect(connect_script)
	Archipelago.disconnected.connect(disconnect_script)
	Archipelago.remove_location.connect(remove_location)
	
	main.get_node("TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ArchipelagoSettings").hide()
	
	await main.finished_requesting
	ITEM_NAME_TO_ID = get_item_name_to_id()


func connect_script(_conn: ConnectionInfo, _json: Dictionary) -> void:
	main.player_state.ap_prog_items = []
	for i: LocationPanel in main.get_node("TabContainer/LocationRequirements/VBoxContainer").get_children():
		i.checked = false
		if i.has_node("Checked"):
			i.get_node("Checked").disabled = true
	Archipelago.conn.obtained_item.connect(get_item)
	Archipelago.conn.force_scout_all()
	Archipelago.conn.bounce.connect(receive_bounce)
	if is_manual:
		Archipelago.set_deathlink(Archipelago.conn.slot_data["death_link"])
	Archipelago.conn.deathlink.connect(receive_deathlink)
	LOCATION_NAME_TO_ID.assign(Archipelago.conn.get_gamedata_for_player(Archipelago.conn.player_id).location_name_to_id)
	main.get_node("TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ArchipelagoSettings").show()
	
	var start_index: int = get_yaml_option("starting_room", -1)
	if start_index > -1:
		var node: OptionButton = main.get_node("TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/HBoxContainer/StartingLocation")
		for i in range(node.get_item_count()):
			if node.get_item_text(i) in starting_loc_list:
				if starting_loc_list.find(node.get_item_text(i)) == start_index:
					node.select(i)
					node.item_selected.emit(i)
					break
	
	main.update_itempool.emit()
	
	await get_tree().process_frame
	for i in main.get_node("PopupContainer").get_children():
		i.queue_free()
	Archipelago.conn.obtained_item.connect(func(e: NetworkItem): ap_items_recieved_this_session.append(Main.PlayerState.convert_if_manual(e.get_name())))
	
	try_getting_events()
	#Archipelago.conn.send_bounce({}, ["Memories in Orbit"], [Archipelago.conn.player_id], [])


func disconnect_script() -> void:
	main.player_state.ap_prog_items = []
	ap_items_recieved_this_session = []
	for i: LocationPanel in main.get_node("TabContainer/LocationRequirements/VBoxContainer").get_children():
		i.checked = false
		if i.has_node("Checked"):
			i.get_node("Checked").disabled = false
	main.get_node("TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ArchipelagoSettings").hide()


func remove_location(loc_id: int) -> void:
	await get_tree().process_frame
	if loc_id <= 0:
		return
	var loc_name: String = LOCATION_NAME_TO_ID.find_key(loc_id)
	var loc_panel: LocationPanel
	if is_manual:
		loc_panel = Main.PlayerState.get_manual_loc_node(loc_name)
	else:
		loc_panel = main.get_location_panel(loc_name)
	if loc_panel != null:
		loc_panel.checked = true


func get_item(item: NetworkItem) -> void:
	var item_name: String
	if is_manual:
		item_name = Main.PlayerState.convert_from_manual_item(item.get_name())
	else:
		item_name = item.get_name()
	main.player_state.ap_prog_items.append(item_name)
	trigger_popup("Received item: %s" % item_name, Globals.main.color_mappings["default_popup"], false, true)
	
	queued_refresh = true


func check_location(location: LocationPanel, send := true) -> void:
	if location == null:
		return
	var item: Item = main.get_item_at_location(location)
	if item == null:
		printerr(location.vanilla_item)
		return
	if item.type == Item.ItemTypes.EVENT:
		if send:
			set_datastorage("events", [item.item_name], [], "add")
			main.player_state.ap_prog_items.append(item.item_name)
		else:
			set_datastorage("events", [item.item_name], [], "remove")
			main.player_state.ap_prog_items.erase(item.item_name)
		main.update_itempool.emit()
		main.update_go_mode()
	else:
		var id: int = get_location_id(location)
		Archipelago.conn.scout(id, 0, func(e: NetworkItem): 
			if e.dest_player_id == Archipelago.conn.player_id:
				return
			trigger_popup("Archipelago Item: " + Archipelago.conn.get_player_name(e.dest_player_id) + "'s " + e.get_name(), Globals.main.color_mappings["timeline_path"], main.get_preference("ARCHIPELAGO>PERSISTENT_SENT_ITEMS")))
		Archipelago.collect_location(id)


func get_location_id(location: LocationPanel) -> int:
	var serialized: String
	
	if is_manual:
		serialized = Main.PlayerState.get_manual_serialized(location)
		if location.room_id in ["LQ_under_mast_C1", "GA_bou_up_F1"]:
			if location.loc_description.contains("Left"):
				serialized = serialized.replace("Nacre", "Nacre_left")
			elif location.loc_description.contains("Right"):
				serialized = serialized.replace("Nacre", "Nacre_right")
			elif location.loc_description == "Above a Door":
				serialized = serialized.replace("Nacre", "Nacre_lower")
			elif location.loc_description == "In the Middle of the Room":
				serialized = serialized.replace("Nacre", "Nacre_upper")
		
		if serialized == "GA_vin_terrace_P2--(Pearl Record - No Future)":
			serialized = "GA_vin_bridge_P1--(Pearl Record - No Future)"
	else:
		serialized = Main.PlayerState.serialize_location(location)
		if serialized.contains("Capucine") and not LOCATION_NAME_TO_ID.keys().has(serialized):
			serialized = "Capucine: " + location.loc_description
	
	if not LOCATION_NAME_TO_ID.keys().has(serialized):
		serialized = serialized.replace("Crystallised", "Crystallized")
		serialized = serialized.replace("Re: Incoming Signal", "Re> Incoming Signal")
	
	if not LOCATION_NAME_TO_ID.keys().has(serialized):
		serialized = serialized.strip_edges()
		if not LOCATION_NAME_TO_ID.keys().has(serialized):
			printerr("\"%s\" not in ap locations" % serialized)
			return 0
	
	return LOCATION_NAME_TO_ID[serialized]


func get_loc_name_to_id() -> Dictionary[String, int]:
	var result: Dictionary[String, int] = {}
	var id: int = 0
	for i: LocationPanel in main.get_node("TabContainer/LocationRequirements/VBoxContainer").get_children():
		if not main.is_location_event(i):
			id += 1
			result[Main.PlayerState.serialize_location(i)] = id
	return result


func get_item_name_to_id() -> Dictionary[String, int]:
	return {}


func receive_deathlink(source: String, cause: String, _json: Dictionary) -> void:
	if Archipelago.is_ap_connected():
		if Archipelago.is_deathlink():
			trigger_popup("DeathLink from %s: %s" % [source, cause], Globals.main.color_mappings["death_link"], true)


func send_deathlink(cause: String) -> void:
	if Archipelago.is_ap_connected():
		if Archipelago.is_deathlink():
			Archipelago.conn.send_deathlink(cause)


func get_yaml_option(key: String, default: Variant) -> Variant:
	if Archipelago.is_ap_connected():
		if key in Archipelago.conn.slot_data:
			return Archipelago.conn.slot_data[key]
	
	return default


func datastorage_prefix() -> String:
	if Archipelago.is_ap_connected():
		return "Mio_%d_%d_" % [Archipelago.conn.player_id, Archipelago.conn.team_id]
	else:
		return ""


func get_datastorage(key: String, on_get: Callable) -> void:
	if Archipelago.is_ap_connected():
		Archipelago.conn.retrieve(datastorage_prefix() + key, on_get)


func set_datastorage(key: String, value: Variant, default: Variant, operation := "replace") -> void:
	if Archipelago.is_ap_connected():
		var args = {
			"key": datastorage_prefix() + key,
			"default": default,
			"operations": [
				{"operation": operation, "value": value},
			]
		}
		Archipelago.send_command("Set", args)


func try_getting_events() -> void:
	get_datastorage("events", func(e):
			if e == null: 
				set_datastorage("events", [], [])
			else:
				for i in e:
					if not main.player_state.ap_prog_items.has(i):
						main.player_state.ap_prog_items.append(i)
				for loc: LocationPanel in main.get_node("TabContainer/LocationRequirements/VBoxContainer").get_children():
					if loc.vanilla_item in e:
						loc.checked = true
				main.update_itempool.emit())


func receive_bounce(json: Dictionary) -> void:
	if "games" in json and "slots" in json and "data" in json:
		if Archipelago.conn.player_id in json["slots"].map(func(e): return roundi(e)):
			if "bounce_type" in json["data"]:
				match json["data"]["bounce_type"]:
					"UpdateEvents":
						try_getting_events()
					"TriggerPopup":
						if "text" in json["data"]:
							var color := Color.WHITE
							var persistent := false
							if "color" in json["data"]:
								color = Color.from_string(json["data"]["color"], color)
							if "persistant" in json["data"]:
								persistent = json["data"]["persistent"]
							trigger_popup(json["data"]["text"], color, persistent)


func trigger_popup(text: String, color := Color.WHITE, persistent := false, is_item := false, other_buttons: Array[Button] = []) -> void:
	var popup := PanelContainer.new()
	var delete_popup: Callable = popup.reparent.bind(main.get_node("TabContainer/PopupHistory/ScrollContainer/VBoxContainer"))
	var container := HBoxContainer.new()
	popup.add_child(container)
	var label := Label.new()
	label.text = text
	label.label_settings = LabelSettings.new()
	label.label_settings.font_color = color
	label.label_settings.font_size = roundi(main.get_preference("GRAPHICS>POPUPS_FONT_SIZE"))
	label.size_flags_horizontal = Control.SIZE_EXPAND
	container.add_child(label)
	if is_item:
		text = text.replace("Crystallized", "Crystallised")
		var node: Item = main.get_item_node(text.trim_prefix("Received item: "))
		if node != null:
			if main.show_item_flags:
				label.text += " (%s)" % node.save_entry
				
				var copy_button := Button.new()
				copy_button.text = "Copy Flag"
				copy_button.pressed.connect(DisplayServer.clipboard_set.bind(node.save_entry))
				container.add_child(copy_button)
			
			label.label_settings.font_color = Item.COLORS[node.classification]
	
	if (is_item and main.persistent_items) or persistent:
		var button := Button.new()
		button.text = "Dismiss" if persistent else "Added?"
		button.pressed.connect(delete_popup, CONNECT_ONE_SHOT)
		container.add_child(button)
	for i in other_buttons:
		i.pressed.connect(delete_popup, CONNECT_ONE_SHOT)
		container.add_child(i)
	main.get_node("PopupContainer").add_child(popup)
	var set_label_size = func():
		label.custom_minimum_size.x = minf(get_viewport().get_visible_rect().size.x - (container.size.x - label.size.x), label.size.x)
	set_label_size.call()
	get_viewport().size_changed.connect(set_label_size)
	container.tree_exiting.connect(func(): get_viewport().size_changed.disconnect(set_label_size), CONNECT_ONE_SHOT)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	print_rich("[color=%s]%s[/color]" % [label.label_settings.font_color.to_html(false), text])
	
	if (is_item and main.persistent_items) or persistent or not other_buttons.is_empty():
		return
	await get_tree().create_timer(3).timeout
	if is_instance_valid(popup):
		if popup.get_parent() == main.get_node("PopupContainer"):
			delete_popup.call()


static func fix_underscores(input: String) -> String:
	return input.replace("_", "\\_")


static func capitalize_first(input: String) -> String:
	var split: Array[String]
	split.assign(Array(input.split(" ")))
	for i in range(split.size()):
		split[i] = split[i].capitalize()
	return " ".join(split)


static func free_all_children(node: Node, queue := true) -> void:
	for i in node.get_children():
		if queue:
			i.queue_free()
		else:
			i.free()


static func get_coords(pos: Vector2) -> Vector2:
	return pos * 5 * Vector2(1, -1)


static func get_coords_integer(pos: Vector2i) -> Vector2i:
	return pos * 5 * Vector2i(1, -1)


static func get_pos(coords: Vector2) -> Vector2:
	return coords / 5 * Vector2(1, -1)
