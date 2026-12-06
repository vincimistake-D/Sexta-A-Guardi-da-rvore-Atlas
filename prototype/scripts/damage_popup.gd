class_name DamagePopup
extends Label
## Texto flutuante ("BLOQUEADO", "0", "DESVIOU!", dano...) que sobe e some.

static func spawn(parent: Node, pos: Vector2, text: String, color: Color = Color.WHITE) -> void:
	var p := DamagePopup.new()
	p.text = text
	p.add_theme_font_size_override("font_size", 22)
	p.add_theme_color_override("font_color", color)
	p.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	p.add_theme_constant_override("outline_size", 6)
	p.position = pos + Vector2(-30, -20)
	p.z_index = 50
	parent.add_child(p)
	var tw := p.create_tween()
	tw.set_parallel(true)
	tw.tween_property(p, "position:y", p.position.y - 46.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "modulate:a", 0.0, 0.9).set_delay(0.25)
	tw.chain().tween_callback(p.queue_free)
