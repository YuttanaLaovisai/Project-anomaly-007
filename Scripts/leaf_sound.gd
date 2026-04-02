extends AudioStreamPlayer3D

# ดรอปเสียงลงในลิสต์นี้ผ่าน Inspector ได้เลยครับ หรือจะปล่อยว่างไว้ให้สคริปต์โหลดค่าเริ่มต้นเองก็ได้
@export var sounds: Array[AudioStream] = []

# ปรับช่วงเวลาการสุ่มได้ตรงนี้ (หน่วยเป็นวินาที)
@export var min_interval: float = 3.0
@export var max_interval: float = 10.0

var timer: float = 0.0

func _ready() -> void:
	# ถ้าไม่มีเสียงในลิสต์ ให้โหลดค่าเริ่มต้นจากโฟลเดอร์โปรเจกต์
	if sounds.is_empty():
		_load_defaults()
	
	# กรองเฉพาะไฟล์ที่โหลดสำเร็จ
	sounds = sounds.filter(func(s): return s != null)
	
	if sounds.is_empty():
		push_error("ไม่พบไฟล์เสียงใบไม้ใน Project")
		return
	
	# สุ่มเวลาเริ่มเล่นครั้งแรก เพื่อให้แต่ละต้นไม่ดังพร้อมกัน (Stagger start)
	timer = randf_range(0.5, max_interval)

func _load_defaults():
	var paths = [
		"res://Import/Sound effects/leaves/leaves-rustle-03.mp3",
		"res://Import/Sound effects/leaves/leaves-rustling-2.mp3"
	]
	for p in paths:
		var s = load(p)
		if s:
			sounds.append(s)
		else:
			# ลองโหลดจาก path สำรอง (เผื่อ path มีการเปลี่ยนแปลง)
			var fallback = p.replace("res://Sound effects/", "res://Import/Sound effects/")
			s = load(fallback)
			if s:
				sounds.append(s)

func _process(delta: float) -> void:
	if sounds.is_empty():
		return
		
	timer -= delta
	if timer <= 0:
		# สุ่มเสียงใหม่จากลิสต์มาเล่น
		stream = sounds.pick_random()
		play()
		
		# ตั้งเวลาใหม่แบบสุ่มสำหรับรอบถัดไป
		timer = randf_range(min_interval, max_interval)
