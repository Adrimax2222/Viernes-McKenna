class_name StreetFX
extends Node3D
## Mejoras "de motor" para la calle importada de la web:
## - Copas de árbol en 3D (masa de hojas con viento) en vez de planos cruzados.
## - Farolas con luz focal real, sombras y haz en la niebla volumétrica.
## - Árboles, farolas y postes se disuelven cuando tapan a Adri.
## Todo se adapta a la calidad gráfica (GameState.high_quality).

const LEAF_SHADER := preload("res://shaders/foliage.gdshader")

var occluders := []   # [{x, z, r, meshes: [StandardMaterial3D], canopy: int, o}]
var lamps: Array[SpotLight3D] = []
var fake_cones: Array[MeshInstance3D] = []
var leaves: MultiMeshInstance3D
var leaf_mat: ShaderMaterial
var env: Environment


func setup(street: Node3D, p_env: Environment, tree_list: Array) -> void:
	env = p_env
	var metas := []
	for n in street.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		metas.append({"mi": mi, "box": mi.global_transform * mi.get_aabb()})
	_hide_glb_moon(metas)
	_build_trees(metas, tree_list)
	_build_lamps(metas)
	_collect_poles(metas)
	GameState.quality_changed.connect(apply_quality)
	apply_quality()


func _hide_glb_moon(metas: Array) -> void:
	# La web tenía su propia luna como cartel; aquí la luna es un shader aparte.
	for m in metas:
		if m.box.get_center().y > 40.0:
			m.mi.visible = false


# ---------------------------------------------------------------------------
# Árboles
# ---------------------------------------------------------------------------
func _build_trees(metas: Array, tree_list: Array) -> void:
	var blobs := []   # [Transform3D, tree index]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for tr in tree_list:
		var x := float(tr[0])
		var z := float(tr[1])
		var entry := {"x": x, "z": z, "r": 0.9, "meshes": [], "canopy": occluders.size(), "o": 1.0}
		var top := 3.6
		for m in metas:
			var c: Vector3 = m.box.get_center()
			if Vector2(c.x - x, c.z - z).length() > 2.2:
				continue
			var sz: Vector3 = m.box.size
			if c.y > 2.6 and maxf(sz.x, sz.z) > 0.85:
				# plano de hojas de la versión web: fuera
				m.mi.visible = false
				top = maxf(top, m.box.end.y)
			elif Vector2(c.x - x, c.z - z).length() < 0.6 and c.y > 0.5 and sz.x < 1.0 and sz.z < 1.0:
				entry.meshes.append_array(_own_materials(m.mi))
		# Copa: grupos de bultos alrededor del centro de la copa
		var center := Vector3(x + (0.35 if x < 0 else -0.35), top - 1.25, z)
		var count := 11
		for i in count:
			var a := TAU * i / float(count) + rng.randf_range(-0.3, 0.3)
			var rad := rng.randf_range(0.5, 1.25)
			var p := center + Vector3(cos(a) * rad, rng.randf_range(-0.45, 0.6), sin(a) * rad)
			var s := rng.randf_range(0.75, 1.15)
			var b := Basis.from_euler(Vector3(rng.randf() * 3.0, rng.randf() * 6.0, 0.0)).scaled(Vector3(s, s * 0.8, s))
			blobs.append([Transform3D(b, p), occluders.size()])
		blobs.append([Transform3D(Basis().scaled(Vector3(1.25, 1.0, 1.25)), center + Vector3(0, 0.45, 0)), occluders.size()])
		occluders.append(entry)
	if blobs.is_empty():
		return
	var sphere := SphereMesh.new()
	sphere.radius = 0.85; sphere.height = 1.7
	sphere.radial_segments = 20; sphere.rings = 12
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = sphere
	mm.instance_count = blobs.size()
	for i in blobs.size():
		mm.set_instance_transform(i, blobs[i][0])
		mm.set_instance_custom_data(i, Color(float(blobs[i][1]), rng.randf(), 0.0, 1.0))
	leaf_mat = ShaderMaterial.new()
	leaf_mat.shader = LEAF_SHADER
	leaves = MultiMeshInstance3D.new()
	leaves.multimesh = mm
	leaves.material_override = leaf_mat
	add_child(leaves)
	_leaf_blobs = blobs


var _leaf_blobs := []


func _own_materials(mi: MeshInstance3D) -> Array:
	var out := []
	for s in mi.mesh.get_surface_count():
		var m := mi.get_active_material(s)
		if m is StandardMaterial3D:
			var m2: StandardMaterial3D = m.duplicate()
			mi.set_surface_override_material(s, m2)
			out.append(m2)
	return out


# ---------------------------------------------------------------------------
# Farolas
# ---------------------------------------------------------------------------
func _build_lamps(metas: Array) -> void:
	for m in metas:
		var mi: MeshInstance3D = m.mi
		var sz: Vector3 = m.box.size
		var mat := mi.get_active_material(0)
		if mat == null or not String(mat.resource_name).begins_with("fx_add"):
			continue
		var c: Vector3 = m.box.get_center()
		if absf(sz.x - 4.4) < 0.3 and absf(sz.y - 4.6) < 0.3:
			# cono falso de luz -> foco real
			fake_cones.append(mi)
			var sp := SpotLight3D.new()
			sp.light_color = Color("#ffb066")
			sp.light_energy = 6.0
			sp.spot_range = 9.0
			sp.spot_angle = 48.0
			sp.spot_angle_attenuation = 0.6
			sp.spot_attenuation = 0.9
			sp.light_volumetric_fog_energy = 1.6
			sp.light_size = 0.15
			sp.shadow_blur = 1.5
			add_child(sp)
			sp.position = Vector3(c.x, 4.7, c.z)
			sp.rotation = Vector3(-PI / 2, 0, 0)
			lamps.append(sp)
		elif sz.y < 0.05 and absf(sz.x - 6.0) < 0.3:
			fake_cones.append(mi)   # charco de luz pintado en el suelo


func _collect_poles(metas: Array) -> void:
	for m in metas:
		var sz: Vector3 = m.box.size
		var c: Vector3 = m.box.get_center()
		if sz.y > 3.0 and sz.x < 0.45 and sz.z < 0.45 and c.y < 8.0 and m.mi.visible:
			var taken := false
			for o in occluders:
				if Vector2(c.x - o.x, c.z - o.z).length() < 0.6:
					taken = true
					break
			if not taken:
				occluders.append({"x": c.x, "z": c.z, "r": 0.5, "meshes": _own_materials(m.mi), "canopy": -1, "o": 1.0})


# ---------------------------------------------------------------------------
# Calidad
# ---------------------------------------------------------------------------
func apply_quality() -> void:
	var hq := GameState.high_quality
	for c in fake_cones:
		c.visible = not hq
	for i in lamps.size():
		lamps[i].visible = hq
		lamps[i].shadow_enabled = hq
	if env:
		env.volumetric_fog_enabled = hq
		env.volumetric_fog_density = 0.016
		env.volumetric_fog_albedo = Color("#8890b8")
		env.volumetric_fog_emission = Color("#06070f")
		env.volumetric_fog_emission_energy = 1.0
		env.volumetric_fog_anisotropy = 0.55
		env.volumetric_fog_length = 48.0
		env.volumetric_fog_ambient_inject = 0.15
		env.volumetric_fog_sky_affect = 0.0


# ---------------------------------------------------------------------------
# Disolver lo que tapa a Adri
# ---------------------------------------------------------------------------
func update(dt: float, cam_pos: Vector3, target: Vector3) -> void:
	var cx := cam_pos.x
	var cz := cam_pos.z
	var ax := target.x - cx
	var az := target.z - cz
	var l2 := maxf(ax * ax + az * az, 0.0001)
	var canopy_changed := false
	for o in occluders:
		var u := clampf(((o.x - cx) * ax + (o.z - cz) * az) / l2, 0.0, 1.0)
		var dd := Vector2(cx + ax * u - o.x, cz + az * u - o.z).length()
		var near_cam := Vector2(o.x - cx, o.z - cz).length() < 1.2
		var want := 0.2 if ((dd < o.r and u > 0.02 and u < 0.97) or near_cam) else 1.0
		var prev: float = o.o
		o.o += (want - o.o) * minf(1.0, dt * 6.0)
		if absf(prev - o.o) < 0.001 and (o.o == 1.0 or absf(o.o - want) < 0.001):
			continue
		if absf(o.o - want) < 0.002:
			o.o = want
		for m in o.meshes:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if o.o < 0.99 else BaseMaterial3D.TRANSPARENCY_DISABLED
			m.albedo_color.a = o.o
		if o.canopy >= 0:
			canopy_changed = true
	if canopy_changed and leaves:
		var mm := leaves.multimesh
		for i in _leaf_blobs.size():
			var o: Dictionary = occluders[_leaf_blobs[i][1]]
			var cd := mm.get_instance_custom_data(i)
			cd.a = o.o
			mm.set_instance_custom_data(i, cd)
