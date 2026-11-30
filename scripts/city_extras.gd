extends Node3D
## Extra map dressing on top of the base city: crosswalks, a boardwalk with
## palms and umbrellas, neon blade signs, stunt ramps and a ferris wheel.
## Everything repeated is a MultiMesh, so it costs only a few draw calls.

const FerrisWheel = preload("res://scripts/ferris_wheel.gd")

var c: City

func build(city: City) -> void:
	c = city
	_crosswalks()
	_boardwalk()
	_palms()
	_neon_blades()
	_ramps()
	_ferris_wheel()

# ---- helpers --------------------------------------------------------------

func _multi(mesh: Mesh, material: Material, xforms: Array[Transform3D]) -> void:
	if xforms.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = material
	add_child(mi)

func _unit_box() -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3.ONE
	return b

func _scaled(pos: Vector3, size: Vector3) -> Transform3D:
	return Transform3D(Basis.from_scale(size), pos)

func _box(pos: Vector3, size: Vector3, material: Material, solid := false) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = material
	if solid:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = pos
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		body.add_child(cs)
		body.add_child(mi)
		add_child(body)
	else:
		mi.position = pos
		add_child(mi)

func _shore_z() -> float:
	return c.st_zs[0] - 22.0

# ---- crosswalks -----------------------------------------------------------

func _crosswalks() -> void:
	var xf: Array[Transform3D] = []
	for i in c.ave_xs.size():
		for j in c.st_zs.size():
			var x: float = c.ave_xs[i]
			var z: float = c.st_zs[j]
			for side in [-1.0, 1.0]:
				for k in 7:
					var off := (float(k) - 3.0) * 1.25
					xf.append(_scaled(Vector3(x + side * 12.4, 0.07, z + off), Vector3(2.0, 0.02, 0.6)))
					xf.append(_scaled(Vector3(x + off, 0.07, z + side * 11.2), Vector3(0.6, 0.02, 1.8)))
	_multi(_unit_box(), Palette.mat(Color("ecebe4"), 0.0, 0.6), xf)

# ---- boardwalk, palms, umbrellas -----------------------------------------

func _boardwalk() -> void:
	var z := _shore_z() + 6.0
	var wood := Palette.surfaced("wood", Color("d9b48a"), 0.0, 0.8, 0.3)
	var x0: float = c.ave_xs[0] - 10.0
	var x1: float = c.ave_xs[c.ave_xs.size() - 1] + 10.0
	_box(Vector3((x0 - 14.5) * 0.5, 0.12, z), Vector3(-14.5 - x0, 0.24, 7.0), wood, true)
	_box(Vector3((x1 + 14.5) * 0.5, 0.12, z), Vector3(x1 - 14.5, 0.24, 7.0), wood, true)
	# umbrellas on the boardwalk
	var poles: Array[Transform3D] = []
	var pink: Array[Transform3D] = []
	var cyan: Array[Transform3D] = []
	var yellow: Array[Transform3D] = []
	var x := x0 + 12.0
	var n := 0
	while x < x1 - 8.0:
		if absf(x) > 20.0:
			var p := Vector3(x, 0.24, z + 2.2)
			poles.append(_scaled(p + Vector3(0, 1.1, 0), Vector3(1, 1, 1)))
			var top := Transform3D(Basis.IDENTITY, p + Vector3(0, 2.3, 0))
			match n % 3:
				0: pink.append(top)
				1: cyan.append(top)
				_: yellow.append(top)
			n += 1
		x += 17.0
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.04
	pole_mesh.bottom_radius = 0.04
	pole_mesh.height = 2.2
	_multi(pole_mesh, Palette.mat(Color("e8e8e8")), poles)
	var cone := CylinderMesh.new()
	cone.top_radius = 0.02
	cone.bottom_radius = 1.5
	cone.height = 0.55
	cone.radial_segments = 10
	_multi(cone, Palette.mat(Color("ff5fae"), 0.0, 0.7), pink)
	_multi(cone, Palette.mat(Color("3fd8ff"), 0.0, 0.7), cyan)
	_multi(cone, Palette.mat(Color("ffd84a"), 0.0, 0.7), yellow)

func _palms() -> void:
	var trunks: Array[Transform3D] = []
	var fronds: Array[Transform3D] = []
	var spots: Array[Vector3] = []
	# along the boardwalk
	var z := _shore_z() + 3.2
	var x: float = c.ave_xs[0] - 6.0
	while x < c.ave_xs[c.ave_xs.size() - 1] + 6.0:
		if absf(x) > 16.0:
			spots.append(Vector3(x, 0.24, z))
		x += 13.0
	# along the avenues, between the crossings
	for i in c.ave_xs.size():
		for j in range(c.st_zs.size() - 1):
			var side := 1.0 if (i + j) % 2 == 0 else -1.0
			var zz: float = (c.st_zs[j] + c.st_zs[j + 1]) * 0.5
			spots.append(Vector3(c.ave_xs[i] + side * 9.6, 0.1, zz))
	var idx := 0
	for p in spots:
		idx += 1
		var tilt := (float((idx * 37) % 11) - 5.0) * 0.012
		var trunk_basis := Basis(Vector3.FORWARD, tilt)
		trunks.append(Transform3D(trunk_basis, p + Vector3(tilt * -3.0, 3.0, 0)))
		var top := p + Vector3(tilt * -6.0, 6.0, 0)
		for k in 7:
			var yaw := float(k) * TAU / 7.0 + float(idx % 5)
			var pitch := 0.28 if k % 2 == 0 else -0.38
			var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
			fronds.append(Transform3D(b, top + b * Vector3(0, 0, -1.3)))
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.14
	trunk_mesh.bottom_radius = 0.22
	trunk_mesh.height = 6.0
	trunk_mesh.radial_segments = 6
	_multi(trunk_mesh, Palette.mat(Color("8a6a4a"), 0.0, 0.9), trunks)
	var frond_mesh := BoxMesh.new()
	frond_mesh.size = Vector3(0.7, 0.05, 2.7)
	var leaf := Palette.mat(Color("2f9a52"), 0.0, 0.8)
	leaf.cull_mode = BaseMaterial3D.CULL_DISABLED
	_multi(frond_mesh, leaf, fronds)

# ---- neon blade signs -----------------------------------------------------

func _neon_blades() -> void:
	var pink_xf: Array[Transform3D] = []
	var cyan_xf: Array[Transform3D] = []
	var n := 0
	for i in range(3, 8):
		for j in range(5, 10):
			if (i + j) % 2 != 0:
				continue
			var p := Vector3(c.ave_xs[i] + 10.4, 9.0, c.st_zs[j] + 10.4)
			var t := _scaled(p, Vector3(0.35, 8.0, 1.8))
			if n % 2 == 0:
				pink_xf.append(t)
			else:
				cyan_xf.append(t)
			n += 1
	var pink := Palette.mat(Color("ff4fa3"), 0.0, 0.4, Color("ff4fa3"), 3.0)
	var cyan := Palette.mat(Color("35d6ff"), 0.0, 0.4, Color("35d6ff"), 3.0)
	c.neon_mats.append(pink)
	c.neon_mats.append(cyan)
	_multi(_unit_box(), pink, pink_xf)
	_multi(_unit_box(), cyan, cyan_xf)

# ---- stunt ramps ----------------------------------------------------------

func _ramps() -> void:
	var z := _shore_z() + 6.0
	var paint := Palette.mat(Color("f2c230"), 0.0, 0.7)
	for spec in [[-55.0, -1.0], [55.0, 1.0], [-110.0, 1.0], [110.0, -1.0]]:
		var x: float = spec[0]
		var dir: float = spec[1]
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = Vector3(x, 0.95, z)
		body.rotation.z = deg_to_rad(14.0) * dir
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(9.0, 0.4, 5.6)
		cs.shape = bs
		body.add_child(cs)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(9.0, 0.4, 5.6)
		mi.mesh = bm
		mi.material_override = paint
		body.add_child(mi)
		add_child(body)

# ---- ferris wheel ---------------------------------------------------------

func _ferris_wheel() -> void:
	var wheel := Node3D.new()
	wheel.set_script(FerrisWheel)
	var base := Vector3(-70.0, 1.0, _shore_z() - 10.0)
	wheel.position = base
	add_child(wheel)
	_box(base + Vector3(0, -0.4, 0), Vector3(18.0, 1.2, 5.0), Palette.surfaced("concrete", Color("cfcac2"), 0.0, 0.7, 0.2), true)
	var steel := Palette.mat(Color("e6e8ee"), 0.2, 0.5)
	for side in [-1.0, 1.0]:
		for zoff in [-1.4, 1.4]:
			var leg := MeshInstance3D.new()
			var lm := BoxMesh.new()
			lm.size = Vector3(0.5, 18.0, 0.5)
			leg.mesh = lm
			leg.material_override = steel
			leg.position = Vector3(side * 3.0, 8.6, zoff)
			leg.rotation.z = side * 0.34
			wheel.add_child(leg)
	var pivot := Node3D.new()
	pivot.position = Vector3(0, 17.0, 0)
	wheel.add_child(pivot)
	wheel.set("pivot", pivot)
	var pink := Palette.mat(Color("ff4fa3"), 0.0, 0.4, Color("ff4fa3"), 3.0)
	var cyan := Palette.mat(Color("35d6ff"), 0.0, 0.4, Color("35d6ff"), 2.5)
	c.neon_mats.append(pink)
	c.neon_mats.append(cyan)
	var rim := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 13.7
	torus.outer_radius = 14.1
	torus.rings = 36
	torus.ring_segments = 6
	rim.mesh = torus
	rim.rotation.x = deg_to_rad(90.0)
	rim.material_override = pink
	pivot.add_child(rim)
	for k in 6:
		var spoke := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.14, 28.0, 0.14)
		spoke.mesh = sm
		spoke.material_override = cyan
		spoke.rotation.z = float(k) * PI / 6.0
		pivot.add_child(spoke)
	var gondolas: Array[Node3D] = []
	var gm := Palette.mat(Color("ffd84a"), 0.0, 0.6)
	for k in 12:
		var a := float(k) * TAU / 12.0
		var g := MeshInstance3D.new()
		var gb := BoxMesh.new()
		gb.size = Vector3(1.8, 1.3, 1.6)
		g.mesh = gb
		g.material_override = gm
		g.position = Vector3(cos(a) * 14.0, sin(a) * 14.0 - 0.9, 0)
		pivot.add_child(g)
		gondolas.append(g)
	wheel.set("gondolas", gondolas)
