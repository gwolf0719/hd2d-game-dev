extends Node
## 一組前牆或屋頂只交給一個控制器管理。可將多個相交區域交給同一控制器。
## 初始可見性會在遮擋解除時還原。保留碰撞、導航和角色本身。

@export var subject: PhysicsBody3D
@export var zones: Array[Area3D] = []
@export var surfaces: Array[GeometryInstance3D] = []
var _saved: Dictionary = {}


func _physics_process(_delta: float) -> void:
	var covered := false
	if is_instance_valid(subject) and subject.is_inside_tree():
		for zone in zones:
			if is_instance_valid(zone) and zone.is_inside_tree() and zone.monitoring and zone.overlaps_body(subject):
				covered = true
				break
	if covered and _saved.is_empty():
		for surface in surfaces:
			if is_instance_valid(surface) and not _saved.has(surface):
				_saved[surface] = surface.visible
				surface.hide()
	elif not covered:
		restore()


func restore() -> void:
	for surface in _saved:
		if is_instance_valid(surface):
			surface.visible = _saved[surface]
	_saved.clear()


func _exit_tree() -> void:
	restore()
