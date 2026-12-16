
extends CharacterBody2D

signal died

const SPEED = 370.0
const SPEED_INCREASE = 8.0
const MAX_SPEED = 600.0

const GRAVITY = 1500.0
const FLAP_STRENGTH = -500.0

var current_speed = SPEED

var started = false
var alive = true

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.keycode == KEY_SPACE and event.pressed and not event.echo:
			if alive:
				started = true
				velocity.y = FLAP_STRENGTH
				print("FLAP!")

func _physics_process(delta: float) -> void:
	if not alive or not started:
		return

	current_speed = min(current_speed + SPEED_INCREASE * delta, MAX_SPEED)
	velocity.x = current_speed

	velocity.y += GRAVITY * delta

	move_and_slide()

	$Sprite2D.rotation = clampf(velocity.y / 1000.0, -0.5, 0.8)

	if get_slide_collision_count() > 0:
		die()

func die() -> void:
	alive = false
	died.emit()
	print("PLAYER DIED!")
