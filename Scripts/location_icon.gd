class_name LocationIcon extends BaseIcon


var is_checked: bool:
	set(v):
		is_checked = v
		if v:
			self_modulate.a = 0.05
			modulate.a = 0.3
		else:
			self_modulate.a = 1.0
			modulate.a = 1.0
