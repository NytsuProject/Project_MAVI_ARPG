class_name CombatStats
extends RefCounted
## Snapshot de estadisticas de UN actor (VS-01, docs/19 §10).
##
## Inmutable por convencion entre recalculos: nadie modifica un snapshot
## en uso; al equipar/subir de nivel se construye uno nuevo (VS-03).
## Nunca compartido entre personajes: cada actor tiene el suyo.
##
## armor_k es propiedad del DEFENSOR: el jugador usa 60 + 15*nivel
## (formula provisional de docs/19 §4); los enemigos llevan el suyo en su
## definicion (data/enemies/*.json). El DamageResolver lo recibe por
## impacto desde defense_dict() del objetivo concreto — jamas desde un
## contexto de cast compartido entre varios objetivos.

var max_hp: float = 100.0
var armor: float = 0.0
var armor_k: float = 60.0
var resistances: Dictionary = {}  # solo elementales: fire/frost/storm/decay
var weapon_damage: float = 0.0
var flat_damage: float = 0.0
var crit_chance: float = 0.0
var crit_multiplier: float = 1.5
var move_speed: float = 220.0
var resource_max: float = 0.0
var level: int = 1


static func player_base(p_level: int = 1) -> CombatStats:
	## Custodio nivel 1 de la slice (docs/19 §4), con la resolucion VS-C09:
	## dano de arma base 7 (no 6) para que el ataque basico (coef. 1,0)
	## mate al Hostigador de 42 PV en 6 golpes, criterio de docs/19 §13.1.
	var s := CombatStats.new()
	s.level = maxi(p_level, 1)
	s.max_hp = 130.0 + 14.0 * float(s.level - 1)
	s.armor = 4.0 + float(s.level - 1)
	s.armor_k = 60.0 + 15.0 * float(s.level)
	s.weapon_damage = 7.0
	s.flat_damage = 0.0
	s.crit_chance = 0.05
	s.crit_multiplier = 1.5
	s.move_speed = 220.0
	s.resource_max = 100.0
	return s


static func from_enemy_def(def: Dictionary) -> CombatStats:
	var s := CombatStats.new()
	s.max_hp = float(def.get("max_hp", 1.0))
	s.armor = float(def.get("armor", 0.0))
	s.armor_k = float(def.get("armor_k", 60.0))
	var res: Dictionary = def.get("resistances", {})
	if res is Dictionary:
		s.resistances = res.duplicate()
	s.weapon_damage = 0.0
	s.flat_damage = 0.0
	s.crit_chance = 0.0
	s.crit_multiplier = 1.5
	s.move_speed = float(def.get("move_speed", 0.0))
	s.resource_max = 0.0
	s.level = 1
	return s


func clone() -> CombatStats:
	var s := CombatStats.new()
	s.max_hp = max_hp
	s.armor = armor
	s.armor_k = armor_k
	s.resistances = resistances.duplicate()
	s.weapon_damage = weapon_damage
	s.flat_damage = flat_damage
	s.crit_chance = crit_chance
	s.crit_multiplier = crit_multiplier
	s.move_speed = move_speed
	s.resource_max = resource_max
	s.level = level
	return s


## Defensa de este actor como entrada del DamageResolver (por impacto).
func defense_dict() -> Dictionary:
	var out: Dictionary = {"armor": armor, "armor_k": armor_k}
	if not resistances.is_empty():
		out["resistance_by_type"] = resistances.duplicate()
	return out
