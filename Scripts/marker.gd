class_name Marker extends BaseIcon


var panel: MarkerPanel



static func make_new_marker() -> Marker:
	var base: BaseIcon = preload("res://Scenes/base_icon.tscn").instantiate()
	base.set_script(preload("res://Scripts/marker.gd"))
	var result: Marker = base
	return result
