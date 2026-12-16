extends Node
## Debug: `godot --path . --resolution 640x400 res://scenes/game.tscn -- --skip-boot --b1-plan <png>` (windowed) = a
## labelled top-down plan of B1 — the baggage sorting hall, the bag store and the 관리 통로 behind it — cut through at CUT
## (the camera sits there looking down, so everything above it drops out and the floor and what stands on it show).
## What runs overhead or stands on the decks is drawn over it: the four lines (their whole run, wall to wall), the decks,
## the catwalks. Flat white light, no fog, smoke or lamps. Saves <png> and quits.

var world: Node3D

const O := BaggageHall.ORIGIN
const RECT := Rect2(-44.0, -36.0, 66.0, 47.0)   # hall-local x, z (north at the top of the picture)
const PX_PER_M := 22.0
const CUT := 2.4                                 # m over the hall's floor
const ROOM := Color(1.0, 1.0, 1.0)
const LINE_C := [Color(1.0, 0.55, 0.2), Color(1.0, 0.82, 0.25), Color(0.45, 0.85, 1.0), Color(0.6, 1.0, 0.55)]
const OVER := Color(0.78, 0.62, 1.0)             # decks and catwalks (overhead)
const DOOR := Color(0.95, 0.8, 0.6)
const GO := Color(0.45, 1.0, 0.55)
const STORY := Color(1.0, 0.4, 0.38)
const AIR := Color(0.75, 0.75, 0.75)

var _marks: Node3D
var _font: Font
var _line_m: StandardMaterial3D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	var out: String = args[args.find("--b1-plan") + 1]
	await get_tree().create_timer(2.0).timeout
	for n in get_tree().root.find_children("*", "CanvasLayer", true, false):
		(n as CanvasLayer).visible = false
	var t: Terminal = world.terminal
	var hall := t.baggage_hall
	for n in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if not (hall == g or hall.is_ancestor_of(g)) or (g.layers & Geo.VIS_PORTAL_HIDDEN) != 0 or g is CPUParticles3D:
			g.visible = false
	for n in get_tree().root.find_children("*", "FogVolume", true, false):
		(n as Node3D).visible = false
	for n in get_tree().root.find_children("*", "VisualInstance3D", true, false):
		if n is ReflectionProbe or n is Decal or n is VoxelGI or n is LightmapGI:
			(n as VisualInstance3D).visible = false
	for n in get_tree().root.find_children("*", "Light3D", true, false):
		(n as Light3D).visible = false
		(n as Light3D).light_cull_mask = 0
	_marks = Node3D.new()
	_marks.name = "PlanMarks"
	world.add_child(_marks)
	_font = Geo.korean_font(700, true)
	_line_m = StandardMaterial3D.new()
	_line_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_line_m.no_depth_test = true
	_line_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_line_m.render_priority = 1
	var sun := DirectionalLight3D.new()
	_marks.add_child(sun)
	sun.rotation = Vector3(-PI / 2 + 0.25, 0.7, 0)
	sun.light_energy = 0.9
	sun.light_specular = 0.0
	sun.shadow_enabled = false          # (what the cut leaves out — the slab, the decks — would shade it all)
	_draw(hall)

	var vp := SubViewport.new()
	vp.size = Vector2i(int(RECT.size.x * PX_PER_M), int(RECT.size.y * PX_PER_M))
	vp.msaa_3d = Viewport.MSAA_4X
	vp.world_3d = world.get_world_3d()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var cam := Camera3D.new()
	vp.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = RECT.size.y
	cam.near = 0.01
	cam.far = 12.0
	cam.cull_mask = 0xFFFFF & ~Geo.VIS_LENS
	cam.position = O + Vector3(RECT.get_center().x, CUT, RECT.get_center().y)
	cam.rotation = Vector3(-PI / 2, 0, 0)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.085, 0.09)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.9
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	cam.environment = env
	cam.attributes = CameraAttributesPractical.new()
	cam.current = true
	await get_tree().create_timer(1.5).timeout
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(out)
	print("b1 plan: ", out)
	get_tree().quit()


func _draw(hall: BaggageHall) -> void:
	# walls (the cut leaves them hollow): the hall, the bag store, the vent's duct
	var wt := BaggageHall.WALL_T
	_rect(Rect2(BaggageHall.X0 - wt, BaggageHall.Z0 - wt, BaggageHall.X1 - BaggageHall.X0 + 2 * wt, BaggageHall.Z1 - BaggageHall.Z0 + 2 * wt), 0.35, AIR)
	_rect(Rect2(BagStore.RX0, BagStore.RZ0, BagStore.RX1 - BagStore.RX0, BagStore.RZ1 - BagStore.RZ0), 0.25, AIR)
	_rect(Rect2(BaggageHall.VENT_X - BaggageHall.SHAFT * 0.5, BaggageHall.Z1 + wt, BaggageHall.SHAFT, BaggageHall.DUCT_LEN + BaggageHall.SHAFT), 0.15, AIR)
	# the four lines, their whole run (overhead where they run high)
	for i in hall.lines.size():
		var pts: PackedVector3Array = (hall.lines[i] as BhsLine).main.p
		var step := maxi(1, pts.size() / 60)
		var k := 0
		while k + step < pts.size():
			_bar(pts[k], pts[k + step], 0.32, Color(LINE_C[i], 0.85))
			k += step
		_bar(pts[k], pts[pts.size() - 1], 0.32, Color(LINE_C[i], 0.85))
		var x: float = BaggageHall.LINE_X[i]
		_tag("LINE %d" % (i + 1), x, BaggageHall.Z0 + 2.6 + (i % 2) * 1.4, 0.62, LINE_C[i], true)
	_tag("▼ 라인은 북쪽 벽에서 높게 들어옴 (체크인)", 4.6, BaggageHall.Z0 - 1.6, 0.55, Color(1, 1, 1, 0.75))
	_tag("서쪽 벽으로 나감 ◀", BaggageHall.X0 + 2.4, BaggageHall.run_start(3).z - 1.6, 0.5, Color(1, 1, 1, 0.75))
	_tag("▶ 동쪽 벽으로 나감", BaggageHall.X1 - 2.8, BaggageHall.run_start(0).z - 2.8, 0.5, Color(1, 1, 1, 0.75))
	# the rooms: the lobby (the deck over it), the control room, the MCC room
	_rect(BaggageHall.LOBBY, 0.14, OVER)
	_tag("입구 로비 (천장 낮음)\n위: 2층 데크", BaggageHall.LOBBY.get_center().x - 1.6, -4.2, 0.6, ROOM)
	_rect(Rect2(BaggageHall.STAIR_X.x, BaggageHall.STAIR_Z.y, BaggageHall.STAIR_X.y - BaggageHall.STAIR_X.x, BaggageHall.STAIR_Z.x - BaggageHall.STAIR_Z.y), 0.08, OVER)
	_tag("데크 계단 ▲", (BaggageHall.STAIR_X.x + BaggageHall.STAIR_X.y) * 0.5, -0.9, 0.4, OVER)
	# the walks in the air (BhsGantry): walks solid, stairs thinner, their names
	for o: Array in BhsGantry.outlines():
		_rect(o[0], 0.1 if o[1] == "walk" else 0.06, OVER)
	_tag("W1 (3.2 m)", BhsGantry.W1.get_center().x, -15.0, 0.38, OVER, true)
	_tag("N1 다리 (3.2 m)", 0.6, BhsGantry.N1.get_center().y, 0.4, OVER)
	_tag("E1 (3.2 m)", BhsGantry.E1.get_center().x, -15.0, 0.38, OVER, true)
	_tag("U1 (4.6 m)", BhsGantry.U1.get_center().x, -26.6, 0.38, OVER, true)
	_tag("U2 윗길 (4.6 m)", 8.2, BhsGantry.U2.get_center().y + 1.0, 0.38, OVER)
	_tag("S1 ▼", -3.6, -23.6, 0.36, OVER)
	_tag("S3 ▼", 10.6, -26.4, 0.36, OVER)
	_tag("X1 건너기", -10.75, -13.3, 0.36, OVER)
	_tag("X2 건너기", 15.75, -13.3, 0.36, OVER)
	for t: Array in [BhsGantry.T1, BhsGantry.T2]:
		_bar(Vector3(t[0], 0, BaggageHall.Z1), Vector3(t[0], 0, BaggageHall.Z0), 0.05, Color(0.85, 0.85, 0.85, 0.7))
	_tag("T1 (5 m)", float(BhsGantry.T1[0]) + 0.6, -6.0, 0.36, Color(0.85, 0.85, 0.85), true)
	_tag("T2 (5 m)", float(BhsGantry.T2[0]) - 0.6, -24.0, 0.36, Color(0.85, 0.85, 0.85), true)
	_rect(BaggageHall.DESK, 0.12, GO)
	_tag("2층 라인 운영 데스크 (LCS 1–4)", BaggageHall.DESK.get_center().x, BaggageHall.DESK.end.y + 0.8, 0.45, GO)
	_rect(BhsZones.CONTROL, 0.14, ROOM)
	_tag("수하물 관제실\nBHS CONTROL", BhsZones.CONTROL.get_center().x, BhsZones.CONTROL.get_center().y, 0.7, ROOM)
	_rect(BaggageHall.MCC_ROOM, 0.14, ROOM)
	_tag("동력반실 MCC", BaggageHall.MCC_ROOM.get_center().x, BaggageHall.MCC_ROOM.get_center().y + 1.6, 0.6, ROOM)
	# the aisle, the strip, the scan stations, the tag reader, the screening machine
	_tag("통로", 4.65, -26.0, 0.75, ROOM, true)
	_tag("스캔 동선", -1.2, -13.0, 0.6, GO)
	for i in hall.scan_points.size():
		var at: Vector3 = hall.scan_points[i].pos
		_dot(at, 0.45, GO)
		_tag("스캔 %d" % (i + 1), at.x, at.z + (0.95 if at.z > (hall.scan_points[i].root as Node3D).position.z else -0.95), 0.4, GO)
	var ax := BaggageHall.atr_x(1)
	_rect(Rect2(ax.x, BaggageHall.atr_z(1) - BaggageHall.ATR_LEN * 0.5, ax.y - ax.x, BaggageHall.ATR_LEN), 0.1, STORY)
	_tag("ATR", ax.x - 0.9, BaggageHall.atr_z(1), 0.4, STORY)
	_rect(Rect2(BaggageHall.EDS_X.x, BaggageHall.EDS_AT.z - BaggageHall.EDS_LEN * 0.5, BaggageHall.EDS_X.y - BaggageHall.EDS_X.x, BaggageHall.EDS_LEN), 0.12, STORY)
	_tag("EDS-2 검색기 ▶\n(스캔 · 걸린 것)", 4.4, BaggageHall.EDS_AT.z - 0.4, 0.45, STORY)
	# the working areas
	_tag("미분류 수하물", -7.95, -26.4, 0.55, ROOM)
	_tag("작업자 휴게", 16.0, -23.6, 0.5, ROOM, true)
	_tag("예비 부품", 14.6, -30.0, 0.5, ROOM)
	# the bag store and the passage
	_tag("수하물 보관실", (BagStore.RX0 + BagStore.RX1) * 0.5, -3.2, 0.7, ROOM)
	_tag("보관함", (float(BagStore.BANKS[0][1]) + float(BagStore.BANKS[3][1])) * 0.5, BagStore.RZ0 + 1.6, 0.42, ROOM)
	for i in BaggageStory.STAINS.size():
		_dot(BaggageStory.STAINS[i], 0.35, STORY)
	_tag("얼룩 ①–④", -18.6, -11.2, 0.42, STORY)
	_tag("짐 선반", (BagStore.RACK_X.x + BagStore.RACK_X.y) * 0.5, -6.4, 0.45, ROOM)
	_tag("이전 근무자 책상", BagStore.DESK_AT.x + 1.8, BagStore.DESK_AT.z - 0.4, 0.42, STORY)
	_tag("환기구 ▼ 덕트 → 수직 통로 (사다리)", BaggageHall.VENT_X, BaggageHall.Z1 + BaggageHall.DUCT_LEN + 2.6, 0.45, STORY)
	_dot(BaggageStory.SCANNER_AT, 0.3, STORY)
	_tag("스캐너 · 단말기", -6.2, -8.9, 0.38, STORY)
	_dot(BaggageStory.MOP_AT, 0.35, STORY)
	_tag("대걸레", BaggageStory.MOP_AT.x + 1.2, BaggageStory.MOP_AT.z, 0.38, STORY)
	_dot(Vector3(BaggageStory.MCC_FACE - 0.3, 0, BaggageStory.MCC_Z), 0.4, STORY)
	_tag("2번 라인 차단기함 (0217)", 14.2, BaggageStory.MCC_Z + 0.9, 0.4, STORY)
	# doors
	_tag("◀ 보관실 문", BaggageHall.X0 + 1.9, BagStore.DOOR_Z - 0.9, 0.42, DOOR)
	_tag("관제실 북쪽 문 ▼", BhsZones.NORTH_DOOR_X, BaggageHall.SOUTH - 1.0, 0.42, DOOR)
	_tag("◀ 동력반실 문", BaggageHall.MCC_ROOM.position.x + 1.6, BaggageHall.MCC_DOOR_Z, 0.42, DOOR)
	_tag("북쪽 이중문 (잠김)", BaggageHall.FAR_DOOR.x, BaggageHall.FAR_DOOR.z + 1.1, 0.45, DOOR)
	_dot(Vector3(0, 0, 1.2), 0.5, GO)
	_tag("승강기 (멈춤)", 0.0, 2.6, 0.55, GO)
	_dot(Vector3(BaggageHall.STAIR_DOOR_X, 0, 0.6), 0.5, GO)
	_tag("계단 문 ▲ (4층에서)", BaggageHall.STAIR_DOOR_X + 4.0, 2.6, 0.55, GO)
	# smoke and steam
	for s: Vector3 in BaggageHall.SMOKE:
		_dot(s, 0.35, AIR)
	for s: Vector3 in [Vector3(4.3, 0, -15.6), Vector3(12.9, 0, -23.2), BaggageHall.FAR_STEAM]:
		_dot(s, 0.35, Color(0.85, 0.95, 1.0))
	# legend, scale, north
	var lx := -43.5
	var lz := -34.5
	var lines := [
		["지하 1층 · 수하물 분류장 · 탑뷰 (바닥에서 2.4 m 단면)", Color.WHITE, 0.9],
		["주황·노랑·하늘·연두 = 컨베이어 1~4번 라인 (벽에서 벽까지)", Color(1, 0.8, 0.5), 0.55],
		["보라 = 입구 로비 위 2층 데크 · 공중 통로 W1·N1·E1 (3.2 m) · 윗길 U1·U2 (4.6 m) · 계단 · 건너기 X1·X2", OVER, 0.55],
		["회색 선 = 높은 이송 컨베이어 T1·T2 (5 m, 계속 작동)", Color(0.85, 0.85, 0.85), 0.55],
		["초록 = 들어오는 곳 · 라인 조작반 LCS", GO, 0.55],
		["빨강 = 이야기 지점 (EDS, 차단기함, 얼룩, 책상)", STORY, 0.55],
		["라인은 북쪽 벽에서 3.1 m 높이로 들어와 내려온 뒤 꺾여 양쪽 벽으로", Color(1, 0.8, 0.5), 0.55],
		["회색 점 = 연기 · 흰 점 = 증기", AIR, 0.55],
	]
	for i in lines.size():
		_tag(lines[i][0], lx, lz + i * 1.15, lines[i][2], lines[i][1], false, HORIZONTAL_ALIGNMENT_LEFT)
	var sz := -24.5
	_bar(Vector3(lx, 0, sz), Vector3(lx + 10.0, 0, sz), 0.2, Color.WHITE)
	for k in 3:
		_bar(Vector3(lx + k * 5.0, 0, sz - 0.4), Vector3(lx + k * 5.0, 0, sz + 0.4), 0.12, Color.WHITE)
	_tag("10 m", lx + 11.0, sz, 0.6, Color.WHITE, false, HORIZONTAL_ALIGNMENT_LEFT)
	_tag("▲ 북", lx + 2.0, sz + 2.0, 0.75, Color.WHITE)


## A flat label lying on the plan (hall-local x, z), reading from the south (or, `vertical`, from the east).
func _tag(text: String, x: float, z: float, size: float, color := Color.WHITE, vertical := false,
		align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var holder := Node3D.new()
	_marks.add_child(holder)
	holder.position = O + Vector3(x, CUT - 0.05, z)
	holder.rotation.y = PI / 2 if vertical else 0.0
	var l := Label3D.new()
	holder.add_child(l)
	l.text = text
	l.font = _font
	l.font_size = 96
	l.pixel_size = size / 96.0
	l.modulate = color
	l.outline_size = 24
	l.outline_modulate = Color(0, 0, 0, 0.92)
	l.horizontal_alignment = align
	l.no_depth_test = true
	l.shaded = false
	l.double_sided = true
	l.render_priority = 10
	l.outline_render_priority = 9
	l.rotation = Vector3(-PI / 2, 0, 0)
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED


## A flat bar from a to b (hall-local; on the plan), `w` wide.
func _bar(a: Vector3, b: Vector3, w: float, color: Color) -> void:
	var d := b - a
	d.y = 0.0
	if d.length() < 0.001:
		return
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(d.length() + w, 0.005, w)
	mi.mesh = bm
	var m := _line_m.duplicate() as StandardMaterial3D
	m.albedo_color = color
	mi.material_override = m
	_marks.add_child(mi)
	mi.position = O + Vector3((a.x + b.x) * 0.5, CUT - 0.08, (a.z + b.z) * 0.5)
	mi.rotation.y = -atan2(d.z, d.x)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A rectangle's outline (x, z, width, depth).
func _rect(r: Rect2, w: float, color: Color) -> void:
	var a := Vector3(r.position.x, 0, r.position.y)
	var b := Vector3(r.end.x, 0, r.position.y)
	var c := Vector3(r.end.x, 0, r.end.y)
	var d := Vector3(r.position.x, 0, r.end.y)
	for e: Array in [[a, b], [b, c], [c, d], [d, a]]:
		_bar(e[0], e[1], w, color)


## A round marker.
func _dot(at: Vector3, r: float, color: Color) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = 0.005
	mi.mesh = cm
	var m := _line_m.duplicate() as StandardMaterial3D
	m.albedo_color = color
	mi.material_override = m
	_marks.add_child(mi)
	mi.position = O + Vector3(at.x, CUT - 0.07, at.z)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
