extends Node
## Debug: `godot --path . res://scenes/game.tscn -- --skip-boot --office` puts you at the south end of the security
## office, only its lights on, its door shut (walk the office only); `--maze` just outside its west door (the key card
## door) in the service corridors round it (ServiceHall), the office lit inside its windows; `--b1` in the baggage hall
## (BaggageHall) in front of the lift's B1 doors, looking up its aisle; `--arrivals` on the airport's 2F (ArrivalHall) by
## the lift, looking west down the atrium (`--arrivals 1` on 1F). No story runs; the lift works (4F, 2F, 1F, B1).

var world: Node3D


func _ready() -> void:
	var t: Terminal = world.terminal
	var args := OS.get_cmdline_user_args()
	for zn in t.zones:
		t.set_zone_light(zn, zn == "secoffice", true)
	(t.zones.secoffice as LightZone).night_dim = 1.0
	# no story: the lift runs (Shift1.setup leaves it dead with its breakdown ride hooked on)
	t.lift.ride_hook = Callable()
	t.service_hall.power_room.set_on(true, true)
	t.lift.set_powered(true)
	if args.has("--arrivals"):
		var i := args.find("--arrivals")
		var first := i + 1 < args.size() and args[i + 1] == "1"
		world.player.teleport(Transform3D(Basis(Vector3.UP, PI / 2), t.arrival_hall.to_global(ArrivalHall.start_spot(first))))
	elif args.has("--b1"):
		world.player.teleport(Transform3D(Basis(), t.baggage_hall.to_global(Vector3(BaggageHall.EYE.x, 0.05, BaggageHall.EYE.z))))
	elif args.has("--maze"):
		var hall := t.service_hall
		(hall.entry.leaf as Node3D).visible = true          # the office's key card door (west), shut behind you
		(hall.entry.leaf as Node3D).rotation.y = 0.0
		(hall.entry.block as StaticBody3D).collision_layer = Geo.LAYER_WORLD
		world.player.teleport(Transform3D(Basis(), hall.to_global(Vector3(-23.65, 0.05, Terminal.SEC_ENTRY_Z - 0.4))))
		world.player.zone_override = "servicehall"
	else:
		world.player.teleport(t.spawns.office)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
