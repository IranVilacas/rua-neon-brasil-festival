extends Node3D
## Rua Neon Brasil — Festival v1.2.0: corrida street noturna brasileira (original).
## Cidade procedural densa, asfalto molhado com reflexos simulados, neon com
## bloom, chuva/spray, texturas procedurais, tuning, nitro, drift, IA, HUD arcade.

const TRACK_POINTS: Array[Vector3] = [
	Vector3(0, 0, 0), Vector3(0, 0, -180), Vector3(60, 0, -320),
	Vector3(180, 0, -380), Vector3(320, 0, -340), Vector3(400, 0, -200),
	Vector3(380, 0, -40), Vector3(280, 0, 80), Vector3(140, 0, 120),
	Vector3(40, 0, 80),
]
const ROAD_HALF := 11.0
const NEON_COLORS := [
	Color(1.0, 0.15, 0.55), Color(0.1, 0.85, 1.0), Color(0.55, 0.2, 1.0),
	Color(0.15, 1.0, 0.45), Color(1.0, 0.75, 0.1), Color(1.0, 0.3, 0.15),
]
const SIGNS := ["AÇAÍ", "SAMBA", "TURBO", "OFICINA", "HOTEL", "FUTEBOL",
	"BAR DO ZÉ", "PIZZA", "NEON", "GARAGEM", "PRAIA", "LAVA JATO"]
const CAR_DEFS := [
	{"name": "Hatch Popular 1.0", "color": Color(0.85,0.1,0.15), "top": 52.0, "accel": 15.0, "grip": 0.82, "price": 0},
	{"name": "Sedan Flex", "color": Color(0.1,0.35,0.9), "top": 57.0, "accel": 17.0, "grip": 0.86, "price": 8000},
	{"name": "Picape Cabine Dupla", "color": Color(0.15,0.15,0.17), "top": 55.0, "accel": 16.0, "grip": 0.78, "price": 12000},
	{"name": "Esportivo Nacional Turbo", "color": Color(1.0,0.55,0.05), "top": 68.0, "accel": 22.0, "grip": 0.92, "price": 30000},
	{"name": "Buggy de Praia", "color": Color(0.95,0.8,0.1), "top": 48.0, "accel": 16.0, "grip": 0.7, "price": 6000},
	{"name": "Cupê Retrô V8", "color": Color(0.45,0.05,0.6), "top": 64.0, "accel": 20.0, "grip": 0.8, "price": 22000},
	{"name": "SUV Aventura 4x4", "color": Color(0.2,0.35,0.25), "top": 56.0, "accel": 16.0, "grip": 0.84, "price": 15000},
	{"name": "Conversível da Orla", "color": Color(0.9,0.9,0.92), "top": 62.0, "accel": 19.0, "grip": 0.88, "price": 26000},
	{"name": "Protótipo Elétrico BR", "color": Color(0.1,0.9,0.85), "top": 72.0, "accel": 26.0, "grip": 0.94, "price": 45000},
	{"name": "Supercarro Aurora GT", "color": Color(1.0,0.15,0.45), "top": 80.0, "accel": 28.0, "grip": 0.96, "price": 70000},
	{"name": "Fusca Tunado Lenda", "color": Color(0.15,0.65,0.9), "top": 58.0, "accel": 18.0, "grip": 0.76, "price": 10000},
	{"name": "Caminhonete Agro Diesel", "color": Color(0.35,0.22,0.1), "top": 54.0, "accel": 17.0, "grip": 0.79, "price": 14000},
]
const QualityManager := preload("res://scripts/quality_manager.gd")
const InputManager := preload("res://scripts/input_manager.gd")
const STORY := [
	{"title": "Cap. 1 — Chegada ao Festival", "laps": 2, "reward": 5000},
	{"title": "Cap. 2 — Rei da Orla", "laps": 3, "reward": 9000},
	{"title": "Cap. 3 — Noite do Drift", "laps": 2, "reward": 12000},
	{"title": "Cap. 4 — Estrada Sem Fim", "laps": 3, "reward": 18000},
	{"title": "Cap. 5 — Final Mundial", "laps": 4, "reward": 40000},
]

var curve: Curve3D
var track_length := 0.0
var player: Dictionary = {}
var rivals: Array[Dictionary] = []
var camera: Camera3D
var cam_mode := 0
var race_started := false
var countdown := 3.99
var lap := 1
var total_laps := 3
var player_progress := 0.0
var last_offset := 0.0
var race_time := 0.0
var finished := false
var tuning := {"car": 3, "paint": 0, "neon": 1, "engine": 2, "wheels": 1}
var garage_ui: Control
var hud: Control
var hud_speed: Label
var hud_lap: Label
var hud_pos: Label
var hud_nitro: ProgressBar
var hud_msg: Label
var minimap: Control
var engine_audio: AudioStreamPlayer
var rain: GPUParticles3D
var rng := RandomNumberGenerator.new()
var mode := "corrida"
var money := 20000
var xp := 0
var story_chapter := 0
var drift_score := 0.0
var top_speed_run := 0.0
var event_timer := 0.0
var day_t := 0.02
var sun: DirectionalLight3D
var world_env: Environment
var traffic: Array[Dictionary] = []
var is_mobile := false
var splash_ui: CanvasLayer
# --- ajustes gráficos/controles ---
var quality_idx := 1
var quality: Dictionary = {}
var tilt_on := false
var quality_btn: Button
var tilt_btn: Button
var sky_mat: ProceduralSkyMaterial

func _ready() -> void:
	# v1.0.1: Compatibility (OpenGL) em tudo — Forward+/Vulkan dava tela preta no Android.
	is_mobile = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
	quality_idx = QualityManager.default_index(is_mobile)
	tilt_on = is_mobile
	_load_save()
	rng.seed = 20261220
	curve = Curve3D.new()
	for p in TRACK_POINTS:
		curve.add_point(p)
	curve.add_point(TRACK_POINTS[0])
	curve.bake_interval = 2.0
	track_length = curve.get_baked_length()
	_build_environment()
	_build_city()
	_build_rain()
	_spawn_cars()
	_build_audio()
	_build_ui()
	_apply_quality()
	_show_garage(true)
	_build_splash()

# ---------------------------------------------------------------- ambiente
func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	# Céu procedural (pôr do sol -> noite) — nunca preto, mesmo se algo falhar.
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.03, 0.05, 0.16)
	sky_mat.sky_horizon_color = Color(0.32, 0.18, 0.34)
	sky_mat.sky_curve = 0.09
	sky_mat.sky_energy_multiplier = 1.15
	sky_mat.ground_bottom_color = Color(0.02, 0.02, 0.05)
	sky_mat.ground_horizon_color = Color(0.2, 0.13, 0.22)
	sky_mat.sun_angle_max = 22.0
	sky_mat.sun_curve = 0.06
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.background_color = Color(0.04, 0.06, 0.13)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.34, 0.4, 0.58)
	env.ambient_light_energy = 0.95 if is_mobile else 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.ambient_light_sky_contribution = 0.35
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_strength = 0.9
	env.glow_bloom = 0.04
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_enabled = true
	env.fog_light_color = Color(0.07, 0.1, 0.2)
	env.fog_density = 0.002
	# SSR/SSAO/neblina volumétrica só existem no Forward+; no Compatibility/mobile
	# ficam desligados (eram parte da causa da tela preta/peso no celular).
	var heavy_ok: bool = not is_mobile and str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")) == "forward_plus"
	env.volumetric_fog_enabled = heavy_ok
	env.volumetric_fog_density = 0.012
	env.volumetric_fog_albedo = Color(0.35, 0.45, 0.7)
	env.ssr_enabled = heavy_ok
	env.ssr_max_steps = 64
	env.ssao_enabled = heavy_ok
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.05
	env.adjustment_contrast = 1.06
	we.environment = env
	world_env = env
	add_child(we)
	var moon := DirectionalLight3D.new()
	moon.light_color = Color(0.45, 0.55, 0.9)
	moon.light_energy = 0.55
	moon.rotation_degrees = Vector3(-52, -35, 0)
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 260.0
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	moon.shadow_blur = 1.4
	sun = moon
	add_child(moon)
	# Sonda de reflexo só fora do mobile/Compatibility (UPDATE_ALWAYS era pesado demais).
	if not is_mobile and str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")) == "forward_plus":
		var probe := ReflectionProbe.new()
		probe.size = Vector3(500, 60, 500)
		probe.origin_offset = Vector3(190, 6, -140)
		probe.intensity = 1.0
		probe.update_mode = ReflectionProbe.UPDATE_ONCE
		add_child(probe)
	camera = Camera3D.new()
	camera.fov = 68.0
	camera.far = 900.0
	add_child(camera)

func _mat(color: Color, rough := 0.85, metal := 0.0, emission := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = rough
	m.metallic = metal
	if emission > 0.0:
		m.emission_enabled = false
		m.emission = color
		m.emission_energy_multiplier = emission
	return m

var _tex_cache := {}
## Textura procedural (ruído determinístico) — asfalto/concreto sem assets externos.
func _noise_texture(key: String, base: Color, speck: Color, size := 256, density := 0.5) -> ImageTexture:
	if _tex_cache.has(key):
		return _tex_cache[key]
	var img := Image.create(size, size, false, Image.FORMAT_RGB8)
	var r := RandomNumberGenerator.new()
	r.seed = hash(key)
	for y in size:
		for x in size:
			var n := r.randf()
			var c := base.lerp(speck, n * density)
			if r.randf() < 0.012:
				c = speck.lightened(0.35)  # pedrinhas/brilho do agregado
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_tex_cache[key] = tex
	return tex

## Fachada de prédio com janelas acesas (albedo + emissão na mesma textura).
func _facade_material(tint: Color, seed_key: String) -> StandardMaterial3D:
	var key := "facade_" + seed_key
	if _tex_cache.has(key):
		return _tex_cache[key]
	var w := 128
	var h := 256
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	var r := RandomNumberGenerator.new()
	r.seed = hash(key)
	img.fill(tint)
	var eimg := Image.create(w, h, false, Image.FORMAT_RGB8)
	eimg.fill(Color.BLACK)
	for gy in range(6, h - 10, 18):
		for gx in range(6, w - 8, 16):
			var lit := r.randf()
			var c := Color(0.05, 0.07, 0.11)
			if lit < 0.2:
				c = Color(1.0, 0.72, 0.38) * r.randf_range(0.55, 1.0)
			elif lit < 0.3:
				c = Color(0.55, 0.8, 1.0) * r.randf_range(0.5, 0.95)
			for yy in 7:
				for xx in 6:
					img.set_pixel(gx + xx, gy + yy, c)
					if lit < 0.3:
						eimg.set_pixel(gx + xx, gy + yy, c)
	img.generate_mipmaps()
	eimg.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.5, 1.55, 1.8)
	m.albedo_texture = tex
	m.roughness = 0.72
	m.metallic = 0.0
	m.uv1_scale = Vector3(2, 5, 1)
	m.emission_enabled = false
	m.emission = Color.WHITE
	m.emission_texture = ImageTexture.create_from_image(eimg)
	m.emission_energy_multiplier = 0.55
	m.texture_repeat = 1
	_tex_cache[key] = m
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot_y := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat
	mi.mesh = mesh
	mi.position = pos
	mi.rotation.y = rot_y
	parent.add_child(mi)
	return mi

# ---------------------------------------------------------------- cidade
func _build_city() -> void:
	var city := Node3D.new()
	add_child(city)
	# Chão geral escuro e molhado.
	var ground_mat := _mat(Color(0.7, 0.72, 0.85), 0.38, 0.18)
	ground_mat.albedo_texture = _noise_texture("ground", Color(0.11, 0.12, 0.17), Color(0.2, 0.21, 0.27))
	ground_mat.uv1_scale = Vector3(90, 90, 1)
	ground_mat.texture_repeat = 1
	_box(city, Vector3(1100, 0.2, 1100), Vector3(190, -0.35, -140), ground_mat)
	_build_road(city)
	_build_buildings(city)
	_build_street_props(city)
	_build_beach(city)
	_build_festival(city)
	_build_highway(city)

func _road_transform(offset: float) -> Transform3D:
	return curve.sample_baked_with_rotation(offset, true)

func _build_road(city: Node3D) -> void:
	# Asfalto molhado: roughness baixa + metálico = reflexo de neon (SSR + sonda).
	# Asfalto molhado: textura procedural + roughness baixa/metálico = brilho neon.
	var asphalt := _mat(Color(0.85, 0.88, 1.0), 0.28, 0.32)
	asphalt.albedo_texture = _noise_texture("asphalt", Color(0.13, 0.14, 0.19), Color(0.3, 0.32, 0.4), 256, 0.75)
	asphalt.uv1_scale = Vector3(3, 1.2, 1)
	asphalt.texture_repeat = 1
	var curb_l := _mat(NEON_COLORS[0], 0.4, 0.0, 1.1)
	var curb_r := _mat(NEON_COLORS[1], 0.4, 0.0, 1.1)
	var line_mat := _mat(Color(0.9, 0.9, 0.85), 0.35, 0.0, 0.35)
	var step := 6.0
	var count := int(track_length / step)
	for i in count:
		var off := i * step
		var t := _road_transform(off)
		var seg := _box(city, Vector3(ROAD_HALF * 2.0, 0.12, step + 0.6),
			t.origin + Vector3(0, 0.02, 0), asphalt)
		seg.transform.basis = t.basis
		seg.position = t.origin + Vector3(0, 0.02, 0)
		for side in [-1.0, 1.0]:
			var curb := _box(city, Vector3(0.45, 0.22, step + 0.6), Vector3.ZERO,
				curb_l if side < 0.0 else curb_r)
			curb.transform = t.translated_local(Vector3(side * (ROAD_HALF + 0.4), 0.1, 0))
		if i % 2 == 0:
			var dash := _box(city, Vector3(0.28, 0.05, 2.6), Vector3.ZERO, line_mat)
			dash.transform = t.translated_local(Vector3(0, 0.1, 0))
		# Poças espelhadas + reflexo neon alongado no asfalto molhado.
		if i % 3 == 0:
			var puddle := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = rng.randf_range(1.8, 3.8)
			cyl.bottom_radius = cyl.top_radius
			cyl.height = 0.03
			cyl.material = _mat(Color(0.16, 0.26, 0.42, 0.42), 0.05, 0.85)
			puddle.mesh = cyl
			puddle.transform = t.translated_local(Vector3(rng.randf_range(-7, 7), 0.09, rng.randf_range(-2, 2)))
			city.add_child(puddle)
		if i % 4 == 1:
			var streak_col: Color = NEON_COLORS[i % NEON_COLORS.size()]
			streak_col.a = 0.16
			var streak := _box(city, Vector3(0.9, 0.03, 9.0), Vector3.ZERO,
				_mat(streak_col, 0.15, 0.0, 0.8))
			streak.transform = t.translated_local(Vector3(rng.randf_range(-8, 8), 0.09, 0))
	# Linha de largada xadrez.
	var start := _road_transform(0.0)
	for x in 8:
		for z in 2:
			var sq := _box(city, Vector3(2.6, 0.06, 2.6), Vector3.ZERO,
				_mat(Color.WHITE if (x + z) % 2 == 0 else Color(0.02, 0.02, 0.02), 0.3, 0.3))
			sq.transform = start.translated_local(Vector3(-ROAD_HALF + 1.6 + x * 2.7, 0.1, -2.6 + z * 2.7))

func _build_buildings(city: Node3D) -> void:
	var wall_mats: Array[Material] = []
	var tints := [Color(0.16, 0.17, 0.25), Color(0.21, 0.17, 0.27), Color(0.13, 0.16, 0.24),
		Color(0.23, 0.18, 0.21), Color(0.15, 0.2, 0.27), Color(0.19, 0.19, 0.2)]
	for ti in tints.size():
		wall_mats.append(_facade_material(tints[ti], str(ti)))
	var placed := 0
	var tries := 0
	while placed < 240 and tries < 1600:
		tries += 1
		var pos := Vector3(rng.randf_range(-260, 640), 0, rng.randf_range(-560, 280))
		var off := curve.get_closest_offset(pos)
		if curve.sample_baked(off).distance_to(pos) < ROAD_HALF + 26.0:
			continue
		var w := rng.randf_range(16, 34)
		var d := rng.randf_range(16, 34)
		var h := rng.randf_range(18, 115)
		var rot := rng.randf_range(0, TAU)
		_box(city, Vector3(w, h, d), pos + Vector3(0, h / 2.0, 0),
			wall_mats[rng.randi() % wall_mats.size()], rot)
		# Detalhes de telhado: caixa d'água, antena e ar-condicionado.
		if rng.randf() < 0.5:
			var tank := MeshInstance3D.new()
			var tc := CylinderMesh.new()
			tc.top_radius = 2.2
			tc.bottom_radius = 2.2
			tc.height = 3.2
			tc.material = _mat(Color(0.25, 0.27, 0.32), 0.6, 0.3)
			tank.mesh = tc
			tank.transform = Transform3D(Basis(Vector3.UP, rot), pos) * Transform3D(Basis.IDENTITY, Vector3(w * 0.22, h + 1.6, 0))
			city.add_child(tank)
		if rng.randf() < 0.4:
			var ant := _box(city, Vector3(0.18, 9, 0.18), Vector3.ZERO, _mat(Color(0.1, 0.1, 0.13), 0.4, 0.8))
			ant.transform = Transform3D(Basis(Vector3.UP, rot), pos) * Transform3D(Basis.IDENTITY, Vector3(-w * 0.25, h + 4.5, 0))
			var beacon := _box(city, Vector3(0.5, 0.5, 0.5), Vector3.ZERO, _mat(Color(1, 0.1, 0.15), 0.3, 0, 3.0))
			beacon.transform = Transform3D(Basis(Vector3.UP, rot), pos) * Transform3D(Basis.IDENTITY, Vector3(-w * 0.25, h + 9.2, 0))
		# Borda de telhado neon em alguns prédios.
		if rng.randf() < 0.35:
			var edge := _box(city, Vector3(w + 0.4, 0.35, d + 0.4), Vector3.ZERO,
				_mat(NEON_COLORS[rng.randi() % NEON_COLORS.size()], 0.4, 0.0, 2.4))
			edge.transform = Transform3D(Basis(Vector3.UP, rot), pos + Vector3(0, h + 0.2, 0))
		placed += 1

func _build_street_props(city: Node3D) -> void:
	var pole_mat := _mat(Color(0.08, 0.08, 0.1), 0.4, 0.7)
	var lamp_mat := _mat(Color(1.0, 0.8, 0.5), 0.3, 0.0, 3.2)
	var step := 42.0
	var i := 0
	while i * step < track_length:
		var t := _road_transform(i * step)
		var side := 1.0 if i % 2 == 0 else -1.0
		var base := t.translated_local(Vector3(side * (ROAD_HALF + 2.2), 0, 0))
		var pole := _box(city, Vector3(0.28, 8.5, 0.28), Vector3.ZERO, pole_mat)
		pole.transform = base.translated_local(Vector3(0, 4.25, 0))
		var lamp := _box(city, Vector3(0.7, 0.35, 1.6), Vector3.ZERO, lamp_mat)
		lamp.transform = base.translated_local(Vector3(-side * 1.1, 8.5, 0))
		if i % (6 if is_mobile else 3) == 0:
			var omni := OmniLight3D.new()
			omni.light_color = Color(1.0, 0.78, 0.5)
			omni.light_energy = 1.4
			omni.omni_range = 34.0
			omni.omni_attenuation = 1.3
			omni.transform = base.translated_local(Vector3(-side * 1.1, 8.2, 0))
			city.add_child(omni)
		# Letreiro neon brasileiro.
		if i % 2 == 1:
			var color: Color = NEON_COLORS[i % NEON_COLORS.size()]
			var board := _box(city, Vector3(11, 3.2, 0.4), Vector3.ZERO,
				_mat(Color(0.02, 0.02, 0.04), 0.3, 0.4, 0.25))
			board.transform = t.translated_local(Vector3(-side * (ROAD_HALF + 9.0), 6.5, 0))
			var label := Label3D.new()
			label.text = SIGNS[i % SIGNS.size()]
			label.font_size = 160
			label.modulate = color
			label.outline_size = 18
			label.outline_modulate = color
			label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
			label.transform = board.transform.translated_local(Vector3(0, 0, 0.35))
			city.add_child(label)
			if is_mobile:
				i += 1
				continue
			var glow := OmniLight3D.new()
			glow.light_color = color
			glow.light_energy = 1.1
			glow.omni_range = 26.0
			glow.transform = board.transform.translated_local(Vector3(0, 0, 3.0))
			city.add_child(glow)
		i += 1
	# Guard-rails metálicos, cones e barreiras listradas (detalhe urbano).
	var rail_mat := _mat(Color(0.55, 0.6, 0.68), 0.3, 0.9)
	var cone_mat := _mat(Color(1.0, 0.45, 0.08), 0.55, 0.0, 0.35)
	for k in 120:
		var t2 := _road_transform(track_length * k / 120.0)
		for side2 in [-1.0, 1.0]:
			var rail := _box(city, Vector3(0.14, 0.5, track_length / 120.0 + 0.3), Vector3.ZERO, rail_mat)
			rail.transform = t2.translated_local(Vector3(side2 * (ROAD_HALF + 1.5), 0.75, 0))
	if not is_mobile:
		for k in 60:
			var t3 := _road_transform(rng.randf() * track_length)
			var cone := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.06
			cm.bottom_radius = 0.34
			cm.height = 0.85
			cm.material = cone_mat
			cone.mesh = cm
			cone.transform = t3.translated_local(Vector3((1.0 if k % 2 == 0 else -1.0) * (ROAD_HALF - 0.7), 0.45, 0))
			city.add_child(cone)
	# Palmeiras ao longo da pista.
	var trunk := _mat(Color(0.16, 0.1, 0.06), 0.9)
	var leaf := _mat(Color(0.03, 0.22, 0.1), 0.8)
	for k in 70:
		var t := _road_transform(rng.randf() * track_length)
		var side := 1.0 if k % 2 == 0 else -1.0
		var base := t.translated_local(Vector3(side * rng.randf_range(15, 24), 0, rng.randf_range(-8, 8)))
		var trunk_mi := _box(city, Vector3(0.45, 7.5, 0.45), Vector3.ZERO, trunk)
		trunk_mi.transform = base.translated_local(Vector3(0, 3.75, 0))
		for leaf_i in 6:
			var frond := _box(city, Vector3(4.6, 0.12, 0.9), Vector3.ZERO, leaf)
			var ang := leaf_i * TAU / 6.0
			frond.transform = base.translated_local(Vector3(cos(ang) * 1.9, 7.7, sin(ang) * 1.9))
			frond.rotation.y = -ang
			frond.rotation.z = 0.35

func _build_beach(city: Node3D) -> void:
	# Mar com reflexo de lua/neon e morro com estátua estilizada ao fundo.
	var sea := _box(city, Vector3(700, 0.15, 260), Vector3(190, -0.15, 330),
		_mat(Color(0.04, 0.14, 0.28), 0.25, 0.3))
	sea.material_override = sea.mesh.material
	_box(city, Vector3(700, 0.1, 26), Vector3(190, -0.05, 196),
		_mat(Color(0.35, 0.3, 0.22), 0.6, 0.1))
	var hill := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 8.0
	cone.bottom_radius = 120.0
	cone.height = 150.0
	cone.material = _mat(Color(0.05, 0.13, 0.1), 0.9)
	hill.mesh = cone
	hill.position = Vector3(-230, 74, 300)
	city.add_child(hill)
	var statue := _box(city, Vector3(3, 22, 3), Vector3(-230, 160, 300),
		_mat(Color(0.75, 0.85, 0.8), 0.4, 0.0, 0.7))
	_box(city, Vector3(26, 2.4, 2.4), Vector3(-230, 166, 300),
		_mat(Color(0.75, 0.85, 0.8), 0.4, 0.0, 0.7))
	statue.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _build_rain() -> void:
	rain = GPUParticles3D.new()
	rain.amount = 700 if is_mobile else 2600
	rain.lifetime = 0.75
	rain.local_coords = false
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(55, 2, 55)
	pm.direction = Vector3(0.12, -1, 0)
	pm.initial_velocity_min = 34.0
	pm.initial_velocity_max = 42.0
	pm.gravity = Vector3.ZERO
	pm.scale_min = 0.6
	pm.scale_max = 1.1
	rain.process_material = pm
	var drop := BoxMesh.new()
	drop.size = Vector3(0.015, 0.55, 0.015)
	drop.material = _mat(Color(0.65, 0.8, 1.0, 0.4), 0.2, 0.0, 0.8)
	rain.draw_pass_1 = drop
	add_child(rain)

# ---------------------------------------------------------------- carros
func _make_car(def: Dictionary, paint: Color, neon: Color, wheel_scale: float, real_lights := true) -> Node3D:
	var car := Node3D.new()
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = paint
	body_mat.metallic = 0.85
	body_mat.roughness = 0.26
	if str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")) == "forward_plus":
		body_mat.clearcoat_enabled = true
		body_mat.clearcoat = 1.0
		body_mat.clearcoat_roughness = 0.08
	var dark := _mat(Color(0.07, 0.07, 0.1), 0.45, 0.3)
	var glass := _mat(Color(0.06, 0.1, 0.18), 0.08, 0.9)
	var chrome := _mat(Color(0.8, 0.85, 0.9), 0.12, 1.0)
	_box(car, Vector3(1.95, 0.52, 4.55), Vector3(0, 0.52, 0), body_mat)
	_box(car, Vector3(1.8, 0.42, 1.5), Vector3(0, 0.72, -1.45), body_mat)
	_box(car, Vector3(1.68, 0.55, 2.0), Vector3(0, 1.02, 0.25), glass)
	_box(car, Vector3(1.74, 0.14, 2.1), Vector3(0, 1.34, 0.28), body_mat)
	_box(car, Vector3(2.0, 0.34, 0.5), Vector3(0, 0.42, -2.25), dark)
	_box(car, Vector3(2.0, 0.4, 0.45), Vector3(0, 0.46, 2.28), dark)
	_box(car, Vector3(0.5, 0.1, 4.6), Vector3(0, 0.8, 0), _mat(Color(0.95, 0.95, 0.95), 0.25, 0.6))
	# Detalhes realistas: grade, farol projetor, maçanetas, placa, capô.
	_box(car, Vector3(1.5, 0.3, 0.1), Vector3(0, 0.5, -2.52), _mat(Color(0.03, 0.03, 0.05), 0.35, 0.8))
	_box(car, Vector3(0.62, 0.34, 0.06), Vector3(0, 0.52, 2.54), _mat(Color(0.92, 0.93, 0.95), 0.4, 0.2))
	_box(car, Vector3(0.9, 0.09, 0.8), Vector3(0, 0.96, -1.5), dark)  # entrada de ar do capô
	for sx2 in [-0.99, 0.99]:
		_box(car, Vector3(0.05, 0.07, 0.5), Vector3(sx2, 0.82, -0.15), chrome)  # maçaneta
		_box(car, Vector3(0.05, 0.07, 0.5), Vector3(sx2, 0.82, 1.05), chrome)
		_box(car, Vector3(0.04, 0.5, 0.06), Vector3(sx2, 0.62, 0.45), dark)  # vinco da porta
	# Aerofólio, saias, retrovisores, escapamentos.
	_box(car, Vector3(1.9, 0.09, 0.55), Vector3(0, 1.28, 2.25), dark)
	_box(car, Vector3(0.12, 0.5, 0.3), Vector3(-0.8, 1.0, 2.25), dark)
	_box(car, Vector3(0.12, 0.5, 0.3), Vector3(0.8, 1.0, 2.25), dark)
	_box(car, Vector3(2.02, 0.22, 2.4), Vector3(0, 0.3, 0), dark)
	_box(car, Vector3(0.34, 0.2, 0.16), Vector3(-1.08, 1.05, -0.65), body_mat)
	_box(car, Vector3(0.34, 0.2, 0.16), Vector3(1.08, 1.05, -0.65), body_mat)
	for sx in [-0.55, 0.55]:
		var exhaust := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.09
		cyl.bottom_radius = 0.11
		cyl.height = 0.4
		cyl.material = chrome
		exhaust.mesh = cyl
		exhaust.position = Vector3(sx, 0.34, 2.55)
		exhaust.rotation.x = PI / 2.0
		car.add_child(exhaust)
	# Faróis com luz real e lanternas neon.
	var head_mat := _mat(Color(0.85, 0.95, 1.0), 0.2, 0.0, 4.5)
	var tail_mat := _mat(Color(1.0, 0.06, 0.12), 0.2, 0.0, 3.5)
	for sx in [-0.68, 0.68]:
		_box(car, Vector3(0.52, 0.2, 0.12), Vector3(sx, 0.68, -2.32), head_mat)
		_box(car, Vector3(0.56, 0.18, 0.12), Vector3(sx, 0.72, 2.52), tail_mat)
		if not real_lights:
			continue
		var spot := SpotLight3D.new()
		spot.position = Vector3(sx, 0.75, -2.3)
		spot.rotation_degrees = Vector3(-6, 180, 0)
		spot.light_color = Color(0.8, 0.9, 1.0)
		spot.light_energy = 3.2
		spot.spot_range = 55.0
		spot.spot_angle = 26.0
		spot.shadow_enabled = false
		car.add_child(spot)
		var cone_mi := MeshInstance3D.new()
		var cone_mesh := CylinderMesh.new()
		cone_mesh.top_radius = 0.16
		cone_mesh.bottom_radius = 1.5
		cone_mesh.height = 9.0
		cone_mesh.material = _mat(Color(0.75, 0.88, 1.0, 0.035), 0.2, 0.0, 0.35)
		cone_mi.mesh = cone_mesh
		cone_mi.position = Vector3(sx, 0.62, -6.6)
		cone_mi.rotation.x = PI / 2.0 - 0.05
		cone_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		car.add_child(cone_mi)
	# Neon embaixo com luz no asfalto.
	_box(car, Vector3(1.7, 0.06, 3.9), Vector3(0, 0.14, 0), _mat(neon, 0.3, 0.0, 3.2))
	var under := OmniLight3D.new()
	under.position = Vector3(0, 0.35, 0)
	under.light_color = neon
	under.light_energy = 1.6
	under.omni_range = 6.5
	under.visible = real_lights
	car.add_child(under)
	# Rodas com raios.
	var wheels: Array[Node3D] = []
	var tire := _mat(Color(0.015, 0.015, 0.018), 0.85)
	for wp in [Vector3(-0.92, 0.42, -1.5), Vector3(0.92, 0.42, -1.5),
			Vector3(-0.92, 0.42, 1.55), Vector3(0.92, 0.42, 1.55)]:
		var pivot := Node3D.new()
		pivot.position = wp
		car.add_child(pivot)
		var tire_mi := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.27 * wheel_scale
		torus.outer_radius = 0.44 * wheel_scale
		torus.material = tire
		tire_mi.mesh = torus
		tire_mi.rotation.y = PI / 2.0
		pivot.add_child(tire_mi)
		var disc := MeshInstance3D.new()
		var dm := CylinderMesh.new()
		dm.top_radius = 0.24 * wheel_scale
		dm.bottom_radius = 0.24 * wheel_scale
		dm.height = 0.07
		dm.material = _mat(Color(0.6, 0.62, 0.66), 0.35, 0.9)
		disc.mesh = dm
		disc.rotation.z = PI / 2.0
		pivot.add_child(disc)
		for spoke in 5:
			var s := _box(pivot, Vector3(0.1, 0.62 * wheel_scale, 0.09), Vector3.ZERO, chrome)
			s.rotation.x = spoke * TAU / 5.0
		wheels.append(pivot)
	car.set_meta("wheels", wheels)
	car.set_meta("underglow", under)
	# Chamas de nitro.
	var flames: Array[Node3D] = []
	for sx in [-0.55, 0.55]:
		var flame := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.02
		cone.bottom_radius = 0.13
		cone.height = 1.5
		cone.material = _mat(Color(0.25, 0.65, 1.0), 0.2, 0.0, 5.0)
		flame.mesh = cone
		flame.position = Vector3(sx, 0.34, 3.35)
		flame.rotation.x = -PI / 2.0
		flame.visible = false
		car.add_child(flame)
		flames.append(flame)
	car.set_meta("flames", flames)
	# Spray de água dos pneus.
	var spray := GPUParticles3D.new()
	spray.amount = 35 if is_mobile else 90
	spray.lifetime = 0.55
	spray.local_coords = false
	var spm := ParticleProcessMaterial.new()
	spm.direction = Vector3(0, 0.45, 1)
	spm.spread = 24.0
	spm.initial_velocity_min = 3.0
	spm.initial_velocity_max = 7.0
	spm.gravity = Vector3(0, -9.8, 0)
	spray.process_material = spm
	var puff := SphereMesh.new()
	puff.radius = 0.07
	puff.height = 0.14
	puff.material = _mat(Color(0.7, 0.82, 1.0, 0.28), 0.4, 0.0, 0.4)
	spray.draw_pass_1 = puff
	spray.position = Vector3(0, 0.25, 2.2)
	car.add_child(spray)
	car.set_meta("spray", spray)
	return car

func _paint_color(idx: int) -> Color:
	return [Color(0.85, 0.1, 0.15), Color(0.05, 0.3, 0.95), Color(0.95, 0.6, 0.03),
		Color(0.05, 0.75, 0.35), Color(0.55, 0.15, 0.9), Color(0.92, 0.92, 0.95),
		Color(0.04, 0.04, 0.06)][idx % 7]

func _spawn_cars() -> void:
	var def: Dictionary = CAR_DEFS[tuning.car]
	var node := _make_car(def, _paint_color(tuning.paint), NEON_COLORS[tuning.neon],
		[0.92, 1.0, 1.12][tuning.wheels])
	add_child(node)
	player = {"node": node, "vel": Vector3.ZERO, "heading": 0.0, "nitro": 1.0,
		"def": def, "steer_visual": 0.0}
	_place_on_grid(player, 0, -4.5)
	var rival_colors := [Color(0.1, 0.8, 0.9), Color(0.9, 0.2, 0.7), Color(0.2, 0.9, 0.3),
		Color(0.95, 0.85, 0.1), Color(0.6, 0.3, 1.0)]
	for i in 5:
		var rdef: Dictionary = CAR_DEFS[i % CAR_DEFS.size()]
		var rnode := _make_car(rdef, rival_colors[i], NEON_COLORS[(i + 2) % NEON_COLORS.size()], 1.0, not is_mobile)
		add_child(rnode)
		var rival := {"node": rnode, "offset": 26.0 + i * 17.0,
			"lane": [-5.5, 4.5, -2.5, 6.0, 0.5][i], "speed": 0.0,
			"skill": rng.randf_range(0.86, 0.97), "def": rdef, "progress": 26.0 + i * 17.0}
		rivals.append(rival)
		_update_rival(rival, 0.0)

func _place_on_grid(car: Dictionary, _slot: int, lane: float) -> void:
	var t := _road_transform(8.0)
	var node: Node3D = car.node
	node.transform = t.translated_local(Vector3(lane, 0.05, 0))
	car.heading = atan2(t.basis.z.x, t.basis.z.z)
	last_offset = curve.get_closest_offset(node.position)

func _respawn_player() -> void:
	if player.is_empty():
		return
	var node: Node3D = player.node
	var off := curve.get_closest_offset(node.position)
	var t := _road_transform(off)
	node.transform = t.translated_local(Vector3(0, 0.05, 0))
	player.heading = atan2(t.basis.z.x, t.basis.z.z)
	player.vel = Vector3.ZERO

# ---------------------------------------------------------------- áudio
func _build_audio() -> void:
	engine_audio = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.35
	engine_audio.stream = gen
	engine_audio.volume_db = -16.0
	add_child(engine_audio)

var _audio_phase := 0.0
func _feed_engine_audio(rpm01: float, throttle: float) -> void:
	if not engine_audio.playing:
		return
	var playback := engine_audio.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return
	var frames := playback.get_frames_available()
	var freq := 55.0 + rpm01 * 235.0
	for i in frames:
		_audio_phase += freq / 22050.0
		var v := sin(_audio_phase * TAU) * 0.55 + sin(_audio_phase * TAU * 2.02) * 0.28 \
			+ sin(_audio_phase * TAU * 3.97) * 0.12
		v *= 0.35 + throttle * 0.65
		playback.push_frame(Vector2(v, v))

# ---------------------------------------------------------------- UI
func _label(parent: Control, text: String, size: int, pos: Vector2, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("shadow_offset_x", 3)
	l.add_theme_constant_override("shadow_offset_y", 3)
	l.position = pos
	parent.add_child(l)
	return l

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)
	hud_lap = _label(hud, "VOLTA 1/3", 40, Vector2(36, 26), Color(0.4, 0.95, 1.0))
	hud_pos = _label(hud, "6º", 64, Vector2(36, 74), Color(1.0, 0.35, 0.75))
	hud_msg = _label(hud, "", 72, Vector2(0, 230))
	hud_msg.set_anchors_preset(Control.PRESET_CENTER_TOP)
	hud_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_speed = _label(hud, "0 km/h", 64, Vector2(920, 20), Color.WHITE)
	hud_speed.size = Vector2(320, 80)
	hud_speed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud_nitro = ProgressBar.new()
	hud_nitro.min_value = 0
	hud_nitro.max_value = 100
	hud_nitro.value = 100
	hud_nitro.custom_minimum_size = Vector2(330, 26)
	hud_nitro.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	hud_nitro.position = Vector2(-366, 132)
	hud.add_child(hud_nitro)
	var nitro_label := _label(hud, "N2O  SHIFT", 26, Vector2(914, 100), Color(0.4, 0.85, 1.0))
	nitro_label.size = Vector2(330, 36)
	minimap = Control.new()
	minimap.custom_minimum_size = Vector2(250, 250)
	minimap.set_anchors_preset(Control.PRESET_TOP_LEFT)
	minimap.position = Vector2(30, 160)
	minimap.draw.connect(_draw_minimap)
	hud.add_child(minimap)
	_build_garage(layer)
	if is_mobile or DisplayServer.is_touchscreen_available():
		_add_touch_controls()
	hud.visible = false

func _draw_minimap() -> void:
	var rect := Rect2(Vector2.ZERO, Vector2(250, 250))
	minimap.draw_rect(rect, Color(0, 0, 0, 0.45))
	var pts := PackedVector2Array()
	for i in 90:
		var p := curve.sample_baked(track_length * i / 90.0)
		pts.append(Vector2(28 + (p.x + 90.0) / 3.1, 222 - (p.z + 470.0) / 3.1))
	pts.append(pts[0])
	minimap.draw_polyline(pts, Color(0.35, 0.9, 1.0, 0.9), 3.0)
	for r in rivals:
		var rp: Vector3 = (r.node as Node3D).position
		minimap.draw_circle(Vector2(28 + (rp.x + 90.0) / 3.1, 222 - (rp.z + 470.0) / 3.1),
			4.0, Color(1.0, 0.4, 0.7))
	var pp: Vector3 = (player.node as Node3D).position
	minimap.draw_circle(Vector2(28 + (pp.x + 90.0) / 3.1, 222 - (pp.z + 470.0) / 3.1),
		6.0, Color(0.3, 1.0, 0.5))

var garage_info: Label
func _build_garage(layer: CanvasLayer) -> void:
	garage_ui = Control.new()
	garage_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(garage_ui)
	# Fundo sólido: menu visível mesmo se o 3D falhar (nunca tela preta).
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.02, 0.09, 0.35)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	garage_ui.add_child(bg)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	panel.position = Vector2(24, -356)
	panel.custom_minimum_size = Vector2(500, 712)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.05, 0.03, 0.14, 0.92)
	panel_style.border_color = Color(1.0, 0.3, 0.7)
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(18)
	panel_style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", panel_style)
	garage_ui.add_child(panel)
	_build_profile_card(garage_ui)
	_build_settings_menu(garage_ui)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var title := Label.new()
	title.text = "RUA NEON BRASIL — Festival"
	title.add_theme_font_size_override("font_size", 33)
	title.add_theme_color_override("font_color", Color(1.0, 0.3, 0.7))
	box.add_child(title)
	var sub := Label.new()
	sub.text = "Garagem — monte seu carro e corra na noite brasileira"
	sub.add_theme_font_size_override("font_size", 18)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(sub)
	var rows := [
		["Carro", "car"], ["Pintura", "paint"], ["Neon", "neon"],
		["Motor", "engine"], ["Rodas", "wheels"],
	]
	for row in rows:
		var h := HBoxContainer.new()
		var name_l := Label.new()
		name_l.text = row[0]
		name_l.custom_minimum_size = Vector2(150, 0)
		name_l.add_theme_font_size_override("font_size", 26)
		h.add_child(name_l)
		var prev := Button.new()
		prev.text = "◀"
		prev.add_theme_font_size_override("font_size", 26)
		prev.custom_minimum_size = Vector2(64, 30)
		var key: String = row[1]
		prev.pressed.connect(func() -> void: _tune(key, -1))
		h.add_child(prev)
		var next := Button.new()
		next.text = "▶"
		next.add_theme_font_size_override("font_size", 26)
		next.custom_minimum_size = Vector2(64, 30)
		next.pressed.connect(func() -> void: _tune(key, 1))
		h.add_child(next)
		box.add_child(h)
	garage_info = Label.new()
	garage_info.add_theme_font_size_override("font_size", 21)
	garage_info.add_theme_color_override("font_color", Color(0.45, 0.95, 1.0))
	box.add_child(garage_info)
	for mode_def in [["MUNDO LIVRE", "livre"], ["HISTÓRIA", "historia"], ["EVENTO DRIFT", "drift"], ["EVENTO VELOCIDADE", "velocidade"]]:
		var mb := Button.new()
		mb.text = mode_def[0]
		mb.add_theme_font_size_override("font_size", 22)
		mb.custom_minimum_size = Vector2(0, 34)
		var mname: String = mode_def[1]
		mb.pressed.connect(func() -> void: mode = mname; _start_race())
		box.add_child(mb)
	var start := Button.new()
	start.text = "CORRIDA DO FESTIVAL"
	start.add_theme_font_size_override("font_size", 29)
	start.custom_minimum_size = Vector2(0, 46)
	start.pressed.connect(_start_race)
	box.add_child(start)
	var help := Label.new()
	help.text = "WASD dirigir · SHIFT nitro · ESPAÇO drift · C câmera · ESC garagem"
	help.add_theme_font_size_override("font_size", 17)
	box.add_child(help)
	_refresh_garage_info()


func _tex(path: String) -> Texture2D:
	var t := load(path) as Texture2D
	return t

func _build_profile_card(parent: Control) -> void:
	# Foto + logotipo do Iran no perfil do piloto (canto superior direito da garagem).
	var card := PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	card.position = Vector2(-356, 24)
	card.custom_minimum_size = Vector2(332, 128)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.03, 0.14, 0.92)
	st.border_color = Color(0.15, 0.9, 1.0)
	st.set_border_width_all(3)
	st.set_corner_radius_all(16)
	st.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", st)
	parent.add_child(card)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	card.add_child(h)
	var foto := TextureRect.new()
	foto.texture = _tex("res://assets/foto_iran.jpg")
	foto.custom_minimum_size = Vector2(96, 96)
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	h.add_child(foto)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	h.add_child(v)
	var logo := TextureRect.new()
	logo.texture = _tex("res://assets/logo_iran.jpg")
	logo.custom_minimum_size = Vector2(188, 62)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	v.add_child(logo)
	var pilot := Label.new()
	pilot.text = "Piloto: Iran Vilacas"
	pilot.add_theme_font_size_override("font_size", 23)
	pilot.add_theme_color_override("font_color", Color(0.45, 0.95, 1.0))
	v.add_child(pilot)

func _build_splash() -> void:
	# Abertura de 2,5s: logotipo do Iran em tela cheia (toque/tecla pula).
	splash_ui = CanvasLayer.new()
	splash_ui.layer = 20
	add_child(splash_ui)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	splash_ui.add_child(root)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.02, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var logo := TextureRect.new()
	logo.texture = _tex("res://assets/logo_iran.jpg")
	logo.set_anchors_preset(Control.PRESET_FULL_RECT)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	root.add_child(logo)
	var strip := ColorRect.new()
	strip.color = Color(0.02, 0.01, 0.06, 0.78)
	strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	strip.offset_top = -168
	strip.offset_bottom = 0
	root.add_child(strip)
	var title := Label.new()
	title.text = "RUA NEON BRASIL — Festival"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", Color(1.0, 0.35, 0.75))
	title.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	title.position = Vector2(0, -158)
	root.add_child(title)
	var sub := Label.new()
	sub.text = "Um jogo de Iran Vilacas"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 32)
	sub.add_theme_color_override("font_color", Color.WHITE)
	sub.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sub.position = Vector2(0, -92)
	root.add_child(sub)
	var loading := Label.new()
	loading.text = "Carregando..."
	loading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loading.add_theme_font_size_override("font_size", 24)
	loading.add_theme_color_override("font_color", Color(0.45, 0.95, 1.0))
	loading.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	loading.position = Vector2(0, -48)
	root.add_child(loading)
	root.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			_close_splash())
	get_tree().create_timer(2.5).timeout.connect(_close_splash)

func _close_splash() -> void:
	if splash_ui and is_instance_valid(splash_ui):
		splash_ui.queue_free()
		splash_ui = null

func _tune(key: String, delta: int) -> void:
	var limits := {"car": CAR_DEFS.size(), "paint": 7, "neon": NEON_COLORS.size(),
		"engine": 3, "wheels": 3}
	tuning[key] = wrapi(tuning[key] + delta, 0, limits[key])
	_rebuild_player_car()
	_refresh_garage_info()

func _rebuild_player_car() -> void:
	var old: Node3D = player.node
	var transform := old.transform
	old.queue_free()
	var def: Dictionary = CAR_DEFS[tuning.car]
	var node := _make_car(def, _paint_color(tuning.paint), NEON_COLORS[tuning.neon],
		[0.92, 1.0, 1.12][tuning.wheels])
	add_child(node)
	node.transform = transform
	player.node = node
	player.def = def

func _refresh_garage_info() -> void:
	var engines := ["1.0", "1.6 Flex", "2.0 Turbo"]
	var wheels := ["Aro 15", "Aro 17", "Aro 20"]
	garage_info.text = "%s · R$ %d\nMotor %s · %s · R$ %d · %d XP\n%s" % [CAR_DEFS[tuning.car].name, CAR_DEFS[tuning.car].price, engines[tuning.engine], wheels[tuning.wheels], money, xp, STORY[mini(story_chapter, STORY.size()-1)].title]

func _show_garage(show: bool) -> void:
	garage_ui.visible = show
	hud.visible = not show

func _start_race() -> void:
	_show_garage(false)
	race_started = true
	countdown = 0.01 if mode == "livre" else 3.99
	total_laps = STORY[mini(story_chapter, STORY.size()-1)].laps if mode == "historia" else 3
	drift_score = 0.0
	top_speed_run = 0.0
	event_timer = 90.0
	lap = 1
	player_progress = 0.0
	race_time = 0.0
	finished = false
	player.nitro = 1.0
	player.vel = Vector3.ZERO
	_place_on_grid(player, 0, -4.5)
	for i in rivals.size():
		rivals[i].offset = 26.0 + i * 17.0
		rivals[i].progress = rivals[i].offset
		rivals[i].speed = 0.0
	engine_audio.play()

# ---------------------------------------------------------------- corrida
func _physics_process(delta: float) -> void:
	if player.is_empty():
		return
	_update_camera(delta)
	if rain:
		rain.global_position = (player.node as Node3D).global_position + Vector3(0, 34, 0)
	if not race_started:
		return
	if countdown > 0.0:
		countdown -= delta
		hud_msg.text = str(maxi(1, int(countdown))) if countdown > 0.15 else "VAI!"
		if countdown <= 0.0:
			hud_msg.text = ""
		return
	race_time += delta
	_update_day_night(delta)
	_update_traffic(delta)
	_drive_player(delta)
	_update_event(delta)
	if mode != "livre":
		for r in rivals:
			_update_rival(r, delta)
	_update_race_state()
	_update_hud()
	minimap.queue_redraw()

func _drive_player(delta: float) -> void:
	var node: Node3D = player.node
	var def: Dictionary = player.def
	var engine_bonus: float = [0.82, 1.0, 1.22][tuning.engine]
	var top: float = def.top * engine_bonus
	var accel: float = def.accel * engine_bonus
	var forward := Vector3(sin(player.heading), 0, cos(player.heading)) * -1.0
	var vel: Vector3 = player.vel
	var off_early := curve.get_closest_offset(node.position)
	var drive := InputManager.drive_input(tilt_on)
	var throttle: float = drive.throttle
	var brake: float = drive.brake
	var steer: float = drive.steer
	var handbrake: bool = drive.handbrake
	var fwd_speed := vel.dot(forward)
	# Nitro.
	var using_nitro: bool = bool(drive.nitro) and player.nitro > 0.01 and throttle > 0.1
	if using_nitro:
		player.nitro = maxf(0.0, player.nitro - delta * 0.32)
		vel += forward * 26.0 * delta
		top *= 1.28
	else:
		player.nitro = minf(1.0, player.nitro + delta * (0.045 if handbrake and absf(fwd_speed) > 12.0 else 0.016))
	for flame in node.get_meta("flames"):
		(flame as Node3D).visible = using_nitro
		if using_nitro:
			(flame as Node3D).scale = Vector3.ONE * rng.randf_range(0.8, 1.5)
	# Direção: mais giro em baixa, drift com freio de mão.
	var speed01 := clampf(absf(fwd_speed) / top, 0.0, 1.0)
	var turn_rate := lerpf(1.65, 0.72, speed01) * (1.55 if handbrake else 1.0)
	if absf(fwd_speed) > 0.6:
		player.heading += steer * turn_rate * delta * signf(fwd_speed)
		forward = Vector3(sin(player.heading), 0, cos(player.heading)) * -1.0
	player.steer_visual = lerpf(player.steer_visual, steer, delta * 8.0)
	# Aceleração/freio/ré.
	if throttle > 0.0 and fwd_speed < top:
		vel += forward * accel * throttle * delta * (1.0 - speed01 * 0.55)
	if brake > 0.0:
		if fwd_speed > 1.0:
			vel -= forward * 30.0 * brake * delta
		elif fwd_speed > -14.0:
			vel -= forward * 11.0 * brake * delta
	# Aderência lateral (drift quando grip cai).
	var right := Vector3(-forward.z, 0, forward.x)
	var lateral := right * vel.dot(right)
	var grip: float = def.grip * (0.32 if handbrake else 1.0)
	vel -= lateral * clampf(grip * delta * 7.5, 0.0, 1.0)
	vel *= pow(0.42, delta * (0.55 if throttle > 0.0 else 1.0))
	# Fora da pista: grama/areia segura o carro.
	var off := curve.get_closest_offset(node.position)
	var dist := curve.sample_baked(off).distance_to(node.position)
	if dist > ROAD_HALF + 1.5:
		vel *= pow(0.16, delta)
	# Colisão simples com rivais.
	for r in rivals:
		var rp: Vector3 = (r.node as Node3D).position
		var diff := node.position - rp
		diff.y = 0
		if diff.length() < 3.4 and diff.length() > 0.01:
			vel += diff.normalized() * 9.0 * delta * 10.0
			vel *= 0.94
	player.vel = vel
	node.position += vel * delta
	node.position.y = 0.05
	node.rotation = Vector3(0, player.heading, 0)
	var roll: float = -player.steer_visual * speed01 * 0.05
	node.rotate_object_local(Vector3.FORWARD, roll)
	# Rodas giram e esterçam.
	var wheels: Array = node.get_meta("wheels")
	for i in wheels.size():
		var w := wheels[i] as Node3D
		w.rotate_x(fwd_speed * delta / 0.44)
		if i < 2:
			w.rotation.y = player.steer_visual * 0.42
	var spray := node.get_meta("spray") as GPUParticles3D
	spray.emitting = absf(fwd_speed) > 9.0
	spray.amount_ratio = clampf(absf(fwd_speed) / top, 0.15, 1.0)
	_feed_engine_audio(speed01, throttle)
	# Progresso/voltas.
	var delta_off := off - last_offset
	if delta_off > track_length / 2.0:
		delta_off -= track_length
	elif delta_off < -track_length / 2.0:
		delta_off += track_length
	player_progress += delta_off
	last_offset = off
	if Input.is_action_just_pressed("reset_car"):
		_respawn_player()
	if Input.is_action_just_pressed("camera_change"):
		cam_mode = (cam_mode + 1) % 3

func _update_rival(r: Dictionary, delta: float) -> void:
	var def: Dictionary = r.def
	if race_started and countdown <= 0.0 and not finished:
		var target: float = def.top * r.skill
		# Curva à frente reduz a velocidade alvo.
		var ahead := _road_transform(fmod(r.offset + 55.0, track_length))
		var here := _road_transform(fmod(r.offset, track_length))
		var bend := ahead.basis.z.angle_to(here.basis.z)
		target *= clampf(1.0 - bend * 1.15, 0.42, 1.0)
		r.speed = move_toward(r.speed, target, def.accel * 0.8 * delta)
		r.offset += r.speed * delta
		r.progress += r.speed * delta
		r.lane += sin(race_time * 0.35 + r.skill * 20.0) * delta * 1.1
		r.lane = clampf(r.lane, -7.5, 7.5)
	var t := _road_transform(fmod(r.offset, track_length))
	var node: Node3D = r.node
	node.transform = t.translated_local(Vector3(r.lane, 0.05, 0))
	for w in node.get_meta("wheels"):
		(w as Node3D).rotate_x(r.speed * delta / 0.44)
	var spray := node.get_meta("spray") as GPUParticles3D
	spray.emitting = r.speed > 9.0

func _update_race_state() -> void:
	var new_lap := int(player_progress / track_length) + 1
	if new_lap > lap and new_lap <= total_laps:
		lap = new_lap
		hud_msg.text = "VOLTA %d!" % lap
		get_tree().create_timer(1.6).timeout.connect(func() -> void:
			if not finished:
				hud_msg.text = "")
	if player_progress >= track_length * total_laps and not finished:
		finished = true
		var pos := _player_position()
		var reward := 3000 + (6 - pos) * 1500
		if mode == "historia":
			reward = STORY[mini(story_chapter, STORY.size()-1)].reward
			story_chapter = mini(story_chapter + 1, STORY.size() - 1)
		money += reward
		xp += 100 * (6 - pos)
		hud_msg.text = "%dº LUGAR! +R$ %d\nTempo %.1fs — ENTER garagem" % [pos, reward, race_time]

func _player_position() -> int:
	var pos := 1
	for r in rivals:
		if r.progress > player_progress + 8.0:
			pos += 1
	return pos

func _update_hud() -> void:
	var speed := (player.vel as Vector3).length() * 3.6
	hud_speed.text = "%d km/h" % int(speed)
	hud_lap.text = "MUNDO LIVRE" if mode == "livre" else "DRIFT %d pts · %.0fs" % [int(drift_score), event_timer] if mode == "drift" else "TOP %.0f km/h · %.0fs" % [top_speed_run, event_timer] if mode == "velocidade" else "VOLTA %d/%d" % [mini(lap, total_laps), total_laps]
	hud_pos.text = "%dº" % _player_position()
	hud_nitro.value = player.nitro * 100.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		day_t = fmod(day_t + 0.25, 1.0)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and race_started:
		finished = true
	if finished and event is InputEventKey and event.pressed and (event.keycode == KEY_ENTER or event.keycode == KEY_ESCAPE):
		race_started = false
		engine_audio.stop()
		_show_garage(true)
		_place_on_grid(player, 0, -4.5)
		for i in rivals.size():
			rivals[i].offset = 26.0 + i * 17.0
			rivals[i].progress = rivals[i].offset
			rivals[i].speed = 0.0
			_update_rival(rivals[i], 0.0)

func _update_camera(delta: float) -> void:
	var node: Node3D = player.node
	var forward := Vector3(sin(player.heading), 0, cos(player.heading)) * -1.0
	var speed := (player.vel as Vector3).length()
	var target_pos: Vector3
	var look: Vector3
	if not race_started:
		# Câmera de garagem orbitando o carro.
		var ang := 0.65 + sin(Time.get_ticks_msec() / 5200.0) * 0.35
		var fwd := Vector3(sin(player.heading), 0, cos(player.heading)) * -1.0
		var right := Vector3(-fwd.z, 0, fwd.x)
		target_pos = node.position + fwd * cos(ang) * 9.0 + right * sin(ang) * 9.0 + Vector3(0, 2.7, 0)
		look = node.position + Vector3(0, 0.8, 0)
		camera.position = camera.position.lerp(target_pos, clampf(delta * 3.0, 0, 1)) \
			if camera.position != Vector3.ZERO else target_pos
		camera.look_at(look)
		camera.fov = lerpf(camera.fov, 55.0, delta * 3.0)
		return
	match cam_mode:
		0:
			target_pos = node.position - forward * 8.6 + Vector3(0, 2.35, 0)
			look = node.position + forward * 15.0 + Vector3(0, 1.0, 0)
		1:
			target_pos = node.position - forward * 6.2 + Vector3(0, 1.7, 0)
			look = node.position + forward * 18.0 + Vector3(0, 0.9, 0)
		_:
			target_pos = node.position + forward * 0.4 + Vector3(0, 1.25, 0)
			look = node.position + forward * 30.0 + Vector3(0, 0.8, 0)
	var stiffness := 1.0 if cam_mode == 2 else clampf(delta * 5.5, 0.0, 1.0)
	camera.position = camera.position.lerp(target_pos, stiffness)
	if speed > 34.0:
		camera.position += Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 0.6), 0) \
			* (speed - 34.0) * 0.0016
	camera.look_at(look)
	var nitro_fov := 14.0 if Input.is_action_pressed("nitro") and player.nitro > 0.01 else 0.0
	camera.fov = lerpf(camera.fov, 66.0 + speed * 0.16 + nitro_fov, delta * 4.0)


# ---------------------------------------------------------------- festival / mundo aberto
func _build_festival(city: Node3D) -> void:
	var stage := Vector3(190, 0, -60)
	_box(city, Vector3(46, 2, 20), stage + Vector3(0, 1, 0), _mat(Color(0.05,0.05,0.09),0.4,0.5))
	_box(city, Vector3(46, 14, 1), stage + Vector3(0, 8, 10), _mat(Color(0.1,0.05,0.25),0.3,0.2,1.2))
	var sign := Label3D.new()
	sign.text = "FESTIVAL RUA NEON BRASIL"
	sign.font_size = 220
	sign.modulate = Color(0.3, 0.95, 1.0)
	sign.outline_size = 24
	sign.outline_modulate = Color(1.0, 0.25, 0.7)
	sign.position = stage + Vector3(0, 10, 9.2)
	sign.rotation.y = PI
	city.add_child(sign)
	for i in 24:
		var c: Color = NEON_COLORS[i % NEON_COLORS.size()]
		_box(city, Vector3(1.2, 16, 1.2), Vector3(150 + i * 3.6, 8, -28), _mat(c,0.4,0,2.0))
		var flag := _box(city, Vector3(3.2, 1.6, 0.08), Vector3(151.6 + i * 3.6, 15, -28), _mat(c,0.6,0,0.8))
		flag.rotation.z = 0.12
	for i in 40:
		var balloon := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = rng.randf_range(1.2, 2.4)
		sm.height = sm.radius * 2.4
		sm.material = _mat(NEON_COLORS[i % NEON_COLORS.size()], 0.35, 0, 1.4)
		balloon.mesh = sm
		balloon.position = Vector3(rng.randf_range(-80, 520), rng.randf_range(35, 85), rng.randf_range(-460, 180))
		city.add_child(balloon)
	var center := Vector3(470, 34, 150)
	for i in 16:
		var ang := i * TAU / 16.0
		var cab := _box(city, Vector3(3.4, 3.4, 3.4), center + Vector3(cos(ang)*30, sin(ang)*30, 0), _mat(NEON_COLORS[i % NEON_COLORS.size()],0.4,0,1.8))
		cab.rotation.z = ang
	_box(city, Vector3(2, 38, 2), Vector3(458, 17, 150), _mat(Color(0.1,0.1,0.14),0.4,0.7))
	_box(city, Vector3(2, 38, 2), Vector3(482, 17, 150), _mat(Color(0.1,0.1,0.14),0.4,0.7))

func _build_highway(city: Node3D) -> void:
	var asphalt := _mat(Color(0.16,0.17,0.22), 0.45, 0.1)
	_box(city, Vector3(26, 0.12, 900), Vector3(620, 0.02, -140), asphalt)
	for i in 90:
		_box(city, Vector3(0.35, 0.06, 4), Vector3(620, 0.12, -580 + i * 10), _mat(Color(0.95,0.9,0.6),0.3,0,0.6))
		if i % 4 == 0:
			_box(city, Vector3(0.5, 7, 0.5), Vector3(605, 3.5, -580 + i * 10), _mat(Color(0.08,0.08,0.1),0.4,0.7))
			_box(city, Vector3(1.8, 0.4, 0.7), Vector3(606.2, 7, -580 + i * 10), _mat(Color(1,0.8,0.5),0.3,0,3.0))
	for i in 14:
		var hill := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = rng.randf_range(6, 18)
		cone.bottom_radius = rng.randf_range(70, 130)
		cone.height = rng.randf_range(70, 150)
		cone.material = _mat(Color(0.06,0.15,0.11),0.95)
		hill.mesh = cone
		hill.position = Vector3(rng.randf_range(-420, 760), cone.height/2 - 4, rng.randf_range(-720, -560) if i % 2 == 0 else rng.randf_range(420, 560))
		city.add_child(hill)
	for i in 10:
		var def: Dictionary = CAR_DEFS[i % CAR_DEFS.size()]
		var node := _make_car(def, _paint_color(i), NEON_COLORS[i % NEON_COLORS.size()], 1.0, not is_mobile)
		add_child(node)
		traffic.append({"node": node, "z": -520.0 + i * 85.0, "lane": 614.0 if i % 2 == 0 else 626.0, "speed": rng.randf_range(14, 24) * (1.0 if i % 2 == 0 else -1.0)})

func _update_traffic(delta: float) -> void:
	for t in traffic:
		t.z += t.speed * delta
		if t.z > 320.0: t.z = -580.0
		if t.z < -580.0: t.z = 320.0
		var node: Node3D = t.node
		node.position = Vector3(t.lane, 0.05, t.z)
		node.rotation.y = 0.0 if t.speed > 0 else PI

func _update_day_night(delta: float) -> void:
	day_t = fmod(day_t + delta / 360.0, 1.0)
	var sun_h := sin(day_t * TAU - PI / 2.0)
	var day01 := clampf(sun_h * 0.5 + 0.5, 0.0, 1.0)
	if sun:
		sun.rotation_degrees = Vector3(lerpf(-8.0, -62.0, day01), day_t * 360.0 - 180.0, 0)
		sun.light_energy = lerpf(0.3, 1.35, day01)
		sun.light_color = Color(0.45,0.55,0.9).lerp(Color(1.0,0.92,0.78), day01)
	if world_env:
		world_env.background_color = Color(0.04,0.06,0.13).lerp(Color(0.35,0.62,0.95), day01)
	if sky_mat:
		sky_mat.sky_top_color = Color(0.03,0.05,0.16).lerp(Color(0.2,0.45,0.85), day01)
		sky_mat.sky_horizon_color = Color(0.32,0.18,0.34).lerp(Color(0.75,0.82,0.92), day01)
		world_env.ambient_light_energy = lerpf(0.85, 1.05, day01)
		world_env.fog_light_color = Color(0.07,0.1,0.2).lerp(Color(0.65,0.78,0.95), day01)
		world_env.glow_intensity = lerpf(0.45, 0.2, day01)
	if rain:
		rain.emitting = day01 < 0.45

func _update_event(delta: float) -> void:
	if mode == "livre" or finished:
		return
	var vel: Vector3 = player.vel
	var kmh := vel.length() * 3.6
	top_speed_run = maxf(top_speed_run, kmh)
	if mode == "drift":
		var forward := Vector3(sin(player.heading), 0, cos(player.heading)) * -1.0
		var lateral := absf(vel.dot(Vector3(-forward.z, 0, forward.x)))
		if lateral > 4.0 and kmh > 35.0:
			drift_score += lateral * kmh * delta * 0.55
	if mode in ["drift", "velocidade"]:
		event_timer -= delta
		if event_timer <= 0.0:
			finished = true
			var reward := int(drift_score / 10.0) if mode == "drift" else int(top_speed_run * 45.0)
			money += reward
			xp += 150
			hud_msg.text = ("DRIFT %d pts! +R$ %d" % [int(drift_score), reward]) if mode == "drift" else ("TOP %.0f km/h! +R$ %d" % [top_speed_run, reward])
			hud_msg.text += "\nENTER garagem"

func _add_touch_controls() -> void:
	# Botões de toque (Android): segurar = ação pressionada.
	var defs := [["◀", "steer_left", Vector2(30, -260)], ["▶", "steer_right", Vector2(190, -260)],
		["FREIO", "brake", Vector2(-520, -260)], ["N2O", "nitro", Vector2(-360, -420)],
		["ACELERAR", "accelerate", Vector2(-210, -260)], ["DRIFT", "handbrake", Vector2(-520, -420)]]
	for d in defs:
		var b := Button.new()
		b.text = d[0]
		b.add_theme_font_size_override("font_size", 34)
		b.custom_minimum_size = Vector2(140, 140)
		b.modulate = Color(1, 1, 1, 0.75)
		var action: String = d[1]
		b.button_down.connect(func() -> void: Input.action_press(action))
		b.button_up.connect(func() -> void: Input.action_release(action))
		if (d[2] as Vector2).x < 0:
			b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		else:
			b.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		b.position = d[2]
		hud.add_child(b)

# ---------------------------------------------------------------- ajustes
## Save local de ajustes (qualidade/inclinação) e presets gráficos.

func _save_path() -> String:
	return "user://rua_neon_save.cfg"

func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(_save_path()) == OK:
		quality_idx = clampi(int(cfg.get_value("settings", "quality", quality_idx)), 0, 3)
		tilt_on = bool(cfg.get_value("settings", "tilt", tilt_on))

func _save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "quality", quality_idx)
	cfg.set_value("settings", "tilt", tilt_on)
	cfg.save(_save_path())

func _apply_quality() -> void:
	quality = QualityManager.apply_preset(quality_idx, world_env, sun, get_viewport())
	if rain:
		rain.amount = int(quality.get("rain", 700))
	if quality_btn:
		quality_btn.text = "Qualidade: " + QualityManager.preset_name(quality_idx)

func _build_settings_menu(parent: Control) -> void:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	box.position = Vector2(-472, -196)
	box.custom_minimum_size = Vector2(448, 172)
	box.add_theme_constant_override("separation", 8)
	parent.add_child(box)
	var note := Label.new()
	note.text = "GRÁFICOS / CONTROLES"
	note.add_theme_font_size_override("font_size", 24)
	note.add_theme_color_override("font_color", Color(0.45, 0.95, 1.0))
	box.add_child(note)
	quality_btn = Button.new()
	quality_btn.add_theme_font_size_override("font_size", 26)
	quality_btn.custom_minimum_size = Vector2(448, 56)
	quality_btn.pressed.connect(func() -> void:
		quality_idx = wrapi(quality_idx + 1, 0, 4)
		_apply_quality()
		_save_game())
	box.add_child(quality_btn)
	tilt_btn = Button.new()
	tilt_btn.add_theme_font_size_override("font_size", 26)
	tilt_btn.custom_minimum_size = Vector2(448, 56)
	tilt_btn.pressed.connect(func() -> void:
		tilt_on = not tilt_on
		_refresh_tilt_btn()
		_save_game())
	box.add_child(tilt_btn)
	_refresh_tilt_btn()

func _refresh_tilt_btn() -> void:
	if tilt_btn:
		tilt_btn.text = "Volante por inclinação: " + ("LIGADO" if tilt_on else "desligado")
