class_name ColorsHandler extends FoldableContainer


func _ready() -> void:
	await Globals.main.finished_requesting
	
	for id: String in Globals.main.color_mappings:
		var box := HBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		var button := ColorPickerButton.new()
		button.edit_alpha = false
		button.color = Globals.main.color_mappings[id]
		button.text = id
		button.color_changed.connect(color_changed.bind(id))
		box.add_child(button)
		
		var label := Label.new()
		label.text = id.capitalize()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_child(label)
		
		$VBoxContainer.add_child(box)


func update_color_pickers() -> void:
	for box: HBoxContainer in $VBoxContainer.get_children():
		var button: ColorPickerButton = box.get_child(0)
		button.color = Globals.main.color_mappings[button.text]


func color_changed(color: Color, id: String) -> void:
	assert(id in Globals.main.color_mappings)
	Globals.main.color_mappings[id] = color
	Globals.main.save_all_preferences()


func load_preferences(value: Dictionary[String, String]) -> void:
	for id: String in value:
		Globals.main.color_mappings[id] = Color(value[id])
	update_color_pickers()


func get_serializable() -> Dictionary[String, String]:
	var result: Dictionary[String, String]
	for id: String in Globals.main.color_mappings:
		result[id] = Globals.main.color_mappings[id].to_html()
	return result
