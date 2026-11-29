class_name TimelineManager extends Control


signal active_changed(new: Timeline, old: Timeline)

var active_timeline: Timeline = null:
	set(v):
		if active_timeline != null:
			active_timeline.is_active = false
		active_changed.emit(v, active_timeline)
		active_timeline = v
		if v != null:
			v.is_active = true


func _ready() -> void:
	await Globals.main.finished_requesting
	if not DirAccess.dir_exists_absolute(Timeline.TIMELINES_PATH):
		DirAccess.make_dir_recursive_absolute(Timeline.TIMELINES_PATH)
	else:
		for t: String in DirAccess.get_files_at(Timeline.TIMELINES_PATH):
			add_timeline(Timeline.load_timeline(t.get_basename()))


func add_timeline(timeline: Timeline) -> void:
	$VBoxContainer/ScrollContainer/VBoxContainer.add_child(timeline)
	active_timeline = timeline


func get_new_timeline_name() -> String:
	var all_names: Array[String]
	for tline in get_timelines():
		all_names.append(tline.timeline_name)
	var current: int = 1
	while ("Timeline " + str(current)) in all_names:
		current += 1
	return "Timeline " + str(current)


func get_timelines() -> Array[Timeline]:
	var result: Array[Timeline]
	result.assign($VBoxContainer/ScrollContainer/VBoxContainer.get_children())
	return result


func new_timeline() -> void:
	add_timeline(Timeline.new(get_new_timeline_name()))


func _on_file_loc_pressed() -> void:
	if not OS.has_feature("web"):
		OS.shell_open(ProjectSettings.globalize_path(Timeline.TIMELINES_PATH))
