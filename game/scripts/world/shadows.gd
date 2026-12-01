class_name Shadows
extends RefCounted
## Materiales y texturas compartidos: sombra redonda, brillo aditivo, etc.

static var _blob: StandardMaterial3D
static var _glow_tex: GradientTexture2D


static func glow_texture() -> GradientTexture2D:
	if _glow_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		_glow_tex = GradientTexture2D.new()
		_glow_tex.gradient = g
		_glow_tex.fill = GradientTexture2D.FILL_RADIAL
		_glow_tex.fill_from = Vector2(0.5, 0.5)
		_glow_tex.fill_to = Vector2(1.0, 0.5)
		_glow_tex.width = 128
		_glow_tex.height = 128
	return _glow_tex


static func blob_material() -> StandardMaterial3D:
	if _blob == null:
		_blob = StandardMaterial3D.new()
		_blob.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_blob.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_blob.albedo_color = Color(0, 0, 0, 0.55)
		_blob.albedo_texture = glow_texture()
		_blob.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return _blob


static func additive(color: Color, tex: Texture2D = null, billboard := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = color
	m.albedo_texture = tex if tex else glow_texture()
	if billboard:
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	return m


## Ajusta un escenario importado de la web: materiales "fx_add" a aditivos,
## carteles "billboard" que miran a cámara y sin sombras proyectadas raras.
static func fix_imported(root: Node) -> void:
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var bb := mi.name.begins_with("billboard")
		for s in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(s)
			if mat is StandardMaterial3D:
				var rn: String = mat.resource_name
				if rn.begins_with("fx_add") or bb:
					var m2: StandardMaterial3D = mat.duplicate()
					m2.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
					m2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					m2.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
					m2.cull_mode = BaseMaterial3D.CULL_DISABLED
					if bb:
						m2.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
						m2.billboard_keep_scale = true
					mi.set_surface_override_material(s, m2)
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Luces exportadas (JSON) -> OmniLight3D / DirectionalLight3D
static func add_lights(parent: Node3D, lights: Array, scale := 1.0) -> Array:
	var out := []
	for L in lights:
		var c := Color(L.color)
		match L.type:
			"omni":
				var o := OmniLight3D.new()
				o.light_color = c
				o.light_energy = float(L.intensity) * 1.6 * scale
				o.omni_range = float(L.range) if float(L.range) > 0.0 else 12.0
				o.omni_attenuation = 1.4
				o.light_volumetric_fog_energy = 0.35   # halo suave en la niebla volumétrica
				o.position = Vector3(L.pos[0], L.pos[1], L.pos[2])
				parent.add_child(o); out.append(o)
			"dir":
				var d := DirectionalLight3D.new()
				d.light_color = c
				d.light_energy = float(L.intensity) * scale
				parent.add_child(d)
				d.look_at_from_position(Vector3(L.pos[0], L.pos[1], L.pos[2]), Vector3.ZERO)
				out.append(d)
	return out
