class_name DashPatternExecutor
extends RefCounted
## Desplazamiento corto con colision (VS-01: la esquiva del jugador).
##
## En VS-02 lo reutilizara Muro Andante (misma interfaz begin/tick):
## el patron de dash no se reescribe por habilidad (docs/19 §10).
## Se mueve con move_and_collide: ninguna pared es atravesable y no se
## usa ninguna escala de tiempo global.

var body: CharacterBody2D = null
var direction: Vector2 = Vector2.RIGHT
var distance: float = 0.0
var duration: float = 0.16
var elapsed: float = 0.0
var active: bool = false
var finished: bool = true


func begin(
	p_body: CharacterBody2D,
	p_direction: Vector2,
	p_distance: float,
	p_duration: float
) -> void:
	body = p_body
	direction = (
		p_direction.normalized() if p_direction.length() > 0.0001 else Vector2.RIGHT
	)
	distance = p_distance
	duration = maxf(p_duration, 0.001)
	elapsed = 0.0
	active = true
	finished = false


func tick(delta: float) -> bool:
	## Devuelve true cuando el desplazamiento ha terminado.
	if not active:
		return true
	if body == null:
		cancel()
		return true
	elapsed += delta
	var speed := distance / duration
	var step := direction * speed * delta
	if step.length() > 0.0:
		body.move_and_collide(step)
	if elapsed >= duration:
		active = false
		finished = true
	return finished


func cancel() -> void:
	active = false
	finished = true
	elapsed = 0.0
