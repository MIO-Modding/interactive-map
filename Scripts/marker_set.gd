class_name MarkerSet extends RefCounted


const MARKER_SET_FOLDER := "user://Data/MarkerSets/"
const MARKER_SET_PATH := MARKER_SET_FOLDER + "%s.dat"


var set_name: String

var markers: Array[MarkerPanel] = []


func _init(new_name: String = "") -> void:
	set_name = new_name


func save() -> void:
	var file := FileAccess.open(MARKER_SET_PATH % set_name, FileAccess.WRITE)
	for mark: MarkerPanel in markers:
		file.store_line(mark.save_entry())
	file.close()


static func load_set(from_name: String) -> MarkerSet:
	var result := MarkerSet.new(from_name)
	var path := MARKER_SET_PATH % from_name
	if not FileAccess.file_exists(path):
		return result
	var file := FileAccess.open(path, FileAccess.READ)
	for value: String in file.get_as_text().split("\n"):
		if not value.is_empty():
			result.markers.append(MarkerPanel.load_from(value))
	return result


static func setup() -> void:
	if not DirAccess.dir_exists_absolute(MARKER_SET_FOLDER):
		DirAccess.make_dir_absolute(MARKER_SET_FOLDER)
	var sets: Array[String]
	sets.assign(Array(DirAccess.get_files_at(MARKER_SET_FOLDER)))
	if sets.is_empty():
		Globals.main.marker_set = MarkerSet.new("default")
	else:
		Globals.main.marker_set = load_set(sets[0].get_basename())
