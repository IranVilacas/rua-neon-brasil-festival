extends Node3D
## Rua Neon Brasil PC — corrida street noturna brasileira (jogo original).
## Cidade procedural, asfalto molhado com reflexos, neon com bloom,
## chuva, tuning, nitro, drift, IA e HUD arcade.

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
	{"name": "SUV Família 4x4", "color": Color(0.2,0.35,0.25), "top": 56.0, "accel": 16.0, "grip": 0.84, "price": 15000},
	{"name": "Conversível da Orla", "color": Color(0.9,0.9,0.92), "top": 62.0, "accel": 19.0, "grip": 0.88, "price": 26000},
	{"name": "Protótipo Elétrico BR", "color": Color(0.1,0.9,0.85), "top": 72.0, "accel": 26.0, "grip": 0.94, "price": 45000},
	{"name": "Supercarro Aurora GT", "color": Color(1.0,0.15,0.45), "top": 80.0, "accel": 28.0, "grip": 0.96, "price": 70000},
	{"name": "Fusca Tunado Lenda", "color": Color(0.15,0.65,0.9), "top": 58.0, "accel": 18.0, "grip": 0.76, "price": 10000},
	{"name": "Caminhonete Agro Diesel", "color": Color(0.35,0.22,0.1), "top": 54.0, "accel": 17.0, "grip": 0.79, "price": 14000},
]
const QualityManager := preload("res://scripts/quality_manager.gd")
const InputManager := preload("res://scripts/input_manager.gd")
const KidsCarController := preload("res://scripts/kids_car_controller.gd")
## Modo Família/Kids: Monster Trucks e SUVs simpáticos, cores vibrantes,
## sem violência/danos — classificação livre.
const KIDS_DEFS := [
	{"name": "Monster Truck Arco-Íris", "color": Color(1.0, 0.35, 0.65), "top": 38.0, "accel": 15.0, "grip": 0.95, "kind": "monster"},
	{"name": "SUV Solzinho", "color": Color(1.0, 0.75, 0.1), "top": 36.0, "accel": 14.0, "grip": 0.96, "kind": "suv"},
	{"name": "Monster Truck Oceano", "color": Color(0.1, 0.65, 1.0), "top": 39.0, "accel": 16.0, "grip": 0.94, "kind": "monster"},
	{"name": "SUV Uva Feliz", "color": Color(0.62, 0.3, 1.0), "top": 37.0, "accel": 14.5, "grip": 0.96, "kind": "suv"},
	{"name": "Elétrico Futuro Bolt ", "color": Color(0.15, 0.95, 0.9), "top": 40.0, "accel": 18.0, "grip": 0.97, "kind": "electric"},
	{"name": "SUV Aventura Safari", "color": Color(0.35, 0.8, 0.3), "top": 37.0, "accel": 15.0, "grip": 0.96, "kind": "suv"},
]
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
# --- Modo Família/Kids ---
var kids_mode := false
var quality_idx := 1
var quality: Dictionary = {}
var assist_on := true
var tilt_on := false
var kids_coins := 0
var kids_coins_total := 0
var magnet_timer := 0.0
var bubble_timer := 0.0
var player_vy := 0.0
var player_airborne := false
var powerups: Array[Dictionary] = []
var kids_props: Node3D
var kids_btn: Button
var quality_btn: Button
var assist_btn: Button
var scenario_idx := 0  # 0 Praia, 1 Floresta, 2 Cidade do Futuro
var scenario_btn: Button
var kids_paint_idx := -1  # -1 = cor original do carro
var kids_sticker_idx := 0
var kids_wheel_idx := 1
var parental_panel: PanelContainer
var parental_answer := 0
var parental_input: LineEdit
var parental_msg: Label
var horn_player: AudioStreamPlayer
const SCENARIOS := ["Estrada da Praia", "Parque da Floresta", "Cidade do Futuro"]
const STICKERS := ["Estrela", "Coração", " Raio", "Arco-íris"]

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
	_build_kids_props()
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
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.04, 0.06, 0.13)  # nunca preto, mesmo se algo falhar
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.34, 0.4, 0.58)
	env.ambient_light_energy = 1.15 if is_mobile else 1.05
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.12
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_strength = 1.15
	env.glow_bloom = 0.12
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
	moon.light_energy = 0.75
	moon.rotation_degrees = Vector3(-52, -35, 0)
	moon.shadow_enabled = not is_mobile
	moon.directional_shadow_max_distance = 220.0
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
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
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
	_box(city, Vector3(1100, 0.2, 1100), Vector3(190, -0.35, -140),
		_mat(Color(0.13, 0.14, 0.2), 0.55, 0.05))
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
	var asphalt := _mat(Color(0.16, 0.17, 0.22), 0.45, 0.1)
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
	# Linha de largada xadrez.
	var start := _road_transform(0.0)
	for x in 8:
		for z in 2:
			var sq := _box(city, Vector3(2.6, 0.06, 2.6), Vector3.ZERO,
				_mat(Color.WHITE if (x + z) % 2 == 0 else Color(0.02, 0.02, 0.02), 0.3, 0.3))
			sq.transform = start.translated_local(Vector3(-ROAD_HALF + 1.6 + x * 2.7, 0.1, -2.6 + z * 2.7))

func _build_buildings(city: Node3D) -> void:
	var wall_mats: Array[Material] = []
	for c in [Color(0.14, 0.15, 0.22), Color(0.18, 0.15, 0.24), Color(0.11, 0.14, 0.21),
			Color(0.2, 0.16, 0.19), Color(0.13, 0.18, 0.24)]:
		wall_mats.append(_mat(c, 0.6, 0.05))
	var win_warm := _mat(Color(1.0, 0.72, 0.35), 0.4, 0.0, 1.6)
	var win_cool := _mat(Color(0.55, 0.8, 1.0), 0.4, 0.0, 1.3)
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
		# Janelas acesas (instâncias simples nas fachadas).
		var floors := int(h / 4.2)
		for f in floors:
			if rng.randf() < 0.45:
				continue
			var cols := int(w / 3.4)
			for c in cols:
				if rng.randf() < 0.55:
					continue
				var local := Vector3(-w / 2.0 + 2.0 + c * 3.4, 3.0 + f * 4.2, d / 2.0 + 0.06)
				var win := _box(city, Vector3(1.5, 2.0, 0.1), Vector3.ZERO,
					win_warm if rng.randf() < 0.7 else win_cool)
				win.transform = Transform3D(Basis(Vector3.UP, rot), pos) * Transform3D(Basis.IDENTITY, local)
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
	body_mat.metallic = 0.3
	body_mat.roughness = 0.32
	if str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")) == "forward_plus":
		body_mat.clearcoat_enabled = true
		body_mat.clearcoat = 1.0
		body_mat.clearcoat_roughness = 0.08
	var dark := _mat(Color(0.07, 0.07, 0.1), 0.45, 0.3)
	var glass := _mat(Color(0.1, 0.2, 0.34), 0.2, 0.4)
	var chrome := _mat(Color(0.8, 0.85, 0.9), 0.12, 1.0)
	_box(car, Vector3(1.95, 0.52, 4.55), Vector3(0, 0.52, 0), body_mat)
	_box(car, Vector3(1.8, 0.42, 1.5), Vector3(0, 0.72, -1.45), body_mat)
	_box(car, Vector3(1.68, 0.55, 2.0), Vector3(0, 1.02, 0.25), glass)
	_box(car, Vector3(1.74, 0.14, 2.1), Vector3(0, 1.34, 0.28), body_mat)
	_box(car, Vector3(2.0, 0.34, 0.5), Vector3(0, 0.42, -2.25), dark)
	_box(car, Vector3(2.0, 0.4, 0.45), Vector3(0, 0.46, 2.28), dark)
	_box(car, Vector3(0.5, 0.1, 4.6), Vector3(0, 0.8, 0), _mat(Color(0.95, 0.95, 0.95), 0.25, 0.6))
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
		car.add_child(spot)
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
	_build_kids_menu(garage_ui)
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
	if kids_mode:
		_exit_kids_visuals()
	kids_mode = false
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
	if not kids_mode:
		_update_day_night(delta)
	_update_traffic(delta)
	_drive_player(delta)
	_update_event(delta)
	if mode != "livre" and not kids_mode:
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
	if kids_mode:
		top = minf(top, 38.0)
		accel = minf(accel, 16.0)
	var forward := Vector3(sin(player.heading), 0, cos(player.heading)) * -1.0
	var vel: Vector3 = player.vel
	var off_early := curve.get_closest_offset(node.position)
	var drive := InputManager.drive_input(tilt_on)
	var throttle: float = drive.throttle
	var brake: float = drive.brake
	var steer: float = drive.steer
	var handbrake: bool = drive.handbrake and not kids_mode
	if kids_mode and assist_on:
		var t_here := _road_transform(off_early)
		var lateral := (node.position - t_here.origin).dot(t_here.basis.x)
		steer = KidsCarController.assist_steer(steer, player.heading, -t_here.basis.z, lateral)
		var ahead := _road_transform(fmod(off_early + 55.0, track_length))
		var bend := ahead.basis.z.angle_to(t_here.basis.z)
		brake = maxf(brake, KidsCarController.smart_brake(absf(vel.dot(forward)), bend))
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
		vel *= pow(0.45 if kids_mode else 0.16, delta)
	# Colisão simples com rivais.
	for r in rivals:
		var rp: Vector3 = (r.node as Node3D).position
		var diff := node.position - rp
		diff.y = 0
		if diff.length() < 3.4 and diff.length() > 0.01:
			if kids_mode:
				vel = KidsCarController.soft_bounce(vel, diff)
			else:
				vel += diff.normalized() * 9.0 * delta * 10.0
				vel *= 0.94
	player.vel = vel
	node.position += vel * delta
	if kids_mode:
		_update_kids_physics(delta, vel)
	else:
		node.position.y = 0.05
	node.rotation = Vector3(0, player.heading, 0)
	var roll: float = -player.steer_visual * speed01 * 0.05
	if kids_mode:
		roll = KidsCarController.clamp_roll(roll)  # centro de gravidade baixo: não capota
	node.rotate_object_local(Vector3.FORWARD, roll)
	if kids_mode and Input.is_action_just_pressed("horn"):
		_honk()
	if kids_mode:
		var trail := node.get_meta("rainbow_trail") as GPUParticles3D
		if trail:
			trail.emitting = using_nitro
		_update_powerups(delta)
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
	hud_lap.text = ("FAMÍLIA · %d moedas" % kids_coins if kids_mode else "MUNDO LIVRE" if mode == "livre" else "DRIFT %d pts · %.0fs" % [int(drift_score), event_timer] if mode == "drift" else "TOP %.0f km/h · %.0fs" % [top_speed_run, event_timer] if mode == "velocidade" else "VOLTA %d/%d" % [mini(lap, total_laps), total_laps])
	hud_pos.text = "BOLHA" if kids_mode and bubble_timer > 0.0 else "IMA" if kids_mode and magnet_timer > 0.0 else "KIDS" if kids_mode else "%dº" % _player_position()
	hud_nitro.value = player.nitro * 100.0

func _unhandled_input(event: InputEvent) -> void:
	if kids_mode and race_started and event is InputEventKey and event.pressed and event.keycode == KEY_H:
		_honk()
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		day_t = fmod(day_t + 0.25, 1.0)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and race_started:
		finished = true
	if finished and event is InputEventKey and event.pressed and (event.keycode == KEY_ENTER or event.keycode == KEY_ESCAPE):
		race_started = false
		engine_audio.stop()
		if kids_mode:
			_exit_kids_visuals()
			kids_mode = false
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
		var ang := Time.get_ticks_msec() / 2600.0
		target_pos = node.position + Vector3(sin(ang) * 8.5, 2.6, cos(ang) * 8.5)
		look = node.position + Vector3(0, 0.8, 0)
		camera.position = camera.position.lerp(target_pos, clampf(delta * 3.0, 0, 1)) \
			if camera.position != Vector3.ZERO else target_pos
		camera.look_at(look)
		camera.fov = lerpf(camera.fov, 55.0, delta * 3.0)
		return
	match cam_mode:
		0:
			target_pos = node.position - forward * 9.5 + Vector3(0, 3.1, 0)
			look = node.position + forward * 14.0 + Vector3(0, 1.2, 0)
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
		world_env.ambient_light_energy = lerpf(1.1, 1.15, day01)
		world_env.fog_light_color = Color(0.07,0.1,0.2).lerp(Color(0.65,0.78,0.95), day01)
		world_env.glow_intensity = lerpf(0.9, 0.25, day01)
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
		["ACELERAR", "accelerate", Vector2(-210, -260)], ["DRIFT", "handbrake", Vector2(-520, -420)], ["", "horn", Vector2(-360, -260)]]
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

# ---------------------------------------------------------------- Modo Família/Kids
## Classificação livre: sem colisões violentas/danos, sem cronômetro no
## Free Roam, sem compras/anúncios/chat. Save local (nuvem documentada
## no README; privacidade COPPA/GDPR-K/LGPD, controle parental).

func _save_path() -> String:
	return "user://rua_neon_kids_save.cfg"

func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(_save_path()) == OK:
		kids_coins_total = int(cfg.get_value("kids", "coins_total", 0))
		quality_idx = clampi(int(cfg.get_value("settings", "quality", quality_idx)), 0, 3)
		assist_on = bool(cfg.get_value("settings", "assist", true))
		tilt_on = bool(cfg.get_value("settings", "tilt", tilt_on))
		scenario_idx = clampi(int(cfg.get_value("kids", "scenario", 0)), 0, 2)
		kids_paint_idx = int(cfg.get_value("kids", "paint", -1))
		kids_sticker_idx = clampi(int(cfg.get_value("kids", "sticker", 0)), 0, 3)
		kids_wheel_idx = clampi(int(cfg.get_value("kids", "wheels", 1)), 0, 2)

func _save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("kids", "coins_total", kids_coins_total)
	cfg.set_value("settings", "quality", quality_idx)
	cfg.set_value("settings", "assist", assist_on)
	cfg.set_value("settings", "tilt", tilt_on)
	cfg.set_value("kids", "scenario", scenario_idx)
	cfg.set_value("kids", "paint", kids_paint_idx)
	cfg.set_value("kids", "sticker", kids_sticker_idx)
	cfg.set_value("kids", "wheels", kids_wheel_idx)
	cfg.save(_save_path())

func _apply_quality() -> void:
	quality = QualityManager.apply_preset(quality_idx, world_env, sun, get_viewport())
	if rain:
		rain.amount = int(quality.get("rain", 700))
	if quality_btn:
		quality_btn.text = "Qualidade: " + QualityManager.preset_name(quality_idx)

func _build_kids_menu(parent: Control) -> void:
	# Botões grandes e coloridos (criança + toque) no canto inferior direito.
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	box.position = Vector2(-472, -452)
	box.custom_minimum_size = Vector2(448, 428)
	box.add_theme_constant_override("separation", 8)
	parent.add_child(box)
	kids_btn = Button.new()
	kids_btn.text = "MODO FAMÍLIA / KIDS"
	kids_btn.add_theme_font_size_override("font_size", 34)
	kids_btn.custom_minimum_size = Vector2(448, 74)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1.0, 0.45, 0.7)
	st.border_color = Color(1.0, 0.85, 0.2)
	st.set_border_width_all(4)
	st.set_corner_radius_all(22)
	kids_btn.add_theme_stylebox_override("normal", st)
	kids_btn.add_theme_stylebox_override("hover", st)
	kids_btn.add_theme_stylebox_override("pressed", st)
	kids_btn.pressed.connect(_start_kids)
	box.add_child(kids_btn)
	scenario_btn = Button.new()
	scenario_btn.add_theme_font_size_override("font_size", 26)
	scenario_btn.custom_minimum_size = Vector2(448, 52)
	scenario_btn.pressed.connect(func() -> void:
		scenario_idx = wrapi(scenario_idx + 1, 0, 3)
		_refresh_scenario_btn()
		_save_game())
	box.add_child(scenario_btn)
	var custom_row := HBoxContainer.new()
	custom_row.add_theme_constant_override("separation", 8)
	box.add_child(custom_row)
	for spec in [["Cor", "paint"], ["Adesivo", "sticker"], ["Rodas", "wheels"]]:
		var cb := Button.new()
		cb.text = spec[0]
		cb.add_theme_font_size_override("font_size", 23)
		cb.custom_minimum_size = Vector2(144, 52)
		var what: String = spec[1]
		cb.pressed.connect(func() -> void: _cycle_custom(what))
		custom_row.add_child(cb)
	quality_btn = Button.new()
	quality_btn.add_theme_font_size_override("font_size", 24)
	quality_btn.custom_minimum_size = Vector2(448, 48)
	quality_btn.pressed.connect(func() -> void:
		quality_idx = wrapi(quality_idx + 1, 0, 4)
		_apply_quality()
		_save_game())
	box.add_child(quality_btn)
	assist_btn = Button.new()
	assist_btn.add_theme_font_size_override("font_size", 24)
	assist_btn.custom_minimum_size = Vector2(448, 48)
	assist_btn.pressed.connect(func() -> void:
		assist_on = not assist_on
		_refresh_assist_btn()
		_save_game())
	box.add_child(assist_btn)
	var parental_btn := Button.new()
	parental_btn.text = "Área dos Pais"
	parental_btn.add_theme_font_size_override("font_size", 24)
	parental_btn.custom_minimum_size = Vector2(448, 48)
	parental_btn.pressed.connect(_open_parental)
	box.add_child(parental_btn)
	var note := Label.new()
	note.text = "Kids: sem compras/anúncios · save local · %d" % kids_coins_total
	note.add_theme_font_size_override("font_size", 19)
	note.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0))
	box.add_child(note)
	_refresh_assist_btn()
	_refresh_scenario_btn()
	_build_parental_panel(parent)

func _refresh_scenario_btn() -> void:
	if scenario_btn:
		scenario_btn.text = "Pista: " + SCENARIOS[scenario_idx]

func _cycle_custom(what: String) -> void:
	match what:
		"paint": kids_paint_idx = wrapi(kids_paint_idx + 1, -1, 7)
		"sticker": kids_sticker_idx = wrapi(kids_sticker_idx + 1, 0, 4)
		"wheels": kids_wheel_idx = wrapi(kids_wheel_idx + 1, 0, 3)
	_save_game()

func _refresh_assist_btn() -> void:
	if assist_btn:
		assist_btn.text = "Assistência de direção: " + ("LIGADA " if assist_on else "desligada")

func _build_kids_props() -> void:
	# Cenário ensolarado do modo Kids (visível só nele): poças brilhantes no
	# asfalto molhado, árvores/folhagem, flores, arcos arco-íris e rampas.
	kids_props = Node3D.new()
	kids_props.visible = false
	add_child(kids_props)
	var puddle := _mat(Color(0.45, 0.75, 1.0), 0.08, 0.55)
	var trunk := _mat(Color(0.35, 0.22, 0.12), 0.9)
	var leaf_mats := [_mat(Color(0.15, 0.6, 0.25), 0.85), _mat(Color(0.25, 0.75, 0.3), 0.85),
		_mat(Color(0.1, 0.5, 0.35), 0.85)]
	for i in 46:
		var t := _road_transform(rng.randf() * track_length)
		var p := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = rng.randf_range(1.6, 3.6)
		cyl.bottom_radius = cyl.top_radius
		cyl.height = 0.04
		cyl.material = puddle
		p.mesh = cyl
		p.transform = t.translated_local(Vector3(rng.randf_range(-7, 7), 0.1, rng.randf_range(-4, 4)))
		kids_props.add_child(p)
	for i in 90:
		var t := _road_transform(rng.randf() * track_length)
		var side := 1.0 if i % 2 == 0 else -1.0
		var base := t.translated_local(Vector3(side * rng.randf_range(16, 34), 0, rng.randf_range(-10, 10)))
		var trunk_mi := _box(kids_props, Vector3(0.55, 3.4, 0.55), Vector3.ZERO, trunk)
		trunk_mi.transform = base.translated_local(Vector3(0, 1.7, 0))
		for j in 3:
			var crown := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = rng.randf_range(1.7, 2.6)
			sm.height = sm.radius * 2.0
			sm.material = leaf_mats[j % leaf_mats.size()]
			crown.mesh = sm
			crown.transform = base.translated_local(Vector3(rng.randf_range(-1, 1), 4.4 + j * 0.9, rng.randf_range(-1, 1)))
			kids_props.add_child(crown)
		for j in 4:
			var flower := MeshInstance3D.new()
			var fm := SphereMesh.new()
			fm.radius = 0.28
			fm.height = 0.56
			fm.material = _mat(NEON_COLORS[(i + j) % NEON_COLORS.size()], 0.5, 0.0, 0.5)
			flower.mesh = fm
			flower.transform = base.translated_local(Vector3(rng.randf_range(-3, 3), 0.35, rng.randf_range(-3, 3)))
			kids_props.add_child(flower)
	# Arcos arco-íris sobre a pista.
	for k in 5:
		var t := _road_transform(track_length * (0.08 + k * 0.19))
		for band in 5:
			var arc := MeshInstance3D.new()
			var torus := TorusMesh.new()
			torus.inner_radius = 13.5 - band * 0.85
			torus.outer_radius = 14.3 - band * 0.85
			torus.material = _mat([Color(1, 0.25, 0.3), Color(1, 0.6, 0.1), Color(1, 0.9, 0.2),
				Color(0.25, 0.85, 0.4), Color(0.25, 0.55, 1.0)][band], 0.45, 0.0, 0.7)
			arc.mesh = torus
			arc.transform = t.translated_local(Vector3(0, 0.4, 0))
			kids_props.add_child(arc)
	_build_powerups()

func _build_powerups() -> void:
	# Moedas, bolhas de sabão, molas e ímã de moedas ao longo da pista + rampas.
	powerups.clear()
	var kinds := ["coin", "coin", "bubble", "coin", "spring", "coin", "magnet", "coin"]
	for i in 64:
		var kind: String = kinds[i % kinds.size()]
		var t := _road_transform(track_length * float(i) / 64.0 + 14.0)
		var node := Node3D.new()
		node.transform = t.translated_local(Vector3(sin(i * 1.7) * 5.5, 1.15, 0))
		match kind:
			"coin":
				var mi := MeshInstance3D.new()
				var cyl := CylinderMesh.new()
				cyl.top_radius = 0.75
				cyl.bottom_radius = 0.75
				cyl.height = 0.16
				cyl.material = _mat(Color(1.0, 0.8, 0.15), 0.25, 0.85, 1.2)
				mi.mesh = cyl
				mi.rotation.x = PI / 2.0
				node.add_child(mi)
			"bubble":
				var mi := MeshInstance3D.new()
				var sm := SphereMesh.new()
				sm.radius = 0.95
				sm.height = 1.9
				sm.material = _mat(Color(0.65, 0.9, 1.0, 0.35), 0.1, 0.2, 0.8)
				mi.mesh = sm
				node.add_child(mi)
			"spring":
				for j in 4:
					var mi := MeshInstance3D.new()
					var torus := TorusMesh.new()
					torus.inner_radius = 0.55
					torus.outer_radius = 0.85
					torus.material = _mat(Color(1.0, 0.4, 0.75), 0.4, 0.3, 0.7)
					mi.mesh = torus
					mi.rotation.x = PI / 2.0
					mi.position.y = -0.7 + j * 0.45
					node.add_child(mi)
			"magnet":
				var mi := MeshInstance3D.new()
				var torus := TorusMesh.new()
				torus.inner_radius = 0.55
				torus.outer_radius = 1.0
				torus.material = _mat(Color(0.95, 0.15, 0.2), 0.35, 0.4, 0.6)
				mi.mesh = torus
				node.add_child(mi)
				_box(node, Vector3(0.45, 0.7, 0.45), Vector3(-0.78, -0.55, 0), _mat(Color.WHITE, 0.4))
				_box(node, Vector3(0.45, 0.7, 0.45), Vector3(0.78, -0.55, 0), _mat(Color.WHITE, 0.4))
		kids_props.add_child(node)
		powerups.append({"kind": kind, "node": node, "taken": false,
			"home": node.position, "phase": rng.randf() * TAU})
	# Rampas coloridas para saltos com confetes (sem dano na aterrissagem).
	for k in 6:
		var t := _road_transform(track_length * (0.05 + k * 0.16))
		var ramp := _box(kids_props, Vector3(7.0, 0.35, 9.0), Vector3.ZERO,
			_mat([Color(1, 0.5, 0.15), Color(0.2, 0.8, 1.0), Color(1, 0.35, 0.7)][k % 3], 0.5, 0.0, 0.5))
		ramp.transform = t.translated_local(Vector3(0, 0.85, 0))
		ramp.rotate_object_local(Vector3.RIGHT, -0.21)
		powerups.append({"kind": "ramp", "node": ramp, "taken": false,
			"home": ramp.position, "phase": 0.0})

func _make_kids_car(def: Dictionary, paint: Color) -> Node3D:
	# Monster Truck / SUV simpático: pintura metálica vibrante, pneus grandes
	# com cravos, suspensão visível (molas), olhos expressivos e sorriso.
	# Visual alto, mas física com centro de gravidade baixo (não capota).
	var car := Node3D.new()
	var monster: bool = str(def.get("kind", "suv")) == "monster"
	var lift := 1.05 if monster else 0.42 if str(def.get("kind", "")) == "electric" else 0.62
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = paint
	body_mat.metallic = 0.65
	body_mat.roughness = 0.22
	var dark := _mat(Color(0.1, 0.1, 0.14), 0.5, 0.3)
	var glass := _mat(Color(0.55, 0.85, 1.0), 0.15, 0.4)
	var chrome := _mat(Color(0.85, 0.9, 0.95), 0.12, 1.0)
	_box(car, Vector3(2.25, 0.85, 4.7), Vector3(0, lift + 0.45, 0), body_mat)
	_box(car, Vector3(2.05, 0.95, 2.3), Vector3(0, lift + 1.25, 0.25), glass)
	_box(car, Vector3(2.15, 0.22, 2.45), Vector3(0, lift + 1.82, 0.25), body_mat)
	_box(car, Vector3(2.3, 0.5, 0.55), Vector3(0, lift + 0.25, -2.4), body_mat)
	_box(car, Vector3(0.55, 0.12, 4.75), Vector3(0, lift + 0.92, 0), _mat(Color.WHITE, 0.3, 0.4))
	# Olhos expressivos no para-brisa + sorriso no para-choque.
	for sx in [-0.52, 0.52]:
		var eye := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.34
		sm.height = 0.68
		sm.material = _mat(Color.WHITE, 0.25)
		eye.mesh = sm
		eye.position = Vector3(sx, lift + 1.38, -0.95)
		car.add_child(eye)
		var pupil := MeshInstance3D.new()
		var pm := SphereMesh.new()
		pm.radius = 0.16
		pm.height = 0.32
		pm.material = _mat(Color(0.05, 0.05, 0.1), 0.3)
		pupil.mesh = pm
		pupil.position = Vector3(sx, lift + 1.42, -1.26)
		car.add_child(pupil)
		var shine := MeshInstance3D.new()
		var shm := SphereMesh.new()
		shm.radius = 0.06
		shm.height = 0.12
		shm.material = _mat(Color.WHITE, 0.2, 0.0, 2.0)
		shine.mesh = shm
		shine.position = Vector3(sx + 0.07, lift + 1.52, -1.38)
		car.add_child(shine)
		# Bochecha rosada.
		var cheek := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = 0.2
		cm.height = 0.4
		cm.material = _mat(Color(1.0, 0.55, 0.7), 0.6)
		cheek.mesh = cm
		cheek.scale = Vector3(1, 0.7, 0.4)
		cheek.position = Vector3(sx * 1.75, lift + 0.62, -2.62)
		car.add_child(cheek)
	for i in 5:
		var ang := -0.7 + i * 0.35
		_box(car, Vector3(0.22, 0.14, 0.1), Vector3(sin(ang) * 0.85, lift + 0.28 - cos(ang) * 0.22, -2.7),
			_mat(Color(0.08, 0.08, 0.12), 0.5))
	# Luzes do teto coloridas + bandeirinha.
	for i in 4:
		_box(car, Vector3(0.32, 0.22, 0.22), Vector3(-0.75 + i * 0.5, lift + 2.02, -0.75),
			_mat(NEON_COLORS[i % NEON_COLORS.size()], 0.35, 0.0, 2.2))
	_box(car, Vector3(0.06, 1.1, 0.06), Vector3(0.95, lift + 2.3, 1.9), chrome)
	_box(car, Vector3(0.75, 0.45, 0.05), Vector3(1.32, lift + 2.65, 1.9),
		_mat(Color(0.15, 0.8, 0.35), 0.6, 0.0, 0.4))
	# Faróis simpáticos + lanternas.
	for sx in [-0.8, 0.8]:
		_box(car, Vector3(0.5, 0.3, 0.12), Vector3(sx, lift + 0.55, -2.7),
			_mat(Color(1.0, 0.95, 0.7), 0.25, 0.0, 3.0))
		_box(car, Vector3(0.5, 0.26, 0.12), Vector3(sx, lift + 0.6, 2.42),
			_mat(Color(1.0, 0.2, 0.3), 0.25, 0.0, 2.2))
	# Rodas grandes com cravos + suspensão visível (amortecedor + mola).
	var wheels: Array[Node3D] = []
	var tire := _mat(Color(0.04, 0.04, 0.06), 0.9)
	var wr: float = (0.78 if monster else 0.56) * [0.88, 1.0, 1.18][kids_wheel_idx]
	for wp in [Vector3(-1.12, wr, -1.55), Vector3(1.12, wr, -1.55),
			Vector3(-1.12, wr, 1.6), Vector3(1.12, wr, 1.6)]:
		var pivot := Node3D.new()
		pivot.position = wp
		car.add_child(pivot)
		var tire_mi := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = wr * 0.55
		torus.outer_radius = wr
		torus.material = tire
		tire_mi.mesh = torus
		tire_mi.rotation.y = PI / 2.0
		pivot.add_child(tire_mi)
		for tread in 12:
			var a := tread * TAU / 12.0
			var block := _box(pivot, Vector3(0.42, 0.18, 0.3),
				Vector3(0, sin(a) * wr, cos(a) * wr), tire)
			block.rotation.x = -a
		var hub := MeshInstance3D.new()
		var hc := CylinderMesh.new()
		hc.top_radius = wr * 0.42
		hc.bottom_radius = wr * 0.42
		hc.height = 0.46
		hc.material = chrome
		hub.mesh = hc
		hub.rotation.z = PI / 2.0
		pivot.add_child(hub)
		wheels.append(pivot)
		# Suspensão: braço + mola helicoidal visível até a carroceria.
		var sx := signf(wp.x)
		var arm := _box(car, Vector3(0.85, 0.14, 0.2), Vector3(wp.x - sx * 0.45, wr + 0.1, wp.z), dark)
		arm.rotation.z = sx * 0.35
		for j in 4:
			var coil := MeshInstance3D.new()
			var ct := TorusMesh.new()
			ct.inner_radius = 0.16
			ct.outer_radius = 0.26
			ct.material = _mat(Color(1.0, 0.75, 0.15), 0.35, 0.7)
			coil.mesh = ct
			coil.rotation.x = PI / 2.0
			coil.position = Vector3(wp.x - sx * 0.55, wr + 0.3 + j * 0.24, wp.z)
			car.add_child(coil)
	car.set_meta("wheels", wheels)
	# Adesivo personalizável nas portas + faixa neon do elétrico futurista.
	for sx in [-1.16, 1.16]:
		match kids_sticker_idx:
			0:
				var star := _box(car, Vector3(0.06, 0.62, 0.62), Vector3(sx, lift + 0.55, 0.2), _mat(Color(1, 0.85, 0.15), 0.4, 0.3, 0.8))
				star.rotation.x = PI / 4.0
			1:
				for dx in [-0.18, 0.18]:
					var lobe := MeshInstance3D.new()
					var lm := SphereMesh.new()
					lm.radius = 0.24
					lm.height = 0.48
					lm.material = _mat(Color(1, 0.35, 0.6), 0.45, 0.0, 0.6)
					lobe.mesh = lm
					lobe.scale = Vector3(0.3, 1, 1)
					lobe.position = Vector3(sx, lift + 0.72, 0.2 + dx)
					car.add_child(lobe)
				var tip := _box(car, Vector3(0.06, 0.5, 0.5), Vector3(sx, lift + 0.38, 0.2), _mat(Color(1, 0.35, 0.6), 0.45, 0.0, 0.6))
				tip.rotation.x = PI / 4.0
			2:
				var bolt1 := _box(car, Vector3(0.06, 0.75, 0.3), Vector3(sx, lift + 0.62, 0.12), _mat(Color(1, 0.9, 0.15), 0.35, 0.3, 1.0))
				bolt1.rotation.x = 0.5
				var bolt2 := _box(car, Vector3(0.06, 0.65, 0.28), Vector3(sx, lift + 0.35, 0.34), _mat(Color(1, 0.9, 0.15), 0.35, 0.3, 1.0))
				bolt2.rotation.x = 0.5
			_:
				for band in 3:
					var arc := MeshInstance3D.new()
					var tm := TorusMesh.new()
					tm.inner_radius = 0.34 - band * 0.1
					tm.outer_radius = 0.44 - band * 0.1
					tm.material = _mat([Color(1, 0.3, 0.4), Color(1, 0.85, 0.2), Color(0.3, 0.6, 1)][band], 0.45, 0.0, 0.7)
					arc.mesh = tm
					arc.rotation.y = PI / 2.0
					arc.position = Vector3(sx, lift + 0.45, 0.2)
					car.add_child(arc)
	if str(def.get("kind", "")) == "electric":
		for sx in [-1.14, 1.14]:
			_box(car, Vector3(0.05, 0.14, 4.2), Vector3(sx, lift + 0.18, 0), _mat(Color(0.2, 0.95, 1.0), 0.3, 0.2, 2.4))
	# Turbo arco-íris: cones coloridos + rastro de partículas arco-íris.
	var flames: Array[Node3D] = []
	for i in 3:
		var flame := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.03
		cone.bottom_radius = 0.2
		cone.height = 1.7
		cone.material = _mat([Color(1, 0.3, 0.4), Color(1, 0.85, 0.2), Color(0.3, 0.7, 1.0)][i], 0.3, 0.0, 3.5)
		flame.mesh = cone
		flame.position = Vector3(-0.55 + i * 0.55, lift + 0.3, 3.2)
		flame.rotation.x = -PI / 2.0
		flame.visible = false
		car.add_child(flame)
		flames.append(flame)
	car.set_meta("flames", flames)
	var trail := _make_rainbow_particles(90)
	trail.position = Vector3(0, lift + 0.35, 2.6)
	trail.emitting = false
	car.add_child(trail)
	car.set_meta("rainbow_trail", trail)
	# Poeirinha simpática dos pneus.
	var spray := GPUParticles3D.new()
	spray.amount = 40
	spray.lifetime = 0.7
	spray.local_coords = false
	var spm := ParticleProcessMaterial.new()
	spm.direction = Vector3(0, 0.5, 1)
	spm.spread = 26.0
	spm.initial_velocity_min = 2.0
	spm.initial_velocity_max = 5.0
	spm.gravity = Vector3(0, -2.0, 0)
	spray.process_material = spm
	var puff := SphereMesh.new()
	puff.radius = 0.12
	puff.height = 0.24
	puff.material = _mat(Color(0.95, 0.88, 0.7, 0.35), 0.6)
	spray.draw_pass_1 = puff
	spray.position = Vector3(0, 0.3, 2.3)
	car.add_child(spray)
	car.set_meta("spray", spray)
	# Bolha de sabão protetora (power-up).
	var bubble := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 2.6
	bm.height = 5.2
	bm.material = _mat(Color(0.7, 0.92, 1.0, 0.16), 0.1, 0.2, 0.12)
	bubble.mesh = bm
	bubble.position = Vector3(0, lift + 0.8, 0)
	bubble.visible = false
	car.add_child(bubble)
	car.set_meta("bubble_shield", bubble)
	var under := OmniLight3D.new()
	under.visible = false
	car.add_child(under)
	car.set_meta("underglow", under)
	return car

func _make_rainbow_particles(amount: int) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = maxi(8, int(amount * float(quality.get("particles", 0.75))))
	p.lifetime = 0.85
	p.local_coords = false
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 0.25, 1)
	pm.spread = 20.0
	pm.initial_velocity_min = 4.0
	pm.initial_velocity_max = 9.0
	pm.gravity = Vector3(0, 1.5, 0)
	pm.scale_min = 0.7
	pm.scale_max = 1.4
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0.3, 0.4))
	grad.add_point(0.35, Color(1, 0.85, 0.2))
	grad.add_point(0.65, Color(0.3, 0.9, 0.45))
	grad.set_color(1, Color(0.35, 0.55, 1.0, 0.0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = grad
	pm.color_ramp = ramp
	p.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(0.22, 0.22)
	var qmat := StandardMaterial3D.new()
	qmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qmat.vertex_color_use_as_albedo = true
	qmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	quad.material = qmat
	p.draw_pass_1 = quad
	return p

func _confetti_burst(pos: Vector3) -> void:
	var p := _make_rainbow_particles(70)
	p.one_shot = true
	p.explosiveness = 0.92
	p.lifetime = 1.15
	var pm := p.process_material as ParticleProcessMaterial
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 55.0
	pm.initial_velocity_min = 5.0
	pm.initial_velocity_max = 11.0
	pm.gravity = Vector3(0, -7.0, 0)
	p.position = pos + Vector3(0, 1.2, 0)
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.6).timeout.connect(p.queue_free)

func _start_kids() -> void:
	kids_mode = true
	mode = "kids"
	kids_coins = 0
	magnet_timer = 0.0
	bubble_timer = 0.0
	player_vy = 0.0
	player_airborne = false
	# Troca para Monster Truck/SUV simpático (pela escolha da garagem).
	var old: Node3D = player.node
	old.queue_free()
	var def: Dictionary = KIDS_DEFS[tuning.car % KIDS_DEFS.size()]
	var node := _make_kids_car(def, def.color if kids_paint_idx < 0 else _paint_color(kids_paint_idx))
	add_child(node)
	player.node = node
	player.def = def
	player.vel = Vector3.ZERO
	player.nitro = 1.0
	# Mundo ensolarado e amigável; rivais/tráfego somem (sem competição).
	for r in rivals:
		(r.node as Node3D).visible = false
	for t in traffic:
		(t.node as Node3D).visible = false
	kids_props.visible = true
	for pu in powerups:
		pu.taken = false
		(pu.node as Node3D).visible = true
		(pu.node as Node3D).position = pu.home
	if rain:
		rain.emitting = false
	if world_env:
		world_env.background_color = Color(0.42, 0.72, 0.98)
		world_env.ambient_light_color = Color(0.85, 0.9, 1.0)
		world_env.ambient_light_energy = 0.72
		world_env.tonemap_exposure = 0.82
		world_env.fog_density = 0.0011
		world_env.fog_light_color = Color(0.75, 0.85, 0.98)
		world_env.glow_intensity = 0.25
	if sun:
		sun.light_color = Color(1.0, 0.94, 0.8)
		sun.light_energy = 1.05
		sun.rotation_degrees = Vector3(-55, -35, 0)
	_show_garage(false)
	race_started = true
	countdown = 0.0
	finished = false
	lap = 1
	player_progress = 0.0
	_place_on_grid(player, 0, -4.5)
	_apply_scenario()
	hud_msg.text = "PASSEIO LIVRE — %s\nSem cronômetro! Colete moedas · H = buzina " % SCENARIOS[scenario_idx]
	get_tree().create_timer(3.2).timeout.connect(func() -> void:
		if kids_mode:
			hud_msg.text = "")
	engine_audio.play()

func _exit_kids_visuals() -> void:
	for r in rivals:
		(r.node as Node3D).visible = true
	for t in traffic:
		(t.node as Node3D).visible = true
	if kids_props:
		kids_props.visible = false
	if rain:
		rain.emitting = true
	if world_env:
		world_env.background_color = Color(0.04, 0.06, 0.13)
		world_env.ambient_light_color = Color(0.34, 0.4, 0.58)
		world_env.fog_light_color = Color(0.07, 0.1, 0.2)
	if world_env:
		world_env.tonemap_exposure = 1.12
	_apply_quality()
	_rebuild_player_car()
	_save_game()

func _update_kids_physics(delta: float, vel: Vector3) -> void:
	var node: Node3D = player.node
	var speed := vel.length()
	# Rampas: salto alegre com confetes.
	if not player_airborne and speed > 9.0:
		for pu in powerups:
			if pu.kind == "ramp" and node.position.distance_to(pu.home) < 4.6:
				player_vy = 8.5 + speed * 0.16
				player_airborne = true
				_confetti_burst(node.position)
				break
	if player_airborne:
		player_vy -= 22.0 * delta
		node.position.y += player_vy * delta
		if node.position.y <= 0.05:
			node.position.y = 0.05
			player_vy = 0.0
			player_airborne = false
			_confetti_burst(node.position)  # aterrissagem macia, sem dano
	else:
		node.position.y = 0.05
	if bubble_timer > 0.0:
		bubble_timer -= delta
	if magnet_timer > 0.0:
		magnet_timer -= delta
	var shield := node.get_meta("bubble_shield") as Node3D
	if shield:
		shield.visible = bubble_timer > 0.0

func _update_powerups(delta: float) -> void:
	var node: Node3D = player.node
	for pu in powerups:
		if pu.kind == "ramp" or pu.taken:
			continue
		var pn := pu.node as Node3D
		pn.rotate_y(delta * 2.4)
		pn.position.y = pu.home.y + sin(Time.get_ticks_msec() / 420.0 + pu.phase) * 0.22
		var dist := node.position.distance_to(pn.position)
		# Ímã de moedas: moedas voam até o carro.
		if pu.kind == "coin" and magnet_timer > 0.0 and dist < 20.0 and dist > 0.1:
			pn.position = pn.position.move_toward(node.position + Vector3(0, 1.2, 0), delta * 26.0)
			dist = node.position.distance_to(pn.position)
		if dist < 3.1:
			pu.taken = true
			pn.visible = false
			match pu.kind:
				"coin":
					kids_coins += 1
					kids_coins_total += 1
					_confetti_burst(pn.position)
					_save_game()
				"bubble":
					bubble_timer = 12.0
					hud_msg.text = "Bolha de sabão protetora!"
					_confetti_burst(pn.position)
				"spring":
					player_vy = 13.0
					player_airborne = true
					hud_msg.text = "Mola! Uhuuu!"
					_confetti_burst(pn.position)
				"magnet":
					magnet_timer = 14.0
					hud_msg.text = "Ímã de moedas ligado!"
					_confetti_burst(pn.position)
			if pu.kind != "coin":
				get_tree().create_timer(1.8).timeout.connect(func() -> void:
					if kids_mode:
						hud_msg.text = "")

func _apply_scenario() -> void:
	# 3 pistas do Modo Família: muda céu/sol/neblina/clima do mesmo mundo.
	if not world_env:
		return
	match scenario_idx:
		0:  # Estrada da Praia
			world_env.background_color = Color(0.42, 0.72, 0.98)
			world_env.fog_light_color = Color(0.78, 0.88, 0.98)
			world_env.ambient_light_color = Color(0.9, 0.92, 1.0)
			if sun:
				sun.light_color = Color(1.0, 0.94, 0.8)
				sun.light_energy = 1.45
		1:  # Parque da Floresta
			world_env.background_color = Color(0.55, 0.82, 0.72)
			world_env.fog_light_color = Color(0.62, 0.85, 0.68)
			world_env.ambient_light_color = Color(0.8, 0.95, 0.82)
			if sun:
				sun.light_color = Color(0.95, 1.0, 0.85)
				sun.light_energy = 1.3
		_:  # Cidade do Futuro
			world_env.background_color = Color(0.45, 0.5, 0.95)
			world_env.fog_light_color = Color(0.65, 0.65, 0.98)
			world_env.ambient_light_color = Color(0.85, 0.85, 1.0)
			world_env.glow_intensity = 0.6
			if sun:
				sun.light_color = Color(0.9, 0.92, 1.0)
				sun.light_energy = 1.35

func _honk() -> void:
	# Buzina alegre do Passeio Livre (som sintetizado, sem arquivo externo).
	if horn_player == null:
		horn_player = AudioStreamPlayer.new()
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_8_BITS
		wav.mix_rate = 22050
		var data := PackedByteArray()
		for i in int(22050 * 0.38):
			var t := float(i) / 22050.0
			var v := sin(t * TAU * 523.0) * 0.6 + sin(t * TAU * 659.0) * 0.4
			data.append(int(128.0 + v * 90.0 * (1.0 - t / 0.38)))
		wav.data = data
		horn_player.stream = wav
		add_child(horn_player)
	horn_player.play()
	_confetti_burst((player.node as Node3D).position)
	hud_msg.text = "Bi-bi! "
	get_tree().create_timer(1.2).timeout.connect(func() -> void:
		if kids_mode:
			hud_msg.text = "")

func _build_parental_panel(parent: Control) -> void:
	# Área dos Pais com conta de matemática (controle parental simples):
	# sem compras/anúncios no jogo; aqui só ajustes e apagar o save.
	parental_panel = PanelContainer.new()
	parental_panel.set_anchors_preset(Control.PRESET_CENTER)
	parental_panel.position = Vector2(-260, -210)
	parental_panel.custom_minimum_size = Vector2(520, 420)
	parental_panel.visible = false
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.98, 0.97, 0.94, 0.98)
	st.border_color = Color(0.35, 0.65, 0.45)
	st.set_border_width_all(4)
	st.set_corner_radius_all(20)
	st.set_content_margin_all(22)
	parental_panel.add_theme_stylebox_override("panel", st)
	parent.add_child(parental_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	parental_panel.add_child(box)
	var title := Label.new()
	title.text = "Área dos Pais"
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.15, 0.3, 0.2))
	box.add_child(title)
	parental_msg = Label.new()
	parental_msg.add_theme_font_size_override("font_size", 24)
	parental_msg.add_theme_color_override("font_color", Color(0.2, 0.2, 0.25))
	parental_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(parental_msg)
	parental_input = LineEdit.new()
	parental_input.placeholder_text = "Resposta"
	parental_input.add_theme_font_size_override("font_size", 30)
	parental_input.custom_minimum_size = Vector2(0, 58)
	box.add_child(parental_input)
	var confirm := Button.new()
	confirm.text = "Confirmar"
	confirm.add_theme_font_size_override("font_size", 28)
	confirm.custom_minimum_size = Vector2(0, 56)
	confirm.pressed.connect(_check_parental)
	box.add_child(confirm)
	var tilt_btn := Button.new()
	tilt_btn.text = "Inclinação (volante): ligar/desligar"
	tilt_btn.add_theme_font_size_override("font_size", 23)
	tilt_btn.custom_minimum_size = Vector2(0, 50)
	tilt_btn.pressed.connect(func() -> void:
		tilt_on = not tilt_on
		_save_game()
		parental_msg.text = "Inclinação " + ("LIGADA" if tilt_on else "desligada") + ".")
	box.add_child(tilt_btn)
	var reset_btn := Button.new()
	reset_btn.text = "Apagar progresso salvo"
	reset_btn.add_theme_font_size_override("font_size", 23)
	reset_btn.custom_minimum_size = Vector2(0, 50)
	reset_btn.pressed.connect(func() -> void:
		kids_coins_total = 0
		_save_game()
		parental_msg.text = "Progresso apagado.")
	box.add_child(reset_btn)
	var close_btn := Button.new()
	close_btn.text = "Fechar"
	close_btn.add_theme_font_size_override("font_size", 26)
	close_btn.custom_minimum_size = Vector2(0, 52)
	close_btn.pressed.connect(func() -> void: parental_panel.visible = false)
	box.add_child(close_btn)

func _open_parental() -> void:
	var a := rng.randi_range(6, 14)
	var b := rng.randi_range(5, 12)
	parental_answer = a + b
	parental_input.text = ""
	parental_msg.text = "Para entrar, um adulto resolve: quanto é %d + %d?" % [a, b]
	parental_panel.visible = true

func _check_parental() -> void:
	if parental_input.text.strip_edges() == str(parental_answer):
		parental_msg.text = "Bem-vindo! Ajustes abaixo. O Modo Família não tem compras, anúncios nem chat."
	else:
		parental_msg.text = "Ops, tente de novo. "
