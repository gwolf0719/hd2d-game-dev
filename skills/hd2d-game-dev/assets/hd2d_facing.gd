extends RefCounted
## 水平地面、無翻滾鏡頭。只轉換輸入和顯示，遊戲邏輯自行保管世界朝向。

const EIGHT := [&"front", &"front_r", &"right", &"back_r", &"back", &"back_l", &"left", &"front_l"]
const OCTANT := TAU / 8.0


## 相機右側的水平投影，也適用於垂直俯視。正向 Y 輸入代表畫面向下。
static func world_input(stick: Vector2, view: Basis) -> Vector3:
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var down := right.cross(Vector3.UP)
	var axis := stick.limit_length(1.0)
	return right * axis.x + down * axis.y


## 傳入角色記住的世界朝向。停步仍須傳入，讓轉鏡後的站姿與世界一致。
static func sector(facing: Vector3, view: Basis, previous: int = -1, margin_deg: float = 3.0) -> int:
	var valid := previous >= 0 and previous < 8
	var right := world_input(Vector2.RIGHT, view)
	if Vector2(facing.x, facing.z).length_squared() < 0.000001 or right.is_zero_approx():
		return previous if valid else 0
	var angle := atan2(facing.dot(right), facing.dot(right.cross(Vector3.UP)))
	var margin := deg_to_rad(clampf(margin_deg, 0.0, 15.0))
	if valid and absf(angle_difference(previous * OCTANT, angle)) < OCTANT * 0.5 + margin:
		return previous
	return posmod(roundi(angle / OCTANT), 8)


## 同步循環走跑。優先採用獨立左向圖。鏡射要由呼叫端按造型及動作明確啟用。
## 回傳 false 代表沒有可用動畫，保留原畫面供呼叫端處理。
static func play_loop(sprite: AnimatedSprite3D, action: StringName, index: int, mirror_ok: bool = false) -> bool:
	if not is_instance_valid(sprite) or sprite.sprite_frames == null or index < 0 or index > 7:
		return false
	var frames := sprite.sprite_frames
	var prefix := String(action) + "_"
	var clip := StringName(prefix + String(EIGHT[index]))
	var flip := false
	var missing := not frames.has_animation(clip) or frames.get_frame_count(clip) == 0
	if missing and mirror_ok and index > 4:
		clip = StringName(prefix + String(EIGHT[8 - index]))
		flip = true
	if not frames.has_animation(clip) or frames.get_frame_count(clip) == 0 or not frames.get_animation_loop(clip):
		return false
	if sprite.animation != clip:
		var old := sprite.animation
		var same_cycle := String(old).begins_with(prefix) and frames.has_animation(old) \
			and frames.get_frame_count(old) == frames.get_frame_count(clip)
		var old_frame := sprite.frame
		var old_progress := sprite.frame_progress
		sprite.play(clip)
		if same_cycle:
			sprite.set_frame_and_progress(old_frame, old_progress)
	elif not sprite.is_playing():
		sprite.play(clip)
	sprite.flip_h = flip
	return true
