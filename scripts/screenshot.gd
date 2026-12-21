extends SceneTree
## Teste visual v1.2.0: abertura, garagem e corrida noturna realista.
func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	print("SHOT ", path, " size=", img.get_size(), " err=", img.save_png(path))

func _init() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1.0).timeout
	await _shot("res://screenshots/v120-abertura.png")
	await create_timer(2.4).timeout
	await _shot("res://screenshots/v120-garagem.png")
	main.mode = "corrida"
	main._start_race()
	main.countdown = 0.0
	Input.action_press("accelerate")
	await create_timer(3.2).timeout
	Input.action_press("nitro")
	await create_timer(1.2).timeout
	await _shot("res://screenshots/v120-corrida.png")
	Input.action_release("accelerate")
	Input.action_release("nitro")
	var vel: Vector3 = main.player.vel
	print("RACE_STATE speed_kmh=", int(vel.length() * 3.6),
		" quality=", main.quality.get("name", "?"),
		" pos=", (main.player.node as Node3D).position)
	print("SCREENSHOTS_OK")
	quit()
