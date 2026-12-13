extends SceneTree
## Renders a prop mesh made by tools/make_prop_model.gd from four sides (front = -Z, the way it faces in the game, right,
## back, top) into one png. Windowed (it draws):
##   godot --path . --resolution 1200x300 --script res://tools/preview_prop.gd -- <name> <out.png>

var _name: String
var _out: String
var _cam: Camera3D
var _frames := 0
var _shots: Array[Image] = []
var _views := []
var _r := 1.0


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	_name = args[0]
	_out = args[1]
	var root := Node3D.new()
	get_root().add_child(root)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.35, 0.36, 0.38)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.6, 0.6, 0.62)
	env.environment.ambient_light_energy = 0.6
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-50), deg_to_rad(-35), 0)
	sun.light_energy = 1.6
	root.add_child(sun)
	var mi := MeshInstance3D.new()
	mi.mesh = load("res://assets/models/props/%s_mesh.res" % _name)
	mi.material_override = ManagerModel.material_for("res://assets/models/props/" + _name + "_%s.jpg")
	root.add_child(mi)
	var ab := mi.mesh.get_aabb()
	print(_name, " aabb ", ab)
	_r = ab.size.length() * 0.85
	var c := ab.get_center()
	for d: Vector3 in [Vector3(0, 0.35, -1), Vector3(1, 0.35, 0), Vector3(0, 0.35, 1), Vector3(0.01, 1, 0.01)]:
		_views.append([c + d.normalized() * _r * 1.6, c])
	_cam = Camera3D.new()
	_cam.fov = 40.0
	root.add_child(_cam)
	_place(0)


func _place(i: int) -> void:
	_cam.position = _views[i][0]
	_cam.look_at(_views[i][1])


func _process(_dt: float) -> bool:
	_frames += 1
	if _frames % 6 != 0:
		return false
	_shots.append(get_root().get_texture().get_image())
	if _shots.size() < _views.size():
		_place(_shots.size())
		return false
	var w := _shots[0].get_width()
	var h := _shots[0].get_height()
	var tile := Image.create(w * _shots.size(), h, false, _shots[0].get_format())
	for k in _shots.size():
		tile.blit_rect(_shots[k], Rect2i(0, 0, w, h), Vector2i(w * k, 0))
	tile.save_png(_out)
	return true
