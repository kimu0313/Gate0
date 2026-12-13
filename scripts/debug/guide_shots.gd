extends Node
## Debug: `godot --path . res://scenes/game.tscn -- --skip-boot --guide-shots <dir>` (windowed) opens the guidelines
## folder (GameUI.open_guide → GuideView) — first without the guidelines in it (guide_ko_noguide.png) — in Korean,
## English and Japanese and saves guide_ko/en/ja.png; then, in
## Korean with three sample photos (frames of the game) and a sample material, its other spreads turned to:
## guide_ko_photos.png and guide_ko_materials.png (and the empty ones first: guide_ko_photos_empty.png,
## guide_ko_materials_empty.png). The samples are taken out again; then it quits.

var world: Node3D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	var out: String = args[args.find("--guide-shots") + 1]
	DirAccess.make_dir_recursive_absolute(out)
	var keep := TranslationServer.get_locale()
	await get_tree().create_timer(1.5).timeout
	# the file as the manager hands it over (the guidelines not in it yet), then with them
	var had_guide := Game.has_item("guide")
	Game.remove_item("guide")
	TranslationServer.set_locale("ko")
	await _shot(out, "guide_ko_noguide", 0)
	Game.add_item("guide")
	for lang in ["ko", "en", "ja"]:
		TranslationServer.set_locale(lang)
		await _shot(out, "guide_%s" % lang, 0)
	TranslationServer.set_locale("ko")
	await _shot(out, "guide_ko_photos_empty", 1)
	await _shot(out, "guide_ko_materials_empty", 2)
	# samples: three frames of the game as photos, one note
	var photos0 := Game.photos.duplicate()
	var mats0 := Game.materials.duplicate()
	for k in 3:
		world.player.rotation.y += 0.9
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.resize(640, int(640.0 * img.get_height() / img.get_width()))
		Game.photos.append(img)
	Game.add_material("관리실 메모", "4층 복도 끝 엘리베이터는 자정 이후 운행하지 않는다. 운행 중이라면 타지 말 것.")
	# what B1 files there: the control room's printout and the storage room's duty log (the longest pieces)
	Game.add_material(BaggageStory.MOVE_TITLE, BaggageStory.MOVE_BODY)
	Game.add_material(BaggageStory.LOG_TITLE, BaggageStory.LOG_BODY)
	await _shot(out, "guide_ko_photos", 1)
	await _shot(out, "guide_ko_materials", 2)
	Game.photos.assign(photos0)
	Game.materials = mats0
	if not had_guide:
		Game.remove_item("guide")
	TranslationServer.set_locale(keep)
	get_tree().quit()


## Opens the folder, turns it to spread `page` and saves `name`.png.
func _shot(out: String, name: String, page: int) -> void:
	var g: GuideView = world.ui._guide_art
	g.page = 0
	world.ui.open_guide()
	await get_tree().create_timer(0.5).timeout
	for k in page:
		g.turn(1)
		await get_tree().create_timer(0.4).timeout
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("guide shot: ", name)
	world.ui.close_guide()
	await get_tree().create_timer(0.4).timeout
