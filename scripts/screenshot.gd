extends SceneTree
## Teste visual v1.1.0: abertura, garagem Kids e Passeio Livre (coleta moeda).
func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	print("SHOT ", path, " size=", img.get_size(), " err=", img.save_png(path))

func _init() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1.0).timeout
	await _shot("res://screenshots/v110-abertura.png")
	await create_timer(2.4).timeout
	await _shot("res://screenshots/v110-garagem.png")
	main.scenario_idx = 0
	main._cycle_custom("paint")
	main._cycle_custom("sticker")
	main._start_kids()
	# Teleporta para perto da primeira moeda para provar coleta/power-up.
	for pu in main.powerups:
		if pu.kind == "coin":
			(main.player.node as Node3D).position = pu.home + Vector3(0, -1.1, 6)
			break
	Input.action_press("accelerate")
	Input.action_press("nitro")
	await create_timer(2.2).timeout
	main._honk()
	await create_timer(0.35).timeout
	await _shot("res://screenshots/v110-kids.png")
	Input.action_release("accelerate")
	Input.action_release("nitro")
	print("KIDS_STATE coins=", main.kids_coins, " kids=", main.kids_mode,
		" scenario=", main.SCENARIOS[main.scenario_idx],
		" quality=", main.quality.get("name", "?"),
		" assist=", main.assist_on, " pos=", (main.player.node as Node3D).position)
	print("SCREENSHOTS_OK")
	quit()
