extends RigidBody3D

@onready var audio: AudioStreamPlayer3D = $AudioStreamPlayer3D

func _physics_process(delta: float) -> void:
	if get_contact_count() > 0:
		var velocity = linear_velocity.length()
		audio.volume_db = clamp(velocity-20, -20, 5)
		
		if not audio.playing:
			audio.play()
