extends Camera3D

@export var normal_fov := 70.0    
@export var zoom_fov := 30.0      
@export var zoom_speed := 8.0    

var is_zooming := false

func _input(event):
	if event.is_action_pressed("rclick"):
		is_zooming = true
	elif event.is_action_released("rclick"):
		is_zooming = false

func _process(delta):
	var target = zoom_fov if is_zooming else normal_fov
	fov = lerp(fov, target, delta * zoom_speed)
