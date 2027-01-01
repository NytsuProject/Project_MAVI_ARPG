class_name Hurtbox
extends Area2D
## Marcador de objetivo (VS-01, docs/19 §10): NO hace fisica de impacto.
##
## Registra al actor en el grupo "hurtboxes" con equipo, radio de cuerpo,
## su HealthComponent y su CombatStats. Los impactos se resuelven con la
## geometria pura de CombatGeometry contra estos diccionarios: asi el
## telegráfico dibujado y el area real no pueden divergir, y no se crean
## nodos temporales por golpe (relevante en web).
##
## `taken_multiplier` lo actualiza el dueño (p. ej. 1,25 mientras el
## enemigo esta en Stagger): es defensa del actor, no del atacante.

@export var team: String = "enemy"
@export var radius: float = 14.0

var health: HealthComponent = null
var stats: CombatStats = null
var actor_id: String = ""
var taken_multiplier: float = 1.0


func _ready() -> void:
	add_to_group("hurtboxes")
	monitoring = false
	monitorable = false


func setup(
	p_team: String,
	p_radius: float,
	p_health: HealthComponent,
	p_stats: CombatStats,
	p_id: String
) -> void:
	team = p_team
	radius = p_radius
	health = p_health
	stats = p_stats
	actor_id = p_id


func to_target_dict() -> Dictionary:
	if health == null or stats == null:
		return {}
	var out: Dictionary = {
		"id": actor_id if actor_id != "" else name,
		"position": global_position,
		"radius": radius,
		"team": team,
		"health": health,
		"stats": stats,
		"taken_multiplier": taken_multiplier,
	}
	var owner_node := get_parent()
	if owner_node != null and owner_node.has_method("add_stagger"):
		out["on_stagger"] = Callable(owner_node, "add_stagger")
	return out
