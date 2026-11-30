extends Node3D
## Slowly turning ferris wheel; gondolas stay upright.

var pivot: Node3D
var gondolas: Array[Node3D] = []

func _process(delta: float) -> void:
	if pivot == null:
		return
	pivot.rotation.z += delta * 0.1
	for g in gondolas:
		g.global_rotation = Vector3.ZERO
