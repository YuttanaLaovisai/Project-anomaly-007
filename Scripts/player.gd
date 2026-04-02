extends CharacterBody3D

@onready var pivot: Node3D = $CollisionShape3D/pivot
@onready var hand: Node3D = $"../hand"
@onready var cam: Camera3D = $CollisionShape3D/pivot/Camera3D
@onready var flashlight: SpotLight3D = $"../hand/flashlight"
@onready var flashlight_click_1: AudioStreamPlayer3D = $"../hand/flashlight/flashlight_click1"
@onready var flashlight_click_2: AudioStreamPlayer3D = $"../hand/flashlight/flashlight_click2"
@onready var footsteps: AudioStreamPlayer3D = $footsteps
@onready var ray: RayCast3D = $RayCast3D
@onready var fps_label: Label = $CanvasLayer/fps

@export var flashlight_rotation_smoothness: float = 15
@export var flashlight_position_smoothness: float = 15
@export var speed = 5.0
@export var pause_menu: Control # ลาก Node PauseMenu มาใส่ตรงนี้ใน Inspector ครับ

const JUMP_VELOCITY = 4.5
var is_flash_light_on = true

var yaw = 0
var pitch = 0
var sens = 0.002

var footsteps_sounds = []
var footstep_timer = 0.0
const FOOTSTEP_INTERVAL = 0.75 # Adjust this value to change footstep frequency

var is_wet_floor = true # default
var is_metal_sheet = false
var is_canvas = false

func _load_footstep_sound(path: String) -> AudioStream:
	var s = load(path)
	if s:
		return s
	var fallback = path.replace("res://Sound effects/", "res://Import/Sound effects/")
	if fallback != path:
		s = load(fallback)
		if s:
			return s
	push_error("Footstep sound not found: %s" % path)
	return null

func _ready():
	footsteps_sounds = [
		_load_footstep_sound("res://Import/Sound effects/footsteps/puddle-light-footsteps1.mp3"),
		_load_footstep_sound("res://Import/Sound effects/footsteps/puddle-light-footsteps2.mp3"),
		_load_footstep_sound("res://Import/Sound effects/footsteps/puddle-light-footsteps3.mp3"),
		_load_footstep_sound("res://Import/Sound effects/footsteps/puddle-light-footsteps4.mp3"),
		_load_footstep_sound("res://Import/Sound effects/footsteps/puddle-light-footsteps5.mp3")
	]
	# ถ้าโหลดไม่เจอที่ไหนเลย ให้เอาออกจากลิสต์
	for i in range(footsteps_sounds.size() - 1, -1, -1):
		if not footsteps_sounds[i]:
			footsteps_sounds.remove_at(i)

# --- ฟังก์ชันพิเศษรับสัญญาณจาก Portal แก้บั๊กหน้าหันกลับ ---
func on_teleport(portal: Node3D) -> void:
	# เช็คว่าเราเข้าประตูบานไหน (Portal ID ที่เราตั้งไว้ใน Inspector)
	#print("เข้าประตูที่: ", portal.portal_id)
	
	# ตัวอย่าง: ถ้าเข้าประตู 0 (จุดเริ่ม) อาจจะรีเซ็ตอะไรบางอย่าง
	if portal.portal_id == 0:
		pass # ใส่โค้ด reset ตรงนี้ได้
	
	# อัปเดตตัวแปรเมาส์ (yaw/pitch) ให้ตรงกับการหมุนโลกใหม่ที่โดนวาร์ปมา
	yaw = rotation.y
	if pivot:
		pitch = pivot.rotation.x
# --------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	# ถ้าเปิดเมนูอยู่ ไม่ต้องจับเมาส์กลับมาเป็น CAPTURED
	if pause_menu and pause_menu.visible:
		return
	if event is InputEventMouseMotion:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event: InputEvent) -> void:
	# ถ้าเปิดเมนูอยู่ ไม่ต้องเลื่อนกล้องตามเมาส์
	if pause_menu and pause_menu.visible:
		if event is InputEventMouseMotion:
			return
	
	if event is InputEventMouseMotion:
		yaw -= event.relative.x * sens * 0.5
		pitch -= event.relative.y * sens * 0.5
		pitch = clamp(pitch, deg_to_rad(-80), deg_to_rad(90))
		rotation.y = yaw
		pivot.rotation.x = pitch
	
	if event.is_action_pressed("ui_cancel"):
		toggle_pause_menu()

func toggle_pause_menu():
	if not pause_menu:
		push_warning("ไม่ได้เชื่อมต่อ Pause Menu ใน Player Inspector")
		return
		
	pause_menu.visible = !pause_menu.visible
	
	if pause_menu.visible:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta: float) -> void:
	update_flashlight(delta)
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("space") and is_on_floor():
		#velocity.y = JUMP_VELOCITY
		pass

	if Input.is_action_just_pressed("f"):
		if flashlight == null:
			return
		is_flash_light_on = !is_flash_light_on
		if is_flash_light_on:
			flashlight.visible = true
			flashlight_click_1.play()
		else:
			flashlight.visible = false
			flashlight_click_2.play()

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("a", "d", "w", "s")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	footstep_timer -= delta
	if direction and footstep_timer <= 0:
		footstep_timer = FOOTSTEP_INTERVAL
		footsteps.stream = footsteps_sounds[randi() % footsteps_sounds.size()]
		footsteps.play()
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

func _process(delta: float) -> void:
	if fps_label:
		fps_label.text = "FPS: " + str(Engine.get_frames_per_second())

func update_flashlight(delta: float):
	if hand == null:
		return
	hand.global_transform = Transform3D(
		hand.global_transform.basis.slerp(cam.global_transform.basis, delta * flashlight_rotation_smoothness),
		hand.global_transform.origin.slerp(cam.global_transform.origin, delta * flashlight_position_smoothness)
	)
