class_name MarkerPanel extends FeaturePanel


const BASE_WIKITEXT := "
# Marker: %s

### Notes
%s
"

var title: String:
	set(v):
		title = v
		if $HBoxContainer/Title.text != v:
			$HBoxContainer/Title.text = v
		trigger_save()
var icon_type: String:
	set(v):
		icon_type = v
		if point != null:
			if point.icon_type != v:
				point.icon_type = v
		if $HBoxContainer/IconType.get_item_text($HBoxContainer/IconType.selected) != v:
			$HBoxContainer/IconType.select(Main.MAP_ICON_TEXTURES.keys().find(v))
		trigger_save()
var notes: String:
	set(v):
		notes = v
		if $HBoxContainer/Notes.text != v:
			$HBoxContainer/Notes.text = v
		trigger_save()
var color: Color:
	set(v):
		color = v
		point.color = v
		if $HBoxContainer/Color.color != v:
			$HBoxContainer/Color.color = v
		trigger_save()

var point: Marker


func _ready() -> void:
	for i in Main.MAP_ICON_TEXTURES:
		$HBoxContainer/IconType.add_icon_item(Main.MAP_ICON_TEXTURES[i], i)
	var popup: PopupMenu = $HBoxContainer/IconType.get_popup()
	popup.add_theme_constant_override("icon_max_width", 30)
	icon_type = "Misc"


func save_entry() -> String:
	var str_list: Array[String] = [title, icon_type, notes, color.to_html(false), str($HBoxContainer/Vector2iBox.values)]
	for i in range(str_list.size()):
		str_list[i] = str_list[i].replace(" : ", ":::")
	return "(%s)" % (" : ".join(str_list))


static func load_from(entry: String) -> MarkerPanel:
	var panel: MarkerPanel = preload("res://Scenes/marker_panel.tscn").instantiate()
	var mark := Marker.make_new_marker()
	panel.point = mark
	mark.panel = panel
	var split: Array[String]
	entry = entry.trim_prefix("(").trim_suffix(")")
	split.assign(Array(entry.split(" : ")))
	for i in range(split.size()):
		split[i] = split[i].replace(":::", " : ")
	panel.title = split[0]
	panel._ready()
	panel.icon_type = split[1]
	panel.notes = split[2]
	panel.color = Color.from_string(split[3], Color.WHITE)
	panel.get_node("HBoxContainer/Vector2iBox").tree_entered.emit()
	@warning_ignore("static_called_on_instance")
	panel.get_node("HBoxContainer/Vector2iBox").values = Vector2i(str_to_var("Vector2" + split[4]))
	Globals.main.get_node("TabContainer/Map/SubViewportContainer/SubViewport/Node2D/Markers").add_child(mark)
	return panel


func trigger_save() -> void:
	if Globals.main.marker_set != null:
		Globals.main.marker_set.save()


func get_wikitext() -> String:
	@warning_ignore("static_called_on_instance")
	return BASE_WIKITEXT % [
		title,
		notes
	]


func get_pagename() -> String:
	return title


func _on_link_pressed() -> void:
	Globals.main.get_node("TabContainer/Info").add_page(self)


func _on_title_text_submitted(new_text: String) -> void:
	title = new_text


func _on_notes_text_submitted(new_text: String) -> void:
	notes = new_text


func _on_color_color_changed(new_color: Color) -> void:
	color = new_color


func _on_icon_type_item_selected(index: int) -> void:
	icon_type = $HBoxContainer/IconType.get_item_text(index)


func _on_vector_2i_box_value_changed(new_value: Vector2i) -> void:
	@warning_ignore("static_called_on_instance")
	point.position = Globals.get_pos(Vector2(new_value))


func _on_delete_pressed() -> void:
	Globals.main.marker_set.markers.erase(self)
	Globals.main.marker_set.save()
	point.queue_free()
	queue_free()
