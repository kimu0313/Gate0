extends Node
## TEMPORARY debug: measures frame rate while the game runs and prints it to the Output / console.
## - every REPORT_EVERY s: avg / min / max FPS of that window and of the whole run so far
## - a drop (a frame slower than DROP_FPS) is logged with when it happened, how bad, how long, where
## - a summary with every drop when the scene ends (quit, or a scene change)
## Attached as a child of scenes/game.tscn. Remove the node (and this file) when done.

const REPORT_EVERY := 1.0       # s between window reports
const DROP_FPS := 60.0          # a frame under this counts as a drop
const JITTER_MS := 1.0          # vsync jitter allowance: a 60 Hz frame of 16.9 ms is not a drop
const MERGE_GAP := 0.25         # drop frames closer than this are one drop event
const WARMUP := 1.5             # s after start left out (loading hitches)

var _t := 0.0                   # time since this node started (real time, unscaled)
var _frames := 0
# window
var _w_time := 0.0
var _w_frames := 0
var _w_min := INF
var _w_max := 0.0
# whole run
var _all_time := 0.0
var _all_frames := 0
var _all_min := INF
var _all_max := 0.0
var _all_min_at := 0.0
# drops
var _drops: Array[Dictionary] = []
var _cur: Dictionary = {}       # the drop event in progress
var _last_drop_t := -100.0
var _start_ms := 0
var _detail := false             # `-- --fps-detail`: GPU ms per viewport, draw calls, pipelines (costs some frame time itself)


func _ready() -> void:
	if OS.get_cmdline_user_args().has("--perf-probe"):
		set_process(false)
		set_meta("probe", true)
		add_child.call_deferred(load("res://scripts/debug/perf_probe.gd").new())
		return
	_detail = OS.get_cmdline_user_args().has("--fps-detail")
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000      # after everything else, so the frame's work is in its delta
	_start_ms = Time.get_ticks_msec()
	print("[fps] monitor on — drop < %d FPS (frame > %.1f ms), report every %.1f s, warm-up %.1f s, vsync %s, max_fps %d, headless %s" % [
		DROP_FPS, _drop_ms(), REPORT_EVERY, WARMUP,
		["off", "on", "adaptive", "mailbox"][DisplayServer.window_get_vsync_mode()],
		Engine.max_fps, DisplayServer.get_name() == "headless"])


func _drop_ms() -> float:
	return 1000.0 / DROP_FPS + JITTER_MS


func _process(_delta: float) -> void:
	# real frame time, independent of Engine.time_scale (the story tests speed time up)
	var now := Time.get_ticks_usec()
	var dt: float = (now - get_meta("last_us", now)) / 1_000_000.0
	set_meta("last_us", now)
	if dt <= 0.0:
		return
	_t += dt
	_frames += 1
	if _t < WARMUP:
		return
	var fps := 1.0 / dt

	_w_time += dt
	_w_frames += 1
	_w_min = minf(_w_min, fps)
	_w_max = maxf(_w_max, fps)
	_all_time += dt
	_all_frames += 1
	if fps < _all_min:
		_all_min = fps
		_all_min_at = _t
	_all_max = maxf(_all_max, fps)

	if dt * 1000.0 > _drop_ms():
		_on_drop_frame(fps, dt)
	elif not _cur.is_empty() and _t - _last_drop_t > MERGE_GAP:
		_close_drop()

	if _detail:
		_sample_detail()
	if _w_time >= REPORT_EVERY:
		print("[fps] %s  avg %6.1f  min %6.1f  max %6.1f   | run avg %6.1f  min %6.1f  max %6.1f  drops %d" % [
			_stamp(_t), _w_frames / _w_time, _w_min, _w_max,
			_all_frames / _all_time, _all_min, _all_max, _drops.size() + (0 if _cur.is_empty() else 1)])
		if _detail:
			_print_detail()
		_w_time = 0.0
		_w_frames = 0
		_w_min = INF
		_w_max = 0.0


# ---- detail: what the frame's time went on (GPU ms per viewport, CPU, pipeline compilations) ------------------------
const PIPE := [Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_MESH,
	Performance.PIPELINE_COMPILATIONS_SURFACE, Performance.PIPELINE_COMPILATIONS_DRAW,
	Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]
var _vps: Array[SubViewport] = []
var _vp_scan := 0.0
var _gpu: Dictionary = {}            # label -> [sum ms, frames, max ms]
var _cpu_proc := 0.0
var _cpu_max := 0.0
var _pipe_sum := [0, 0, 0, 0, 0]
var _pipe_last := [-1, -1, -1, -1, -1]
var _d_frames := 0


func _measure(rid: RID) -> void:
	RenderingServer.viewport_set_measure_render_time(rid, true)


func _sample_detail() -> void:
	if _vp_scan <= 0.0:
		_vp_scan = 0.5
		_vps.clear()
		for n in get_tree().root.find_children("*", "SubViewport", true, false):
			_vps.append(n as SubViewport)
			_measure((n as SubViewport).get_viewport_rid())
		_measure(get_viewport().get_viewport_rid())
	_vp_scan -= get_process_delta_time()
	_d_frames += 1
	_add_gpu("main", RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
	for vp in _vps:
		if not is_instance_valid(vp) or vp.render_target_update_mode == SubViewport.UPDATE_DISABLED:
			continue
		var label := "%s %dx%d" % [_vp_label(vp), vp.size.x, vp.size.y]
		_add_gpu(label, RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid()))
	var p := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	_cpu_proc += p
	_cpu_max = maxf(_cpu_max, p)
	for i in PIPE.size():
		var v := int(Performance.get_monitor(PIPE[i]))
		_pipe_sum[i] += v
		_pipe_last[i] = v


func _add_gpu(label: String, ms: float) -> void:
	var g: Array = _gpu.get(label, [0.0, 0, 0.0])
	g[0] += ms
	g[1] += 1
	g[2] = maxf(g[2], ms)
	_gpu[label] = g


func _vp_label(vp: SubViewport) -> String:
	var bits: PackedStringArray = []
	var n: Node = vp.get_parent()
	for i in 3:
		if n == null or n == get_tree().root:
			break
		bits.insert(0, String(n.name))
		n = n.get_parent()
	return "/".join(bits)


func _print_detail() -> void:
	var parts: PackedStringArray = []
	for label in _gpu:
		var g: Array = _gpu[label]
		parts.append("%s gpu %.1f ms (max %.1f, %d%%)" % [label, g[0] / g[1], g[2], roundi(100.0 * g[1] / maxi(_d_frames, 1))])
	print("[fps-gpu] %s" % " | ".join(parts))
	print("[fps-cpu] process %.1f ms (max %.1f)  objects %d  draws %d  prims %dk  vram %d MB  pipelines/s canvas %d mesh %d surface %d draw %d spec %d (last %s)" % [
		_cpu_proc / maxi(_d_frames, 1), _cpu_max,
		Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576,
		_pipe_sum[0], _pipe_sum[1], _pipe_sum[2], _pipe_sum[3], _pipe_sum[4], str(_pipe_last)])
	_gpu.clear()
	_cpu_proc = 0.0
	_cpu_max = 0.0
	_pipe_sum = [0, 0, 0, 0, 0]
	_d_frames = 0


func _on_drop_frame(fps: float, dt: float) -> void:
	_last_drop_t = _t
	if _cur.is_empty():
		_cur = {"start": _t - dt, "end": _t, "frames": 1, "worst": fps, "worst_ms": dt * 1000.0,
			"where": _where(), "frame_no": _frames}
		print("[fps] DROP start %s  frame #%d  %.1f FPS (%.1f ms)  %s" % [
			_stamp(_t), _frames, fps, dt * 1000.0, _cur.where])
	else:
		_cur.end = _t
		_cur.frames += 1
		if fps < _cur.worst:
			_cur.worst = fps
			_cur.worst_ms = dt * 1000.0


func _close_drop() -> void:
	var d := _cur
	_drops.append(d)
	_cur = {}
	print("[fps] DROP end   %s  lasted %.2f s, %d slow frames, worst %.1f FPS (%.1f ms)" % [
		_stamp(d.end), d.end - d.start, d.frames, d.worst, d.worst_ms])


## where the player is: scene, story chapter, camera position
func _where() -> String:
	var bits: PackedStringArray = []
	var scene := get_tree().current_scene
	if scene:
		bits.append("scene=%s" % scene.scene_file_path.get_file())
	if has_node("/root/Game"):
		var ch = get_node("/root/Game").get("chapter")
		if ch != null and str(ch) != "":
			bits.append("chapter=%s" % ch)
	var cam := get_viewport().get_camera_3d()
	if cam:
		var p := cam.global_position
		bits.append("cam=(%.1f, %.1f, %.1f)" % [p.x, p.y, p.z])
	return " ".join(bits)


## "t=12.34s (00:12)" — time since this scene started
func _stamp(t: float) -> String:
	return "t=%7.2fs (%02d:%02d)" % [t, int(t) / 60, int(t) % 60]


func _exit_tree() -> void:
	if not _cur.is_empty():
		_close_drop()
	if _all_frames == 0:
		print("[fps] summary: no frames measured")
		return
	var drop_time := 0.0
	var worst := {}
	for d in _drops:
		drop_time += d.end - d.start
		if worst.is_empty() or d.worst < worst.worst:
			worst = d
	print("[fps] ===== summary (%s measured, %d frames) =====" % [_stamp(_all_time), _all_frames])
	print("[fps] avg %.1f  min %.1f (at %s)  max %.1f" % [
		_all_frames / _all_time, _all_min, _stamp(_all_min_at), _all_max])
	print("[fps] drops < %d FPS: %d events, %.2f s in all (%.1f %% of the run)" % [
		DROP_FPS, _drops.size(), drop_time, 100.0 * drop_time / _all_time])
	for d in _drops:
		print("[fps]   %s  %.2f s  %d frames  worst %.1f FPS (%.1f ms)  %s" % [
			_stamp(d.start), d.end - d.start, d.frames, d.worst, d.worst_ms, d.where])
