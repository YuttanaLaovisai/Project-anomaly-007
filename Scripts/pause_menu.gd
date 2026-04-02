extends Control



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


const BASE_SHADOW_SIZE = 4096

func _on_x_1_pressed() -> void:
	set_shadow_size(BASE_SHADOW_SIZE)
	print("Shadow Size set to x1 (4096)")

func _on_x_1_5_pressed() -> void:
	set_shadow_size(int(BASE_SHADOW_SIZE * 1.5))
	print("Shadow Size set to x1.5 (6144)")

func _on_x_2_pressed() -> void:
	set_shadow_size(BASE_SHADOW_SIZE * 2)
	print("Shadow Size set to x2 (8192)")

func _on_x_0_5_pressed() -> void:
	set_shadow_size(BASE_SHADOW_SIZE * 0.5)

func set_shadow_size(new_size: int) -> void:
	# ปรับขนาดเงาแบบ Real-time โดยไม่ต้องรีสตาร์ทเกม
	RenderingServer.directional_shadow_atlas_set_size(new_size, true)

var is_on = false
@onready var vsync: Label = $vsync

func _on_toggle_vsync_pressed() -> void:
	is_on = !is_on
	if is_on:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		vsync.text = "vsync : on"
		print("VSync: ON")
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		vsync.text = "vsync : off"
		print("VSync: OFF")
