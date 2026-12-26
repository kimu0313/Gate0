extends Node3D
## Root of a playable part of the story (Game.chapter): builds the terminal (the office and the corridors round it),
## the player, the UI and the story director, then runs the part.

var atmosphere: Atmosphere
var terminal: Terminal
var player: Player
var ui: GameUI
var director: StoryDirector


func _ready() -> void:
	atmosphere = Atmosphere.new()
	add_child(atmosphere)
	atmosphere.setup("night")
	terminal = Terminal.new()
	terminal.name = "Terminal"
	add_child(terminal)
	terminal.build()
	player = Player.new()
	player.name = "Player"
	player.terminal = terminal
	add_child(player)
	player.teleport(terminal.spawns.office)
	ui = GameUI.new()
	add_child(ui)
	director = StoryDirector.new()
	add_child(director)
	director.setup(self)
	ui.bind(player, director)
	for tool in [["--level-shots", "level_shots"], ["--level-plan", "level_plan"],
			["--office", "lounge_walk"], ["--maze", "lounge_walk"], ["--b1", "lounge_walk"], ["--arrivals", "lounge_walk"],
			["--office-plan", "office_plan"], ["--b1-plan", "b1_plan"], ["--guide-shots", "guide_shots"], ["--bake-level", "level_bake"],
			["--walk-shots", "walk_shots"], ["--perf-probe", "perf_probe"]]:
		if OS.get_cmdline_user_args().has(tool[0]):
			_debug_tool(tool[1], true)
			return
	for tool in [["--zfight-audit", "zfight_audit"],
			["--label-audit", "label_audit"], ["--reach-audit", "reach_audit"], ["--storytest", "story_test"],
			["--lift-test", "lift_test"]]:
		if OS.get_cmdline_user_args().has(tool[0]):
			_debug_tool(tool[1], false)
			return
	_begin()


## Debug and look-dev tools (scripts/debug): each gets the world (`world`, or `level`/`player` for the level tools).
func _debug_tool(file: String, lift_fade: bool) -> void:
	var t = load("res://scripts/debug/%s.gd" % file).new()
	for prop in [["world", self], ["level", terminal], ["player", player]]:
		if prop[0] in t:
			t.set(prop[0], prop[1])
	add_child(t)
	if lift_fade:
		ui.fade_to(0.0, 0.01)


func _begin() -> void:
	Game.grab_mouse()
	Snd.set_music("", 1.0)
	Snd.set_scatter(false)
	await get_tree().process_frame
	director.start()
