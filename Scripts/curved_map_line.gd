class_name CurvedMapLine extends MapLine


var curve := Curve2D.new():
	set(v):
		curve = v
		update_points()

var from: Vector2:
	set(v):
		from = v
		update_points()
var to: Vector2:
	set(v):
		to = v
		update_points()


func update_points() -> void:
	curve.clear_points()
	curve.add_point(from)
	curve.add_point(to)
	clear_points()
	points = curve.get_baked_points()
