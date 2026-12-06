class_name BaseIcon extends Polygon2D


var icon_type: String:
	set(v):
		if v not in Main.MAP_ICON_TEXTURES:
			v = "Default"
		icon_type = v
		$IconImage.texture = Main.MAP_ICON_TEXTURES[icon_type]

var icon_style: String:
	set(v):
		icon_style = v
		if v == "Border Color":
			$IconImage.modulate = Color.WHITE
			$InnerBackground.modulate.a = 1
		elif v == "Full Color":
			$IconImage.modulate = Color.BLACK
			$InnerBackground.modulate.a = 0

@onready var camera: MapCamera = get_parent().get_parent().get_node("Camera2D")


func _ready() -> void:
	camera.zoom_changed.connect(update_scale)
	update_scale(camera.zoom.x)


func update_scale(zoom_value: float) -> void:
	scale = Vector2.ONE * clampf(((35.0 - zoom_value) / 25.0), 0.4, 1.0)
