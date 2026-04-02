extends Node3D

# --- ตัวแปรสำหรับระบบเกม (Game State) ---
var streak = 0 # จำนวนรอบที่ผ่านติดต่อกัน (คะแนน)
var isAnomaly = false # กำลังเกิดสิ่งผิดปกติ (Anomaly) ในรอบนี้หรือไม่
var change = 1 # โอกาสการเกิด Anomaly (ในที่นี้คือ 50/50 ถ้า change=1)
var anomaly = 0 # ID ของ Anomaly ที่สุ่มได้ในรอบนี้
var is_player_walking = false # เช็คว่าผู้เล่นกำลังเดินอยู่หรือไม่ (ใช้สำหรับเสียงเท้า)
var anomaled = [] # รายการ Anomaly ที่เคยเกิดขึ้นแล้ว (เพื่อไม่ให้เกิดซ้ำจนกว่าจะครบ)

# --- ตัวแปรควบคุม Logic รอบ (Loop Control) ---
var is_first_round = true # เป็นรอบแรกสุดที่เพิ่งเริ่มเกมหรือไม่
var has_randomize = false # สุ่มความน่าจะเป็น (rand_change) ไปแล้วหรือยังในรอบนี้
var has_anomaly_randomize = false # สุ่มเลือกตัว Anomaly (rand_anomaly) ไปแล้วหรือยัง

func _ready() -> void:
	# เริ่มต้นเกม
	print("GameManager Ready! Initial Anomaly Status: ", isAnomaly)

## ฟังก์ชันสุ่มว่ารอบนี้จะ "มี" หรือ "ไม่มี" Anomaly
func rand_change():
	# randi_range(0, change) ถ้าได้ค่าที่ไม่ใช่ 0 จะให้มี Anomaly
	# เช่น ถ้า change = 1 จะมีโอกาส 50/50
	if randi_range(0, change) != 0:
		isAnomaly = true
		print("[GameManager] รอบนี้: มีสิ่งผิดปกติ (Anomaly)")
	else:
		isAnomaly = false
		print("[GameManager] รอบนี้: ปกติ (No Anomaly)")

## ฟังก์ชันสุ่มเลือก "หมายเลข" ของ Anomaly (0-32 ตามที่ตั้งไว้ใน main.gd)
func rand_anomaly():
	# ตัวเลือก Anomaly ทั้งหมด (0 ถึง 32)
	var max_anomaly_id = 32
	
	# ถ้า Anomaly เกิดขึ้นจนครบทุกแบบแล้ว ให้ล้างลิสต์เริ่มเก็บใหม่
	if anomaled.size() >= max_anomaly_id + 1:
		anomaled.clear()
		print("[GameManager] เกิด Anomly ครบทุกแบบแล้ว! รีเซ็ตรายการสุ่มใหม่")

	var new_anomaly = randi_range(0, max_anomaly_id)
	
	# สุ่มใหม่ถ้าไปซ้ำกับที่อยู่ใน anomaled
	while anomaled.has(new_anomaly):
		new_anomaly = randi_range(0, max_anomaly_id)
	
	anomaly = new_anomaly
	anomaled.append(new_anomaly) # เก็บไว้ในลิสต์กันซ้ำ
	print("[GameManager] สุ่มได้ Anomaly ID: ", anomaly)
