extends Node

var time := 0.0
var impact_timer := 0.0

func update_pose(hero: Node3D, input_amount: float, sprinting: bool, grounded: bool, vertical_speed: float, delta: float) -> void:
	time += delta * (9.0 if sprinting else 6.2)
	var bob := sin(time * 2.0) * 0.045 * clampf(input_amount, 0.0, 1.0) if grounded else 0.0
	hero.position.y = lerpf(hero.position.y, bob, minf(1.0, delta * 12.0))
	hero.rotation.z = lerpf(hero.rotation.z, -sin(time) * 0.035 * input_amount, delta * 7.0)
	if grounded and vertical_speed < -2.5: impact_timer = 0.16
	impact_timer = maxf(0.0, impact_timer - delta)
	hero.scale.y = lerpf(hero.scale.y, 0.92 if impact_timer > 0.0 else 1.0, delta * 10.0)
