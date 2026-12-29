extends Node3D
## 掛在獨立 Node3D，指定子節點 Camera3D 和場景中的追蹤目標。
## 相機投影、是否啟用景深、清晰帶之外的模糊強度由專案設定。

@export var subject: Node3D
@export var camera: Camera3D
@export var focus_height := 1.0
@export_range(-85.0, -1.0) var pitch_deg := -30.0
@export var yaw_deg := 0.0
@export_range(0.1, 500.0, 0.1, "or_greater") var distance := 18.0
@export_range(0.0, 60.0) var follow_rate := 10.0
@export var limit_xz := false
@export var bounds_xz := Rect2(-10, -8, 20, 16)
@export var track_dof := false
@export_range(0.0, 50.0) var clear_half_depth := 2.0

var tracking := true
var _lens: CameraAttributesPractical
var _placed := false


func _ready() -> void:
	if not is_instance_valid(camera) or camera.get_parent() != self:
		push_error("請將指定的 Camera3D 放在鏡頭架正下層。")
		set_process(false)
		return
	if track_dof:
		if camera.attributes is CameraAttributesPractical:
			_lens = camera.attributes.duplicate() as CameraAttributesPractical
			camera.attributes = _lens
		else:
			push_warning("追焦需要在 Camera3D 指定 CameraAttributesPractical。")
	snap()


func _process(delta: float) -> void:
	if tracking:
		_follow(delta)


func snap() -> void:
	_placed = false
	_follow(0.0)


func _bounded(point: Vector3) -> Vector3:
	if limit_xz:
		var box := bounds_xz.abs()
		point.x = clampf(point.x, box.position.x, box.end.x)
		point.z = clampf(point.z, box.position.y, box.end.y)
	return point


func _follow(delta: float) -> void:
	if not is_instance_valid(subject) or not subject.is_inside_tree() or not is_instance_valid(camera):
		_placed = false
		return
	var aim := subject.global_position + Vector3.UP * focus_height
	var center := _bounded(aim)
	if _placed and follow_rate > 0.0:
		# 進入較小區域時，前一幀的位置也可能超出新邊界。
		center = _bounded(global_position).lerp(center, 1.0 - exp(-follow_rate * delta))
	global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(yaw_deg)), center)
	var pitch := Basis(Vector3.RIGHT, deg_to_rad(pitch_deg))
	camera.transform = Transform3D(pitch, pitch.z * distance)
	_placed = true
	if track_dof and _lens != null:
		var view := camera.get_camera_transform()
		var depth := (aim - view.origin).dot(-view.basis.z)
		if depth > camera.near:
			_lens.dof_blur_near_distance = maxf(camera.near, depth - clear_half_depth)
			_lens.dof_blur_far_distance = depth + clear_half_depth
