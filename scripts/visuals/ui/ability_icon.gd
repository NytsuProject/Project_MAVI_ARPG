class_name AbilityIcon
extends RefCounted
## Iconos de habilidades GENERADOS (docs/22, ART-04): ilustraciones
## individuales (assets/art/ui/) dibujadas dentro del Rect2 del slot,
## encajadas por aspecto. El color recibido actúa de modulador:
## turquesa al estar listo, marfil en cooldown, apagado si deshabilitado
## (lo decide AbilitySlot). Sin texto en las imagenes; las teclas y
## cifras siguen siendo nativas de Godot. Los kinds futuros VS-02
## "barrido" y "muro" existen como iconos generados (docs/23) pero
## sus slots salen BLOQUEADOS: VS-02 no esta implementado.

const TEX_BASIC: Texture2D = preload("res://assets/art/ui/icon_basic.png")
const TEX_ESTOCADA: Texture2D = preload(
	"res://assets/art/ui/icon_estocada.png"
)
const TEX_DODGE: Texture2D = preload("res://assets/art/ui/icon_dodge.png")


static func draw_icon(item: CanvasItem, kind: String, rect: Rect2,
		color: Color) -> void:
	var tex: Texture2D = null
	match kind:
		"basic":
			tex = TEX_BASIC
		"estocada":
			tex = TEX_ESTOCADA
		"dodge":
			tex = TEX_DODGE
	if tex == null:
		item.draw_circle(rect.get_center(), rect.size.x * 0.2, color)
		return
	item.draw_texture_rect(tex, _fit_rect(tex, rect), false, color)


static func _fit_rect(tex: Texture2D, rect: Rect2) -> Rect2:
	var tex_size := tex.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return rect
	var scale := minf(rect.size.x / tex_size.x, rect.size.y / tex_size.y)
	var fitted := tex_size * scale
	return Rect2(
		rect.position + (rect.size - fitted) * 0.5, fitted
	)
