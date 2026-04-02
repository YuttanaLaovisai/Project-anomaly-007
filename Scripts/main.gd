extends Node3D

var portal_id

#===== anomaly =====

#==================

func _ready() -> void:
	Engine.max_fps = 0
	
	# เชื่อมต่อ Portal ทุกบานเข้ากับฟังก์ชันใน main
	for portal in get_tree().get_nodes_in_group("portals"):
		if portal is Portal3D:
			# เราใช้ .bind(portal) เพื่อส่งตัว Portal เองเข้าไปในฟังก์ชันด้วย จะได้เช็ค ID ได้
			portal.on_teleport.connect(_on_portal_teleported.bind(portal))

func _process(_delta: float) -> void:
	if GameManager.streak == 0:
		GameManager.isAnomaly = false
		GameManager.change = 1
		GameManager.anomaled.clear()
		reset_envi()
		return
		
	if not GameManager.has_randomize:
		reset_envi()
		GameManager.rand_change()
		GameManager.has_randomize = true
	
	if GameManager.isAnomaly:
		GameManager.change = 1
		if not GameManager.has_anomaly_randomize:
			GameManager.rand_anomaly()
			GameManager.has_anomaly_randomize = true
		anomaly()
	else:
		reset_envi()


func _on_portal_teleported(_body: Node3D, portal: Portal3D):
	print("Main รับค่า Portal ID: ", portal.portal_id)
	portal_id = portal.portal_id
	
	anomaly_check()

func anomaly_check():
	if GameManager.isAnomaly:
		# ถ้ามี Anomaly -> ต้องเข้าประตู 1 (ทางกลับ) ถึงจะนับคะแนน
		if portal_id == 1:
			GameManager.streak += 1
		else:
			GameManager.streak = 0
	else:
		# ถ้าไม่มี Anomaly -> ต้องเข้าประตู 0 (ไปต่อ) ถึงจะนับคะแนน
		if portal_id == 0:
			GameManager.streak += 1
		else:
			GameManager.streak = 0
	
	# สั่งรีสุ่มใหม่รอบหน้า
	GameManager.has_randomize = false
	GameManager.has_anomaly_randomize = false


func _on_go_back_body_exited(_body: Node3D) -> void:
	print("go back exit")


func reset_envi():
	pass

func anomaly():
	match GameManager.anomaly:
		0:
			pass
		1:
			pass
		2:
			pass
		3:
			pass
		4:
			pass
		5:
			pass
		6:
			pass
		7:
			pass
		8:
			pass
		9:
			pass
		10:
			pass
		11:
			pass
		12:
			pass
		13:
			pass
		14:
			pass
		15:
			pass
		16:
			pass
		17:
			pass
		18:
			pass
		19:
			pass
		20:
			pass
		21:
			pass
		22:
			pass
		23:
			pass
		24:
			pass
		25:
			pass
		26:
			pass
		27:
			pass
		28:
			pass
		29:
			pass
