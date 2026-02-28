extends Node2D
class_name CoinParticle

@onready var particle := $CPUParticles2D
func start_particle(amount: String):
	%CoinDisplay.text = "+" + GlobalDatas.format_number(int(amount))
	$CPUParticles2D.emitting = true


func _on_cpu_particles_2d_finished() -> void:
	queue_free()
