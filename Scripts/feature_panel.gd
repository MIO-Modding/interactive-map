class_name FeaturePanel extends PanelContainer


func get_wikitext() -> String:
	return ""


func get_pagename() -> String:
	return ""


func _to_string() -> String:
	return get_pagename()
