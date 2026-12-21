extends RefCounted
## InputManager unificado — teclado, gamepad, toque (botões grandes que
## pressionam as mesmas ações) e inclinação/giroscópio no mobile.
## Equivalente ao Enhanced Input (UE5) / Input System (Unity) / eventos
## de teclado+touch+gamepad da versão Web (Three.js).

## Devolve {throttle, brake, steer (-1 dir .. +1 esq), nitro, handbrake}.
static func drive_input(tilt_enabled: bool) -> Dictionary:
	var throttle := Input.get_action_strength("accelerate")
	var brake := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("steer_left") \
		- Input.get_action_strength("steer_right")
	var nitro := Input.is_action_pressed("nitro")
	var handbrake := Input.is_action_pressed("handbrake")
	# Gamepad: analógico esquerdo dirige, gatilhos aceleram/freiam,
	# A acelera, B freia, X/Y turbo arco-íris/nitro, ombro = drift.
	if Input.get_connected_joypads().size() > 0:
		var axis := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
		if absf(axis) > 0.15:
			steer = clampf(-axis, -1.0, 1.0)
		throttle = maxf(throttle, Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT))
		brake = maxf(brake, Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT))
		if Input.is_joy_button_pressed(0, JOY_BUTTON_A):
			throttle = 1.0
		if Input.is_joy_button_pressed(0, JOY_BUTTON_B):
			brake = 1.0
		nitro = nitro or Input.is_joy_button_pressed(0, JOY_BUTTON_X) \
			or Input.is_joy_button_pressed(0, JOY_BUTTON_Y)
		handbrake = handbrake or Input.is_joy_button_pressed(0, JOY_BUTTON_RIGHT_SHOULDER)
	# Inclinação: virar o celular como volante (só se não houver direção manual).
	if tilt_enabled and absf(steer) < 0.05:
		var accel := Input.get_accelerometer()
		if accel.length() > 0.1:
			steer = clampf(-accel.x / 4.5, -1.0, 1.0)
	return {"throttle": clampf(throttle, 0.0, 1.0), "brake": clampf(brake, 0.0, 1.0),
		"steer": clampf(steer, -1.0, 1.0), "nitro": nitro, "handbrake": handbrake}
