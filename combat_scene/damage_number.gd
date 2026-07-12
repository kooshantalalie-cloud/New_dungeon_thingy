## A floating combat number that rises and fades, then frees itself.
extends Label


func show_amount(amount: int, crit: bool, heal := false) -> void:
	text = ("+%d" % amount) if heal else str(amount)
	var col := Color(0.4, 1.0, 0.4) if heal else (Color(1.0, 0.85, 0.2) if crit else Color(1, 1, 1))
	add_theme_color_override("font_color", col)
	if crit:
		add_theme_font_size_override("font_size", 28)
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(self, "position:y", position.y - 40.0, 0.6)
	t.tween_property(self, "modulate:a", 0.0, 0.6)
	t.set_parallel(false)
	t.tween_callback(queue_free)
