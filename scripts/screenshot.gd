extends SceneTree
## Teste visual v1.0.1: abertura (logo), garagem (foto do piloto) e corrida.
func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var err := img.save_png(path)
	print("SHOT ", path, " size=", img.get_size(), " err=", err)

func _init() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main: Node = scene.instantiate()
	root.add_child(main)
	await create_timer(1.0).timeout
	await _shot("res://screenshots/v101-abertura.png")
	await create_timer(2.4).timeout
	await _shot("res://screenshots/v101-garagem.png")
	main._start_race()
	main.countdown = 0.0
	Input.action_press("accelerate")
	await create_timer(1.9).timeout
	await _shot("res://screenshots/v101-corrida.png")
	Input.action_release("accelerate")
	print("SCREENSHOTS_OK")
	quit()
