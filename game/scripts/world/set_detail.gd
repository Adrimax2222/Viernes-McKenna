class_name SetDetail
## Detalle fotográfico en los escenarios (estilo PS2): sobre las texturas pintadas
## de cada .glb se multiplica, en coordenadas del mundo (triplanar), el relieve de
## una foto CC0 (yeso en paredes, asfalto u hormigón en el suelo) con su normal
## map. Así las paredes y el suelo dejan de ser planos con las luces de la escena.
## Texturas: assets/textures/detail (Poly Haven, CC0), ver tools/preparar_detalle.gd

const DIR := "res://assets/textures/detail/"

static var _tex := {}


static func _t(n: String) -> Texture2D:
	if not _tex.has(n):
		_tex[n] = load(DIR + n + ".png") if ResourceLoader.exists(DIR + n + ".png") else null
	return _tex[n]


## kind_floor: "asphalt_02" para la calle, "concrete_floor_worn_001" en interiores.
## wet: el suelo brilla un poco (charcos tras la lluvia que no ha llegado a caer)
static func apply(root: Node, kind_floor: String, wet := 0.0, wall := "painted_plaster_wall") -> void:
	var done := {}
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var aabb := m.global_transform * m.get_aabb()
		var is_floor := aabb.size.y < 0.25 and aabb.position.y < 0.35 and aabb.size.x * aabb.size.z > 1.5
		for s in m.mesh.get_surface_count():
			var mat := m.get_active_material(s) as StandardMaterial3D
			if mat == null or mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
					or mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED or mat.emission_enabled:
				continue
			var key := "%d_%s" % [mat.get_instance_id(), is_floor]
			if not done.has(key):
				var n := mat.duplicate() as StandardMaterial3D
				var det := kind_floor if is_floor else wall
				n.detail_enabled = true
				n.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
				n.detail_albedo = _t(det + "_det")
				n.detail_normal = _t(det + "_nor")
				n.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
				n.uv2_triplanar = true
				n.uv2_world_triplanar = true
				n.uv2_scale = Vector3.ONE * (0.45 if is_floor else 0.6)
				n.uv2_triplanar_sharpness = 4.0
				if is_floor and wet > 0.0:
					n.roughness = lerpf(n.roughness, 0.25, wet)
				done[key] = n
			m.set_surface_override_material(s, done[key])


## Quita el detalle (vuelve a los materiales del .glb)
static func clear(root: Node) -> void:
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh:
			for s in m.mesh.get_surface_count():
				m.set_surface_override_material(s, null)
