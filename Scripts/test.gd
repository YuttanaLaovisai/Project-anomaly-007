extends Node3D

var is_warping: bool = false

# อ้างอิงกล่อง Area3D ของคุณจากหน้า Scene ตรงๆ (เช็คให้แน่ใจว่าชื่อพิมพ์เล็ก-ใหญ่ตรงกัน)
@onready var exit_1: Area3D = $exit1
@onready var exit_2: Area3D = $exit2


func _ready() -> void:
	pass


func _process(delta: float) -> void:
	pass


func _on_exit_1_body_entered(body: Node3D) -> void:
	if is_warping: return
	
	if body.name == "Player" or body.is_in_group("player"):
		is_warping = true
		
		# อัลกอริทึมของ Exit 8 ของแท้ (อ้างอิงระยะห่างจากตัวแผ่นหน้าประตูโดยตรง)
		var offset_from_door = body.global_position - exit_1.global_position
		
		# 2. เอาผู้เล่นไปวางที่หน้าศูนย์กลางจุดวาร์ปที่ 2 แล้วบวกระยะเบี้ยวเดิม
		var new_pos = exit_2.global_position + offset_from_door
		
		# ล็อกความสูงแกน Y ให้ผู้เล่นเท้าติดพื้นเท่าเดิมตลอดกาล (กันคุณเผลอวางกล่อง Area เบี้ยวขึ้นฟ้า)
		new_pos.y = body.global_position.y
		
		body.global_position = new_pos
		
		print("โดนดึงกลับไปที่: exit 2 เรียบร้อย")
		
		await get_tree().create_timer(0.1).timeout
		is_warping = false


func _on_exit_2_body_entered(body: Node3D) -> void:
	if is_warping: return
	
	if body.name == "Player" or body.is_in_group("player"):
		is_warping = true
		
		# กรณีเดินถอยหลัง
		var offset_from_door = body.global_position - exit_2.global_position
		
		var new_pos = exit_1.global_position + offset_from_door
		new_pos.y = body.global_position.y # ล็อกความสูงเหมือนกัน
		
		body.global_position = new_pos
		
		print("โดนดันไปข้างหน้าที่: exit 1 เรียบร้อย")
		
		await get_tree().create_timer(0.1).timeout
		is_warping = false
