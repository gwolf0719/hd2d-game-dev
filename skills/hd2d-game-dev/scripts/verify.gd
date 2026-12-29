extends SceneTree

const Facing := preload("res://hd2d_facing.gd")
const Rig := preload("res://hd2d_rig.gd")
const Cutaway := preload("res://hd2d_cutaway.gd")

var checks := 0
var failed: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failed.append(label)


func _run() -> void:
	_test_facing()
	_test_sprite()
	_test_rig()
	await _test_room()
	print("HD2D_RESULT:", JSON.stringify({
		"engine": Engine.get_version_info().string, "checks": checks, "failed": failed,
		"passed": failed.is_empty(), "display": DisplayServer.get_name()
	}))
	quit(0 if failed.is_empty() else 1)


func _test_facing() -> void:
	var bearings := [Vector3.BACK, Vector3(1,0,1), Vector3.RIGHT, Vector3(1,0,-1),
			Vector3.FORWARD, Vector3(-1,0,-1), Vector3.LEFT, Vector3(-1,0,1)]
	for quarter in range(4):
		var view := Basis(Vector3.UP, quarter * PI / 2) * Basis(Vector3.RIGHT, -0.52)
		for i in range(8):
			check(Facing.sector(bearings[i], view) == posmod(i - 2 * quarter, 8),
					"世界朝向 %s，相機轉 %s 個直角" % [i, quarter])
		check(Facing.world_input(Vector2.RIGHT, view).is_equal_approx(bearings[2 * (quarter + 1) % 8]),
				"畫面右方 %s" % quarter)
		check(Facing.world_input(Vector2.UP, view).is_equal_approx(bearings[(4 + 2 * quarter) % 8]),
				"畫面上方 %s" % quarter)
	var basis := Basis.IDENTITY
	check(Facing.sector(Vector3.UP, basis, 6) == 6, "無水平向量沿用前值")
	check(Facing.sector(Vector3.ZERO, basis) == 0, "初始朝向")
	check(is_equal_approx(Facing.world_input(Vector2.ONE, basis).length(), 1.0), "斜向限速")
	check(is_equal_approx(Facing.world_input(Vector2(0,0.4), basis).length(), 0.4), "保留類比輸入")
	check(Facing.sector(Vector3.BACK.rotated(Vector3.UP, deg_to_rad(24.0)), basis, 0) == 0, "邊界內")
	check(Facing.sector(Vector3.BACK.rotated(Vector3.UP, deg_to_rad(26.0)), basis, 0) == 1, "越過邊界")
	check(Facing.sector(Vector3.BACK.rotated(Vector3.UP, deg_to_rad(-21.0)), basis, 7) == 7, "跨零遲滯")


func _test_sprite() -> void:
	var sprite := AnimatedSprite3D.new()
	var frames := SpriteFrames.new()
	var blank := PlaceholderTexture2D.new()
	for name in ["walk_front", "walk_front_r", "walk_right", "walk_back_r", "walk_back"]:
		frames.add_animation(name)
		frames.add_frame(name, blank)
		frames.add_frame(name, blank)
	sprite.sprite_frames = frames
	root.add_child(sprite)
	var names := ["front", "front_r", "right", "back_r", "back", "back_r", "right", "front_r"]
	for i in range(8):
		var ok := Facing.play_loop(sprite, &"walk", i, true)
		check(ok and sprite.animation == "walk_" + names[i] and sprite.flip_h == (i > 4), "鏡射對應 %s" % i)
	sprite.set_frame_and_progress(1, 0.4)
	Facing.play_loop(sprite, &"walk", 0)
	check(sprite.frame == 1 and is_equal_approx(sprite.frame_progress, 0.4), "換向保持步態")
	check(not Facing.play_loop(sprite, &"walk", 6) and not sprite.flip_h and sprite.animation == &"walk_front",
			"非對稱禁止鏡射且無副作用")
	frames.add_animation(&"walk_left")
	check(Facing.play_loop(sprite, &"walk", 6, true) and sprite.flip_h and sprite.animation == &"walk_right",
			"空白左向且允許鏡射時使用右向")
	check(not Facing.play_loop(sprite, &"walk", 6, false), "空白左向仍尊重禁止鏡射")
	check(Facing.play_loop(sprite, &"walk", 2, false) and not sprite.flip_h, "缺圖後下一個有效方向能恢復")
	frames.add_frame(&"walk_left", blank)
	check(Facing.play_loop(sprite, &"walk", 6, true) and not sprite.flip_h and sprite.frame == 0
			and sprite.animation == &"walk_left", "獨立左向優先且幀數不同重置")
	frames.set_animation_loop(&"walk_left", false)
	check(not Facing.play_loop(sprite, &"walk", 6), "跳過單次動作")
	check(not Facing.play_loop(sprite, &"run", 9), "拒絕無效方向")
	sprite.free()


func _test_rig() -> void:
	var actor := Node3D.new()
	root.add_child(actor)
	actor.position = Vector3(9, 0, 6)
	var rig := Rig.new()
	var cam := Camera3D.new()
	var original := CameraAttributesPractical.new()
	cam.attributes = original
	rig.add_child(cam)
	rig.camera = cam
	rig.subject = actor
	rig.limit_xz = true
	rig.bounds_xz = Rect2(-2, -2, 4, 4)
	rig.track_dof = true
	rig.distance = 20
	rig.pitch_deg = -30
	root.add_child(rig)
	check(rig.global_position.is_equal_approx(Vector3(2, 1, 2)), "邊界限制")
	check(is_equal_approx(cam.global_position.distance_to(rig.global_position), 20.0), "鏡頭距離")
	check(cam.attributes != original, "鏡頭資源獨立")
	var lens := cam.attributes as CameraAttributesPractical
	check(is_equal_approx(lens.dof_blur_far_distance, 22.0 - 4.0 * cos(PI / 6.0)), "離中央軸向追焦")
	check(is_equal_approx(lens.dof_blur_far_distance - lens.dof_blur_near_distance, 4.0), "清晰帶")
	rig.tracking = false
	actor.position = Vector3.ZERO
	rig._process(0.2)
	check(rig.position.is_equal_approx(Vector3(2, 1, 2)), "暫交鏡頭控制權")
	rig.tracking = true
	rig._process(0.1)
	check(is_equal_approx(rig.position.x, 2.0 * exp(-1.0)), "跟隨速率")
	rig.yaw_deg = 90.0
	rig.snap()
	check(rig.position.is_equal_approx(Vector3.UP) and Facing.sector(Vector3.RIGHT, cam.global_basis) == 0,
			"傳送後重置並重算朝向")
	actor.position = Vector3(7, 0, 6)
	rig.snap()
	rig.bounds_xz = Rect2(-1, -1, 2, 2)
	rig._process(1.0 / 60.0)
	check(rig.position.is_equal_approx(Vector3(1, 1, 1)), "動態縮小邊界立即生效")
	rig.free()
	actor.free()


func _box(parent: CollisionObject3D, size: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var volume := BoxShape3D.new()
	volume.size = size
	shape.shape = volume
	parent.add_child(shape)
	root.add_child(parent)


func _settle() -> void:
	for tick in range(5):
		await physics_frame


func _test_room() -> void:
	var body := CharacterBody3D.new()
	body.position.x = -6
	_box(body, Vector3.ONE * 0.4)
	var a := Area3D.new()
	var b := Area3D.new()
	b.position.x = 3
	_box(a, Vector3(4,2,2))
	_box(b, Vector3(4,2,2))
	var front := MeshInstance3D.new()
	var dormant := MeshInstance3D.new()
	dormant.visible = false
	root.add_child(front)
	root.add_child(dormant)
	var cut := Cutaway.new()
	cut.subject = body
	cut.surfaces.assign([front, dormant])
	cut.zones.assign([a, b])
	root.add_child(cut)
	await _settle()
	check(front.visible and not dormant.visible, "屋外")
	body.position.x = 0
	await _settle()
	check(not front.visible and a.overlaps_body(body), "進門保留物理偵測")
	body.position.x = 1.5
	await _settle()
	check(not front.visible and a.overlaps_body(body) and b.overlaps_body(body), "雙區重疊")
	body.position.x = 3.5
	await _settle()
	check(not front.visible and not a.overlaps_body(body), "只離開一區")
	body.position.x = 9
	await _settle()
	check(front.visible and not dormant.visible, "出門恢復原狀")
	body.position.x = 0
	await _settle()
	cut.free()
	check(front.visible and not dormant.visible, "移除控制器還原")
	for item in [a, b, body, front, dormant]:
		item.free()
