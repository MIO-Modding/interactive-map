class_name Main extends Control


## Emited whenever the itempool is added to or taken away from
signal update_itempool
## Emitted whenever transitions should update (is connected to each individual 
##[TransitionPanel], [RoomPanel], and [LocationPanel]) (all [FeaturePanel]s [i]except[/i] for [Item.ItemPanel]s)
signal update_transitions
## Emitted whenever logic should be reset (as in, the way to calculate it changed)
signal reset_logic
## Emitted when the [HttpRequest] for the sheet finishes requesting and loading all data
signal finished_requesting
## Emitted when the [HttpRequest] finishes requesting non-sheet data
signal finished_other_requests
## Emitted when [member wheel_rotation] is set
signal rotation_changed

## The links to the csv exports for the sheets
const DATA_LINKS: Dictionary[String, String] = {
	"room requirements": "https://docs.google.com/spreadsheets/d/e/2PACX-1vQYd9mu0z_IXnGbZ0bUtAVHz3ZNRZymIfcYkz9HWXWNhd_ChxBTCdAVDcpHI3YMCtXrFNfkuvot1rbe/pub?gid=2144568902&single=true&output=csv",
	"items": "https://docs.google.com/spreadsheets/d/e/2PACX-1vQYd9mu0z_IXnGbZ0bUtAVHz3ZNRZymIfcYkz9HWXWNhd_ChxBTCdAVDcpHI3YMCtXrFNfkuvot1rbe/pub?gid=972951089&single=true&output=csv",
	"transition requirements": "https://docs.google.com/spreadsheets/d/e/2PACX-1vQYd9mu0z_IXnGbZ0bUtAVHz3ZNRZymIfcYkz9HWXWNhd_ChxBTCdAVDcpHI3YMCtXrFNfkuvot1rbe/pub?gid=1532215933&single=true&output=csv",
	"location requirements": "https://docs.google.com/spreadsheets/d/e/2PACX-1vQYd9mu0z_IXnGbZ0bUtAVHz3ZNRZymIfcYkz9HWXWNhd_ChxBTCdAVDcpHI3YMCtXrFNfkuvot1rbe/pub?gid=0&single=true&output=csv",
	"boss/combat requirements": "https://docs.google.com/spreadsheets/d/e/2PACX-1vQYd9mu0z_IXnGbZ0bUtAVHz3ZNRZymIfcYkz9HWXWNhd_ChxBTCdAVDcpHI3YMCtXrFNfkuvot1rbe/pub?gid=760960441&single=true&output=csv",
	"non-location components": "https://docs.google.com/spreadsheets/d/e/2PACX-1vQYd9mu0z_IXnGbZ0bUtAVHz3ZNRZymIfcYkz9HWXWNhd_ChxBTCdAVDcpHI3YMCtXrFNfkuvot1rbe/pub?gid=872985578&single=true&output=csv",
	"tubes": "https://docs.google.com/spreadsheets/d/e/2PACX-1vQYd9mu0z_IXnGbZ0bUtAVHz3ZNRZymIfcYkz9HWXWNhd_ChxBTCdAVDcpHI3YMCtXrFNfkuvot1rbe/pub?gid=1391193017&single=true&output=csv",
}

## The columns used for each data set
const KIND_MAXES: Dictionary[String, int] = {
	"room requirements": 13,
	"items": 10,
	"transition requirements": 8,
	"location requirements": 15,
	"boss/combat requirements": 5,
	"non-location components": 15,
	"tubes": 9,
}

## The transitions that are wrapped around the map for each rotation
const MAP_WRAP_TRANSITIONS = {
	"0": {
		"GA_vin_transi_P1": "LQ_vin_intro",
		"ST_tube_tech_F1_kassandra": "ST_pearl_halyn_P4",
		"ST_tube_tech_F1": "ST_pearl_halyn_P2",
	},
	"120": {
		"GA_vin_transi_P1": "LQ_vin_intro",
		"ST_tube_vanilla_S1": "ST_tube_vanilla_C3",
		"ST_pearl_halyn_P5": "ST_tube_vanilla_C2",
	},
	"240": {
		"GA_vin_transi_P1": "LQ_vin_intro",
		"ST_cuves_goo_P7": "ST_cuves_goo_P8",
		"ST_cuves_goo_P2": "ST_cuves_goo_P1",
		"ST_tube_chase_P3": "ST_tube_chase_C2",
		"ST_pearl_conex_P1": "ST_pearl_lab_P0",
	},
}

## X-coordinate ranges for regions of the lower part of the map around each shuttle
const SHUTTLE_REGIONS := { 
	"Lab": [-3600, -2500],
	"Vaults": [-2500, -650],
	"Crucible": [-650, 650],
}

## How much the x-coordinates of points in each region need to be offset by in each wheel rotation
const ROTATION_OFFSETS := { 
	"0": {
		"Lab": 0,
		"Vaults": 0,
		"Crucible": 0,
	},
	"120": {
		"Lab": 2904,
		"Vaults": -1452,
		"Crucible": -1452,
	},
	"240": {
		"Lab": 1452,
		"Vaults": 1452,
		"Crucible": -2904,
	},
}

## Icons for location types on the map
const MAP_ICON_TEXTURES: Dictionary[String, Texture2D] = {
	"Ability": preload("res://Sprites/map-icons/UNLOCK_HOOK.png"),
	"Boss": preload("res://Sprites/map-icons/MAP_MARK_4.png"),
	"Candle": preload("res://Sprites/map-icons/CANDLE.png"),
	"Coating Component": preload("res://Sprites/map-icons/SHIELD_FRAGMENT.png"),
	"Curio": preload("res://Sprites/map-icons/DATAPAD_CURIO_MARBLES.png"),
	"Flash Memory": preload("res://Sprites/map-icons/DATAPAD_MEM_LIBRARIAN.png"),
	"Forebears' Legacy": preload("res://Sprites/map-icons/ATTACK_POWER.png"),
	"Key": preload("res://Sprites/map-icons/KEY_ROOTS_CORRIDOR.png"),
	"Misc": preload("res://Sprites/map-icons/TRINKET_MISSING_ICON.png"),
	"Modifier Extension": preload("res://Sprites/map-icons/TRINKET_SLOT_UPGRADE.png"),
	"Modifier": preload("res://Sprites/map-icons/TRINKET_HUD.png"),
	"Nacre": preload("res://Sprites/map-icons/RESOURCE_PEARL_SHARDS.png"),
	"Npc": preload("res://Sprites/map-icons/MAP_MARK_3.png"),
	"Old Core": preload("res://Sprites/map-icons/RESOURCE_FULL_PEARLS.png"),
	"Overseer": preload("res://Sprites/map-icons/MAP_MARK_1.png"),
	"Pearl Record": preload("res://Sprites/map-icons/DATAPAD_PEARL_KHLIA.png"),
	"Serial Number": preload("res://Sprites/map-icons/CHEST_KEY.png"),
	"Tomo Letter": preload("res://Sprites/map-icons/DATAPAD_LETTER_FIRST_CASE.png"),
	"Traveller's Log": preload("res://Sprites/map-icons/DATAPAD_TXT_TRAVELLER_LOG1_TRANSLATED.png"),
	"Tremor": preload("res://Sprites/map-icons/MAP_MARK_2.png"),
	"Voice": preload("res://Sprites/map-icons/VOICE_ASMA.png"),
	"Default": preload("res://Sprites/map-icons/TRINKET_MISSING_ICON.png"),
	"Network Gate": preload("res://Sprites/map-icons/MAP_CHECKPOINT.png"),
	"Crystalliser": preload("res://Sprites/map-icons/MAP_ALAMBIC.png"),
	"Nacre Basin": preload("res://Sprites/map-icons/MAP_FOUNTAIN.png"),
}

const MEL_LEVELS: Array[String] = [
	"Meet Mel",
	"1 Scrapling",
	"2 Scraplings",
	"3 Scraplings",
	"Mel Freed"
]

const DEFAULT_COLOR_MAPPINGS: Dictionary[String, Color] = {
	"none": Color.WHITE,
	"intended": Color.GREEN,
	"simple": Color.YELLOW,
	"advanced": Color(1.0, 0.5, 0.0),
	"impossible": Color.RED,
	
	"progression": Color("d4edbc"),
	"useful": Color("ffe5a0"),
	"filler": Color("e6cff2"),
	"trap": Color("b10202"),
	
	"item": Color("bfe1f6"),
	"event": Color("ffc8aa"),
	
	"checked": Color(0.232, 0.566, 0.61),
	"event_point": Color.REBECCA_PURPLE,
	"hinted": Color.LIGHT_SEA_GREEN,
	
	"timeline_path": Color.CORNFLOWER_BLUE,
	"route_path": Color.HOT_PINK,
	
	"default_popup": Color.GREEN,
	"scout_popup": Color.MEDIUM_PURPLE,
	
	"death_link": Color.MAROON,
	
	"unhighlighted": Color(0.5, 0.5, 0.5),
	
	"temp_player_state": Color.AQUA,
	"best_saves": Color.GOLDENROD,
	
	"shape_visual": Color(0.0, 0.795, 1.0, 0.543),
}


## All of the [Main.Application]s
var applications: Array[Application] = [
	Application.new("Interactive Map", "MIO-Modding/interactive-map", [], "SEEN_PATCH_NOTES"),
	Application.new("Manual Randomizer", "MIO-Modding/manual-randomizer", [], "MANUAL_PATCH_NOTES"),
	Application.new("Mio Archipelago", "ShackledMars261/mio-archipelago", [], "AP_PATCH_NOTES"),
	Application.new("Interactive Map Mod", "MIO-Modding/interactive-map-mod", [], "MOD_PATCH_NOTES")
]

## All old cores
var all_cores: Array[String] = []
## All event items
var all_event_items: Array[String] = []
var include_unchecked_events := false

var overseer_connections = {}

## The state of this player, including items given through this client and items received through archipelago.
static var player_state: PlayerState

var ap_data_available: Array[String]

## The values of the room requirements sheet, as a 2D array of strings.
var room_requirements_sheet: Array[Array]
## The values of the items sheet, as a 2D array of strings.
var items_sheet: Array[Array]
## The values of the transition requirements sheet, as a 2D array of strings.
var transition_requirements_sheet: Array[Array]
## The values of the location requirements sheet, as a 2D array of strings.
var location_requirements_sheet: Array[Array]
## The values of the boss/combat requirements sheet, as a 2D array of strings.
var combat_requirements_sheet: Array[Array]
## The values of the non-location components sheet, as a 2D array of strings.
var non_location_components_sheet: Array[Array]
## The values of the tubes sheet, as a 2D array of strings.
var tubes_sheet: Array[Array]

## If the main [HTTPRequest] is busy
var requester_busy: bool = true

## Wether to highlight rows of sheets that their logic can be completed
var highlight_rows_in_logic := true
## Wether to highlight rows of sheets that are reachable
var highlight_reachable_rows := true
## The current logic kind, used to calculate reachable locations/items
var logic_kind: LogicLevel.LogicLevels = LogicLevel.LogicLevels.INTENDED_LOGIC
## Whether receiving an overseer unlocks fast travel to its gate
var overseers_unlock_fast_travel := false


## Intended reachable rooms
var reachable_rooms: Array[String]
## Simple skips reachable rooms
var simple_reachable_rooms: Array[String]
## Advanced skips reachable rooms
var advanced_reachable_rooms: Array[String]
var astar_web := AStar2D.new()
var room_order: Array[String]
var _event_locs_added: int

## The room that the player starts in, used for logic calculation
var starting_room := "ST_security_fall_P1"
## If double clicking a location should mark it as checked (and send the archipelago check)
var double_click_checks_locations := false
## If item received popups from archipelago shoul persist until acknowledged
var persistent_items := true
## If item recieved popups from archipelago should show their save flags
var show_item_flags := false

## Intended reachable locations
var reachable_locations: Array[LocationPanel]
## Simple skips reachable locations
var simple_reachable_locations: Array[LocationPanel]
## Advanced skips reachable locations
var advanced_reachable_locations: Array[LocationPanel]
## If the player is in go mode
var go_mode := false

## Theme for the scene
var window_theme := Theme.new()

## The current rotation of the wheel
var wheel_rotation := "0":
	set(v):
		wheel_rotation = v
		rotation_changed.emit()


var color_mappings: Dictionary[String, Color] = DEFAULT_COLOR_MAPPINGS.duplicate()


var marker_set: MarkerSet


## The default preference values
var default_preferences: Dictionary[String, Variant] = {}
## Preferences that do not have an associated node
var non_node_preferences: Dictionary[String, Variant] = {
	"UPDATES>SEEN_PATCH_NOTES": "0.0.0",
	"UPDATES>MANUAL_PATCH_NOTES": "0.0.0",
	"UPDATES>AP_PATCH_NOTES": "0.0.0",
	"UPDATES>MOD_PATCH_NOTES": "0.0.0",
	
	"MISC>WELCOMED": false,
}

## The save keys to preference nodes
@onready var preferences_to_save: Dictionary[String, Control] = {
	"MAP_SETTINGS>DOUBLE_CLICK_CHECK": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/DoubleChecker,
	"MAP_SETTINGS>ROOM_POINTS": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/RoomPoints,
	"MAP_SETTINGS>TRANSITIONS": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Transitions,
	"MAP_SETTINGS>LOCATIONS": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Locations,
	"MAP_SETTINGS>MARKERS": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Markers,
	"MAP_SETTINGS>MAP_IMAGE_TYPE": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/MapImageType,
	"MAP_SETTINGS>MAP_ROTATION": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Rotation,
	"MAP_SETTINGS>ICON_STYLE": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/IconStyle,
	"MAP_SETTINGS>MAP_ICONS": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/MapIcons,
	"MAP_SETTINGS>MAZE_TUBES_BACK": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Mazes/VBoxContainer/TubesBack,
	"MAP_SETTINGS>MAZE_TUBES_FRONT": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Mazes/VBoxContainer/TubesFront,
	
	"TIMELINE_PLAYBACK>SKIP_NOTES": $TabContainer/Map/MapSettings/H/TimelinePlayback/VBoxContainer/SkipNotes,
	
	"FILTERS>AREA_FILTER": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/AreaFilter,
	"FILTERS>TYPE_FILTER": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/TypeFilter,
	"FILTERS>LOGIC_FILTER": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/LogicFilter,
	"FILTERS>CHECKED_FILTER": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/CheckedFilter,
	"FILTERS>SCOUTABLE_FILTER": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/ScoutableFilter,
	"FILTERS>HINTED_FILTER": $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/HintedFilter,
	
	"CTRL_PANEL>HIGHLIGHT": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/HighlightToggle,
	"CTRL_PANEL>HIGHLIGHT_REACHABLE": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/HighlightReachable,
	"CTRL_PANEL>TEMP_STATE_POPUPS": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/TempStatePopups,
	"CTRL_PANEL>CHECKED_EVENT_LOCATIONS_GIVE_ITEMS": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ItemsFromChecking/HBoxContainer/Events,
	"CTRL_PANEL>CHECKED_REGULAR_LOCATIONS_GIVE_ITEMS": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ItemsFromChecking/HBoxContainer/Regular,
	"CTRL_PANEL>INCLUDE_UNCHECKED_EVENTS": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/IncludeUncheckedEvents,
	"CTRL_PANEL>STARTING_ROOM": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/HBoxContainer/StartingLocation,
	"CTRL_PANEL>FAST_TRAVEL_UNLOCK": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/FastTravelUnlock,
	"CTRL_PANEL>PROGRESSIVE_STRIDERS": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ProgressiveStriders,
	"CTRL_PANEL>PROGRESSIVE_HARVESTER": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ProgressiveHarvester,
	
	"ARCHIPELAGO>PERSISTENT_ITEMS": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ArchipelagoSettings/VBoxContainer/PersistantItems,
	"ARCHIPELAGO>PERSISTENT_SENT_ITEMS": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ArchipelagoSettings/VBoxContainer/PersistantLocations,
	"ARCHIPELAGO>SHOW_ITEM_FLAGS": $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ArchipelagoSettings/VBoxContainer/ItemFlags,
	"ARCHIPELAGO>ADDRESS": null,
	"ARCHIPELAGO>PORT": null,
	"ARCHIPELAGO>SLOT_NAME": null,
	"ARCHIPELAGO>IS_MANUAL": null,
	
	"SETTINGS>VISIBLE_TABS": $TabContainer/Settings,
	
	"COLORS>COLORS": $TabContainer/Settings/ScrollContainer/VBoxContainer/ColorsHandler,
	
	"GRAPHICS>UI_SCALE": $TabContainer/Settings/ScrollContainer/VBoxContainer/GraphicsFoldable/VBoxContainer/UiScale,
	"GRAPHICS>UI_SCALE_HOTKEYS": $TabContainer/Settings/ScrollContainer/VBoxContainer/GraphicsFoldable/VBoxContainer/UiScaleHotkeys,
	"GRAPHICS>POPUPS_FONT_SIZE": $TabContainer/Settings/ScrollContainer/VBoxContainer/GraphicsFoldable/VBoxContainer/PopupScale,
	
	"DATA>DATA_OVERRIDE_MODE": $TabContainer/Settings/ScrollContainer/VBoxContainer/DataSettings/VBoxContainer/HBoxContainer/DataOverrideMode,
	"DATA>USE_AP_DATA_AS_OVERRIDE_WHEN_PLAYING": $TabContainer/Settings/ScrollContainer/VBoxContainer/DataSettings/VBoxContainer/ArchipelagoData/VBoxContainer/OverrideWithAPData,
}

@onready var colors_handler: ColorsHandler = $TabContainer/Settings/ScrollContainer/VBoxContainer/ColorsHandler


func _ready() -> void:
	MarkerSet.setup()
	for app: Application in applications:
		if not non_node_preferences.has(app.patch_notes_preference_entry):
			non_node_preferences[app.patch_notes_preference_entry] = "0.0.0"
	add_scrollbar_backgrounds()
	if OS.has_feature("web_ios") or OS.has_feature("web_android"):
		get_tree().root.content_scale_factor = 2
		$TabContainer/Settings/ScrollContainer/VBoxContainer/GraphicsFoldable/VBoxContainer/UiScale.value = 2
	$LoadingScreen.show()
	$TabContainer.current_tab = 6
	player_state = PlayerState.new()
	update_itempool.connect(func(): update_transitions.emit())
	update_itempool.connect(update_reachable)
	rotation_changed.connect(update_map)
	update_transitions.connect(update_go_mode)
	finished_other_requests.connect(func(): requester_busy = false)
	
	var client = preload("res://godot_ap/ui/common_client.tscn").instantiate()
	Archipelago.load_console(client, false)
	get_window().theme = window_theme
	get_window().theme_changed.connect(func(): if get_window().theme != window_theme: get_window().theme = window_theme)
	$TabContainer/ArchipelagoClient.add_child(client)
	var label := Label.new()
	var checkbox := CheckBox.new()
	var content_box: GridContainer = get_node("TabContainer/ArchipelagoClient/CommonClient/Tabs/Console/ConnectBox/Row/Box/Margins/VBox/Content")
	label.text = "Manual?"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	checkbox.size_flags_horizontal = Control.SIZE_EXPAND
	checkbox.toggled.connect(set_manual)
	var stylebox := StyleBoxFlat.new()
	stylebox.bg_color = Color(0.3, 0.3, 0.3)
	checkbox.add_theme_stylebox_override("normal", stylebox)
	checkbox.add_theme_stylebox_override("hover", stylebox)
	Archipelago.connected.connect(func(_e, _f): checkbox.disabled = true)
	Archipelago.disconnected.connect(func(): checkbox.disabled = false)
	content_box.add_child(label)
	content_box.move_child(label, 8)
	content_box.add_child(checkbox)
	content_box.move_child(checkbox, 9)
	preferences_to_save["ARCHIPELAGO>ADDRESS"] = content_box.get_node("IP_Box")
	preferences_to_save["ARCHIPELAGO>PORT"] = content_box.get_node("Port_Box")
	preferences_to_save["ARCHIPELAGO>SLOT_NAME"] = content_box.get_node("Slot_Box")
	preferences_to_save["ARCHIPELAGO>IS_MANUAL"] = checkbox
	
	await get_tree().process_frame
	get_node("TabContainer").get_child(0).get_child(0).focus_mode = Control.FOCUS_CLICK
	await get_tree().process_frame
	
	for i in preferences_to_save:
		default_preferences[i] = get_preference(i)
	for i in non_node_preferences:
		default_preferences[i] = non_node_preferences[i]
	
	load_preferences()
	for i in preferences_to_save.values():
		if i is CheckBox or i is CheckButton:
			i.pressed.connect(save_all_preferences)
		elif i is OptionButton:
			i.item_selected.connect(save_all_preferences.unbind(1))
		elif i is LineEdit:
			i.text_changed.connect(save_all_preferences.unbind(1))
		elif i is Slider:
			i.drag_ended.connect(func(b: bool): if b: save_all_preferences())
	
	request_data()
	
	finished_requesting.connect(run_other_requests, CONNECT_ONE_SHOT)


func _input(event: InputEvent) -> void:
	if $TabContainer/Settings/ScrollContainer/VBoxContainer/GraphicsFoldable/VBoxContainer/UiScaleHotkeys.button_pressed:
		if event.is_action_pressed("content_scale_up"):
			change_content_scale(0.1)
		elif event.is_action_pressed("content_scale_down"):
			change_content_scale(-0.1)


func change_content_scale(diff: float) -> void:
	var val: float
	val = $TabContainer/Settings/ScrollContainer/VBoxContainer/GraphicsFoldable/VBoxContainer/UiScale.value
	val += diff
	val = clampf(val, 0.5, 4.0)
	get_tree().root.content_scale_factor = val
	$TabContainer/Settings/ScrollContainer/VBoxContainer/GraphicsFoldable/VBoxContainer/UiScale.value = val


## Requests all the sheet data and loads it when it arrives
func request_data():
	var requester := HTTPRequest.new()
	add_child(requester)
	
	var non_overrid_sheets: Array[String] = DATA_LINKS.keys()
	var overrides: Dictionary[String, String] = get_node("TabContainer/Saves").grab_overrides()
	match $TabContainer/Settings/ScrollContainer/VBoxContainer/DataSettings/VBoxContainer/HBoxContainer/DataOverrideMode.selected:
		0:
			overrides.clear()
		1:
			var error = requester.request("https://google.com")
			if error != OK:
				overrides.clear()
			else:
				await requester.request_completed
		2:
			pass
	
	$LoadingScreen/VBoxContainer/ProgressBar.value += 1
	var kind: String = non_overrid_sheets[0]
	$LoadingScreen/VBoxContainer/Label.text = "Requesting " + kind
	if "room requirements" in overrides:
		iterate_requests(0, 0, [], overrides["room requirements"].to_utf8_buffer(), non_overrid_sheets, overrides)
	else:
		requester.request_completed.connect(iterate_requests.bind(non_overrid_sheets, overrides), CONNECT_ONE_SHOT)
		requester.request(DATA_LINKS[kind])
	Globals.trigger_popup("Queued " + kind)


## Receives a request and runs the next one from [param kinds]. Emits [signal finished_requesting] when finished.
## Runs [method on_finished_request] for each.
func iterate_requests(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray, kinds: Array, overrides: Dictionary[String, String] = {}) -> void:
	await on_finished_request(result, response_code, headers, body, kinds[0])
	kinds.remove_at(0)
	if kinds.is_empty():
		for i in $PopupContainer.get_children():
			i.queue_free()
		$LoadingScreen.visible = false
		finished_requesting.emit()
		return
	if kinds[0] in overrides:
		iterate_requests(result, response_code, headers, overrides[kinds[0]].to_utf8_buffer(), kinds, overrides)
	else:
		get_child(-1).request_completed.connect(iterate_requests.bind(kinds, overrides), CONNECT_ONE_SHOT)
		get_child(-1).request(DATA_LINKS[kinds[0]])
	$LoadingScreen/VBoxContainer/ProgressBar.value += 1
	$LoadingScreen/VBoxContainer/Label.text = "Requesting " + kinds[0]
	Globals.trigger_popup("Queued " + kinds[0])


## Loads data from a sheet.
func on_finished_request(_result: int, _response_code: int, _headers: PackedStringArray, body: PackedByteArray, kind: String = "") -> void:
	$LoadingScreen/VBoxContainer/ProgressBar.value += 1
	$LoadingScreen/VBoxContainer/Label.text = "Loading " + kind
	
	await get_tree().process_frame
	
	Globals.trigger_popup("Recieved " + kind)
	room_requirements_sheet = []
	
	assert(KIND_MAXES.has(kind))
	if body.is_empty():
		return
	fill_sheet(kind, body, KIND_MAXES[kind])
	
	match kind:
		"room requirements":
			var skip_first := true
			var columns := parse_header_row(room_requirements_sheet[0])
			var panel_id: int = 0
			for row in room_requirements_sheet:
				for cell in row:
					var label = Label.new()
					label.text = cell
					$TabContainer/RoomRequirements/GridContainer.add_child(label)
				
				if not skip_first:
					#get_row_value(row, columns, "")
					var panel: RoomPanel = preload("res://Scenes/room_panel.tscn").instantiate()
					panel.region_name = get_row_value(row, columns, "Region Name")
					panel.room_id = get_row_value(row, columns, "Room ID")
					panel.connected_rooms.assign(Array(get_row_value(row, columns, "Connected Rooms").split(", ")))
					panel.logical_coords = get_vector2i_value(row, columns, "Room Coordinates (logical center)")
					panel.logical_coords_description = get_row_value(row, columns, "Center Description")
					panel.notes = get_row_value(row, columns, "Remarks")
					panel.coords = get_vector2i_value(row, columns, "Room Text Position")
					
					update_transitions.connect(panel.update)
					panel.hide()
					$TabContainer/Map/SubViewportContainer/SubViewport/Node2D/Panels.add_child(panel)
					panel.update()
					
					if panel.room_id != "ST_security_fall_P1":
						$TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/HBoxContainer/StartingLocation.add_item(panel.room_id)
					if not panel.room_id in Globals.starting_loc_list and get_row_value(row, columns, "Starting Room?") == "TRUE":
						Globals.starting_loc_list.append(panel.room_id)
					
					panel.astar_id = panel_id
					astar_web.add_point(panel_id, panel.coords)
					
					panel_id += 1
					room_order.append(panel.room_id)
				
				skip_first = false
		"items":
			items_sheet = items_sheet.filter(func(e): return not e[0].is_empty())
			var skip_first := true
			var columns := parse_header_row(items_sheet[0])
			for row in items_sheet:
				if not skip_first:
					var item: Item = preload("res://Scenes/item.tscn").instantiate()
					item.item_name = get_row_value(row, columns, "Item Name")
					item.max_amount = get_row_value(row, columns, "Amount").to_int()
					item.room = get_row_value(row, columns, "Room ID")
					item.type = Item.ItemTypes[get_row_value(row, columns, "Type").to_upper()]
					if item.type == Item.ItemTypes.EVENT:
						all_event_items.append(item.item_name)
					item.classification = Item.ItemClassifications[get_row_value(row, columns, "AP Classification").to_upper()]
					item.save_entry = get_row_value(row, columns, "Save Entry Key")
					item.notes = get_row_value(row, columns, "Remarks")
					item.in_game_description = get_row_value(row, columns, "In-Game Description")
					item.category = get_row_value(row, columns, "Item Category")
					
					update_itempool.connect(item.update)
					
					if item.item_name.contains("Old Core"):
						if item.save_entry.contains("DIALOG:"):
							$TabContainer/Saves.old_core_dialog.append(item.save_entry)
						all_cores.append(item.save_entry)
					
					item.alternative_panel = preload("res://Scenes/alternative_item_panel.tscn").instantiate()
					item.alternative_panel.item = item
					$TabContainer/PlayerState/BigItemsPanel/VBoxContainer/ScrollContainer/GridContainer.add_child(item.alternative_panel)
					
					%ItemPool.add_child(item)
					item.update()
				else:
					skip_first = false
				
				for cell in row:
					var label = Label.new()
					label.text = cell
					$TabContainer/Items/GridContainer.add_child(label)
		"transition requirements":
			transition_requirements_sheet = transition_requirements_sheet.filter(func(e): return not e[0].is_empty())
			var columns := parse_header_row(transition_requirements_sheet[0])
			var skip_first := true
			for row in transition_requirements_sheet:
				if skip_first:
					skip_first = false
					continue
				
				var panel: TransitionPanel = preload("res://Scenes/transition_panel.tscn").instantiate()
				panel.from = get_row_value(row, columns, "From")
				panel.to = get_row_value(row, columns, "To")
				panel.first_pass = get_row_value(row, columns, "First Pass") == "TRUE"
				panel.intended_string = get_row_value(row, columns, "Intended Logic")
				panel.simple_string = get_row_value(row, columns, "Simple Skips")
				panel.advanced_string = get_row_value(row, columns, "Advanced Skips")
				panel.door = get_row_value(row, columns, "Door?")
				panel.notes = get_row_value(row, columns, "Remarks")
				
				reset_logic.connect(panel.reset_logic)
				update_transitions.connect(panel.update)
				$TabContainer/TransitionRequirements/VBoxContainer.add_child(panel)
			
			update_reachable()
			update_transitions.emit()
		"location requirements":
			location_requirements_sheet = location_requirements_sheet.filter(func(e): return not e[0].is_empty())
			var skip_first := true
			var columns := parse_header_row(location_requirements_sheet[0])
			for row in location_requirements_sheet:
				if skip_first:
					skip_first = false
					continue
				if get_row_value(row, columns, "Location Category") == "Junk Pile":
					continue
				
				var panel: LocationPanel = preload("res://Scenes/location_panel.tscn").instantiate()
				panel.region_name = get_row_value(row, columns, "Region Name")
				panel.room_id = get_row_value(row, columns, "Room ID")
				panel.loc_description = get_row_value(row, columns, "Description of Location")
				panel.coords = get_vector2i_value(row, columns, "Location Coordinates")
				panel.vanilla_item = get_row_value(row, columns, "Vanilla Location Reward")
				panel.save_flag = get_row_value(row, columns, "Flag")
				panel.intended_string = get_row_value(row, columns, "Intended Logic")
				panel.simple_string = get_row_value(row, columns, "Simple Skips")
				panel.advanced_string = get_row_value(row, columns, "Advanced Skips")
				panel.notes = get_row_value(row, columns, "Remarks")
				panel.type = get_row_value(row, columns, "Location Category")
				panel.scoutable = get_row_value(row, columns, "Scoutable") == "TRUE"
				if not "Scoutable" in columns:
					panel.scoutable = panel.serialize() in LocationPanel.OLD_SCOUTABLE_LOCS
				panel.nacre_amount = get_row_value(row, columns, "Nacre Amount", "0").to_int()
				
				reset_logic.connect(panel.reset_logic)
				update_transitions.connect(panel.update)
				$TabContainer/LocationRequirements/VBoxContainer.add_child(panel)
		"boss/combat requirements":
			var boss_locations: Array[LocationPanel]
			for location: LocationPanel in $TabContainer/LocationRequirements/VBoxContainer.get_children():
				if location.save_flag.contains("BOSS"):
					boss_locations.append(location)
			
			combat_requirements_sheet = combat_requirements_sheet.filter(func(e): return not e[0].is_empty())
			var skip_first := true
			var columns := parse_header_row(combat_requirements_sheet[0])
			for row in combat_requirements_sheet:
				if skip_first:
					skip_first = false
					continue
				
				var loc_panel: LocationPanel
				for loc: LocationPanel in boss_locations:
					if loc.save_flag == get_row_value(row, columns, "Save Flag"):
						loc_panel = loc
				if loc_panel == null:
					continue
				
				if loc_panel.advanced_string == "-":
					if loc_panel.simple_string == "-":
						loc_panel.advanced_string = combine_logic_strings(loc_panel.intended_string, get_row_value(row, columns, "Advanced Skips"))
					else:
						loc_panel.advanced_string = combine_logic_strings(loc_panel.simple_string, get_row_value(row, columns, "Advanced Skips"))
				else:
					loc_panel.advanced_string = combine_logic_strings(loc_panel.advanced_string, get_row_value(row, columns, "Advanced Skips"))
				if loc_panel.simple_string == "-":
					loc_panel.simple_string = combine_logic_strings(loc_panel.intended_string, get_row_value(row, columns, "Simple Skips"))
				else:
					loc_panel.simple_string = combine_logic_strings(loc_panel.simple_string, get_row_value(row, columns, "Simple Skips"))
				loc_panel.intended_string = combine_logic_strings(loc_panel.intended_string, get_row_value(row, columns, "Intended Logic"))
			
			await get_tree().process_frame
			update_reachable()
			for i in range(3):
				await get_tree().process_frame
			update_map()
			if not update_itempool.is_connected(update_map):
				update_itempool.connect(update_map)
		"non-location components":
			non_location_components_sheet = non_location_components_sheet.filter(func(e): return not e[0].is_empty())
			var skip_first := true
			var columns := parse_header_row(non_location_components_sheet[0])
			var checkpoint_rooms = {}
			for row in non_location_components_sheet:
				if skip_first:
					skip_first = false
					continue
				
				var panel: LocationPanel = preload("res://Scenes/location_panel.tscn").instantiate()
				
				panel.region_name = get_row_value(row, columns, "Region Name")
				panel.room_id = get_row_value(row, columns, "Room ID")
				panel.loc_description = get_row_value(row, columns, "Description of Location")
				panel.coords = get_vector2i_value(row, columns, "Location Coordinates")
				panel.vanilla_item = get_row_value(row, columns, "Vanilla Location Reward")
				panel.save_flag = get_row_value(row, columns, "Flag")
				panel.intended_string = get_row_value(row, columns, "Intended Logic")
				panel.simple_string = get_row_value(row, columns, "Simple Skips")
				panel.advanced_string = get_row_value(row, columns, "Advanced Skips")
				panel.notes = get_row_value(row, columns, "Remarks")
				panel.type = get_row_value(row, columns, "Location Category")
				
				$TabContainer/NonLocationComponents/VBoxContainer.add_child(panel)
				
				if panel.type == "Network Gate":
					if not (panel.vanilla_item.contains("Pit") or panel.vanilla_item.contains("Library")):
						overseer_connections[panel.room_id] = {
							"overseer_name": panel.vanilla_item.replace("Network Gate", "Overseer"),
							"checkpoint_flag": panel.save_flag,
							"connected_checkpoints": get_row_value(row, columns, "Connected Checkpoints").split(","),
							"connections": [],
							"location_panel": panel,
						}
						checkpoint_rooms[panel.save_flag] = panel.room_id
			
			for room in overseer_connections.keys():
				for connected in overseer_connections[room]["connected_checkpoints"]:
					var connected_room = checkpoint_rooms[connected.strip_edges()]
					overseer_connections[room]["connections"].append({
						"overseer_name": overseer_connections[connected_room]["overseer_name"],
						"room": connected_room,
					})
			
			update_map()
		"tubes":
			tubes_sheet = tubes_sheet.filter(func(e): return not e[0].is_empty())
			var skip_first := true
			var columns := parse_header_row(tubes_sheet[0])
			
			for row in tubes_sheet:
				if skip_first:
					skip_first = false
					continue
				
				var vertex := MazeVertex.new()
				vertex.maze = get_row_value(row, columns, "Tube")
				vertex.vertex_id = get_row_value(row, columns, "Segment")
				vertex.from_vertex_id = get_row_value(row, columns, "From")
				vertex.region_name = get_row_value(row, columns, "Region Name")
				vertex.room_id = get_row_value(row, columns, "Room ID")
				vertex.type = MazeVertex.VertexType[get_row_value(row, columns, "Type").to_snake_case().to_upper()]
				vertex.coords = get_vector2i_value(row, columns, "Vertex Position")
				vertex.background = get_row_value(row, columns, "Behind") == "TRUE"
				vertex.notes = get_row_value(row, columns, "Remarks")
				if not vertex.maze in MazeVertex.all_mazes:
					MazeVertex.all_mazes[vertex.maze] = []
				MazeVertex.all_mazes[vertex.maze].append(vertex)
			
			$TabContainer/Map.update_maze()


func clear_all_data() -> void:
	var nodes_to_remove_children_of: Array[Node] = [
		$TabContainer/RoomRequirements/GridContainer,
		$TabContainer/Map/SubViewportContainer/SubViewport/Node2D/Panels,
		$TabContainer/PlayerState/BigItemsPanel/VBoxContainer/ScrollContainer/GridContainer,
		%ItemPool,
		$TabContainer/Items/GridContainer,
		$TabContainer/TransitionRequirements/VBoxContainer,
		$TabContainer/LocationRequirements/VBoxContainer,
		$TabContainer/NonLocationComponents/VBoxContainer,
	]
	for node: Node in nodes_to_remove_children_of:
		for child: Node in node.get_children():
			child.queue_free()
	var things_to_clear: Array = [
		$TabContainer/Saves.old_core_dialog,
		items_sheet,
		room_requirements_sheet,
		combat_requirements_sheet,
		location_requirements_sheet,
		non_location_components_sheet,
		transition_requirements_sheet,
		tubes_sheet,
		overseer_connections,
		room_order,
		all_cores,
		all_event_items,
	]
	for thing in things_to_clear:
		thing.clear()
	astar_web.clear()
	Globals.starting_loc_list = [Globals.ABSOLUTE_STARTING_ROOM]


## Requests the other info needed
func run_other_requests() -> void:
	await request_all_releases()
	
	for app: Application in applications:
		if non_node_preferences["UPDATES>" + app.patch_notes_preference_entry] != app.release_tags[0]:
			request_release_notes("latest", app)
			non_node_preferences["UPDATES>" + app.patch_notes_preference_entry] = app.release_tags[0]
			save_all_preferences()
			await get_child(-1).request_completed
		
		if app.app_name == "Mio Archipelago":
			for v: String in app.release_tags:
				$TabContainer/Settings/ScrollContainer/VBoxContainer/DataSettings/VBoxContainer/ArchipelagoData/VBoxContainer/HBoxContainer/Versions.add_item(v)
	
	request_bingo()
	await get_child(-1).request_completed
	
	finished_other_requests.emit()


## Requests release notes from github
func request_release_notes(target_release := "latest", application: Application = null) -> void:
	if target_release != "latest" and not target_release.contains("tag/"):
		target_release = "tag/" + target_release
	var connector: Callable = func(_r, _r_c, _h, body): make_release_notes_page(body, application.app_name + " ")
	var repo_name: String = application.repo
	if application.app_name == "Interactive Map":
		connector = on_release_notes_recieved
	get_child(-1).request_completed.connect(connector, CONNECT_ONE_SHOT)
	get_child(-1).request(("https://api.github.com/repos/%s/releases/" % repo_name) + target_release)


func make_release_notes_page(body: PackedByteArray, name_prefix: String) -> void:
	var text := body.get_string_from_utf8()
	var json: Dictionary = JSON.parse_string(text)
	
	var page := InfoPage.new()
	page.text = json["body"]
	page.name = name_prefix + json["name"]
	$TabContainer/Info.add_page_node(page)
	$TabContainer/Info.select_last_page()


## Opens an info page for a release
func on_release_notes_recieved(_result: int, _response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var text := body.get_string_from_utf8()
	var json: Dictionary = JSON.parse_string(text)
	
	var page := InfoPage.new()
	page.text = "**Mio Interactive Map " + json["body"].trim_prefix("**")
	page.name = page.text.get_slice("**", 1)
	if is_version_less(ProjectSettings.get_setting("application/config/version"), non_node_preferences["UPDATES>SEEN_PATCH_NOTES"]):
		page.text += "\n\nThis version is more recent than the one you have installed, you should update to it."
	$TabContainer/Info.add_page_node(page)
	$TabContainer/Info.select_last_page()


## Requests a list of all releases from github
func request_all_releases() -> void:
	for app: Application in applications:
		get_child(-1).request_completed.connect(on_releases_recieved.bind(app.release_tags), CONNECT_ONE_SHOT)
		get_child(-1).request("https://api.github.com/repos/%s/releases?per_page=100" % app.repo)
		await get_child(-1).request_completed
		app.release_tags.assign(app.release_tags.map(func(e): return e.trim_prefix("v")))


## Sets [param target_list] with the info from github
func on_releases_recieved(_result: int, _response_code: int, _headers: PackedStringArray, body: PackedByteArray, target_list: Array[String]) -> void:
	if body.is_empty():
		return
	var text := body.get_string_from_utf8()
	var list: Array = JSON.parse_string(text)
	list = list.map(func(e): return e["html_url"].get_slice("/tag/", 1))
	target_list.assign(list)


## Returns true if the [param target_version] is an earlier version than [param compared_to]
func is_version_less(target_version: String, compared_to: String) -> bool:
	var target_values: Array[int]
	var compared_values: Array[int]
	target_values.assign(Array(target_version.split(".")).map(func(e): return e.to_int()))
	compared_values.assign(Array(compared_to.split(".")).map(func(e): return e.to_int()))
	for i in range(3):
		if target_values[i] < compared_values[i]:
			return true
		elif target_values[i] > compared_values[i]:
			return false
	return false


func request_bingo() -> void:
	get_child(-1).request_completed.connect(on_bingo_recieved, CONNECT_ONE_SHOT)
	get_child(-1).request("https://raw.githubusercontent.com/Zhetadelta/Silksong.BingoGenerator/main/assets/mio.json")


func on_bingo_recieved(_result: int, _response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var string: String = body.get_string_from_utf8()
	var data: Dictionary = JSON.parse_string(string)
	get_node("TabContainer/Bingo").load_bingo(data)


## Fills a sheet with data from [param body], limiting the amount of columns to [param cap]
func fill_sheet(sheet_kind: String, body: PackedByteArray, cap: int = -1) -> void:
	for i in body.get_string_from_utf8().split("\n"):
		i = i.replace("\r", "")
		var current = row_to_list(i, cap)
		if not is_empty_string_list(current):
			if current[0] != "":
				get("%s_sheet" % sheet_kind.to_snake_case().replace("boss/","")).append(current)


## Converts a stringified row to an array, limiting the amount of columns to [param cap]
func row_to_list(row: String, cap := -1) -> Array:
	var result: Array[String] = []
	
	var pending: String
	for i in row.split(","):
		if pending.is_empty():
			if i.count("\"") % 2 == 1:
				pending = i
				pending = pending.trim_prefix("\"")
			else:
				result.append(i)
				if result.size() >= cap and cap > 0:
					return result
		else:
			pending += "," + i
			if i.count("\"") % 2 == 1:
				pending = pending.trim_suffix("\"")
				result.append(pending)
				if result.size() >= cap and cap > 0:
					return result
				pending = ""
	return result


## Returns a dictionary of headings to their index
func parse_header_row(row: Array[String]) -> Dictionary[String, int]:
	var columns: Dictionary[String, int] = {}
	for index in range(len(row)):
		var heading = row[index]
		if not heading.is_empty():
			columns[heading] = index
	return columns


func get_row_value(row: Array[String], columns: Dictionary[String, int], key: String, default := "", empty_to_default := true) -> String:
	if not key in columns or columns[key] >= row.size() or (
		(row[columns[key]].is_empty() or row[columns[key]] == "N/A") and empty_to_default):
		return default
	return row[columns[key]]


func get_vector2i_value(row: Array[String], columns: Dictionary[String, int], key: String, default := Vector2i.ZERO) -> Vector2i:
	return str_to_var("Vector2i" + get_row_value(row, columns, key, str(default)))


## 'Ands' two logic strings into one.
func combine_logic_strings(string1: String, string2: String) -> String:
	if string1 == "":
		return string2
	elif string2 == "":
		return string1
	elif string1 == "False":
		return string1
	elif string2 == "False":
		return string2
	elif string1 == "True":
		return string2
	elif string2 == "True":
		return string1
	return "(%s) and (%s)" % [string1, string2]


## Updates all reachable locations and items for each [enum LogicLevel.LogicLevels]
func update_reachable() -> void:
	for i in range(room_order.size()):
		for connection in astar_web.get_point_connections(i):
			astar_web.disconnect_points(i, connection, false)
	
	logic_kind = LogicLevel.LogicLevels.INTENDED_LOGIC
	reachable_rooms.clear()
	reachable_locations.clear()
	reachable_rooms = get_reachable(true)
	reachable_locations = get_reachable_locations(reachable_rooms)
	if include_unchecked_events:
		while _event_locs_added > 0:
			print(_event_locs_added)
			_event_locs_added = 0
			for i in get_reachable(true):
				if not i in reachable_rooms:
					reachable_rooms.append(i)
			#reachable_rooms = get_reachable(true)
			reachable_locations = get_reachable_locations(reachable_rooms)
	logic_kind = LogicLevel.LogicLevels.SIMPLE_SKIPS
	simple_reachable_rooms.clear()
	simple_reachable_locations.clear()
	simple_reachable_rooms = get_reachable(true)
	simple_reachable_locations = get_reachable_locations(simple_reachable_rooms)
	logic_kind = LogicLevel.LogicLevels.ADVANCED_SKIPS
	advanced_reachable_rooms.clear()
	advanced_reachable_locations.clear()
	advanced_reachable_rooms = get_reachable(true)
	advanced_reachable_locations = get_reachable_locations(advanced_reachable_rooms)
	logic_kind = LogicLevel.LogicLevels.INTENDED_LOGIC
	for i in advanced_reachable_rooms:
		if i in reachable_rooms:
			pass
		elif i in simple_reachable_rooms:
			astar_web.set_point_weight_scale(room_order.find(i), 50)
		else:
			astar_web.set_point_weight_scale(room_order.find(i), 500)
	
	if not $TabContainer/LocationRequirements/VBoxContainer.get_children().is_empty():
		await get_tree().process_frame
		
		update_loc_group_labels()


## Updates the location group labels for mel and capucine
func update_loc_group_labels() -> void:
	var group_labels: Control = get_node("TabContainer/Map/SubViewportContainer/SubViewport/Node2D/LocGroupLabels")
	group_labels.get_node("Mel").self_modulate = LogicLevel.get_logic_level_color(await theoretical_logic("HUB_hub_shop", "Mel Freed"))
	group_labels.get_node("MelLabels/Init").self_modulate = group_labels.get_node("Mel").self_modulate
	group_labels.get_node("MelLabels/Gratitude").self_modulate = group_labels.get_node("Mel").self_modulate
	for i in range(1, 4):
		group_labels.get_node("MelLabels/Scrap%d" % i).self_modulate = LogicLevel.get_logic_level_color(await theoretical_logic("HUB_hub_shop", "Mel Freed and %d Scrapling%s" % [i, "" if i == 1 else "s"]))
	
	group_labels.get_node("Capucine").self_modulate = LogicLevel.get_logic_level_color(await theoretical_logic("LQ_ruins_hall_C1", "BOSS:VINE"))


## Returns all reachable locations
func get_reachable_locations(availible_rooms: Array[String]) -> Array[LocationPanel]:
	var result: Array[LocationPanel] = []
	var leftover_locs: Array[LocationPanel]
	var discarded_leftover: Array[LocationPanel]
	var leftover_size: int
	
	for room in availible_rooms:
		for loc: LocationPanel in get_locations_for_room(room):
			if loc_in_logic(loc):
				result.append(loc)
				if include_unchecked_events:
					get_reachable_locations_level(logic_kind).append(loc)
					if not loc in get_reachable_locations_level(logic_kind):
						if is_location_event(loc):
							_event_locs_added += 1
			elif include_unchecked_events:
				discarded_leftover.append(loc)
	
	if include_unchecked_events:
		leftover_size = discarded_leftover.size() + 1
		while discarded_leftover.size() < leftover_size:
			print(discarded_leftover)
			leftover_size = leftover_locs.size()
			discarded_leftover.clear()
			for i in leftover_locs:
				if loc_in_logic(i):
					result.append(i)
					if not i in get_reachable_locations_level(logic_kind):
						get_reachable_locations_level(logic_kind).append(i)
						if is_location_event(i):
							_event_locs_added += 1
				else:
					discarded_leftover.append(i)
			leftover_locs.clear()
	
	
	return result


## Returns all the locations in a room
func get_locations_for_room(room_id: String) -> Array[LocationPanel]:
	var result: Array[LocationPanel] = []
	for i: LocationPanel in $TabContainer/LocationRequirements/VBoxContainer.get_children():
		if i.room_id == room_id:
			result.append(i)
	return result


## Returns all reachable rooms
func get_reachable(set_web := false) -> Array[String]:
	var result: Array[String] = []
	var current_room: String
	var available: Array[String] = [starting_room]
	
	while not available.is_empty():
		current_room = available[-1]
		result.append(current_room)
		available.remove_at(-1)
		var new_available: Array[String]
		new_available.assign(get_room_connections(current_room))
		if set_web:
			for i: String in new_available:
				astar_web.connect_points(room_order.find(current_room), room_order.find(i), false)
		new_available = new_available.filter(func(e): return not result.has(e))
		available.append_array(new_available)
	
	return result


## Returns all rooms connected to [param room] that have their transition in logic.
func get_room_connections(room: String) -> Array[String]:
	var result: Array[String] = []
	for i: TransitionPanel in $TabContainer/TransitionRequirements/VBoxContainer.get_children():
		if i.from == room:
			if in_logic(i):
				if not result.has(i.to):
					result.append(i.to)
	
	if overseers_unlock_fast_travel and room in overseer_connections:
		if ((room == "HUB_hub_central_C1" or player_state.full_itemset().has(overseer_connections[room]["overseer_name"]))
				and loc_in_logic(overseer_connections[room]["location_panel"])):
			var overseer_paths = overseer_connections[room]["connections"]
			for path in overseer_paths:
				if path["overseer_name"] == "N/A" or player_state.full_itemset().has(path["overseer_name"]):
					if not result.has(path["room"]):
						result.append(path["room"])
	return result


## Gets the [enum LogicLevels] for [param panel]
func get_logic(panel: TransitionPanel) -> LogicLevel.LogicLevels:
	if panel.intended_logic.call():
		return LogicLevel.LogicLevels.INTENDED_LOGIC
	
	if panel.simple_string != "-":
		if panel.simple_logic.call():
			return LogicLevel.LogicLevels.SIMPLE_SKIPS
		if panel.advanced_logic.call():
			return LogicLevel.LogicLevels.ADVANCED_SKIPS
	
	return LogicLevel.LogicLevels.NONE


## If the [param panel]'s logic is completable with the current logic kind (can override with [param override_logic_kind]
func in_logic(panel: TransitionPanel, override_logic_kind := LogicLevel.LogicLevels.NONE) -> bool:
	if panel.door == "Wrong Side":
		return false
	
	if panel.intended_logic.call():
		return true
	
	if override_logic_kind == LogicLevel.LogicLevels.NONE:
		override_logic_kind = logic_kind
	
	if panel.simple_string != "-" or include_unchecked_events:
		if not panel.simple_logic.is_null():
			if override_logic_kind != LogicLevel.LogicLevels.INTENDED_LOGIC:
				if panel.simple_logic.call():
					return true
	
	if panel.advanced_string != "-" or include_unchecked_events:
		if not panel.advanced_logic.is_null():
			if override_logic_kind == LogicLevel.LogicLevels.ADVANCED_SKIPS:
				if panel.advanced_logic.call():
					return true
	
	return false


## If the [param loc_panel]'s logic is completable with the current logic kind (can override with [param override_logic_kind]
func loc_in_logic(loc_panel: LocationPanel, override_logic_kind := LogicLevel.LogicLevels.NONE) -> bool:
	if loc_panel.intended_logic.call():
		return true
	
	if override_logic_kind == LogicLevel.LogicLevels.NONE:
		override_logic_kind = logic_kind
	
	if loc_panel.simple_string != "-":
		if override_logic_kind != LogicLevel.LogicLevels.INTENDED_LOGIC:
			if loc_panel.simple_logic.call():
				return true
	
	if loc_panel.advanced_string != "-":
		if override_logic_kind == LogicLevel.LogicLevels.ADVANCED_SKIPS:
			if loc_panel.advanced_logic.call():
				return true
	
	return false


## If the [param string_list] contains only empty strings
func is_empty_string_list(string_list: Array[String]) -> bool:
	return "".join(string_list).is_empty()


## The logic level that a location in room [param room_id] with intended logic [param logic_string] would have
func theoretical_logic(room_id: String, logic_string: String) -> LogicLevel.LogicLevels:
	var parsed: Callable = await LogicLevel.string_to_logic(logic_string, LogicLevel.LogicLevels.INTENDED_LOGIC, self)
	if not parsed.call():
		return LogicLevel.LogicLevels.NONE
	else:
		if reachable_rooms.has(room_id):
			return LogicLevel.LogicLevels.INTENDED_LOGIC
		elif simple_reachable_rooms.has(room_id):
			return LogicLevel.LogicLevels.SIMPLE_SKIPS
		elif advanced_reachable_rooms.has(room_id):
			return LogicLevel.LogicLevels.ADVANCED_SKIPS
		else:
			return LogicLevel.LogicLevels.NONE


## Get the position a point should be drawn on the map in different wheel rotations
func get_rotated_position(start_point: Vector2i) -> Vector2i:
	if start_point.y > 1000: # Don't change anything in the top part of the vessel
		return start_point
	if wheel_rotation == "0": # Don't change anything in rotation 0
		return start_point
	
	var point_region := ""
	for region in SHUTTLE_REGIONS: # find which region in the lower part of the ship the point is in
		if SHUTTLE_REGIONS[region][0] < start_point.x and start_point.x < SHUTTLE_REGIONS[region][1]:
			point_region = region
	start_point.x += ROTATION_OFFSETS[wheel_rotation][point_region] #adjust the x coordinate based on which region it's in
	return start_point


## Updates the map
func update_map() -> void:
	await get_tree().process_frame
	var map_node: Node2D = $TabContainer/Map/SubViewportContainer/SubViewport/Node2D
	
	for i in ["Points", "Lines", "LocPoints", "LocLines", "Icons"].map(func(e): return map_node.get_node(e).get_children()):
		for node: Node in i:
			node.free()
	
	#await get_tree().process_frame
	
	var all_regions: Array[String]
	for i in range($TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/AreaFilter.item_count):
		if i == 0:
			continue
		all_regions.append($TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/AreaFilter.get_item_text(i))
	var all_location_types: Array[String]
	for i in range($TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/TypeFilter.item_count):
		if i == 0:
			continue
		all_location_types.append($TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/TypeFilter.get_item_text(i))
	
	for room: RoomPanel in $TabContainer/Map/SubViewportContainer/SubViewport/Node2D/Panels.get_children():
		if not room.region_name in all_regions:
			all_regions.append(room.region_name)
			$TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/AreaFilter.add_item(room.region_name)
		
		var point := RoomPanel.RoomPoint.new()
		point.polygon = [Vector2(1,0), Vector2(0,1), Vector2(-1,0), Vector2(0,-1)]
		point.base_color = Color(0, 0, 0)
		if highlight_reachable_rows:
			if reachable_rooms.has(room.room_id):
				point.base_color = color_mappings["intended"]
			elif simple_reachable_rooms.has(room.room_id):
				point.base_color = color_mappings["simple"]
			elif advanced_reachable_rooms.has(room.room_id):
				point.base_color = color_mappings["advanced"]
		point.name = room.room_id
		point.id = room.room_id
		point.position = Vector2(get_rotated_position(room.coords)) / 5 * Vector2(1, -1)
		room.point_node = point
		$TabContainer/Map/SubViewportContainer/SubViewport/Node2D/Points.add_child(point)
	
	for transition: TransitionPanel in $TabContainer/TransitionRequirements/VBoxContainer.get_children():
		var line: TransitionLine = preload("res://Scenes/transition_line.tscn").instantiate()
		line.name = transition.from + " -> " + transition.to
		line.default_color = Color(0.7, 0.7, 0.7)
		if highlight_reachable_rows:
			line.default_color = transition.modulate
			line.default_color.v -= 0.5
			if is_equal_approx(line.default_color.s, 0):
				line.z_index = 0
			else:
				line.z_index = 4 - color_mappings.values().find(transition.modulate)
		line.base_color = line.default_color
		line.transition_panel = transition
		line.add_point($TabContainer/Map/SubViewportContainer/SubViewport/Node2D/Points.get_node(transition.from).position)
		var wrap_transitions = MAP_WRAP_TRANSITIONS[wheel_rotation]
		if wrap_transitions.keys().has(transition.from) and wrap_transitions.values().has(transition.to):
			line.add_point(line.points[0] + Vector2(200, 0))
		elif wrap_transitions.values().has(transition.from) and wrap_transitions.keys().has(transition.to):
			line.add_point(line.points[0] + Vector2(-200, 0))
		else:
			line.add_point($TabContainer/Map/SubViewportContainer/SubViewport/Node2D/Points.get_node(transition.to).position)
		line.width = 1 / ceilf(map_node.get_node("Camera2D").zoom.x / 10)
		if line.points.has(Vector2(0, 0)):
			continue
		$TabContainer/Map/SubViewportContainer/SubViewport/Node2D/Lines.add_child(line)
		transition.transition_line = line
	
	var hint_locs := get_hint_locs()
	var taken_positions: Array[Vector2i]
	for loc_panel: LocationPanel in $TabContainer/LocationRequirements/VBoxContainer.get_children():
		var room_panel: RoomPanel = get_room_panel(loc_panel.room_id)
		
		if not all_location_types.has(loc_panel.type):
			all_location_types.append(loc_panel.type)
			$TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/Filters/VBoxContainer/TypeFilter.add_item(loc_panel.type)
			$TabContainer/PlayerState/ItemsPanel/VBoxContainer/Operations/ScrollContainer/VBoxContainer/Filters/Box/CategoryFilter/ToggleGrid.add_toggle(loc_panel.type, true)
		
		var base: BaseIcon = preload("res://Scenes/base_icon.tscn").instantiate()
		base.set_script(preload("res://Scripts/location_icon.gd"))
		var point: LocationIcon = base
		point.set_meta("panel", loc_panel)
		point.icon_type = loc_panel.type
		var reachable_color = Color(0.7, 0.7, 0.7)
		if highlight_reachable_rows:
			if reachable_locations.has(loc_panel):
				reachable_color = color_mappings["intended"]
			elif simple_reachable_locations.has(loc_panel):
				reachable_color = color_mappings["simple"]
			elif advanced_reachable_locations.has(loc_panel):
				reachable_color = color_mappings["advanced"]
		point.self_modulate = reachable_color
		point.scale = Vector2.ONE * clampf(((35.0 - map_node.get_node("Camera2D").zoom.x) / 25.0), 0.4, 1.0)
		loc_panel.modulate = reachable_color
		point.name = loc_panel.room_id + ": " + loc_panel.loc_description
		if loc_panel.room_id == "ST_security_secret_S1":
			point.position = room_panel.point_node.position
			point.position += Vector2(-30, 10)
		else:
			var temp_point: Vector2i = get_rotated_position(loc_panel.coords)
			if wheel_rotation == "120" and loc_panel.room_id == "ST_tube_vanilla_S1" and loc_panel.save_flag == "SHIELD_FRAGMENT:15":
				# workaround so this location doesn't draw a line across the map in rotation 120
				temp_point = loc_panel.coords
				temp_point.x += ROTATION_OFFSETS["120"]["Lab"]
			
			# Mel and capucine checks get moved to the space below the Nexus so they don't clutter up the map
			if loc_panel.region_name == "Mel's Shop":
				for i: String in MEL_LEVELS:
					if loc_panel.intended_string.contains(i):
						temp_point = Vector2i(-1560, 1440 - (30 * MEL_LEVELS.find(i)))
						break
			
			if loc_panel.region_name == "Capucine":
				temp_point = Vector2i(-1560, 1250)
			
			if (Vector2(temp_point) / 5 * Vector2(1, -1)).distance_to(room_panel.point_node.position) <= 0.7:
				temp_point += Vector2i(10, 10)
			
			var iterations: int = 0
			while taken_positions.has(temp_point):
				iterations += 1
				temp_point.x += 26
				if iterations % 4 == 0 and not loc_panel.region_name in ["Mel's Shop", "Capucine"]:
					temp_point.y -= 26
					temp_point.x -= 26*4
			taken_positions.append(temp_point)
			
			point.position = Vector2(temp_point) / 5 * Vector2(1, -1)
		
		loc_panel.point_node = point
		$TabContainer/Map/SubViewportContainer/SubViewport/Node2D/LocPoints.add_child(point)
		
		var line: LocationLine = preload("res://Scenes/location_line.tscn").instantiate()
		line.loc_panel = loc_panel
		line.default_color = reachable_color
		line.base_color = reachable_color
		line.default_color.v -= 0.3
		line.width = 1 / ceilf(map_node.get_node("Camera2D").zoom.x / 10)
		if loc_panel.room_id == "N/A":
			line.add_point(Vector2(100, 100))
		else:
			line.add_point(room_panel.point_node.position)
		line.add_point(point.position)
		
		if loc_panel.region_name == "Mel's Shop" or loc_panel.region_name == "Capucine":
			line.default_color.a = 0
		
		$TabContainer/Map/SubViewportContainer/SubViewport/Node2D/LocLines.add_child(line)
		loc_panel.update()
		
		point.set_meta("line", line)
		if is_location_event(loc_panel):
			point.self_modulate = color_mappings["event_point"]
		elif Archipelago.is_ap_connected():
			if hint_locs.has(loc_panel.serialize()):
				point.self_modulate = color_mappings["hinted"]
	
	for panel: LocationPanel in $TabContainer/NonLocationComponents/VBoxContainer.get_children():
		var icon := preload("res://Scenes/map_icon.tscn").instantiate()
		if panel.type in MAP_ICON_TEXTURES:
			icon.texture = MAP_ICON_TEXTURES[panel.type]
		else:
			icon.texture = MAP_ICON_TEXTURES["Default"]
		
		if panel.type == "Network Gate":
			icon.scale = Vector2.ONE * 0.075
		elif panel.type == "Npc":
			icon.scale = Vector2.ONE * 0.015
		
		var temp_point: Vector2i = get_rotated_position(panel.coords)
		icon.position = Vector2(temp_point) / 5 * Vector2(1, -1)
		
		icon.name = panel.room_id + "-" + panel.vanilla_item
		
		$TabContainer/Map/SubViewportContainer/SubViewport/Node2D/Icons.add_child(icon)
	
	$TabContainer/Map.update_filter()
	$TabContainer/Map.updated_lines.emit()


func get_hint_locs() -> Array[String]:
	var result: Array[String] = []
	if not Archipelago.is_ap_connected():
		return result
	var game_data := Archipelago.conn.get_gamedata_for_player(-1)
	for i in Archipelago.conn.hints:
		var i_name: String
		i_name = game_data.get_loc_name(i.item.loc_id)
		if Globals.is_manual:
			var node: LocationPanel = PlayerState.get_manual_loc_node(i_name)
			if node == null:
				continue
			i_name = node.serialize()
		result.append(i_name)
	return result


## If the [param loc_panel] is an event location
func is_location_event(loc_panel: LocationPanel) -> bool:
	for i: Item in %ItemPool.get_children():
		if i.item_name == loc_panel.vanilla_item or (i.save_entry == loc_panel.save_flag and loc_panel.save_flag != ""):
			return i.type == Item.ItemTypes.EVENT
	return false


## Returns the item at the [param loc_panel]
func get_item_at_location(loc_panel: LocationPanel) -> Item:
	var converted_vanilla: String = loc_panel.vanilla_item
	for i in ["z", "s"]:
		if converted_vanilla.contains("Crystalli%sed Nacre - " % i):
			converted_vanilla = "Crystallised Nacre"
	for i: Item in %ItemPool.get_children():
		if i.item_name == converted_vanilla or (i.save_entry == loc_panel.save_flag and loc_panel.save_flag != ""):
			return i
	return null


## Returns the event location for the event [param item]
func get_event_location(item: Item) -> LocationPanel:
	for i: LocationPanel in $TabContainer/LocationRequirements/VBoxContainer.get_children():
		if i.vanilla_item == item.item_name or (item.save_entry == i.save_flag and i.save_flag != ""):
			return i
	return null


## Shows the [TransitionPanel] when a [param line] is clicked
func line_clicked(line: TransitionLine) -> void:
	for i in $TabContainer/Map/ScrollContainer/PanelContainer/VBoxContainer.get_children():
		i.queue_free()
	
	$TabContainer/Map/ScrollContainer/PanelContainer/VBoxContainer.add_child(line.transition_panel.duplicate())
	var second_panel := get_transition_panel(line.transition_panel.from, line.transition_panel.to)
	if second_panel != null:
		$TabContainer/Map/ScrollContainer/PanelContainer/VBoxContainer.add_child(second_panel.duplicate())


## Shows the [LocationPanel] or [RoomPanel] when a [param point] is clicked 
## (checks the location if it's a location point, [param double_click] is true, and [member double_click_checks_locations] is true)
func point_clicked(point: Node2D, double_click := false) -> void:
	for i in $TabContainer/Map/ScrollContainer/PanelContainer/VBoxContainer.get_children():
		if i is MarkerPanel:
			i.get_parent().remove_child(i)
		else:
			i.queue_free()
	
	if point is Marker:
		$TabContainer/Map/ScrollContainer/PanelContainer/VBoxContainer.add_child(point.panel)
		return
	
	if point.has_meta("panel"):
		var panel: LocationPanel = point.get_meta("panel")
		if double_click and double_click_checks_locations:
			panel.checked = not panel.checked
		var duplicate_panel = panel.duplicate()
		duplicate_panel.room_id = panel.room_id
		duplicate_panel.loc_description = panel.loc_description
		duplicate_panel.original_color = panel.modulate
		
		$TabContainer/Map/ScrollContainer/PanelContainer/VBoxContainer.add_child(duplicate_panel)
		return
	
	if not point is RoomPanel.RoomPoint:
		return
	
	for panel: RoomPanel in $TabContainer/Map/SubViewportContainer/SubViewport/Node2D/Panels.get_children():
		if panel.room_id == point.id:
			var duplicate_panel = panel.duplicate()
			duplicate_panel.show()
			duplicate_panel.room_id = panel.room_id
			$TabContainer/Map/ScrollContainer/PanelContainer/VBoxContainer.add_child(duplicate_panel)
			break


## Checks if the player is in go mode and updates the label for it
func update_go_mode() -> void:
	var event: String
	event = $TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/GoalOption.get_item_text($TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/GoalOption.selected)
	var panel: LocationPanel = get_event_location(get_item_node(event))
	if player_state.ap_prog_items.has(event):
		Archipelago.set_client_status(AP.ClientStatus.CLIENT_GOAL)
	
	var level: LogicLevel.LogicLevels
	if reachable_locations.has(panel):
		level = LogicLevel.LogicLevels.INTENDED_LOGIC
	elif simple_reachable_locations.has(panel):
		level = LogicLevel.LogicLevels.SIMPLE_SKIPS
	elif advanced_reachable_locations.has(panel):
		level = LogicLevel.LogicLevels.ADVANCED_SKIPS
	else:
		level = LogicLevel.LogicLevels.NONE
	
	if level == LogicLevel.LogicLevels.NONE:
		go_mode = false
		$TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/GoModeLabel.text = "NO GO MODE"
		$TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/GoModeLabel.label_settings.font_color = color_mappings["impossible"]
	else:
		go_mode = true
		$TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/GoModeLabel.text = "GO MODE"
		$TabContainer/Map/MapSettings/H/Foldable/VBoxContainer/GoModeLabel.label_settings.font_color = LogicLevel.get_logic_level_color(level)


func get_reachable_rooms_level(level: LogicLevel.LogicLevels) -> Array[String]:
	match level:
		LogicLevel.LogicLevels.NONE:
			return []
		LogicLevel.LogicLevels.INTENDED_LOGIC:
			return reachable_rooms
		LogicLevel.LogicLevels.SIMPLE_SKIPS:
			return simple_reachable_rooms
		LogicLevel.LogicLevels.ADVANCED_SKIPS:
			return advanced_reachable_rooms
	return []


func get_reachable_locations_level(level: LogicLevel.LogicLevels) -> Array[LocationPanel]:
	match level:
		LogicLevel.LogicLevels.NONE:
			return []
		LogicLevel.LogicLevels.INTENDED_LOGIC:
			return reachable_locations
		LogicLevel.LogicLevels.SIMPLE_SKIPS:
			return simple_reachable_locations
		LogicLevel.LogicLevels.ADVANCED_SKIPS:
			return advanced_reachable_locations
	return []



## Gets the [TransitionPanel] for the room [param from] going into [param to]
func get_transition_panel(to: String, from: String) -> TransitionPanel:
	for i: TransitionPanel in $TabContainer/TransitionRequirements/VBoxContainer.get_children():
		if i.to == to and i.from == from:
			return i
	return null


## Gets the [RoomPanel] for the given [param id]
func get_room_panel(id: String) -> RoomPanel:
	for i: RoomPanel in $TabContainer/Map/SubViewportContainer/SubViewport/Node2D.get_node("Panels").get_children():
		if i.room_id == id:
			return i
	return null


## Gets the [LocationPanel] for the serialized value [param serial]
func get_location_panel(serial: String) -> LocationPanel:
	for i: LocationPanel in $TabContainer/LocationRequirements/VBoxContainer.get_children():
		if PlayerState.serialize_location(i) == serial:
			return i
	return null


## Gets the [Item] with name [param item_name]
func get_item_node(item_name: String) -> Item:
	for i: Item in %ItemPool.get_children():
		if i.item_name == item_name:
			return i
	return null


func get_application_res(app_name: String) -> Application:
	for i in applications:
		if i.app_name == app_name:
			return i
	return null


## Sets the game name and [member is_manual]
func set_manual(is_manual: bool) -> void:
	Globals.is_manual = is_manual
	if not Archipelago.is_ap_connected():
		Archipelago.AP_GAME_NAME = "Manual_MIO_Samwell" if is_manual else "Memories in Orbit"


## Saves the player's preferences
func save_all_preferences() -> void:
	if not DirAccess.dir_exists_absolute("user://Data"):
		DirAccess.make_dir_absolute("user://Data")
	
	var file := FileAccess.open("user://Data/prefs.dat", FileAccess.WRITE)
	
	var result: Dictionary[String, Variant]
	for i in preferences_to_save:
		result[i] = get_preference(i)
	for i in non_node_preferences:
		result[i] = non_node_preferences[i]
	var stringified: String = JSON.stringify(result)
	stringified = stringified.replace(",", ",\n\t").replace("{", "{\n\t").replace("}", "\n}")
	file.store_string(stringified)


## Gets the preference value with the given [param key]
func get_preference(key: String) -> Variant:
	if non_node_preferences.has(key):
		return non_node_preferences[key]
	
	var node: Control = preferences_to_save[key]
	if node == null:
		printerr("Node for %s is null" % key)
		return ""
	if node is CheckBox or node is CheckButton:
		return node.button_pressed
	elif node is OptionButton:
		return node.selected
	elif node is LineEdit:
		return node.text
	elif node is Slider:
		return node.value
	elif node == $TabContainer/Settings:
		var settings_key := key.get_slice(">", 1)
		match settings_key:
			"VISIBLE_TABS":
				return $TabContainer/Settings.get_visible_tabs()
	elif node == colors_handler:
		return node.get_serializable()
	else:
		printerr("Unrecognised node for %s" % node.get_path())
	return ""


## Loads the player's preferences
func load_preferences() -> void:
	if not DirAccess.dir_exists_absolute("user://Data"):
		DirAccess.make_dir_absolute("user://Data")
	if not FileAccess.file_exists("user://Data/prefs.dat"):
		FileAccess.open("user://Data/prefs.dat", FileAccess.WRITE)
		return
	
	var stringified: String = FileAccess.get_file_as_string("user://Data/prefs.dat")
	stringified = stringified.replace("\n}", "}").replace("{\n\t", "{").replace(",\n\t", ",")
	if stringified.is_empty():
		return
	var data: Dictionary = JSON.parse_string(stringified)
	for i in non_node_preferences.merged(preferences_to_save):
		if data.has(i):
			set_preference(i, data[i])


## Sets the preference at [param entry] with [param value]
func set_preference(entry: String, value: Variant) -> void:
	if non_node_preferences.has(entry):
		non_node_preferences[entry] = value
		return
	
	var node: Control = preferences_to_save[entry]
	if node is CheckBox or node is CheckButton:
		node.button_pressed = value
	elif node is OptionButton:
		if entry == "CTRL_PANEL>STARTING_ROOM":
			finished_requesting.connect(func():
				node.select(value)
				node.item_selected.emit(value), CONNECT_ONE_SHOT)
		else:
			node.select(value)
			node.item_selected.emit(value)
	elif node is LineEdit:
		node.text = value
		node.text_changed.emit(value)
	elif node is Slider:
		node.value = value
		node.drag_ended.emit(true)
	elif node == $TabContainer/Settings:
		var typed: Array[String]
		typed.assign(value)
		node.choose_tab_set(typed)
	elif node == colors_handler:
		var typed: Dictionary[String, String]
		typed.assign(value)
		node.load_preferences(typed)


func add_scrollbar_backgrounds() -> void:
	var stylebox := StyleBoxFlat.new()
	stylebox.bg_color = Color("00000066")
	stylebox.border_color = stylebox.bg_color
	for i: ScrollContainer in get_child(0).get_children().filter(func(e): return e is ScrollContainer):
		i.get_h_scroll_bar().add_theme_stylebox_override("scroll", stylebox)
		i.get_v_scroll_bar().add_theme_stylebox_override("scroll", stylebox)


func export_gate_warp_data() -> void:
	var file := FileAccess.open("user://Data/warps.dat", FileAccess.WRITE)
	for loc: LocationPanel in $TabContainer/NonLocationComponents/VBoxContainer.get_children():
		if loc.type == "Network Gate":
			file.store_line(":".join([loc.save_flag.trim_prefix("CHECKPOINT:"), loc.vanilla_item.trim_suffix(" Network Gate"), str(loc.coords)]))
	file.close()


func export_open_world_data(data: Array[String]) -> void:
	var file := FileAccess.open("user://Data/shortcuts.dat", FileAccess.WRITE)
	for entry: String in data:
		file.store_line(entry)
	file.close()


func _on_highlight_toggle_toggled(toggled_on: bool) -> void:
	highlight_rows_in_logic = toggled_on
	update_transitions.emit()


func _on_highlight_reachable_toggled(toggled_on: bool) -> void:
	highlight_reachable_rows = toggled_on
	update_transitions.emit()


func _on_clear_button_pressed() -> void:
	player_state.prog_items.clear()
	update_itempool.emit()


func _on_all_button_pressed() -> void:
	for item: Item in %ItemPool.get_children():
		for i in range(item.max_amount):
			player_state.prog_items.append(item.item_name)
	update_itempool.emit()


func _on_give_starting_button_pressed() -> void:
	for i in ["Slash", "Modifier - Self-Awareness"]:
		if not player_state.prog_items.has(i):
			player_state.prog_items.append(i)
	update_itempool.emit()


func _on_give_displayed_pressed() -> void:
	for i: Item in %ItemPool.get_children():
		if i.visible:
			if not player_state.prog_items.has(i.item_name):
				player_state.prog_items.append(i.item_name)
	update_itempool.emit()


func _on_starting_location_item_selected(index: int) -> void:
	if index == 0:
		$TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/HBoxContainer/StartingLocation.selected = (randi_range(1, $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/HBoxContainer/StartingLocation.item_count))
		index = $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/HBoxContainer/StartingLocation.selected
	starting_room = $TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/HBoxContainer/StartingLocation.get_item_text(index)
	update_reachable()
	update_transitions.emit()
	update_map()
	await get_tree().process_frame
	var panel := get_room_panel(starting_room)
	if panel != null:
		panel.point_node.scale = Vector2.ONE * 2


func _on_persistent_items_toggled(toggled_on: bool) -> void:
	persistent_items = toggled_on


func _on_item_flags_toggled(toggled_on: bool) -> void:
	show_item_flags = toggled_on


func _on_goal_option_item_selected(_index: int) -> void:
	update_go_mode()


func _on_skip_button_pressed() -> void:
	$LoadingScreen.visible = false


func _on_double_checker_toggled(toggled_on: bool) -> void:
	double_click_checks_locations = toggled_on


func _on_deathlink_send_pressed() -> void:
	Globals.send_deathlink($TabContainer/PlayerState/ControlPanel/ScrollContainer/VBoxContainer/ArchipelagoSettings/VBoxContainer/DeathLink/Cause.text)


func _on_fast_travel_unlock_toggled(toggled_on: bool) -> void:
	overseers_unlock_fast_travel = toggled_on
	update_itempool.emit()


func _on_progressive_striders_toggled(_toggled_on: bool) -> void:
	reset_logic.emit()
	for i in range(3):
		await get_tree().process_frame
	update_itempool.emit()


func _on_progressive_harvester_toggled(_toggled_on: bool) -> void:
	reset_logic.emit()
	for i in range(3):
		await get_tree().process_frame
	update_itempool.emit()


func _on_include_unchecked_events_toggled(toggled_on: bool) -> void:
	include_unchecked_events = toggled_on
	reset_logic.emit()
	for i in range(3):
		await get_tree().process_frame
	update_itempool.emit()


class PlayerState:
	## Class for holding items given by the client, received from archipelago, and checked locations
	
	
	## Items given from the client
	var prog_items: Array[String] = []
	## Items received from archipelago
	var ap_prog_items: Array[String] = []
	## Items given from a solo rando
	var rando_prog_items: Array[String] = []
	
	var rando_assignments: Dictionary[String, String]
	
	## Checked [LocationPanel]s
	var checked_locations: Array[LocationPanel]
	
	
	## Returns a callable that calls [param calls] with the and operator
	func and_call(calls: Array[Callable]) -> Callable:
		return (func() -> bool:
			for i in calls:
				if not i.call():
					return false
			return true)
	
	
	## Returns a callable that calls [param calls] with the or operator
	func or_call(calls: Array[Callable]) -> Callable:
		return (func() -> bool:
			for i in calls:
				if i.call():
					return true
			return false)
	
	
	## Returns a callable for if the player has the [param item]
	func has_call(item: String, logic_level: LogicLevel.LogicLevels) -> Callable:
		return (func() -> bool:
			if item == "False":
				return false
			elif item == "True":
				return true
			elif item in Globals.main.room_order:
				return Globals.main.get_reachable_rooms_level(logic_level).has(item)
			elif Globals.main.include_unchecked_events:
				if Globals.main.all_event_items.has(item):
					return Globals.main.get_reachable_locations_level(logic_level).has(Globals.main.get_event_location(Globals.main.get_item_node(item)))
			return full_itemset().has(item))
	
	
	## Returns [member checked_locations] but serializes them
	func checked_locations_serialized() -> Array[String]:
		var result: Array[String]
		for i in checked_locations:
			if i == null:
				continue
			result.append(i.room_id + ": " + i.loc_description)
		return result
	
	
	func full_itemset() -> Array[String]:
		return Globals.main.player_state.prog_items + Globals.main.player_state.ap_prog_items + Globals.main.player_state.rando_prog_items
	
	
	## Serializes the [param loc], adding its 
	## [member LocationPanel.room_id] and [member LocationPanel.loc_description] with ": " in the middle
	static func serialize_location(loc: LocationPanel) -> String:
		return loc.room_id + ": " + loc.loc_description
	
	
	## Serializes the [param loc], in manual form. [br]
	## This form is [member LocationPanel.room_id]--([member LocationPanel.vanilla_item])
	static func get_manual_serialized(loc: LocationPanel, fix_crystallised := false) -> String:
		var result: String
		var room: String = loc.room_id
		var item: String = loc.vanilla_item
		if loc.vanilla_item.contains("Capucined"):
			room = "Capucine"
		if loc.vanilla_item.contains("Crystallized Nacre") or loc.vanilla_item.contains("Crystallised Nacre"):
			item = "Crystallised Nacre"
			if fix_crystallised:
				if loc.loc_description.contains("Left") and loc.room_id == "LQ_under_mast_C1":
					item = item.replace("Nacre", "Nacre_left")
				elif loc.loc_description.contains("Right") and loc.room_id == "LQ_under_mast_C1":
					item = item.replace("Nacre", "Nacre_right")
				elif loc.loc_description == "Above a Door":
					item = item.replace("Nacre", "Nacre_lower")
				elif loc.loc_description == "In the Middle of the Room":
					item = item.replace("Nacre", "Nacre_upper")
		
		result = "%s--(%s)" % [room, item]
		return result
	
	
	## Gets the item name for [param item] in manual form. [br]
	## This form is [member Item.save_entry] ([member Item.item_name]) [br]
	## The : in [member Item.save_entry] is replaced with a >
	static func get_manual_item_name(item: Item) -> String:
		var result: String
		result = "%s (%s)" % [item.save_entry.replace(":", ">"), item.item_name]
		return result
	
	
	## Gets the [LocationPanel] for the [param loc_name] in manual form
	## (see [method get_manual_serialized] for this form)
	static func get_manual_loc_node(loc_name: String) -> LocationPanel:
		var room: String = loc_name.get_slice("--(", 0)
		var item: String = loc_name.get_slice("--(", 1).trim_suffix(")")
		if room == "Capucine":
			room = "LQ_ruins_hall_C1"
		for i: LocationPanel in Globals.main.get_node("TabContainer/LocationRequirements/VBoxContainer").get_children():
			if i.room_id == room:
				if loc_name.contains("Crystalli") and i.vanilla_item.contains("Crystalli"):
					if loc_name.contains("Nacre_"):
						if i.loc_description.contains("Left") and loc_name.contains("_left"):
							return i
						elif i.loc_description.contains("Right") and loc_name.contains("_right"):
							return i
						elif i.loc_description == "Above a Door":
							return i
						elif i.loc_description == "In the Middle of the Room":
							return i
					elif i.vanilla_item.contains("Crystallised Nacre") or i.vanilla_item.contains("Crystallized Nacre"):
						return i
				elif i.vanilla_item.containsn(item):
					return i
		return null
	
	
	## Gets the item name from [param item] in manual form
	## (see [method get_manual_item_name] for this form)
	static func convert_from_manual_item(item: String) -> String:
		var save_entry: String = item.get_slice(" (", 0).replace(">", ":")
		if save_entry == "Crystallised Nacre":
			return save_entry
		for i: Item in Globals.main.get_node("%ItemPool").get_children():
			if i.save_entry == save_entry:
				return i.item_name
		printerr("Item with save entry %s not found" % save_entry)
		return ""
	
	
	static func convert_if_manual(item: String) -> String:
		return convert_from_manual_item(item) if Globals.is_manual else item
	
	
	## Checks the location from the [param serial] (unchecks if [param uncheck] is true)
	func check_location_serialized(serial: String, uncheck := false) -> void:
		if not checked_locations_serialized().has(serial):
			if not uncheck:
				checked_locations.append(Globals.main.get_location_panel(serial))
				
				for i in Globals.main.get_node("TabContainer/LocationRequirements/VBoxContainer").get_children():
					i.update()
		elif uncheck:
			checked_locations.erase(Globals.main.get_location_panel(serial))
			
			for i in Globals.main.get_node("TabContainer/LocationRequirements/VBoxContainer").get_children():
				i.update()


class Application extends Resource:
	
	var app_name: String
	var repo: String
	var release_tags: Array[String]
	var patch_notes_preference_entry: String
	
	
	func _init(app_name_val: String = "", repo_val: String = "", release_tags_val: Array[String] = [], patch_notes_preference_entry_val: String = "") -> void:
		app_name = app_name_val
		repo = repo_val
		release_tags = release_tags_val
		patch_notes_preference_entry = patch_notes_preference_entry_val
