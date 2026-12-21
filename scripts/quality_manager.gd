extends RefCounted
## QualityManager — presets gráficos adaptativos (equivalente ao
## QualityManager/Scalability do UE5 e aos Quality Settings/URP do Unity).
## PC: Ultra/Alto. Mobile: Balanced (=Médio) / Performance (=Otimizado, alvo 60 FPS).
## Nunca usa Forward+/Vulkan no Android: Compatibility/OpenGL evita a tela preta.

const PRESETS: Array[Dictionary] = [
	{"name": "Ultra (PC)", "glow": 0.8, "fog": 0.0012, "shadows": true,
		"rain": 2600, "particles": 1.0, "msaa": 3, "scale3d": 1.0, "lights": 1.0},
	{"name": "Alto (PC)", "glow": 0.55, "fog": 0.002, "shadows": true,
		"rain": 1600, "particles": 0.75, "msaa": 2, "scale3d": 1.0, "lights": 0.8},
	{"name": "Balanced (Mobile)", "glow": 0.4, "fog": 0.0025, "shadows": false,
		"rain": 700, "particles": 0.5, "msaa": 2, "scale3d": 0.85, "lights": 0.55},
	{"name": "Performance (Mobile)", "glow": 0.15, "fog": 0.003, "shadows": false,
		"rain": 250, "particles": 0.3, "msaa": 0, "scale3d": 0.7, "lights": 0.35},
]

static func default_index(is_mobile: bool) -> int:
	return 2 if is_mobile else 1

static func preset_name(index: int) -> String:
	return str(PRESETS[clampi(index, 0, PRESETS.size() - 1)].name)

## Aplica o preset ao ambiente/sol/viewport e devolve os ajustes para o jogo
## usar em partículas/chuva. `viewport` pode ser null em testes.
static func apply_preset(index: int, env: Environment, sun: DirectionalLight3D,
		viewport: Viewport) -> Dictionary:
	var p: Dictionary = PRESETS[clampi(index, 0, PRESETS.size() - 1)]
	if env:
		env.glow_enabled = float(p.glow) > 0.0
		env.glow_intensity = float(p.glow)
		env.fog_density = float(p.fog)
	if sun:
		sun.shadow_enabled = bool(p.shadows)
	if viewport:
		# MSAA só faz sentido com escala 3D; Performance desliga os dois (60 FPS).
		viewport.msaa_3d = int(p.msaa) as Viewport.MSAA
		viewport.scaling_3d_scale = float(p.scale3d)
	return p
