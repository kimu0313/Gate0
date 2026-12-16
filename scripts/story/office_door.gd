class_name OfficeDoor
extends Node
## The office's door on the west corridor, for the stories that let you through it (Shift1, Wake). The corridors' copy
## of it (ServiceHall.entry) and the office's own (Terminal.sec_entry) open and shut together; while it stands open, the
## side you are on shows the other through it (a PortalView on the dark box behind the corridor's copy / on the dark
## vestibule outside the office's), and walking through carries you across (Lift.carry). It shuts by itself behind you,
## never on you.
##
## `locked`: a press only calls `on_locked` (a rattle, a thought — the story decides) and the prompt is `locked_prompt`;
## unlock() makes it an ordinary door again.

signal opened(from_side: int)       # each time it swings open: 0 pressed from the corridors, 1 from the office
signal crossed(to: int)             # carried through it: 0 into the corridors, 1 into the office

const AUTO_CLOSE := 1.4             # s after you are through before it shuts behind you

var d: StoryDirector
var hall: ServiceHall
var is_open := false
var side := 0                       # where you are: 0 the corridors, 1 the office
var crossing := false
var locked := false
var locked_prompt := "문 열기"
var on_locked: Callable             # what a press does while it is locked
var kept: Callable                  # -> bool: someone else stands in the doorway (Wake's zombie): it does not shut on them
var _in_view: PortalView            # from the corridor: the office through its west door
var _out_view: PortalView           # from the office: the corridor through the same door
var _close_t := 0.0


static func create(director: StoryDirector) -> OfficeDoor:
	var od := OfficeDoor.new()
	od.name = "OfficeDoor"
	od.d = director
	od.hall = director.terminal.service_hall
	director.add_child(od)
	od._build()
	return od


func _build() -> void:
	var t := d.terminal
	var env: Environment = null
	for we: WorldEnvironment in d.world.find_children("*", "WorldEnvironment", true, false):
		env = we.environment
	_in_view = PortalView.create(hall, hall_frame(), office_frame(), d.player.camera, env)
	for m: MeshInstance3D in hall.entry_closet:
		m.material_override = _in_view.surface_material()
	_out_view = PortalView.create(t, office_frame(), hall_frame(), d.player.camera, env)
	for m: MeshInstance3D in t.sec_vestibule:
		m.material_override = _out_view.surface_material()
		m.layers = Geo.VIS_PORTAL_HIDDEN               # (the corridor's view of the office looks through it)
	for door: Dictionary in [hall.entry, t.sec_entry]:
		(door.leaf as Node3D).visible = true
		(door.leaf as Node3D).rotation.y = 0.0
		(door.block as StaticBody3D).collision_layer = Geo.LAYER_WORLD
		var use := door.use as Interactable
		use.enabled = true
		use.callback = _press
	t.sec_reader.interactable.enabled = false
	refresh()
	var into := Geo.area(hall, ServiceHall.ENTRY + Vector3(0.8, 1.0, 0.0), Vector3(0.6, 2.0, 1.0))
	into.body_entered.connect(func(body):
		if body == d.player and is_open and side == 0 and not crossing:
			_cross.call_deferred(1))
	var out := Geo.area(t, Vector3(-23.2, 1.0, Terminal.SEC_ENTRY_Z), Vector3(0.6, 2.0, 1.0))
	out.body_entered.connect(func(body):
		if body == d.player and is_open and side == 1 and not crossing:
			_cross.call_deferred(0))


func office_frame() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -PI / 2), (d.terminal.sec_entry.root as Node3D).global_position)


func hall_frame() -> Transform3D:
	return hall.entry_frame()


## The copy of the door on your side (its {root, leaf, block, use}).
func here() -> Dictionary:
	return hall.entry if side == 0 else d.terminal.sec_entry


func unlock() -> void:
	locked = false
	refresh()


func _press() -> void:
	if crossing:
		return
	if locked:
		if on_locked.is_valid():
			on_locked.call()
		return
	set_open(not is_open)


func set_open(open: bool) -> void:
	if not open and (in_doorway() or _kept()):
		return
	is_open = open
	var t := d.terminal
	for door: Dictionary in [t.sec_entry, hall.entry]:
		t.swing_door(door, 84.0 if open else 0.0, 0.9 if open else 0.6)
	refresh()
	var r: Node3D = here().root
	Terminal.door_sound(open, r.global_position + Vector3(0, 1.0, 0), -7.0 if open else -12.5, 0.6)
	_views()
	if open:
		opened.emit(side)


## Shut it as soon as nobody stands in the doorway (in `after` s).
func close_soon(after := 0.2) -> void:
	if is_open and not crossing:
		_close_t = after


func refresh() -> void:
	for door: Dictionary in [d.terminal.sec_entry, hall.entry]:
		(door.use as Interactable).prompt = locked_prompt if locked else ("문 닫기" if is_open else "문 열기")


func _views() -> void:
	_in_view.set_active(is_open and side == 0)
	_out_view.set_active(is_open and side == 1)


## Standing in the doorway (either copy): the door will not shut on you.
func in_doorway() -> bool:
	var p := d.player.global_position
	for r: Node3D in [hall.entry.root, d.terminal.sec_entry.root]:
		var q := r.global_transform.affine_inverse() * p
		if absf(q.x) < 0.7 and absf(q.z) < 0.75 and absf(q.y) < 2.0:
			return true
	return false


func _kept() -> bool:
	return kept.is_valid() and bool(kept.call())


## Through the door: the same spot, heading and pace on the other side.
func _cross(to: int) -> void:
	crossing = true
	if to == 1:
		Lift.carry(d.player, hall_frame(), office_frame())
	else:
		Lift.carry(d.player, office_frame(), hall_frame())
	side = to
	d.player.zone_override = "" if to == 1 else "servicehall"
	_views()
	_close_t = AUTO_CLOSE
	crossing = false
	crossed.emit(to)


func _process(delta: float) -> void:
	if is_open and _close_t > 0.0:
		_close_t -= delta
		if _close_t <= 0.0:
			if in_doorway() or _kept():
				_close_t = 0.5
			else:
				set_open(false)
