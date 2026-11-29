class_name InfoPageButton extends Button


@export_file var file: String


func _init() -> void:
	pressed.connect(open)


func open() -> void:
	var info: InfoManager = Globals.main.get_node("TabContainer/Info")
	info.add_page_node_and_select(InfoManager.make_new_page_from_file(file.get_file().get_basename().capitalize()))
