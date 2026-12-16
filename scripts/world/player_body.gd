class_name PlayerBody
extends Node3D
## The player's own body (user, 2026-12-13: "플레이어도 저중에서 근무복 입고 있는 남자로 넣어줘", then "‘security guard 3d
## model.zip’ 플레이어모델도 이걸로 바꿔주고": a Tripo FBX of a security guard in uniform, made by tools/make_manager_model.gd
## as `player` and skinned to ManagerModel.PLAYER's joints, measured on it the way the manager's were). The same body all
## night (the uniform from the office's locker does not change it: the model is already in uniform).
##
## A ManagerModel with the player's own joints, a child of the Player (it turns with you), standing BACK behind the
## eye so that looking down you see your legs and feet, not the inside of your chest; your head is left out for your
## own eye only (shaders/player_body.gdshader), so the lift's mirror shows all of you. It walks in step with the head
## bob (a step on every dip, the arms swinging against the legs), crouches with you, leans a little the way you look,
## and is gone while a scripted moment lowers or tilts the view (falling, lying on the floor, a crouch by the hammer).
## Its render layer follows the room you are in (_lit_mask): every room's lights reach only their own layer (the
## office VIS_OFFICE, the sealed rooms and the lift car VIS_SEALED), so it is lit by where you stand, never through a
## wall. `-- --no-body` leaves it out.

const BACK := 0.12             # the body stands this far behind the eye
const HEAD_R := 0.6            # your own eye does not draw what lies above the cut within this
const NECK_DROP := 0.17        # the cut: this far under the head's joint (the head, collar and shoulder tops go)
const STRIDE := 0.4            # thigh swing walking (rad); more sprinting
const ARM_SWING := 0.32

var player: Player
var model: ManagerModel
var _mat: ShaderMaterial
var _gait := 0.0               # 0 still .. 1 walking .. 2 sprinting (eased)
var _mask := -1


## The model is there (tools/make_manager_model.gd) and not turned off (`-- --no-body`, or `--no-tripo` for all models).
static func available() -> bool:
	var args := OS.get_cmdline_user_args()
	return ResourceLoader.exists(ManagerModel.PLAYER.mesh) and not args.has("--no-body") and not args.has("--no-tripo")


static func create(p: Player) -> PlayerBody:
	var b := PlayerBody.new()
	b.name = "Body"
	b.player = p
	p.add_child(b)
	return b


func _ready() -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/player_body.gdshader")
	for k: String in ["albedo", "normal", "roughness", "metallic"]:
		_mat.set_shader_parameter(k + "_tex", load(ManagerModel.PLAYER.tex % k))
	_mat.set_shader_parameter("head_r", HEAD_R)
	var spec: Dictionary = ManagerModel.PLAYER.duplicate()
	spec["name"] = "Guard"
	spec["material"] = _mat
	model = ManagerModel.create(self, spec)


## Every drawn frame, after the Player has placed the view (a child's _process runs after its parent's).
func _process(delta: float) -> void:
	if player == null:
		return
	# gone while a scripted moment lowers or tilts the view (a fall, lying down, the hammer's crouch)
	var shown := player.view_drop < 0.03 and absf(player.view_roll) < 0.04
	visible = shown
	if not shown:
		return
	# where the view is drawn this frame (the Player places it between the last two physics positions)
	var f := Engine.get_physics_interpolation_fraction()
	var lag: Vector3 = player.global_basis.inverse() * ((player._pos_prev - player.global_position) * (1.0 - f))
	position = Vector3(lag.x, lag.y, lag.z + BACK)
	_pose(delta, f)
	# the room's light
	var m := _lit_mask()
	if m != _mask:
		_mask = m
		model.mesh.layers = m
	# your own eye does not draw your head
	_mat.set_shader_parameter("eye", player.camera.global_position)
	# the cut is square to the chest (the spine), at the head's joint less NECK_DROP
	var up: Vector3 = (model.global_transform * model.bone_global("spine")).basis.y.normalized()
	var neck: Vector3 = model.global_transform * model.bone_global("head").origin - up * NECK_DROP
	_mat.set_shader_parameter("neck_at", neck)
	_mat.set_shader_parameter("body_up", up)


func _pose(delta: float, f: float) -> void:
	var m := model
	var t := lerpf(player._bob_prev, player._bob_t, f)
	var spd := Vector2(player.move_vel.x, player.move_vel.z).length()
	_gait = move_toward(_gait, clampf(spd / Player.WALK_SPEED, 0.0, 2.0), delta * 5.0)
	var g := minf(_gait, 1.0)
	var run := clampf(_gait - 1.0, 0.0, 1.0)
	var c: float = lerpf(player._crouch_prev, player.crouch_t, f)
	c = c * c * (3.0 - 2.0 * c)
	var pitch: float = player._pitch
	var s := sin(t)
	var cs := cos(t)
	var stride := STRIDE * g + 0.22 * run
	m.rot = {}
	# legs: a step on every dip of the bob (sin t = ±1): the left leg forward at +1; a knee bends as its leg swings
	# through; crouched, both deep
	var cr_thigh := 1.45 * c
	var cr_shin := -2.3 * c
	var bend := 0.75 + 0.45 * run
	m.rot["thigh_l"] = Basis.from_euler(Vector3(stride * s + cr_thigh, 0, -0.03))
	m.rot["thigh_r"] = Basis.from_euler(Vector3(-stride * s + cr_thigh, 0, 0.03))
	m.rot["shin_l"] = Basis.from_euler(Vector3(-(0.08 + bend * maxf(0.0, cs)) * g + cr_shin, 0, 0))
	m.rot["shin_r"] = Basis.from_euler(Vector3(-(0.08 + bend * maxf(0.0, -cs)) * g + cr_shin, 0, 0))
	# arms against the legs, a little out from the body, elbows soft (bent more running, forward crouched)
	var swing := ARM_SWING * g + 0.35 * run
	m.rot["arm_l"] = Basis.from_euler(Vector3(-swing * s + 0.25 * c, 0, -0.07))
	m.rot["arm_r"] = Basis.from_euler(Vector3(swing * s + 0.25 * c, 0, 0.07))
	m.rot["fore_l"] = Basis.from_euler(Vector3(0.12 + 0.2 * g + 0.9 * run + 0.4 * c, 0, 0))
	m.rot["fore_r"] = Basis.from_euler(Vector3(0.12 + 0.2 * g + 0.9 * run + 0.4 * c, 0, 0))
	# the body leans into a run, forward crouched and a little the way you look; the head follows your look up/down
	m.rot["spine"] = Basis.from_euler(Vector3(-0.04 * g - 0.14 * run - 0.32 * c + clampf(pitch, -1.2, 0.8) * 0.18, 0, 0))
	m.rot["head"] = Basis.from_euler(Vector3(clampf(pitch, -1.2, 1.0) * 0.7, 0, 0))
	# the hips: the bob's dip, and crouched as low as the bent legs leave them (feet kept under you)
	var bones := m.bones
	var l1: float = (bones[7][3] - bones[7][2]).length()
	var l2: float = (bones[8][3] - bones[8][2]).length()
	var a1 := cr_thigh
	var a2 := cr_thigh + cr_shin
	var drop := (l1 + l2) - (l1 * cos(a1) + l2 * cos(a2))
	var fwd := l1 * sin(a1) + l2 * sin(a2)
	m.root_offset = Vector3(0, -s * s * player._bob_amp - drop, fwd)
	m.apply()


## The render layer the room you stand in lights (see the class notes).
func _lit_mask() -> int:
	return room_mask(player)


## The same for anything that goes about with you.
static func room_mask(player: Player) -> int:
	return mask_at(player.terminal, player.global_position + Vector3(0, 0.9, 0))


## The render layer the lights reach at `p` (global).
static func mask_at(where: Node3D, p: Vector3) -> int:
	if not is_instance_valid(where) or not (where.get_script() == Terminal):   # (none, or the level bake has stripped its script)
		return 1
	var t := where as Terminal
	if t.lift:
		for i in t.lift.cars.size():
			if t.lift.holds(i, p):
				return Geo.VIS_SEALED
	if t.service_hall:
		var l := t.service_hall.to_local(p)
		if ArchiveRoom.contains_local(l) or PowerRoom.contains_local(l) or JanitorCloset.contains_local(l):
			return Geo.VIS_SEALED
	var q := t.to_local(p)
	if absf(q.y - 1.0) < 3.0:
		if q.x > DormRoom.X0 and q.x < DormRoom.X1 and q.z > DormRoom.Z0 and q.z < DormRoom.Z1:
			return Geo.VIS_SEALED
		if t.zone_at(q) == "secoffice":
			return Terminal.VIS_OFFICE
	if t.baggage_hall and t.baggage_hall.store and BagStore.contains_local(t.baggage_hall.store.to_local(p)):
		return Geo.VIS_SEALED
	return 1
