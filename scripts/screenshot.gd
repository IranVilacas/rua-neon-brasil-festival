extends SceneTree
## Renderiza frames da garagem e da corrida e salva PNGs (uso: --script).
func _init() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main: Node = scene.instantiate()
	root.add_child(main)
	await create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://screenshots/garagem.png")
	main._start_race()
	main.countdown = 0.0
	Input.action_press("accelerate")
	Input.action_press("nitro")
	await create_timer(4.5).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://screenshots/corrida.png")
	Input.action_release("accelerate")
	Input.action_release("nitro")
	print("SCREENSHOTS_OK")
	quit()
