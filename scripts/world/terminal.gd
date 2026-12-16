class_name Terminal
extends Node3D
## Procedurally builds the 4th floor of the airport's admin wing — all that is left of the terminal (user 2026-12-01:
## "사무실이랑 복도 자료실 전력실 엘베 계단1층부터4층 이 공간들만 냅두고 다른 공간들은 지워줘"; the lounge, its 2F
## and shops, the aircraft hall and the cabin way, security, the boarding corridor, the gates, baggage claim, the
## storage and maintenance rooms, the apron and everything that stood in them are gone):
##   SECURITY OFFICE (관리실 / 보안실) an L: x[-22.4,-12.4] z[-26,-15] + x[-27.5,-12.4] z[-31.8,-26], the night-duty
##            room (숙직실) behind its south wall, its one door the west door (sec_entry) onto the corridors
##   SERVICE CORRIDORS (ServiceHall, built far below at ServiceHall.ORIGIN but laid out in these coordinates round the
##            office): the maze, the records room (ArchiveRoom), the power room (PowerRoom), the lift (Lift, 4F only)
##            and the open stair hall (StairCore, 4F down to 1F, barred on every floor)
## Metres, Y up, -Z = north, +X = east.

## The terminal's light at night (the abandoned-hall reference): a cold, slightly cyan white. Every zone's panels and
## the lights that take the zone's colour (LightZone) are this; screens and signs keep their own. FILL_LIGHT is the
## colour of the dim omnis that stand in for bounce light: the teal the haze turns everything.
const ZONE_LIGHT := Color(0.84, 0.95, 1.0)
const FILL_LIGHT := Color(0.62, 0.86, 0.92)
## The security office's fluorescent fittings: a plain warm white (the concept art's), against the terminal's cold night.
const SEC_LIGHT := Color(1.0, 0.85, 0.62)        # the office's tubes: warm (the dark old-office reference)
const SEC_SHADE := Color(0.5, 0.72, 0.7)         # the faint teal fill between their pools
## The security office (보안실, _build_security_office): an L (ㄱ) — its south arm along the staff passage (x -22.4..-12.4,
## z -26..-15, both doors in it, you start at its south end) and its north arm turning west at the far end (x
## -27.5..-12.4, z -31.8..-26), the CCTV room (SEC_CCTV) in the elbow's far corner (the rest of that corner block is
## outside the building: sec_floor_rects); a plaster ceiling SEC_CEIL
## up on steel beams over pilasters (SEC_BEAMS_Z across the south arm, SEC_BEAMS_X across the north one).
const SEC_LEG := Rect2(-22.4, -26.0, 10.0, 11.0)
const SEC_BAR := Rect2(-27.5, -31.8, 15.1, 5.8)       # (was x -30.4.., z -34..-26: cut down, user 2026-11-05)
const SEC_CCTV := Rect2(-17.2, -28.5, 3.4, 5.9)      # a third of the corner block it once filled; the rest is outside the building
## The operator's seat at the CCTV room's north console, facing the monitor banks (the chair faces +Z at rot 0, so
## this turns it to face north, a little toward the doorway): the manager sits here (user: "관리자 cctv실 안에 앉아있는걸로").
const SEC_CCTV_SEAT := Vector3(-15.1, 0.0, -27.1)
const SEC_CCTV_SEAT_YAW := PI + 0.2
const SEC_DESK_W := 1.5            # every desk in the office the same (user: "책상마다 크기 간격 다 같게")
## A computer on every island desk (user: "모든 책상에 컴퓨터 다 놔줘"), set forward of the desk's middle so its tube
## clears the screen between the facing desks and its keyboard the desk's front edge (old_pc runs 0.33 back, 0.35 forward),
## to one side (L / R) so the partitions at the desk's ends clear it too.
const _ISLAND_PC_L := ["pc", -0.4, 0.04]
const _ISLAND_PC_R := ["pc", 0.4, 0.04]
const SEC_CEIL := 3.6               # floor to ceiling (was 4.5; user: "층고만 낮춰줘" — the windows and the ceiling's fittings as they were)
const SEC_BEAMS_Z := [-17.6, -21.8, -25.7]
const SEC_BEAMS_X := [-22.4, -26.4]
const SEC_ENTRY_Z := -16.25      # the west door (sec_entry: the key card door) in the south arm's west wall
const SEC_DORM_X := -21.35       # the night-duty room's door in its south wall
## The render layer the security office stands on (office_layers): its lights light only this layer.
const VIS_OFFICE := 1 << 17
## The office's big windows (user: "이쪽 벽에 큰 창문들 달아줘"): two in the south arm's west wall (centres z), one in
## the north arm's south wall (centres x), all SEC_VIEW_SIZE with their middle at SEC_VIEW_Y — real holes in the
## walls. What they look out on is the service corridor's maze round the office (ServiceHall, far below: sec_view),
## and from the maze you look in through them (sec_inview). (Behind those walls here stands the aircraft hall.)
const SEC_VIEW_W := [-19.7, -23.75]
const SEC_VIEW_N := [-24.4]       # (a second at -28.45 went with the north arm's west end)
const SEC_VIEW_SIZE := Vector2(3.2, 2.0)
const SEC_VIEW_Y := 2.05

## Zone footprints (one Rect2 or an Array of them), checked in this order by zone_at.
const ZONE_RECTS := {
	"secoffice": [SEC_LEG, SEC_BAR],
	# B1 (BaggageHall, built far below at its ORIGIN)
	"baggage": [Rect2(BaggageHall.ORIGIN.x + BaggageHall.X0, BaggageHall.ORIGIN.z + BaggageHall.Z0,
		BaggageHall.X1 - BaggageHall.X0, BaggageHall.Z1 - BaggageHall.Z0)],
	# the arrivals floors 1F and 2F (ArrivalHall, at its ORIGIN)
	"arrivals": [Rect2(ArrivalHall.ORIGIN.x + ArrivalHall.X0, ArrivalHall.ORIGIN.z - ArrivalHall.ZW,
		ArrivalHall.X1 - ArrivalHall.X0, 2.0 * ArrivalHall.ZW)],
}
const ZONE_NAMES := {
	"secoffice": "보안실", "servicehall": "관리동 복도", "lift": "엘리베이터", "stairs": "비상계단", "baggage": "수하물 분류장", "arrivals": "도착층",
	"outside": "외부",
}

## Named floor points the story scripts and the debug bots use instead of their own coordinates.
const SPOTS := {
	# the night-duty room (_build_dorm): before its door in the office, and just inside it
	"dorm_front": Vector3(-21.35, 0.05, -15.7), "dorm_in": Vector3(-21.35, 0.05, -13.9),
}
## Fixed views for look-dev: [name, eye, yaw (deg, 0 = -Z), vanishing point (fraction of the image), vertical fov,
## optional pitch (deg, up +)] (debug/level_shots.gd, `-- --level-shots <dir>` on the game scene). The corridors'
## views are in ServiceHall's space: its own coordinates = these less ServiceHall.ORIGIN (-160, -320, 0).
const SKETCH_SHOTS := [
	["maze_e", Vector3(-171.4, -318.4, -16.6), 180.0, Vector2(0.5, 0.52), 72.0],      # out of the passage door, down E
	["maze_s", Vector3(-172.0, -318.4, -11.75), 90.0, Vector2(0.5, 0.52), 72.0],     # round the first corner, west along S
	["maze_w", Vector3(-183.65, -318.4, -11.2), 0.0, Vector2(0.5, 0.52), 72.0],      # north up W, the office's windows right
	["maze_w_win", Vector3(-184.3, -318.4, -17.6), -40.0, Vector2(0.5, 0.52), 72.0], # looking in at the office
	["maze_n", Vector3(-183.4, -318.4, -24.9), 90.0, Vector2(0.5, 0.52), 72.0],      # west along N
	["maze_v", Vector3(-196.1 - ServiceHall.HG, -318.4, -24.75), 180.0, Vector2(0.5, 0.52), 66.0],    # the last run to the far doors
	["maze_b", Vector3(-183.9, -318.4, -19.4), 90.0, Vector2(0.5, 0.52), 72.0],      # down B, the branch west off W
	["maze_b2", Vector3(-191.6 - ServiceHall.HG, -318.4, -19.6), 180.0, Vector2(0.5, 0.52), 72.0],   # down B2 to its dead end
	["maze_door", Vector3(-171.6, -318.45, -16.0), -90.0, Vector2(0.5, 0.52), 64.0],      # a corridor door close up (E's 회의실)
	["closet_ref", Vector3(-197.4 + JanitorCloset.SHIFT, -318.38, -11.5), 90.0, Vector2(0.5, 0.5), 70.0, -20.0],   # the user's cleaning-closet photo: from the corridor through its open door (square, --open-doors 청소도구함실)
	["closet_in", Vector3(-198.35 + JanitorCloset.SHIFT, -318.45, -11.5), 90.0, Vector2(0.5, 0.5), 84.0, -8.0],     # the cleaning closet from just inside its door
	["closet_side", Vector3(-198.5 + JanitorCloset.SHIFT, -318.45, -12.1), 35.0, Vector2(0.5, 0.5), 78.0, -10.0],   # the closet's right wall: shelving, planks, frame, scooter
	["closet_cab", Vector3(-198.4 + JanitorCloset.SHIFT, -318.45, -11.7), 125.0, Vector2(0.5, 0.5), 74.0, -12.0],   # its back left: the speckled cabinet, the sack
	["closet_sink", Vector3(-198.6 + JanitorCloset.SHIFT, -318.4, -12.6), 90.0, Vector2(0.5, 0.5), 72.0, -16.0],    # its stainless sink ([E] on the tap runs the water)
	["closet_plate", Vector3(-195.4 + ServiceHall.GROW * 0.5, -318.4, -11.5), 90.0, Vector2(0.5, 0.5), 70.0, 8.0],    # the closet's door from across V, its name over it
	["archive_door", Vector3(-171.15, -318.4, -16.5), 0.0, Vector2(0.5, 0.52), 66.0],      # E's end: the records room's door
	["archive_ref", Vector3(-170.2, -318.45, -22.35), 0.0, Vector2(0.5, 0.5), 68.0, 3.0],     # the user's storage photo: in by the door, down the middle aisle to the far door
	["archive_peek", Vector3(-171.1, -318.4, -21.0), -9.0, Vector2(0.5, 0.5), 66.0],     # from the doorway (--open-doors 자료실): the face at the back, behind the rack's end
	["archive_desk", Vector3(-165.2, -318.4, -28.3), 24.0, Vector2(0.5, 0.5), 62.0, -16.0],  # the two desks in their bay among the shelving
	["archive_desk_close", Vector3(-166.1, -318.45, -29.25), 10.0, Vector2(0.5, 0.5), 62.0, -30.0],  # the user's desk photo: the south desk, its lamp, phone, trays, open drawer
	["archive_bay", Vector3(-165.216, -318.4, -24.0), 0.0, Vector2(0.5, 0.52), 66.0],   # up the third aisle: the bay opening ahead
	["archive_aisle", Vector3(-165.216, -318.4, -22.6), 0.0, Vector2(0.5, 0.52), 70.0],   # the third aisle
	["archive_far", Vector3(-170.05, -318.4, -31.6), 0.0, Vector2(0.5, 0.5), 66.0],      # the far door close up
	["archive_table", Vector3(-170.4, -318.45, -27.0), -32.0, Vector2(0.5, 0.5), 66.0, -16.0],  # the work table and its cables
	["archive_east", Vector3(-162.011, -318.4, -22.3), 0.0, Vector2(0.5, 0.52), 70.0],   # the last aisle, against the east wall's run
	["archive_back", Vector3(-162.8, -318.4, -33.4), 148.0, Vector2(0.5, 0.52), 74.0],   # from the north-east corner back toward the door
	["archive_posters", Vector3(-163.2, -318.4, -22.25), -50.0, Vector2(0.5, 0.5), 70.0],   # the MISSING posters on the east wall and the cabinet
	["archive_posters_s", Vector3(-168.2, -318.4, -23.0), 180.0, Vector2(0.5, 0.5), 78.0],   # the two by the way in (south wall)
	["archive_files", Vector3(-164.4, -318.4, -33.9), 90.0, Vector2(0.5, 0.5), 66.0, -4.0],   # the back aisle: the file wall behind the desk
	["maze_lift", Vector3(-196.1 - ServiceHall.HG, -318.4, -10.5), 180.0, Vector2(0.5, 0.52), 66.0],
	["maze_numbers", Vector3(-196.7 - ServiceHall.HG, -318.4, -10.0), 12.0, Vector2(0.5, 0.52), 66.0],      # up V from the lift: A01, A02 … on the doors
	["power_door", Vector3(-171.75 + ServiceHall.GROW, -318.4, -14.5), -50.0, Vector2(0.5, 0.52), 66.0, 6.0],   # E's 전력실 door, its plate
	["power_in", Vector3(-170.3 + ServiceHall.GROW, -318.4, -16.0), -90.0, Vector2(0.5, 0.52), 76.0],         # the power room from its doorway
	["power_panel", Vector3(-168.7 + ServiceHall.GROW, -318.55, -16.0), -90.0, Vector2(0.5, 0.52), 58.0, -6.0],   # the lift's power panel
	["power_ref", Vector3(-168.75, -318.45, -16.05), -90.0, Vector2(0.5, 0.5), 80.0, 6.0],     # the user's plant room photo: from inside the door
	["power_right", Vector3(-167.0, -318.4, -14.2), -140.0, Vector2(0.5, 0.5), 70.0, 0.0],     # the tank, the manifold on the right wall
	["lift_car_4f", Vector3(-196.1 - ServiceHall.HG, -318.45, -3.95), 0.0, Vector2(0.5, 0.52), 82.0, 6.0],     # in the 4F car: the door, its floor screen, the panel
	["lift_escape", Vector3(-195.9 - ServiceHall.HG, -318.55, -5.05), -90.0, Vector2(0.5, 0.52), 62.0],        # the emergency escape box (the right-hand wall)
	["lift_ref", Vector3(-196.2 - ServiceHall.HG, -318.4, -3.86), 0.0, Vector2(0.5, 0.5), 86.0, 4.0],          # the user's lift photo: from the back, the door
	["lift_wall", Vector3(-196.2 - ServiceHall.HG, -318.4, -4.6), -90.0, Vector2(0.5, 0.5), 62.0],               # the car's right wall up close (the user's brushed sheet)
	["lift_doors", Vector3(-196.1 - ServiceHall.HG, -318.4, -7.4), 180.0, Vector2(0.5, 0.5), 62.0],              # the landing's doors (with --shut-lift)
	["stair_gate", Vector3(-183.85 - ServiceHall.HG, -318.4, -10.05 + ServiceHall.GROW), 180.0, Vector2(0.5, 0.5), 68.0, -4.0],  # the 4F iron gate up close
	["lift_mirror", Vector3(-195.6 - ServiceHall.HG, -318.4, -4.71), 90.0, Vector2(0.5, 0.5), 74.0],           # the mirror on the left wall
	# the player’s own body (PlayerBody), through your own eye: `--level-shots <dir> --from-player [--uniform] --shots body_down,body_mirror`
	["body_down", Vector3(-17.4, 1.62, -17.2), 0.0, Vector2(0.5, 0.5), 70.0, -62.0],
	["body_mirror", Vector3(-195.75 - ServiceHall.HG, -318.38, -4.55), 90.0, Vector2(0.5, 0.5), 74.0, -6.0],
	["lift_panel", Vector3(-195.5 - ServiceHall.HG, -318.5, -5.01), -17.0, Vector2(0.5, 0.5), 60.0, -8.0],     # the button panel, the phone
	["lift_ceiling", Vector3(-196.1 - ServiceHall.HG, -318.5, -4.6), 0.0, Vector2(0.5, 0.5), 80.0, 70.0],      # up at the ceiling's tiles
	["lift_floor", Vector3(-196.1 - ServiceHall.HG, -318.3, -4.2), 0.0, Vector2(0.5, 0.5), 80.0, -58.0],       # down at the floor
	["lift_from_hall", Vector3(-196.1 - ServiceHall.HG, -318.4, -9.0), 180.0, Vector2(0.5, 0.5), 66.0],        # in through the open doors
	["maze_stairs", Vector3(-183.65 - ServiceHall.HG, -318.4, -15.0), 180.0, Vector2(0.5, 0.52), 70.0],         # up the last run onto the open stair hall
	["stair_landing", Vector3(-183.65 - ServiceHall.HG, -318.4, -10.05 + ServiceHall.GROW), 185.0, Vector2(0.5, 0.5), 74.0, -14.0],   # on the 4F landing: the flight down, the parapet
	["stair_mouth", Vector3(-183.2 - ServiceHall.HG, -318.4, -12.3 + ServiceHall.GROW), 180.0, Vector2(0.5, 0.5), 74.0, -42.0],   # W's south end looking down onto the 4F landing (where W meets the stair hall)
	["stair_4f", Vector3(-187.8 - ServiceHall.HG, -318.4, -9.95 + ServiceHall.GROW), -160.0, Vector2(0.5, 0.5), 74.0, -38.0],
	["stair_mid", Vector3(-185.3 - ServiceHall.HG, -320.5, -3.97 + ServiceHall.GROW), 0.0, Vector2(0.5, 0.5), 74.0, -18.0],
	["stair_1f", Vector3(-186.3 - ServiceHall.HG, -331.0, -8.95 + ServiceHall.GROW), 0.0, Vector2(0.5, 0.5), 74.0, -5.0],
	["stair_3f", Vector3(-185.65 - ServiceHall.HG, -322.6, -6.6 + ServiceHall.GROW), 0.0, Vector2(0.5, 0.5), 70.0, -3.0],      # 3F's painted number over the landing
	["maze_batten", Vector3(-23.65 - ServiceHall.HG - 160.0, -318.6, -18.6), 180.0, Vector2(0.5, 0.5), 70.0, 38.0],   # a corridor batten close up
	["stair_up", Vector3(-183.6 - ServiceHall.HG, -331.0, -9.85 + ServiceHall.GROW), 180.0, Vector2(0.5, 0.5), 74.0, 32.0],
	["stair_rail", Vector3(-186.8, -320.45, -4.87), 0.0, Vector2(0.5, 0.5), 72.0, -32.0],   # down the flight from the half landing: the well's pipe railing
	["stair_turn", Vector3(-184.3, -320.5, -2.37), 22.0, Vector2(0.5, 0.5), 72.0, -18.0],   # the railing turning across the well's end
	["dorm_door", Vector3(-21.35, 1.6, -17.6), 180.0, Vector2(0.5, 0.52), 70.0],
	["dorm_in", Vector3(-21.35, 1.55, -14.6), 180.0, Vector2(0.5, 0.5), 80.0, -4.0],      # the photo's view: down the dormitory from its door
	["dorm_bed", Vector3(-20.95, 1.35, -12.9), -99.6, Vector2(0.5, 0.5), 50.0, -39.0],   # the manager asleep on his bunk (`--manager`)
	["sec_start", Vector3(-17.4, 1.6, -15.9), 0.0, Vector2(0.5, 0.52), 70.0],
	["sec_west_door", Vector3(-18.3, 1.6, -16.3), 90.0, Vector2(0.5, 0.52), 70.0],      # the key card door (west)
	["sec_east_door", Vector3(-16.0, 1.6, -16.0), -90.0, Vector2(0.5, 0.52), 70.0],     # the east wall (its door removed)
	["sec_board", Vector3(-18.9, 1.65, -29.4), -90.0, Vector2(0.5, 0.52), 60.0],        # the cork notice board
	["sec_change_lockers", Vector3(-19.6, 1.6, -29.4), 0.0, Vector2(0.5, 0.52), 64.0],        # the changing lockers (where the print and cabinet were)
	["sec_ref", Vector3(-17.4, 1.55, -15.6), 4.0, Vector2(0.5, 0.5), 76.0, 4.0],
	["sec_corner", Vector3(-18.6, 1.6, -25.0), 70.0, Vector2(0.5, 0.52), 72.0],
	["sec_booth", Vector3(-19.6, 1.6, -27.0), -55.0, Vector2(0.5, 0.52), 74.0],
	["sec_cctv_chair", Vector3(-16.4, 1.25, -24.3), -38.0, Vector2(0.5, 0.42), 72.0],
	["sec_cctv_door", Vector3(-19.0, 1.6, -27.45), -84.0, Vector2(0.5, 0.5), 72.0],     # into the CCTV room by its doorway
	["sec_back", Vector3(-26.6, 1.6, -29.6), -100.0, Vector2(0.5, 0.52), 72.0],
	["sec_south", Vector3(-17.4, 1.6, -25.2), 180.0, Vector2(0.5, 0.52), 72.0],
	["sec_calendar", Vector3(-16.45, 1.6, -17.6), 180.0, Vector2(0.5, 0.5), 60.0],         # the south wall's calendar (2026; 1987 after the breakdown)
	["sec_island", Vector3(-13.6, 1.6, -21.2), 70.0, Vector2(0.5, 0.55), 70.0],
	["sec_window", Vector3(-24.8, 1.6, -30.5), 168.0, Vector2(0.5, 0.5), 72.0],      # out of the north arm's south windows
	["sec_window_w", Vector3(-18.2, 1.6, -21.7), 92.0, Vector2(0.5, 0.5), 72.0],    # out of the south arm's west ones
	["sec_fitting", Vector3(-17.15, 1.95, -18.35), 0.0, Vector2(0.5, 0.5), 60.0, 38.0],  # up at a light fitting over the island
	["sec_desk", Vector3(-17.2, 1.35, -18.25), 0.0, Vector2(0.5, 0.5), 62.0, -24.0],    # a desk, its computer and partitions
	["sec_mug", Vector3(-16.5, 0.98, -18.55), -2.0, Vector2(0.5, 0.5), 30.0, -24.0],    # a mug on that desk, close (the user's mug photo)
	["sec_lockers", Vector3(-25.3, 1.45, -27.1), 88.0, Vector2(0.5, 0.5), 64.0, -6.0],  # the north arm's lockers and cabinets
	["sec_up", Vector3(-21.6, 1.6, -22.4), -35.0, Vector2(0.5, 0.5), 75.0, 48.0],       # up at the ceiling by the way into the north arm
	# B1, the baggage hall (BaggageHall: hall-local + ORIGIN (-160, -360, 120))
	["bhs_ref", Vector3(-160.0, -358.35, 116.4), 0.0, Vector2(0.338, 0.468), 58.0],        # the user's BHS picture: from before the lift, up the aisle
	["bhs_wide", Vector3(-160.0, -358.35, 116.4), 0.0, Vector2(0.5, 0.5), 76.0],           # the same spot, wider
	["bhs_rust", Vector3(-155.4, -358.4, 119.1), 0.0, Vector2(0.5, 0.64), 62.0],          # the user's rusting-plant photo (2026-12-10): from the stairs' door (BaggageHall.PHOTO_EYE)
	# the airport's arrivals floors (ArrivalHall, at ORIGIN (160, -400, 0): its own coordinates + that)
	["arr_photo", Vector3(157.3, -398.35, 8.7), -26.0, Vector2(0.5, 0.5), 64.0, 4.0],         # 1F as in the user's picture (2026-12-15): under the low west ceiling, past a column, the lobby's escalators and the lit 2F
	["arr_2f_south", Vector3(165.6, -392.88, 8.0), 8.0, Vector2(0.5, 0.5), 66.0, -4.0],       # from the 2F's south gallery over the well: the escalators coming up, the far gallery (user's picture, 2026-12-15)
	["arr_2f_west", Vector3(154.2, -392.88, 6.2), -38.0, Vector2(0.5, 0.5), 66.0, 0.0],       # from the 2F's west gallery along the balustrade: a column, the escalators, the lamps hanging in the well (its other picture)
	["arr_lounge", Vector3(138.0, -393.2, 4.0), -125.0, Vector2(0.5, 0.5), 66.0, 0.0],        # the gate lounge (2F): seats, the glass wall, the airliner at its bridge in fog
	["arr_board", Vector3(169.5, -398.4, 2.6), -92.0, Vector2(0.5, 0.5), 66.0, 6.0],          # the arrivals board (one row lit) and the clocks on the lobby's east wall under the 2F gallery
	["arr_board_near", Vector3(178.6, -398.4, 3.0), -90.0, Vector2(0.5, 0.5), 60.0, 16.0],     # the arrivals board (one row lit) and the clocks, close
	["arr_rail", Vector3(170.0, -392.9, -7.2), 180.0, Vector2(0.5, 0.5), 72.0, -22.0],       # from the 2F walkway's balustrade down into the lobby
	["arr_gate_rail", Vector3(155.5, -392.9, 2.0), -90.0, Vector2(0.5, 0.5), 72.0, -15.0],   # from the gate lounge's balustrade across the lobby
	["arr_apron", Vector3(154.0, -392.9, 10.5), 180.0, Vector2(0.5, 0.5), 70.0, -6.0],       # at the glass (2F): the airliner in fog, its red beacon
	["arr_gate", Vector3(151.25, -392.9, 4.0), 180.0, Vector2(0.5, 0.5), 70.0, 2.0],         # the gate door (탑승구 3) from the lounge
	["arr_esc", Vector3(156.0, -392.9, -10.0), 90.0, Vector2(0.5, 0.5), 72.0, -12.0],        # the escalators down to immigration
	["arr_immi", Vector3(136.5, -398.4, -6.8), -95.0, Vector2(0.5, 0.5), 74.0],              # immigration from the escalators' foot: queue belts, booths
	["arr_claim", Vector3(136.5, -398.4, 4.0), -90.0, Vector2(0.5, 0.5), 74.0],              # the baggage claim
	["arr_customs", Vector3(151.0, -398.4, 4.0), -90.0, Vector2(0.5, 0.5), 74.0],            # customs, open onto the lobby past its columns
	["arr_exit", Vector3(161.0, -398.4, 3.0), 90.0, Vector2(0.5, 0.5), 72.0, 4.0],           # from the lobby into the low west hall: customs, immigration, the claim
	["arr_info", Vector3(180.0, -398.4, 4.0), 58.0, Vector2(0.5, 0.5), 72.0],                # the information desk, the services under the walkway
	["arr_lift1", Vector3(176.0, -398.4, -9.0), -90.0, Vector2(0.5, 0.5), 72.0],             # 1F, the lift and the stairs' door
	["arr_lift2", Vector3(174.0, -392.9, -9.0), -90.0, Vector2(0.5, 0.5), 72.0],             # 2F, the lift and the stairs' door
	["bhs_rust_wide", Vector3(-155.4, -358.4, 119.1), 0.0, Vector2(0.5, 0.6), 80.0],      # the same, wider
	["bhs_photo", Vector3(-155.35, -358.3, 108.0), 0.0, Vector2(0.5, 0.5), 62.0, -3.0],   # up the aisle from the strip (2026-12-14: B1 re-laid round the control room)
	["bhs_photo_far", Vector3(-155.35, -358.3, 100.0), 0.0, Vector2(0.5, 0.5), 62.0, -3.0], # further along it, the lines coming down to the screening machine
	["bhs_lobby", Vector3(-157.0, -358.35, 117.0), 90.0, Vector2(0.5, 0.5), 74.0, 2.0],    # the lobby under the deck: the control room's glass and east door
	["bhs_stair", Vector3(-156.0, -358.35, 118.5), -70.0, Vector2(0.5, 0.5), 74.0, 15.0],  # the lobby's stair up to the deck, the MCC room's wall
	["bhs_mcc_door", Vector3(-154.0, -358.4, 111.2), -90.0, Vector2(0.5, 0.5), 72.0, 0.0], # the MCC room's door off the lobby
	["bhs_mcc", Vector3(-149.0, -358.4, 113.5), -90.0, Vector2(0.5, 0.5), 74.0, -4.0],     # in the MCC room: the lineup, spare parts
	["bhs_deck", Vector3(-151.4, -355.15, 109.8), 15.0, Vector2(0.5, 0.52), 76.0, -14.0],  # from the deck's north-east corner over the floor
	["bhs_desk", Vector3(-155.0, -355.15, 112.3), 0.0, Vector2(0.5, 0.5), 66.0, -12.0],    # the line control desk on the deck, the floor beyond
	["bhs_left", Vector3(-161.0, -358.35, 96.0), 75.0, Vector2(0.5, 0.5), 76.0],           # west across the problem bags
	["bhs_problem", Vector3(-163.5, -358.35, 99.0), 48.0, Vector2(0.5, 0.5), 74.0, -6.0],  # the problem bags: rack, cages, tag desk
	["bhs_back", Vector3(-155.35, -358.35, 89.5), 180.0, Vector2(0.5, 0.5), 76.0],         # from the far end back toward the lobby
	["bhs_up", Vector3(-155.35, -358.35, 102.0), 0.0, Vector2(0.5, 0.5), 80.0, 40.0],      # up at the ceiling: pipes, trays, fittings
	["bhs_gantry", Vector3(-163.6, -355.2, 111.0), 0.0, Vector2(0.5, 0.5), 70.0, -6.0],     # on the deck's north-west corner: the walk W1 north, the bridge N1 across
	["bhs_n1", Vector3(-158.0, -355.2, 100.0), -90.0, Vector2(0.5, 0.5), 70.0, -8.0],    # on the bridge N1 looking east: the screening machine beside it, E1
	["bhs_upper", Vector3(-159.2, -353.8, 88.75), -90.0, Vector2(0.5, 0.5), 70.0, -10.0], # on the upper walk U2 along the far wall, the lines coming in under it
	["bhs_u1", Vector3(-157.0, -353.8, 90.0), 180.0, Vector2(0.5, 0.5), 70.0, -14.0],    # from U1's far end looking back over the hall
	["bhs_xover", Vector3(-147.0, -358.4, 107.5), -26.6, Vector2(0.5, 0.5), 66.0, 6.0],   # the crossover X2 over the east side run, from the strip
	["bhs_s3", Vector3(-147.5, -358.4, 97.5), 19.0, Vector2(0.5, 0.5), 70.0, 14.0],       # the stair S3 down from the upper walk into the north-east corner
	["bhs_t2", Vector3(-168.0, -358.4, 93.0), 180.0, Vector2(0.5, 0.5), 72.0, 22.0],      # the problem bags, the transfer T2 overhead, the stair S1
	["bhs_t2_top", Vector3(-163.9, -355.2, 99.8), 62.0, Vector2(0.5, 0.5), 58.0, 4.0],     # from the bridge N1's west end: the running transfer T2, its bags, over the problem bags (the user's view, 2026-12-15)
	["bhs_note1", Vector3(-161.7, -358.35, 118.4), 159.5, Vector2(0.5, 0.5), 46.0, 0.0],   # the four DANGER notices (BaggageHall.DANGER): the lobby by the lift
	["bhs_note2", Vector3(-170.2, -358.35, 106.6), 72.0, Vector2(0.5, 0.5), 62.0, 2.0],     # ... by the storage room's door
	["bhs_note3", Vector3(-146.6, -358.35, 115.6), -157.0, Vector2(0.5, 0.5), 62.0, 0.0],   # ... in the MCC room
	["bhs_note4", Vector3(-154.6, -358.35, 92.8), -14.0, Vector2(0.5, 0.5), 62.0, 2.0],     # ... by the far double door
	["bhs_floor", Vector3(-156.5, -358.4, 117.2), 60.0, Vector2(0.5, 0.5), 62.0, -34.0],   # the floor's paint (gloss_floor.gdshader) in the lobby, looked down at
	["bhs_stairs_wall", Vector3(-155.9, -358.4, 112.2), 222.0, Vector2(0.5, 0.5), 74.0, 0.0],   # the lobby's south-east: the stairs' door and the stair up to the deck, in the 4F corridors' wall
	["bhs_cabinets", Vector3(-158.6, -358.4, 115.2), 18.0, Vector2(0.5, 0.5), 66.0, -2.0],   # the lobby's control cabinets side by side round the BHS column (the user's view)
	["bhs_printer", Vector3(-166.0, -358.45, 111.1), 6.0, Vector2(0.5, 0.5), 60.0, -20.0],   # the supervisor's desk: the printer beside the PC
	["bhs_over", Vector3(-172.5, -352.8, 108.5), -42.0, Vector2(0.5, 0.5), 84.0, -24.0],   # high in the west, over the strip: the floor to the north-east
	["bhs_over2", Vector3(-143.5, -352.8, 89.5), 145.0, Vector2(0.5, 0.5), 84.0, -24.0],   # high in the north-east looking back over the lines
	["bhs_cross", Vector3(-156.0, -358.35, 89.4), 90.0, Vector2(0.5, 0.5), 70.0, 4.0],     # west under the west lines where they run high (the far end)
	["bhs_scan1", Vector3(-147.0, -358.35, 97.0), 180.0, Vector2(0.5, 0.5), 66.0, -8.0],   # LINE 1's scan station from the north-east
	["bhs_scan2", Vector3(-147.0, -358.35, 106.5), 0.0, Vector2(0.5, 0.5), 66.0, -8.0],    # LINE 2's on the strip
	["bhs_scan3", Vector3(-166.5, -358.35, 106.5), 0.0, Vector2(0.5, 0.5), 66.0, -8.0],    # LINE 3's on the strip
	["bhs_scan4", Vector3(-166.5, -358.35, 97.0), 180.0, Vector2(0.5, 0.5), 66.0, -8.0],   # LINE 4's from the north-west
	["bhs_eds", Vector3(-155.0, -358.35, 102.0), -35.0, Vector2(0.5, 0.5), 70.0, 5.0],     # the screening machine over the east lines, its monitor over the aisle
	["bhs_in", Vector3(-155.35, -358.35, 96.0), 0.0, Vector2(0.5, 0.5), 72.0, 12.0],       # the lines coming in high through the far wall
	["bhs_out", Vector3(-149.0, -358.35, 106.0), -70.0, Vector2(0.5, 0.5), 70.0, 4.0],     # the east lines going into the east wall
	["bhs_motors", Vector3(-162.5, -358.35, 93.0), -35.0, Vector2(0.5, 0.5), 66.0, 15.0],  # LINE 4's gearmotors where it runs high
	["bhs_steam", Vector3(-155.35, -358.35, 108.2), 0.0, Vector2(0.5, 0.5), 70.0, -2.0],   # steam out of the drain in the aisle
	["bhs_smoke", Vector3(-155.4, -358.4, 109.0), 0.0, Vector2(0.5, 0.5), 70.0, 4.0],      # smoke off the floor up the aisle (2026-12-11), the red light in it
	["bhs_control", Vector3(-165.0, -358.4, 114.6), 90.0, Vector2(0.5, 0.5), 66.0, -4.0],     # the control room: video wall, mimic panel, consoles
	["bhs_control_out", Vector3(-166.0, -358.35, 105.5), 160.0, Vector2(0.5, 0.5), 70.0, -4.0],  # the control room's north glass and door from the strip
	["bhs_store_out", Vector3(-166.0, -358.35, 107.0), 80.0, Vector2(0.5, 0.5), 72.0, 2.0],      # the storage room's door and its hall side from the strip (2026-12-12)
	["store_lockers", Vector3(-182.3, -358.4, 108.6), 0.0, Vector2(0.5, 0.5), 66.0, 2.0],      # in the storage room: the coin lockers and C-13 (no number plates, 2026-12-12)
	["store_stain", Vector3(-174.9, -358.35, 108.8), 28.0, Vector2(0.5, 0.5), 70.0, -40.0],     # in the storage room: the first stain, in from the door
	["bhs_staff", Vector3(-147.5, -358.35, 95.5), -120.0, Vector2(0.5, 0.5), 74.0, -6.0],    # the north-east: the handlers' corner
]

var zones := {}            # name -> LightZone
var spawns := {}           # name -> Transform3D
var sec_entry: Dictionary          # the office's west door: the steel key card door (steel_door, sec_reader beside it);
                                   # past it a dark vestibule (sec_vestibule)
var sec_locked: Array = []          # the office's doors that only rattle
var sec_root: Node3D               # the office's own node (everything on VIS_OFFICE)
var sec_view_panes: Array[MeshInstance3D] = []   # the backings of its big windows (SEC_VIEW_*)
var sec_view: PortalView           # what they show, the maze (_update_sec_view): live while your eye is in the office
var sec_inview: PortalView         # the maze's side of those windows: the office, live while your eye is near them
var service_hall: ServiceHall      # the maze of corridors round the office, far below (ServiceHall.ORIGIN)
var lift: Lift                     # at the corridors' far end (4F), down to the baggage hall (B1)
var baggage_hall: BaggageHall      # B1, far below (BaggageHall.ORIGIN)
var stairs: StairCore              # the stairwell's B1 door and the hall's south-wall door it opens on, joined
var arrival_hall: ArrivalHall      # the airport's arrivals floors 1F and 2F, far off (ArrivalHall.ORIGIN)
var stairs_2f: StairCore           # the stair hall's 2F door and ArrivalHall's 2F east-wall door, joined
var stairs_1f: StairCore           # and 1F's
var sec_dorm: Dictionary           # the night-duty room's door in the office's south wall (opens: open_dorm)
var sec_calendar_year: Label3D    # the office calendar's year: "2026", "1987" after the lift breaks down (Geo.set_text)
var dorm_bed: Node3D               # the night-duty room's bed (its local y 0.54 = the blanket's top, its head at +X)
var sec_cctv_chair: Node3D         # the CCTV room's operator chair, the manager's (he swivels it round: OfficeNpc.set_chair)
var sec_locker: Dictionary         # changing locker 04 on the north arm's north wall (OfficeKit.lockers hollow)
signal locker_toggled(open: bool)
var sec_reader: CardReader         # by the west door (sec_entry), room side; off until the story wants it
var sec_drawers := {}              # a1..a3 CRT desk, c1..c3 the guard's desk, f1..f4 filing, l1..l4 lateral
var sec_vestibule_end: MeshInstance3D   # the far wall of the dark vestibule outside the west door
var sec_vestibule: Array[MeshInstance3D] = []   # all of that vestibule's black boxes (a story lines them with a portal)

static var current: Terminal


func build() -> void:
	current = self
	_build_zones()
	_build_security_office()
	_build_vertical()
	_build_reverb()
	_define_spawns()
	# no light here casts shadows: none but their own may reach into the lift car (or the wall its mirror hangs on) or
	# the night-duty room
	for l: Light3D in find_children("*", "Light3D", true, false):
		if l.light_cull_mask & ~(Geo.VIS_SEALED | Mirror.VIS_BEHIND) != 0:
			l.light_cull_mask &= ~(Geo.VIS_SEALED | Mirror.VIS_BEHIND)
	Geo.fit_labels(self)


## Every footprint of a zone (ZONE_RECTS holds one Rect2 or several).
static func zone_rects(zn: String) -> Array:
	var r: Variant = ZONE_RECTS[zn]
	return r if r is Array else [r]


## A named point from SPOTS.
func spot(name_text: String) -> Vector3:
	assert(SPOTS.has(name_text), "Terminal spot " + name_text)
	return SPOTS[name_text]


func _build_zones() -> void:
	var z := LightZone.new()
	z.name = "Zone_secoffice"
	add_child(z)
	z.setup("secoffice", "보안실", SEC_LIGHT, 5.0)
	zones["secoffice"] = z


func _smoke(box: AABB, noise_seed: int, density := 0.065, albedo := Color(0.72, 0.86, 0.9), glow := Color.BLACK) -> FogMaterial:
	var smoke := FogVolume.new()
	smoke.name = "LoungeSmoke"
	smoke.size = box.size
	var fm := FogMaterial.new()
	fm.density = density
	fm.albedo = albedo
	fm.emission = glow
	fm.edge_fade = 0.04
	var noise := FastNoiseLite.new()
	noise.frequency = 0.07
	noise.fractal_octaves = 3
	noise.seed = noise_seed
	var tex := NoiseTexture3D.new()           # about a texel a metre, so the drifts keep their size
	tex.width = maxi(8, int(box.size.x))
	tex.height = maxi(8, int(box.size.y * 1.15))
	tex.depth = maxi(8, int(box.size.z))
	tex.noise = noise
	fm.density_texture = tex
	smoke.material = fm
	add_child(smoke)
	smoke.position = box.get_center()
	return fm


## The security office (보안실, the story's 관리실): where the night shift starts. Built after the police-station
## concept art the user gave (Hitman Absolution's; "이렇게해줘 보안실, 이런 기역자"), about twice the size of the room
## it was: an L (ㄱ). Its south arm (SEC_LEG) runs north; from its south end you look up it as in the concept art —
## steel-framed windows with papers taped on them down both walls between pilasters, and at the far end the CCTV
## room's corner block (SEC_CCTV) with its counter
## window and a television on a bracket at its corner (no clocks in the office any more — user); past it on the left the north arm
## (SEC_BAR) turns west. Black-and-white checkerboard vinyl, cream plaster with a darker band at the foot, steel beams
## under a plaster ceiling, pipes, twin-tube fluorescent fittings hung on rods (one dead), brass ceiling fans turning;
## steel desks in pairs buried in folders and papers with old PCs, the reception counter with its glazing, beige,
## olive and grey filing cabinets, lockers, a water cooler, the radio chargers, a coat rack, posters.
## Its one door is the west door (sec_entry: the steel key card door; past it a dark vestibule, which the story lines
## with a portal onto the corridors); it rattles until a story opens it. The night-duty room's door opens (open_dorm).
## The east wall is plain. (The store room's door in the north arm's north wall was removed — user.) Drawers that
## open ([E], Drawer; sec_drawers): the CRT desk's (a), the guard's (c; the key card is in c3), a filing cabinet (f)
## and two lateral cabinets (l). It all stands on VIS_OFFICE, the only render layer its lights reach (office_layers).
func _build_security_office() -> void:
	sec_root = Node3D.new()
	sec_root.name = "SecurityOffice"
	add_child(sec_root)
	var o := sec_root
	_sec_shell(o)
	_sec_ceiling(o)
	# a little smoke hanging in the air, so the light under the fittings shows faintly (user: "약간의 스모크도")
	for r: Rect2 in sec_floor_rects():
		_smoke(AABB(Vector3(r.position.x, 0.0, r.position.y), Vector3(r.size.x, SEC_CEIL, r.size.y)), 31, 0.062, Color(0.8, 0.78, 0.72)).height_falloff = 0.0
	_cctv_room(o)
	var sets := {}
	_sec_south(o, sets)
	_sec_desks(o, sets)
	_sec_walls(o, sets)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2170
	for k: String in sets:
		var arr: Array = sets[k]
		for i in arr.size():
			var dr: Drawer = arr[i]
			sec_drawers["%s%d" % [k, i + 1]] = dr
			OfficeKit.clutter(dr.inside, rng, dr.size.x, dr.size.z)
	sec_reader = CardReader.create(o, Vector3(SEC_LEG.position.x + 0.165, 1.2, SEC_ENTRY_Z + 0.83), PI / 2)   # latch side
	sec_reader.interactable.enabled = false
	# outside the west door: a short dark vestibule (black, no light), its far wall where the way in arrives
	var black := Mats.get_mat("black")
	var vx := SEC_LEG.position.x - 1.25
	sec_vestibule.append(Geo.box(self, Vector3(vx, -0.05, SEC_ENTRY_Z), Vector3(2.3, 0.1, 2.9), black))
	sec_vestibule.append(Geo.box(self, Vector3(vx, 2.55, SEC_ENTRY_Z), Vector3(2.3, 0.1, 2.9), black, false))
	for sz in [-1.0, 1.0]:
		sec_vestibule.append(Geo.box(self, Vector3(vx, 1.3, SEC_ENTRY_Z + sz * 1.4), Vector3(2.3, 2.6, 0.1), black))
	sec_vestibule_end = Geo.box(self, Vector3(SEC_LEG.position.x - 2.35, 1.3, SEC_ENTRY_Z), Vector3(0.1, 2.6, 2.9), black)
	sec_vestibule.append(sec_vestibule_end)
	for dd: Dictionary in sec_locked:
		var d := dd
		(d.use as Interactable).callback = func(): rattle(d)
	office_layers(o)
	office_layers(zones.secoffice)
	# the window backings show sec_view to your eye only: off the office's layer, so the maze's view in through the
	# same windows (sec_inview, which sees only that layer) looks straight through them
	for p in sec_view_panes:
		p.layers = Geo.VIS_PORTAL_HIDDEN
	_build_dorm()
	# what the big windows look out on: the maze of corridors round the office, far below, its lights always on
	service_hall = ServiceHall.new()
	add_child(service_hall)
	service_hall.build()
	service_hall.zone.set_on(true, true)


## The way off the 4th floor: the lift at the corridors' far end (Lift; its car stands behind V's south wall, one
## landing only now that the lounge is gone) and the stair hall (StairCore, barred on every floor). The lift runs on the
## power room's lift panel (PowerRoom): thrown back on, the lift has power again.
func _build_vertical() -> void:
	baggage_hall = BaggageHall.build(self)
	# the airport's arrivals floors, 2F and 1F (ArrivalHall, user 2026-12-12): the lift stops there too, and the stair
	# hall's 2F and 1F doors open onto them
	arrival_hall = ArrivalHall.build(self)
	lift = Lift.link(self, service_hall.lift_car, baggage_hall.lift_car, 4, -1, 0)
	lift.add_landing(arrival_hall.lift_cars[2], 2)
	lift.add_landing(arrival_hall.lift_cars[1], 1)
	stairs = StairCore.link(self, service_hall.stair_door, baggage_hall.stair_door, baggage_hall)
	stairs_2f = StairCore.link(self, service_hall.stair_doors[2], arrival_hall.stair_doors[2], arrival_hall)
	stairs_1f = StairCore.link(self, service_hall.stair_doors[1], arrival_hall.stair_doors[1], arrival_hall)
	service_hall.power_room.switched_on.connect(func(): lift.set_powered(true))


## The night-duty room behind the office's south wall (user: "사무실 안에 숙직실 있잖아, 거기 작은 숙직 공간 임의로
## 만들어줘"; then, with a photo of a bunker dormitory: "숙직실 내부는 이렇게 해줘. 텍스처랑 아주 작은 부분까지"):
## DormRoom — a long cast-concrete room of steel bunk beds, lockers and caged lights south of the office (it outgrew the
## 1.8 m it had between the office and the corridors' S; the corridors are built elsewhere, so nothing shows both). On
## Geo.VIS_SEALED with its own lights. Its door: sec_dorm, open_dorm; the manager's bed: dorm_bed.
func _build_dorm() -> void:
	dorm_bed = DormRoom.build(self, SEC_DORM_X)


## Opens (or shuts) changing locker 04 on the north arm's north wall (sec_locker): its door swings out on its hinge with a tinny creak / a
## small steel slam; locker_toggled tells the story.
func open_locker(open: bool) -> void:
	sec_locker.open = open
	(sec_locker.use as Interactable).prompt = "사물함 닫기" if open else "사물함 열기"
	var door: Node3D = sec_locker.door
	var tw := door.create_tween()
	tw.tween_property(door, "rotation:y", -1.9 if open else 0.0, 0.55 if open else 0.35) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if open else Tween.EASE_IN)
	var at := door.global_position + Vector3(0, 1.0, 0)
	if open:
		Snd.play_at("drawer_open_2", at, -10.0, 0.72, 4.0)
		Snd.play_at("lock_click", at, -14.0, 1.25, 3.0)
	else:
		tw.tween_callback(func(): Snd.play_at("door_slam", at, -20.0, 1.7, 4.0))
	locker_toggled.emit(open)


## Opens (or shuts) the night-duty room's door, into the room, over `time` s. The door is the player's to open and
## shut ([E]) and the story's: the shift colleague goes in there and is not seen again.
func open_dorm(open: bool, time := 0.7) -> void:
	var leaf: Node3D = sec_dorm.leaf
	if not open:
		# not on whoever stands in the doorway
		var p := get_tree().get_first_node_in_group("player") as Node3D
		if p:
			var q := (sec_dorm.root as Node3D).global_transform.affine_inverse() * p.global_position
			if absf(q.x) < 0.5 and absf(q.z) < 0.85:
				return
	sec_dorm.open = open
	(sec_dorm.use as Interactable).prompt = "문 닫기" if open else "문 열기"
	(sec_dorm.block as StaticBody3D).collision_layer = 0 if open else Geo.LAYER_WORLD
	var at := (sec_dorm.root as Node3D).global_position + Vector3(0, 1.0, 0)
	door_sound(open, at, -7.0 if open else -11.5, time)
	var tw := leaf.create_tween()
	tw.tween_property(leaf, "rotation:y", deg_to_rad(-86.0) if open else 0.0, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if open else Tween.EASE_IN)


## Puts `node` and everything under it on the security office's render layer (VIS_OFFICE), the only one the office's
## own lights reach: nothing here casts shadows, so without it they would light the dark staff passage and the
## baggage hall through the walls. Anything the story adds to the office later goes through here too.
static func office_layers(node: Node) -> void:
	var all: Array = [node]
	all.append_array(node.find_children("*", "VisualInstance3D", true, false))
	for n in all:
		if n is Light3D:
			(n as Light3D).light_cull_mask = VIS_OFFICE
			(n as Light3D).layers |= VIS_OFFICE      # a camera that sees only the office (sec_inview) keeps its lights
		elif n is VisualInstance3D:
			(n as VisualInstance3D).layers = VIS_OFFICE


## What has a floor and a ceiling: the office (the L as it was) and the CCTV room in it. The corner block the CCTV room
## once filled, outside its own north and east walls, is outside the building now.
static func sec_floor_rects() -> Array[Rect2]:
	var cw := SEC_CCTV.position.x               # the CCTV room's west face (the office's wall up to the north wall)
	var cs := SEC_CCTV.end.y                    # its south face (the office's wall out to the east wall)
	return [Rect2(SEC_LEG.position.x, cs, SEC_LEG.size.x, SEC_LEG.end.y - cs),
		Rect2(SEC_LEG.position.x, SEC_LEG.position.y, SEC_CCTV.end.x - SEC_LEG.position.x, cs - SEC_LEG.position.y),
		Rect2(SEC_BAR.position.x, SEC_BAR.position.y, cw - SEC_BAR.position.x, SEC_BAR.size.y),
		Rect2(cw, SEC_CCTV.position.y, SEC_CCTV.size.x, SEC_BAR.end.y - SEC_CCTV.position.y)]


## Floor, walls, pilasters and doors. The east wall is the staff passage's (3 m, _build_baggage): it goes on up to the
## ceiling over it and is lined on the room side round the passage door.
func _sec_shell(o: Node3D) -> void:
	var wm := Mats.get_mat("plaster_wall")
	for r: Rect2 in sec_floor_rects():
		var c := r.get_center()
		Geo.box(o, Vector3(c.x, -0.05, c.y), Vector3(r.size.x, 0.1, r.size.y), Mats.get_mat("floor_office_stone"))
	var h := SEC_CEIL + 0.2
	var west := SEC_LEG.position.x
	var north := SEC_BAR.position.y
	var bx := SEC_BAR.position.x
	var ls := SEC_LEG.position.y
	var south := SEC_LEG.end.y
	Geo.wall(o, Vector2(west, south), Vector2(-12.4, south), h, wm, 0.3, [[SEC_DORM_X - west - 0.475, SEC_DORM_X - west + 0.475, 2.13]])
	# the west wall and the north arm's south wall are holed for the big windows (head and sill, SEC_VIEW_*), each
	# with a blocker in its plane
	var hw := SEC_VIEW_SIZE.x * 0.5
	var head := SEC_VIEW_Y + SEC_VIEW_SIZE.y * 0.5
	var sill := SEC_VIEW_Y - SEC_VIEW_SIZE.y * 0.5
	var cuts_w := [[SEC_ENTRY_Z - ls - 0.55, SEC_ENTRY_Z - ls + 0.55, 2.2]]      # the steel key card door's opening
	for z: float in SEC_VIEW_W:
		cuts_w.append([z - ls - hw, z - ls + hw, head, sill])
		Geo.blocker(o, Vector3(west, SEC_VIEW_Y, z), Vector3(0.3, SEC_VIEW_SIZE.y, SEC_VIEW_SIZE.x))
	Geo.wall(o, Vector2(west, ls), Vector2(west, south), h, wm, 0.3, cuts_w)
	var cuts_n := []
	for x: float in SEC_VIEW_N:
		cuts_n.append([x - bx - hw, x - bx + hw, head, sill])
		Geo.blocker(o, Vector3(x, SEC_VIEW_Y, ls), Vector3(SEC_VIEW_SIZE.x, SEC_VIEW_SIZE.y, 0.3))
	Geo.wall(o, Vector2(bx, ls), Vector2(west, ls), h, wm, 0.3, cuts_n)
	Geo.wall(o, Vector2(bx, north), Vector2(bx, ls), h, wm, 0.3)     # (its archive door was removed — user: "문서고 문 없애")
	Geo.wall(o, Vector2(bx, north), Vector2(SEC_CCTV.position.x + 0.2, north), h, wm, 0.3)   # (its store-room door removed — user)
	# (where the store room's door was hung a framed aircraft print — taken down for the lockers, user: "액자 치우고")
	Geo.wall(o, Vector2(-12.4, north), Vector2(-12.4, south), h - 3.0, wm, 0.3, [], 3.0)
	# the room side lined in one piece: no door in it (the 관계자 외 출입금지 door was removed — user: "사무실 내부에
	# 자제창고랑 관계자 출입금지 문 없애줘"); the passage's door stays on its far side (_security_door), and a collider
	# in the lining keeps you (and the [E] ray) out of its opening
	Geo.box(o, Vector3(-12.555, SEC_CEIL * 0.5, (SEC_CCTV.end.y + south - 0.15) * 0.5), Vector3(0.02, SEC_CEIL, south - 0.15 - SEC_CCTV.end.y), wm, false)
	Geo.blocker(o, Vector3(-12.555, 1.1, -16.0), Vector3(0.02, 2.2, 1.1))
	# pilasters under the beams, down both walls of the south arm and on the north arm's walls
	for zz: float in SEC_BEAMS_Z:
		_pilaster(o, Vector3(west + 0.3, 0, zz), true)
		if zz > SEC_CCTV.end.y:
			_pilaster(o, Vector3(-12.55 - 0.15, 0, zz), true)
	for x: float in SEC_BEAMS_X:
		_pilaster(o, Vector3(x, 0, north + 0.3), false)
	_pilaster(o, Vector3(SEC_BEAMS_X[1], 0, ls - 0.3), false)
	# the west door is the steel key card door (it and the '관계자 외 출입금지' door swapped places — user: "카드 키
	# 대고 나갈 수 있는 문을 관계자 외 출입금지 문 위치로"); turned so it opens into the room (rotation.y > 0)
	sec_entry = steel_door(o, Vector3(west, 0, SEC_ENTRY_Z), PI)
	# the night-duty room's door opens (its room is _build_dorm; a threshold under it on the office's layer)
	sec_dorm = OfficeKit.door(o, Vector3(SEC_DORM_X, 0, south), PI / 2, "숙직실")
	sec_dorm.open = false
	(sec_dorm.use as Interactable).callback = func(): open_dorm(not sec_dorm.open)
	Geo.box(o, Vector3(SEC_DORM_X, -0.0175, south + 0.075), Vector3(0.95, 0.045, 0.15), Mats.std(Color(0.3, 0.22, 0.14), 0.6))
	sec_locked = [sec_entry]


## A framed print on a wall face (facing +Z after `rot_y`, `at` on the face): a thin black frame, a white mat, the
## picture `tex` once across `size` (m).
func _framed_print(o: Node3D, at: Vector3, rot_y: float, tex: String, size: Vector2) -> void:
	var h := Node3D.new()
	o.add_child(h)
	h.position = at
	h.rotation.y = rot_y
	var mat_w := 0.05
	var fw := 0.025
	var outer := size + Vector2(mat_w + fw, mat_w + fw) * 2.0
	var black := Mats.std(Color(0.05, 0.05, 0.05), 0.4)
	Geo.box(h, Vector3(0, 0, 0.004), Vector3(outer.x - fw * 2.0, outer.y - fw * 2.0, 0.008), Mats.std(Color(0.9, 0.89, 0.85), 0.85), false)
	for sx in [-1.0, 1.0]:
		Geo.box(h, Vector3(sx * (outer.x - fw) * 0.5, 0, 0.012), Vector3(fw, outer.y, 0.024), black, false)
		Geo.box(h, Vector3(0, sx * (outer.y - fw) * 0.5, 0.012), Vector3(outer.x, fw, 0.024), black, false)
	var q := QuadMesh.new()
	q.size = size
	var pic := MeshInstance3D.new()
	pic.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(tex)
	m.roughness = 0.6
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	pic.material_override = m
	h.add_child(pic)
	pic.position = Vector3(0, 0, 0.0085)
	# a sheet of glass over it, catching the light a little
	var glass := Mats.std(Color(1, 1, 1, 0.06), 0.05)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Geo.box(h, Vector3(0, 0, 0.016), Vector3(outer.x - fw * 2.0, outer.y - fw * 2.0, 0.002), glass, false)


## A plaster pilaster against a wall (0.6 wide, standing 0.3 proud of it) with a base and a plain capital under the
## beam; `along_z`: on a wall running along Z.
func _pilaster(o: Node3D, at: Vector3, along_z: bool) -> void:
	var wm := Mats.get_mat("plaster_wall")
	var s := Vector3(0.3, SEC_CEIL, 0.6) if along_z else Vector3(0.6, SEC_CEIL, 0.3)
	Geo.box(o, at + Vector3(0, SEC_CEIL * 0.5, 0), s, wm)
	var grow := Vector3(0.06, 0, 0.12) if along_z else Vector3(0.12, 0, 0.06)
	Geo.box(o, at + Vector3(0, SEC_CEIL - 0.45, 0), s * Vector3(1, 0, 1) + grow + Vector3(0, 0.1, 0), wm, false)
	Geo.box(o, at + Vector3(0, 0.06, 0), s * Vector3(1, 0, 1) + grow * 0.5 + Vector3(0, 0.12, 0), Mats.get_mat("metal_dark"), false)


## The ceiling (the corridors' marbled tiles, Mats "ceiling_corridor_tile" — user: "복도 천장 텍스처를 사무실 천장에
## 넣어줘") and its steel beams, the pipes along it, the fluorescent fittings hung on rods (the zone's
## panels with no housing of their own; one dead), the brass ceiling fans.
func _sec_ceiling(o: Node3D) -> void:
	var y := SEC_CEIL
	for r: Rect2 in sec_floor_rects():
		var c := r.get_center()
		Geo.box(o, Vector3(c.x, y + 0.15, c.y), Vector3(r.size.x, 0.3, r.size.y), Mats.get_mat("ceiling_corridor_tile"), false)
	var west := SEC_LEG.position.x
	var north := SEC_BAR.position.y
	for zz: float in SEC_BEAMS_Z:
		var be := -12.4 if zz > SEC_CCTV.end.y else SEC_CCTV.end.x      # the one over the CCTV room ends at its east wall
		_ibeam(o, Vector3((west + be) * 0.5, y, zz), be - west, true)
	for x: float in SEC_BEAMS_X:
		_ibeam(o, Vector3(x, y, SEC_BAR.get_center().y), SEC_BAR.size.y, false)
	_ibeam(o, Vector3((west + SEC_CCTV.position.x) * 0.5, y - 0.005, -29.0), SEC_CCTV.position.x - west, true)
	# pipes along the south arm's east side, and along its west side on into the north arm along its north wall — that
	# run between the big windows' heads and the beams' bottom flanges, so it never crosses a window
	var pipe := Mats.std(Color(0.42, 0.4, 0.36), 0.45, 0.6)
	var conduit := Mats.std(Color(0.3, 0.32, 0.3), 0.5, 0.5)
	var py := (SEC_VIEW_Y + SEC_VIEW_SIZE.y * 0.5 + y - 0.3825) * 0.5
	_duct_run(o, Vector3(-13.05, y - 0.54, SEC_LEG.end.y - 0.3), Vector3(-13.05, y - 0.54, SEC_CCTV.end.y - 0.05), 0.065, pipe)
	_duct_run(o, Vector3(-13.3, y - 0.53, SEC_LEG.end.y - 0.3), Vector3(-13.3, y - 0.53, SEC_CCTV.end.y - 0.05), 0.04, conduit)
	_duct_run(o, Vector3(west + 0.6, py, SEC_LEG.end.y - 0.3), Vector3(west + 0.6, py, north + 0.6), 0.05, pipe)
	Geo.sphere(o, Vector3(west + 0.6, py, north + 0.6), 0.055, pipe)
	_duct_run(o, Vector3(west + 0.6, py, north + 0.6), Vector3(SEC_BAR.position.x + 0.3, py, north + 0.6), 0.05, pipe)
	# the fittings: [x, z, along x, energy (0 = dead)]
	var z: LightZone = zones.secoffice
	# (over each desk island, the south arm's and the north arm's: a row of three along it, one over each block —
	# user: "자리위에 조명도 추가해주고")
	for p: Array in [[-19.9, -16.4, false, 2.4], [-14.9, -16.4, false, 2.4],
			[-18.65, -19.6, true, 2.4], [-17.15, -19.6, true, 2.4], [-15.65, -19.6, true, 2.4], [-19.9, -23.75, false, 2.4], [-14.9, -23.75, false, 2.4],     # (-19.9 was dead; lit — user: "여기에 천장조명 하나 달자")
			[-19.1, -27.4, false, 2.0], [-19.1, -30.3, false, 1.8], [-24.975, -28.8, true, 2.0], [-23.475, -28.8, true, 2.0],
			[-21.725, -28.8, true, 2.0]]:        # (a little east of its desk: its chain clears the pipe overhead)
		_sec_fitting(o, z, Vector3(p[0], y - 0.72, p[1]), p[2], p[3])        # the tubes' level (the trough hangs 7 cm lower)
	z.add_hum(Vector3(-17.4, y - 0.9, -18.0), -24.0)
	z.add_hum(Vector3(-23.5, y - 0.9, -28.8), -26.0)
	for f: Vector2 in [Vector2(-17.4, -16.4), Vector2(-17.15, -21.0), Vector2(-18.6, -23.6), Vector2(-24.0, -27.0), Vector2(-26.1, -30.85)]:
		OfficeKit.ceiling_fan(o, Vector3(f.x, 0, f.y), y, true, 0.75)


## A steel I-beam under the ceiling, `length` along X (`along_x`) or Z, centred on `c` (its top at c.y).
func _ibeam(o: Node3D, c: Vector3, length: float, along_x: bool) -> void:
	var m := Mats.std(Color(0.22, 0.24, 0.22), 0.55, 0.45)
	var l := Vector3(length, 0, 0) if along_x else Vector3(0, 0, length)
	var w := Vector3(0, 0, 1) if along_x else Vector3(1, 0, 0)
	Geo.box(o, c + Vector3(0, -0.2, 0), l + Vector3(0, 0.36, 0) + w * 0.016, m, false)
	for fy in [-0.03, -0.37]:
		Geo.box(o, c + Vector3(0, fy, 0), l + Vector3(0, 0.025, 0) + w * 0.19, m, false)


## One of the office's light fittings, its tubes at `at` (lengthwise along X or Z): the old industrial twin-tube kind
## (OfficeKit.tube_fitting — user, with photos of one: "조명 이런 형태로 바꿔줘"), its tubes and slots lit by the zone's
## panel material, or dead and grey. Its light keeps close to it (user, with a dark old-office reference: "어두운데 불이
## 켜져있고, 그 조명 주변만 밝은 연출"): a shadowed spot under the trough throws a warm pool on the floor and desks, a
## short area light lights what stands just round it, a small light inside the trough lights the reflector, an up-light
## the ceiling round the fitting (a soft glow in the haze), and only a faint fill reaches the dark between the pools.
func _sec_fitting(o: Node3D, z: LightZone, at: Vector3, along_x: bool, energy: float) -> void:
	var len := 1.3
	var ps := Vector2(len - 0.1, 0.12) if along_x else Vector2(0.12, len - 0.1)
	if energy <= 0.0:
		OfficeKit.tube_fitting(o, at, along_x, SEC_CEIL, Mats.std(Color(0.55, 0.56, 0.54), 0.3), Mats.get_mat("black"))
		return
	OfficeKit.tube_fitting(o, at, along_x, SEC_CEIL, z.panel_mat, z.panel_mat)
	var inner := Geo.omni(z, at + Vector3(0, 0.03, 0), SEC_LIGHT, energy * 0.35, 0.36)
	inner.light_specular = 0.5
	inner.light_volumetric_fog_energy = 0.0
	z.add_light(inner)
	if energy > 0.0:
		var area := Geo.area_light(z, at + Vector3(0, -0.03, 0), ps, SEC_LIGHT, energy * 0.6, 3.2)
		area.light_volumetric_fog_energy = 0.2
		z.add_light(area)
		var pool := Geo.spot(z, at + Vector3(0, -0.09, 0), at + Vector3(0, -0.09, 0), SEC_LIGHT, energy * 3.9, 6.0, 46.0, true)
		pool.rotation.x = -PI / 2
		pool.spot_attenuation = 1.3
		pool.spot_angle_attenuation = 1.9
		pool.shadow_blur = 2.2
		pool.light_specular = 0.45
		pool.light_volumetric_fog_energy = 0.5
		z.add_light(pool)
		var up := Geo.omni(z, at + Vector3(0, 0.35, 0), SEC_LIGHT, energy * 0.24, 2.4)
		up.light_specular = 0.0
		up.light_volumetric_fog_energy = 0.35
		z.add_light(up)
		var fill := Geo.omni(z, at + Vector3(0, -0.8, 0), SEC_SHADE, energy * 0.42, 6.5)      # cool, like the bounce in the dark (a little up — user: "아주 살짝만 밝았으면")
		fill.light_specular = 0.0
		fill.light_volumetric_fog_energy = 0.0
		z.add_light(fill)


## A straight horizontal run of pipe from `a` to `b` (along X or Z): flanged every couple of metres, hung on rods.
static func _duct_run(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> void:
	var d := b - a
	var l := d.length()
	var along_x := absf(d.x) > absf(d.z)
	var run := Geo.cyl(parent, (a + b) * 0.5, r, l, mat, false, 12)
	if along_x:
		run.rotation.z = PI / 2
	else:
		run.rotation.x = PI / 2
	var n := int(l / 2.2)
	for k in range(1, n + 1):
		var p := a + d * (float(k) / (n + 1))
		var f := Geo.cyl(parent, p, r + 0.015, 0.04, mat, false, 12)
		if along_x:
			f.rotation.z = PI / 2
		else:
			f.rotation.x = PI / 2
		Geo.cyl(parent, Vector3(p.x, (p.y + r + SEC_CEIL) * 0.5, p.z), 0.006, SEC_CEIL - p.y - r, Mats.get_mat("metal_dark"), false, 6)


## An office chair (the Tripo one, else a plain seat) facing +Z at rot 0.
func _sec_chair(o: Node3D, pos: Vector3, rot_y: float) -> Node3D:
	if TripoProps.exists("security", "SEC_OfficeChair"):
		return TripoProps.spawn(o, "security", "SEC_OfficeChair", pos, rot_y, true)
	var n := Node3D.new()
	o.add_child(n)
	n.position = pos
	n.rotation.y = rot_y
	Geo.box(n, Vector3(0, 0.45, 0), Vector3(0.5, 0.08, 0.5), Mats.get_mat("seat"))
	return n


## A pair of steel desks pushed together face to face across `at` (along X), a low screen between them; returns the
## south desk's drawers when `live`.
func _sec_pair(o: Node3D, at: Vector3, south: Array, north_items: Array, seed_n: int, live := false) -> Array[Drawer]:
	var dk := Vector3(SEC_DESK_W, OfficeKit.DESK_H, 0.75)
	var dr := OfficeKit.desk(o, at + Vector3(0, 0, 0.375), 0.0, dk, -1.0, live, "steel")
	OfficeKit.desk(o, at + Vector3(0, 0, -0.375), PI, dk, 1.0, false, "steel")
	OfficeKit.dress(o, at + Vector3(0, 0, 0.375), 0.0, Vector2(dk.x, dk.z), south, seed_n)
	OfficeKit.dress(o, at + Vector3(0, 0, -0.375), PI, Vector2(dk.x, dk.z), north_items, seed_n + 1)
	return dr


## An island of pairs of desks pushed together along X round `c`, every desk the same size and the pairs evenly
## spaced (user: "책상마다 크기 간격 다 같게 하고 칸막이도 해줘"): `items` = [[south items, north items], …] per pair
## west to east, `seeds` and `live` per pair, `chairs` = per pair whether its [south, north] seat has a chair ("chair"
## or ""), the one office chair (_sec_chair) centred on its desk at the same distance. Partitions make every seat
## a cubby. Returns each pair's south-desk drawers.
func _sec_island(o: Node3D, c: Vector3, items: Array, seeds: Array, live: Array, chairs: Array) -> Array:
	var out := []
	var n := items.size()
	var x0 := c.x - SEC_DESK_W * n * 0.5
	var turn := [0.15, -0.2, 0.1, -0.1]
	for i in n:
		var at := Vector3(x0 + SEC_DESK_W * (i + 0.5), 0, c.z)
		out.append(_sec_pair(o, at, items[i][0], items[i][1], seeds[i], live[i]))
		for s in 2:
			var kind: String = chairs[i][s]
			var p := at + Vector3(0, 0, 1.15 if s == 0 else -1.15)
			var r: float = (PI + turn[i % 4]) if s == 0 else -turn[(i + 1) % 4]
			if kind != "":
				_sec_chair(o, p, r)
	_desk_screens(o, x0, x0 + SEC_DESK_W * n, c.z, n)
	return out


## Office partitions on a desk island from x0 to x1 along z zc (the pairs 1.5 m deep): a fabric screen down the
## middle between the facing desks and one across the island at every join and at both ends, in steel frames,
## standing 0.48 m over the desk tops.
func _desk_screens(o: Node3D, x0: float, x1: float, zc: float, n: int) -> void:
	var fabric := Mats.std(Color(0.34, 0.36, 0.35), 0.95)
	var frame := Mats.std(Color(0.2, 0.21, 0.21), 0.5, 0.5)
	var top := OfficeKit.DESK_H
	var h := 0.48
	var t := 0.04
	Geo.box(o, Vector3((x0 + x1) * 0.5, top + h * 0.5, zc), Vector3(x1 - x0, h, t), fabric, false)
	Geo.box(o, Vector3((x0 + x1) * 0.5, top + h + 0.012, zc), Vector3(x1 - x0 + 0.02, 0.024, t + 0.014), frame, false)
	for k in n + 1:
		var x := x0 + (x1 - x0) * k / n
		if k == 0:
			x -= t * 0.5 + 0.004
		elif k == n:
			x += t * 0.5 + 0.004
		Geo.box(o, Vector3(x, top + h * 0.5, zc), Vector3(t, h, 1.5), fabric, false)
		Geo.box(o, Vector3(x, top + h + 0.012, zc), Vector3(t + 0.014, 0.024, 1.52), frame, false)
		for sz in [-1.0, 1.0]:
			Geo.box(o, Vector3(x, top + h * 0.5, zc + sz * 0.75), Vector3(t + 0.014, h, 0.024), frame, false)


## The south end, where you start (cut down to just before the desks — user: "여기 책상없는 공간 잘라. 줄여"): along the
## south wall the night-duty room's door, the CRT desk (a), a filing cabinet with a fan on it, a plant, the water
## cooler and the guard's small CCTV stack, the key box and the extinguisher by the passage door; posters, the
## calendar. (Every chair in the office is the one office chair, at a desk — user: "의자 디자인 하나로 통일하고 책상 앞에만")
func _sec_south(o: Node3D, sets: Dictionary) -> void:
	var south := SEC_LEG.end.y - 0.15            # the south wall's room face
	var beige := Color(0.62, 0.58, 0.46)
	sets["a"] = OfficeKit.desk(o, Vector3(-19.75, 0, south - 0.375), PI, Vector3(SEC_DESK_W, OfficeKit.DESK_H, 0.75), 1.0, true, "steel")
	OfficeKit.dress(o, Vector3(-19.75, 0, south - 0.375), PI, Vector2(SEC_DESK_W, 0.75), [["blotter", -0.1, 0.15],
			["pc", 0.35, 0.0], ["phone_beige", -0.6, -0.3, 0.3], ["folders", -0.7, 0.35, 0.2], ["trays", 0.85, -0.35],
			["pens", -0.25, -0.65], ["mug", 0.85, 0.55], ["lamp", -0.3, -0.5, 0.4]], 3)
	_sec_chair(o, Vector3(-19.45, 0, south - 0.9), 0.15)          # pushed in, clear of the way in from the west door
	OfficeKit.filing_cabinet(o, Vector3(-18.6, 0, south - 0.31), PI, 4, beige, false)
	OfficeKit.fan(o, Vector3(-18.6, 1.32, south - 0.35), PI + 0.5, false)
	OfficeKit.mug(o, Vector3(-18.45, 1.32, south - 0.55))
	# the calendar, larger and with its year (user, 2026-12-11: "달력크기 키워주고 2026년도 표기해줘. 엘베 고장난 이후에는
	# 달력에 1987년도로 표기해주고"): 2026 here, 1987 once the lift has broken down (Wake / BaggageStory set it)
	sec_calendar_year = OfficeKit.wall_calendar(o, Vector3(-16.45, 1.82, south + 0.002), PI, "11", 30, 0, 3, "2026", 2.2)
	OfficeKit.potted_plant(o, Vector3(-16.4, 0, south - 0.18), 1.0, 5)
	OfficeKit.water_cooler(o, Vector3(-15.75, 0, south - 0.17), PI)
	# the guard's small CCTV stack on a cabinet against the south wall, a notice board over it
	OfficeKit.low_cabinet(o, Vector3(-14.4, 0, south - 0.21), PI, Vector3(1.3, 0.85, 0.42))
	OfficeKit.crt_bank(o, Vector3(-14.4, 0, south), PI, 1.2, ["crt", "snow", "crt", "crt"], 9, 0.91, 1.83)
	OfficeKit.notice_board(o, Vector3(-14.4, 2.4, south), PI, Vector2(1.1, 0.7), 11)
	# by the passage door (kept clear of its leaf): the key box, the extinguisher; the no-smoking sign over the door
	OfficeKit.key_box(o, Vector3(-13.15, 1.6, south), PI)
	Geo.cyl(o, Vector3(-12.95, 0.3, south - 0.12), 0.075, 0.5, Mats.std(Color(0.75, 0.08, 0.06), 0.35, 0.2))
	Geo.box(o, Vector3(-12.95, 0.6, south - 0.12), Vector3(0.05, 0.08, 0.05), Mats.get_mat("metal_dark"), false)
	var ns := Node3D.new()
	o.add_child(ns)
	ns.position = Vector3(-12.553, 2.48, -16.0)
	ns.rotation.y = -PI / 2
	Geo.box(ns, Vector3.ZERO, Vector3(0.62, 0.15, 0.01), Mats.std(Color(0.92, 0.91, 0.86), 0.6), false)
	Geo.fit(Geo.label(ns, "금연  NO SMOKING", Vector3(0, 0, 0.006), 0.0, 40, Color(0.7, 0.08, 0.06), 0.0026, false, "print"), 0.54, 0.11)


## The desks: two pairs of steel desks across the south arm (the guard's, c, nearest the doors), the reception counter
## by the west wall with its desk behind, and in the north arm two more pairs and a book trolley.
func _sec_desks(o: Node3D, sets: Dictionary) -> void:
	# the south arm's island of three pairs pushed together (user: "책상 하나 더 추가해서 3개 연결해서 붙여줘"), the
	# guard's (c, the key card in c3) at its west end
	sets["c"] = _sec_island(o, Vector3(-17.15, 0, -19.6), [
			[[_ISLAND_PC_L, ["phone_beige", 0.45, 0.45, -0.2], ["folders", 0.55, -0.35, 0.1], ["pens", 0.85, 0.3], ["mug", 0.88, -0.1]],
			[_ISLAND_PC_R, ["typewriter", -0.6, 0.0]]],
			[[_ISLAND_PC_L, ["lamp", 0.75, -0.45, 0.3], ["pile", 0.4, 0.45, 0.15], ["mug", 0.9, 0.5]],
			[_ISLAND_PC_R, ["folders", -0.55, -0.35, -0.15], ["phone_beige", -0.78, 0.4, 0.2]]],
			[[_ISLAND_PC_R, ["folders", -0.5, -0.35, 0.15], ["folders", -0.5, -0.35, -0.1, 0.18], ["ashtray", -0.85, 0.45],
				["pile", -0.35, 0.45, -0.2]],
			[_ISLAND_PC_L, ["photos", 0.5, 0.4], ["lamp", 0.75, -0.5, -0.4]]]],
			[9, 17, 13], [true, false, false], [["chair", "chair"], ["chair", "chair"], ["chair", "chair"]])[0]
	# the reception counter, glazed, across the room (user: "칸막이 가로로 돌려줘"): it runs west from the CCTV room's
	# corner, its front flush with that room's south face, so the two make one front line facing the doors; the way
	# on into the north arm is past its west end. The clerk's desk is pushed against its back. 3 m: three panels, five
	# glazed bays (one of each shorter than at first — user: "여기서 한칸 짧게해줘").
	var cz := SEC_CCTV.end.y - 0.25
	var cx := SEC_CCTV.position.x - 1.5
	OfficeKit.counter_screen(o, Vector3(cx, 0, cz), 0.0, 3.0, 5, 3)
	var dz := cz - 0.25 - 0.375
	OfficeKit.desk(o, Vector3(cx + 0.4, 0, dz), PI, Vector3(SEC_DESK_W, OfficeKit.DESK_H, 0.75), 1.0, false, "steel")
	OfficeKit.dress(o, Vector3(cx + 0.4, 0, dz), PI, Vector2(SEC_DESK_W, 0.75), [["pc_form", 0.3, 0.0],
			["folders", -0.6, -0.3], ["phone", -0.2, 0.45, 0.2], ["radio", 0.9, -0.2]], 27)
	_sec_chair(o, Vector3(cx + 0.55, 0, dz - 0.8), 0.25)
	# the north arm: a book trolley, two pairs of desks (the whiteboard on a stand that stood here was removed — user:
	# "이거 없애")
	OfficeKit.trolley(o, Vector3(-19.0, 0, -29.6), 1.4, 5)
	# the north arm's island of three (user: "여기도 … 3개 연결해서 붙여줘"), in the elbow by the CCTV room
	_sec_island(o, Vector3(-23.475, 0, -28.8), [
			[[["pc_off", -0.4, 0.04], ["folders", 0.55, -0.35], ["ashtray", 0.85, 0.45]],
			[_ISLAND_PC_R, ["folders", -0.5, -0.35, 0.3], ["phone_beige", -0.75, 0.35]]],
			[[_ISLAND_PC_R, ["folders", -0.5, -0.3, -0.15], ["pile", -0.6, 0.45, 0.2], ["mug", -0.25, 0.5]],
			[["pc_form", -0.4, 0.04], ["lamp", 0.75, -0.45, -0.3], ["photos", 0.4, 0.4]]],
			[[_ISLAND_PC_L, ["folders", 0.5, -0.3, 0.2], ["pile", 0.55, 0.45], ["mug", 0.88, 0.5]],
			[_ISLAND_PC_R, ["typewriter", -0.55, 0.0]]]],
			[33, 35, 31], [false, false, false], [["chair", "chair"], ["chair", "chair"], ["chair", "chair"]])


## Along the walls: the windows between the pilasters with cabinets under them (the lateral cabinets, l, and the
## filing cabinet f), lockers, bookshelves, document and glass cabinets (no posters — user: "벽에 붙은 수배지랑 바닥에 굴러다니는
## 종이 치워줘").
func _sec_walls(o: Node3D, sets: Dictionary) -> void:
	var west := SEC_LEG.position.x + 0.15
	var east := -12.565
	var north := SEC_BAR.position.y + 0.15
	var south_bar := SEC_LEG.position.y - 0.15
	var beige := Color(0.62, 0.58, 0.46)
	var olive := Color(0.34, 0.36, 0.28)
	var grey := Color(0.46, 0.47, 0.45)
	# the south arm's west wall: two big windows onto the maze outside (sec_view), the lateral cabinets (l) and a low
	# cabinet under the first
	for i in 2:
		sec_view_panes.append(OfficeKit.steel_window(o, Vector3(west + 0.005, SEC_VIEW_Y, SEC_VIEW_W[i]), PI / 2, SEC_VIEW_SIZE, 4, 3, 61 + i, true, true, i))
	var lat: Array = []
	lat.append_array(OfficeKit.lateral_cabinet(o, Vector3(west + 0.23, 0, -18.65), PI / 2))
	lat.append_array(OfficeKit.lateral_cabinet(o, Vector3(west + 0.23, 0, -19.6), PI / 2, 0.65))
	sets["l"] = lat
	OfficeKit.binders(o, Vector3(west + 0.23, 0.74, -19.0), PI / 2, 6, 31)
	OfficeKit.trays(o, Vector3(west + 0.25, 0.74, -19.6), PI / 2, 2)
	# the radio chargers on a low cabinet under the window
	OfficeKit.low_cabinet(o, Vector3(west + 0.21, 0, -20.75), PI / 2, Vector3(1.0, 0.85, 0.42))
	Geo.box(o, Vector3(west + 0.19, 1.0, -20.75), Vector3(0.34, 0.04, 0.8), Mats.get_mat("steel_frame"), false)
	for i in 3:
		var rz := -21.0 + i * 0.25
		Geo.box(o, Vector3(west + 0.17, 1.06, rz), Vector3(0.14, 0.08, 0.16), Mats.get_mat("plastic_dark"), false)
		Geo.box(o, Vector3(west + 0.17, 1.2, rz), Vector3(0.035, 0.2, 0.06), Mats.get_mat("plastic_grey"), false)
		Geo.cyl(o, Vector3(west + 0.17, 1.38, rz + 0.02), 0.006, 0.16, Mats.get_mat("plastic_dark"))
		Geo.box(o, Vector3(west + 0.097, 1.06, rz + 0.05), Vector3(0.004, 0.015, 0.015), Mats.get_mat("lamp_green"), false)
	# the south arm's east wall: a window with filing cabinets under it (f), then lockers, a bookshelf, a cabinet
	OfficeKit.steel_window(o, Vector3(east - 0.005, 2.1, -19.7), -PI / 2, Vector2(3.2, 1.2), 4, 2, 63, false, false, 2)
	sets["f"] = OfficeKit.filing_cabinet(o, Vector3(east - 0.31, 0, -18.35), -PI / 2, 4, olive)
	var tints := [beige, grey, beige, olive]
	for i in 4:
		OfficeKit.filing_cabinet(o, Vector3(east - 0.31, 0, -18.85 - i * 0.5), -PI / 2, 4, tints[i], false)
	OfficeKit.folders(o, Vector3(east - 0.3, 1.32, -19.3), -0.1, 7, RandomNumberGenerator.new())
	OfficeKit.fan(o, Vector3(east - 0.32, 1.32, -20.2), -PI / 2 - 0.5, false)
	# the north arm's north wall: a window over a run of filing cabinets; a bookshelf, then the changing lockers
	# (the arm's west end came in — user: "여기 공간 너무 빈다. 줄여줘" — and took the second window and run)
	OfficeKit.steel_window(o, Vector3(-24.4, 2.1, north + 0.005), 0.0, Vector2(3.0, 1.2), 4, 2, 64, false, false, 2)
	var run := [beige, olive, grey, beige, beige]
	for i in 5:
		OfficeKit.filing_cabinet(o, Vector3(-25.55 + i * 0.5, 0, north + 0.31), 0.0, 4, run[i], false)
	OfficeKit.carton(o, Vector3(-25.45, 1.32, north + 0.3), Vector3(0.42, 0.28, 0.38), 0.2)
	OfficeKit.folders(o, Vector3(-24.8, 1.32, north + 0.3), 0.15, 10, RandomNumberGenerator.new())
	OfficeKit.radio_base(o, Vector3(-23.9, 1.32, north + 0.32), 0.0)
	OfficeKit.bookshelf(o, Vector3(-21.6, 0, north + 0.19), 0.0, Vector3(1.0, 2.0, 0.38), 14)
	# from the bookshelf to the coat rack, the staff's changing lockers (user: "액자 치우고 저 보관소도 치우고 옷 갈아
	# 입을 수 있는 사물함으로 채워줘"): seven, 01–07; 04 in the middle (its card 신규) opens, the uniform is in it
	sec_locker = OfficeKit.lockers(o, Vector3(-19.6, 0, north + 0.26), 0.0, 7,
		["김동현", "", "이재석", "신규", "최민호", "", "박정우"], -1, 1, 3, 3)      # 04's card red (user: "이름표가 빨간색")
	sec_locker["open"] = false
	var ld: Node3D = sec_locker.door
	var luse := Interactable.create(ld, Vector3(float(sec_locker.door_w) * 0.5, 1.0, 0.05), Vector3(float(sec_locker.door_w), 1.6, 0.1),
		"사물함 열기", func(): open_locker(not sec_locker.open))
	luse.press_sound = ""
	sec_locker["use"] = luse
	# its name on the wall over the bank's middle (user: "작업복 갈아입는 사물함 위에 사물함이라는 표시해줘"), a dark
	# plate like the records room's
	var lplate := Geo.box(o, Vector3(-19.6, 2.2, north + 0.01), Vector3(0.7, 0.19, 0.016), Mats.std(Color(0.13, 0.14, 0.15), 0.4, 0.3), false)
	Geo.box(o, Vector3(-19.6, 2.2, north + 0.002), Vector3(0.72, 0.21, 0.004), Mats.std(Color(0.55, 0.57, 0.57), 0.35, 0.6), false)
	Geo.fit(Geo.label(lplate, "사물함", Vector3(0, 0, 0.0085), 0.0, 96, Color(0.93, 0.93, 0.9), 0.0016, false, "sign"), 0.56, 0.13)
	# the north arm's south wall: a big window onto the maze outside (sec_view — user: "이쪽 벽에 큰 창문들 달아줘
	# 밖에 보이게"; one since the arm's west end came in) with a low cabinet under it; a coat rack in the corner
	var wx_bar := SEC_VIEW_N
	for i in wx_bar.size():
		sec_view_panes.append(OfficeKit.steel_window(o, Vector3(wx_bar[i], SEC_VIEW_Y, south_bar - 0.005), PI, SEC_VIEW_SIZE, 4, 3, 67 + i, true, true, 0))
		OfficeKit.low_cabinet(o, Vector3(wx_bar[i], 0, south_bar - 0.21), PI, Vector3(1.5, 0.85, 0.42))
	OfficeKit.folders(o, Vector3(-24.0, 0.85, south_bar - 0.22), 0.2, 8, RandomNumberGenerator.new())
	OfficeKit.potted_plant(o, Vector3(-24.9, 0.85, south_bar - 0.2), 0.6, 8)
	OfficeKit.coat_rack(o, Vector3(-17.65, 0, -30.85), 0.9)
	# the west end wall: lockers, a document cabinet and a bookshelf
	var wend := SEC_BAR.position.x + 0.15
	OfficeKit.lockers(o, Vector3(wend + 0.25, 0, -27.25), PI / 2, 4, ["", "정태호", "", "임수빈"], 2, 9)
	OfficeKit.steel_cabinet(o, Vector3(wend + 0.225, 0, -28.8), PI / 2, Vector3(1.1, 1.8, 0.45), ["보안문서 85–90", "출입 기록", "근무 일지"])
	OfficeKit.bookshelf(o, Vector3(wend + 0.19, 0, -29.9), PI / 2, Vector3(1.0, 2.0, 0.38), 15)


## The CCTV room (CCTV 관제실, SEC_CCTV) against the office's south face and west face, which are as they were when it
## filled the whole corner block (x -17.2..-12.4, z -34..-22.6): plaster walls to the ceiling, a counter window in the
## south face with the clock and the room's name over it and a television on a bracket at its corner, a big window and
## the doorway in the west face. The room itself is a third of that block (user: "cctv관제실 사이즈 3분의1로", "밖에서
## 줄여야해, 사무실 크기 그대로"): its north and east walls stand in from the old outer walls and the rest of the block
## is outside the building (no floor or ceiling there, sec_floor_rects). Inside, under the fitting over the counter
## window: an L of console along its north and east walls — built-in CRTs, control panels, open under the worktop where
## the operators sit — under banks of CRT monitors (cameras, static, dead ones), a rack of VCRs, chairs, cartons,
## cables, the screens' green glow.
func _cctv_room(o: Node3D) -> void:
	var wm := Mats.get_mat("plaster_wall")
	var x0 := SEC_CCTV.position.x                   # its west face (outside)
	var z1 := SEC_CCTV.end.y                        # its south face (outside)
	var t := 0.2
	var y := SEC_CEIL
	# the south face: the counter window (wc ± 0.9, y 1.0..2.1)
	var sz := z1 - t * 0.5
	var wc := x0 + 2.2
	for seg in [[x0, wc - 0.9], [wc + 0.9, -12.4]]:
		Geo.box(o, Vector3((seg[0] + seg[1]) * 0.5, y * 0.5, sz), Vector3(seg[1] - seg[0], y, t), wm)
	Geo.box(o, Vector3(wc, 0.5, sz), Vector3(1.8, 1.0, t), wm)
	Geo.box(o, Vector3(wc, (2.1 + y) * 0.5, sz), Vector3(1.8, y - 2.1, t), wm)
	Geo.box(o, Vector3(wc, 1.02, sz), Vector3(2.0, 0.05, 0.62), Mats.std(Color(0.32, 0.27, 0.2), 0.45), false)
	var plate := Node3D.new()
	o.add_child(plate)
	plate.position = Vector3(wc, 2.36, z1 + 0.008)
	Geo.box(plate, Vector3.ZERO, Vector3(1.3, 0.22, 0.012), Mats.std(Color(0.93, 0.92, 0.87), 0.6), false)
	Geo.fit(Geo.label(plate, "CCTV 관제실 · 접수", Vector3(0, 0, 0.007), 0.0, 48, Color(0.12, 0.14, 0.3), 0.003, false, "print"), 1.16, 0.16)
	# (no clock over it — user: "시계도 없었으면 좋겠어")
	OfficeKit.tv_bracket(o, Vector3(x0 + 0.3, 2.7, z1 + 0.012), -PI / 4 + 0.2, 7.0)
	# the west face, the office's wall all the way up to the north wall as before: the window z -27.0..-23.6 (y
	# 1.0..2.45) onto the clerk's desk; the doorway just north of it (past the room's north wall the wall is plain, a
	# notice board and posters on it)
	var wx := x0 + t * 0.5
	var wz := -25.3
	var dz := -27.75
	for seg in [[SEC_BAR.position.y, dz - 0.5], [dz + 0.5, wz - 1.7], [wz + 1.7, z1]]:
		Geo.box(o, Vector3(wx, y * 0.5, (seg[0] + seg[1]) * 0.5), Vector3(t, y, seg[1] - seg[0]), wm)
	Geo.box(o, Vector3(wx, (2.15 + y) * 0.5, dz), Vector3(t, y - 2.15, 1.0), wm)
	Geo.box(o, Vector3(wx, 0.5, wz), Vector3(t, 1.0, 3.4), wm)
	Geo.box(o, Vector3(wx, (2.45 + y) * 0.5, wz), Vector3(t, y - 2.45, 3.4), wm)
	OfficeKit.steel_window(o, Vector3(x0 - 0.002, 1.725, wz), -PI / 2, Vector2(3.4, 1.45), 4, 2, 66, true, false, 2)
	for sx in [-1.0, 1.0]:
		Geo.box(o, Vector3(wx, 1.07, dz + sx * 0.52), Vector3(t + 0.04, 2.14, 0.05), OfficeKit.frame_steel(), false)
	Geo.box(o, Vector3(wx, 2.16, dz), Vector3(t + 0.04, 0.05, 1.09), OfficeKit.frame_steel(), false)
	OfficeKit.tag(o, Vector3(x0 - 0.002, 2.4, dz), -PI / 2, "관계자 외 출입금지", Vector2(0.5, 0.1), Color(0.95, 0.85, 0.8))
	OfficeKit.notice_board(o, Vector3(x0 - 0.012, 1.7, -29.4), -PI / 2, Vector2(1.3, 0.8), 37)
	# its own north and east walls: past them is outside the building
	var x1 := SEC_CCTV.end.x
	var z0 := SEC_CCTV.position.y
	Geo.box(o, Vector3((x0 + x1) * 0.5, y * 0.5, z0 + t * 0.5), Vector3(x1 - x0, y, t), wm)
	Geo.box(o, Vector3(x1 - t * 0.5, y * 0.5, (z0 + z1) * 0.5), Vector3(t, y, z1 - z0), wm)
	# inside (3 x 5.5 m), under the fitting over the counter window: a console along the north wall
	# clear of the doorway and two along the east wall, the monitor banks over them, the VCRs, the receptionist's desk
	# under the counter window
	var ix := x0 + t                                # the west wall's inner face
	var e := x1 - t                                 # the east wall's
	var n := z0 + t                                 # the north wall's
	OfficeKit.console(o, Vector3(ix + 1.975, 0, n), 0.0, 1.95, ["crt", "panel", "crt"], 49, true)
	OfficeKit.crt_bank(o, Vector3((ix + 1.0 + e - 0.46) * 0.5, 0, n), 0.0, (e - 0.46) - (ix + 1.0),
			["crt", "snow", "off", "crt", "crt", "snow"], 4, 1.55, 2.6)
	OfficeKit.console(o, Vector3(e, 0, n + 1.48), -PI / 2, 1.4, ["panel", "snow", "crt"], 41)
	OfficeKit.console(o, Vector3(e, 0, n + 2.78), -PI / 2, 1.2, ["crt", "crt"], 42, true)
	OfficeKit.crt_bank(o, Vector3(e, 0, n + 1.69), -PI / 2, 3.38,
			["crt", "snow", "crt", "off", "crt", "crt", "snow", "crt", "off", "crt", "crt", "crt", "snow", "crt"], 3, 1.55, 2.6)
	OfficeKit.vcr_rack(o, Vector3(e - 0.225, 0, -24.4), -PI / 2, 5)
	OfficeKit.desk(o, Vector3(wc, 0, z1 - t - 0.375), PI, Vector3(SEC_DESK_W, OfficeKit.DESK_H, 0.75), 1.0, false, "steel")
	OfficeKit.dress(o, Vector3(wc, 0, z1 - t - 0.375), PI, Vector2(SEC_DESK_W, 0.75), [["pc_form", 0.4, 0.0],
			["folders", -0.55, -0.3], ["phone_beige", -0.15, 0.4, 0.3], ["mug", -0.85, 0.5]], 51)
	_sec_chair(o, Vector3(wc, 0, z1 - t - 1.25), 0.0)
	OfficeKit.filing_cabinet(o, Vector3(ix + 0.31, 0, z1 - t - 0.31), PI, 4, Color(0.62, 0.58, 0.46), false)
	sec_cctv_chair = _sec_chair(o, SEC_CCTV_SEAT, SEC_CCTV_SEAT_YAW)     # pulled in to the console: the manager's seat
	_sec_chair(o, Vector3(ix + 1.75, 0, n + 2.8), PI / 2 + 0.2)
	OfficeKit.carton(o, Vector3(ix + 0.28, 0, -25.9), Vector3(0.5, 0.4, 0.4), 0.1)
	OfficeKit.carton(o, Vector3(ix + 0.31, 0.4, -25.93), Vector3(0.4, 0.28, 0.34), -0.2)
	Geo.blocker(o, Vector3(ix + 0.28, 0.34, -25.9), Vector3(0.55, 0.68, 0.45))
	var cable := Mats.std(Color(0.05, 0.05, 0.055), 0.6)
	for cb in [[Vector3(ix + 1.4, 0.006, -27.0), 0.9, 0.5], [Vector3(ix + 2.3, 0.006, -25.9), 0.8, -0.35]]:
		Geo.box(o, cb[0], Vector3(cb[1], 0.012, 0.012), cable, false, cb[2])
	# the monitors' light (user: "관제실 모니터 불빛을 더 밝게해줘 불빛때문에 주변 밝아지는 효과"): a shadowed area
	# light the size of each bank of screens shining out of it — the north bank over the manager's console, the east
	# bank along its wall — so the room, the consoles, the chairs and whoever sits there are lit green-white from the
	# screens, and it spills out of the doorway and the windows; a low glow over the consoles' built-in screens, and the
	# room's general glow
	var screen_c := Color(0.56, 0.86, 0.78)
	var bx0 := ix + 1.0
	var bx1 := e - 0.46
	# (OfficeKit.crt_bank: 0.46 deep, two rows of screens from y 1.55 to 2.43; the light just in front of the glass)
	for b: Array in [[Vector3((bx0 + bx1) * 0.5, 1.99, n + 0.49), Vector2(bx1 - bx0, 0.84), PI],
			[Vector3(e - 0.49, 1.99, n + 1.69), Vector2(3.3, 0.84), PI / 2]]:
		var sl := Geo.area_light(o, b[0], b[1], screen_c, 2.2, 6.0, true)
		sl.rotation = Vector3(0, b[2], 0)                # (an area light shines along its -Z: out of the bank)
		sl.light_volumetric_fog_energy = 0.7
		sl.light_specular = 0.5
	var desk_glow := Geo.omni(o, Vector3(ix + 1.9, 1.2, n + 0.95), screen_c, 0.7, 2.6, true)
	desk_glow.light_specular = 0.3
	var glow := Geo.omni(o, Vector3(ix + 1.7, 1.7, -26.0), Color(0.5, 0.82, 0.74), 1.1, 4.5, true)
	glow.light_specular = 0.3
	glow.light_volumetric_fog_energy = 0.35


## A steel door in a wall along local Z (its centre line at local x 0, `pos`; local +X = the side with the push plate):
## a narrow wired-glass light, a pull handle on the -X side, hung on its +Z jamb; it opens toward -X (rotation.y > 0).
## Returns {root, leaf, block, use}; the use is "문 열기" with no callback. The security office's passage door, and the
## same door seen from the far side of it at the service corridor's entrance (ServiceHall).
static func steel_door(parent: Node3D, pos: Vector3, rot_y := 0.0) -> Dictionary:
	var root := Node3D.new()
	parent.add_child(root)
	root.position = pos
	root.rotation.y = rot_y
	var frame := Mats.std(Color(0.3, 0.32, 0.35), 0.4, 0.6)
	for side in [1.0, -1.0]:
		for sz in [-1.0, 1.0]:
			Geo.box(root, Vector3(side * 0.17, 1.07, sz * 0.53), Vector3(0.07, 2.14, 0.07), frame, false)
		Geo.box(root, Vector3(side * 0.17, 2.18, 0), Vector3(0.07, 0.07, 1.13), frame, false)
	var leaf := Node3D.new()
	root.add_child(leaf)
	leaf.position = Vector3(0.1, 0, 0.49)
	var steel := Mats.std(Color(0.42, 0.45, 0.5), 0.5, 0.45)
	var metal := Mats.get_mat("metal")
	var wired := Mats.std(Color(0.05, 0.06, 0.07), 0.15, 0.3)
	Geo.box(leaf, Vector3(0, 1.05, -0.485), Vector3(0.045, 2.08, 0.96), steel, false)
	for side in [1.0, -1.0]:
		Geo.box(leaf, Vector3(side * 0.024, 1.5, -0.75), Vector3(0.006, 0.5, 0.13), wired, false)
		Geo.box(leaf, Vector3(side * 0.025, 0.14, -0.485), Vector3(0.004, 0.24, 0.9), metal, false)
	Geo.box(leaf, Vector3(0.027, 1.08, -0.84), Vector3(0.008, 0.32, 0.1), metal, false)      # push plate
	Geo.box(leaf, Vector3(-0.07, 1.05, -0.84), Vector3(0.028, 0.32, 0.028), metal, false)    # pull handle
	for hy in [0.92, 1.18]:
		Geo.box(leaf, Vector3(-0.045, hy, -0.84), Vector3(0.05, 0.025, 0.025), metal, false)
	var block := Geo.blocker(root, Vector3(0.0, 1.07, 0), Vector3(0.3, 2.14, 1.0))
	var use := Interactable.create(root, Vector3(0.0, 1.1, 0.0), Vector3(1.0, 2.1, 1.1), "문 열기", Callable())
	use.press_sound = ""
	return {"root": root, "leaf": leaf, "block": block, "use": use}



## A locked door tried ({root, leaf, block, use}): it rattles in its frame (LOCKED_SOUND) and the leaf jiggles three
## times with the recording's three knocks. An iron gate on its chain (StairCore._gate: it has a "chain") clanks and
## jangles instead (_rattle_gate).
func rattle(door: Dictionary) -> void:
	var leaf: Node3D = door.leaf
	if leaf.has_meta("rattling"):
		return
	leaf.set_meta("rattling", true)
	if door.has("chain"):
		_rattle_gate(door)
		return
	locked_sound((door.root as Node3D).global_position + Vector3(0, 1.0, 0))
	var tw := leaf.create_tween()
	for k in 3:                                       # (knocks in the clip at 0.09, 0.25, 0.41 s)
		tw.tween_property(leaf, "rotation:y", deg_to_rad(randf_range(0.8, 1.5)), 0.04)
		tw.tween_property(leaf, "rotation:y", 0.0, 0.05)
		tw.tween_interval(0.07)
	tw.tween_callback(func(): leaf.remove_meta("rattling"))


## A locked door's rattle at `pos` (user, 2026-12-13: "잠겨있는 문 열려고 할 때 … rattling-door-81387.mp3 이 음원 0.5초만
## 나오게 해줘"): its first 0.5 s, the handle tried and the door knocking three times in its frame
## (assets/audio/sfx/door_locked_rattle.wav). It is 8 dB quieter than the old door_rattle_* takes, hence LOCKED_DB.
static func locked_sound(pos: Vector3) -> void:
	Snd.play_at(LOCKED_SOUND, pos, LOCKED_DB, randf_range(0.97, 1.03), 5.0)


## The padlocked iron gate shaken (user: "안열리고 흔들때도 진짜 쇠 잘그락 거리는 소리로"): three times it gives as far
## as its chain lets it and bangs back into its frame, the padlock swinging on the chain — timed to gate_rattle_*
## (tools/gen_sfx_gate.gd: out at 0.04 s, back at 0.11 s, every 0.27 s).
func _rattle_gate(door: Dictionary) -> void:
	var leaf: Node3D = door.leaf
	var lock: Node3D = door.lock
	# the user's recording (2026-12-13: "freesound_community-metal-sheet-moving-81835.mp3 잠겨있는 철창 열려고 할때 나는
	# 소리"): a sheet of metal dragged and knocking, its hits at about 0.34, 0.48, 0.62 and 0.82 s — the leaf is
	# pulled out against its chain on each
	Snd.play_at(GATE_LOCKED_SOUND, lock.global_position, GATE_LOCKED_DB, randf_range(0.98, 1.02), 5.0)
	var rest := leaf.rotation.y
	var tw := leaf.create_tween()
	var at := 0.0
	for k in 4:
		var hit: float = [0.32, 0.46, 0.6, 0.8][k]
		tw.tween_property(leaf, "rotation:y", rest + deg_to_rad([0.6, 1.5, 1.7, 1.2][k]), maxf(0.03, hit - at)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(leaf, "rotation:y", rest, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		at = hit + 0.07
	tw.tween_interval(0.5)
	tw.tween_callback(func(): leaf.remove_meta("rattling"))
	var lt := lock.create_tween()
	lt.tween_interval(0.26)
	for k in 3:
		lt.tween_property(lock, "rotation:x", -0.32, 0.05).set_ease(Tween.EASE_OUT)
		lt.tween_property(lock, "rotation:x", 0.22, 0.09).set_trans(Tween.TRANS_SINE)
		lt.tween_property(lock, "rotation:x", 0.0, 0.13).set_trans(Tween.TRANS_SINE)
	lt.tween_property(lock, "rotation:x", 0.08, 0.12).set_trans(Tween.TRANS_SINE)
	lt.tween_property(lock, "rotation:x", 0.0, 0.14).set_trans(Tween.TRANS_SINE)


## An ordinary door opened or shut by hand (the office's west door, the records / power rooms, the
## night-duty room, B1's control room, the stairs' B1 door): the user's recordings (2026-12-13:
## "soundreality-opening-door-411632.mp3 일반 문 열리는 소리", "soundreality-door-closing-455059.mp3 일반 문 닫는
## 소리"). A shutting door's sound is held back so its bang (DOOR_CLOSE_HIT into it) lands as the leaf meets the frame
## (`swing`: how long the leaf takes to shut). Slams the story plays on purpose keep door_slam.
const DOOR_OPEN_SOUND := "door_open"
const DOOR_CLOSE_SOUND := "door_close"
const DOOR_CLOSE_HIT := 0.1

static func door_sound(open: bool, pos: Vector3, db: float, swing := 0.0) -> void:
	if open:
		Snd.play_at(DOOR_OPEN_SOUND, pos, db, randf_range(0.97, 1.03), 5.0)
		return
	var wait := swing - DOOR_CLOSE_HIT
	if wait <= 0.0:
		Snd.play_at(DOOR_CLOSE_SOUND, pos, db, randf_range(0.97, 1.03), 5.0)
		return
	(Engine.get_main_loop() as SceneTree).create_timer(wait).timeout.connect(
			func(): Snd.play_at(DOOR_CLOSE_SOUND, pos, db, randf_range(0.97, 1.03), 5.0))


## The padlocked stair gate tried (_rattle_gate).
const GATE_LOCKED_SOUND := "gate_locked_rattle"
const GATE_LOCKED_DB := 4.0
## A locked door's rattle (locked_sound).
const LOCKED_SOUND := "door_locked_rattle"
const LOCKED_DB := 5.0

## Trying something padlocked (the stair gates) with nothing to break it with: your thought at the bottom of the
## screen, just "잠겨있다." (user, 2026-12-08: "그냥 잠겨있다 라고만 뜨다가, 엘베 고장나고 망치 얻은 다음부터는 … 부술 수
## 있게"; it used to go on "열쇠를 찾아봐야겠다."), not more often than every PADLOCK_GAP_MS (trying it again straight
## away only rattles it).
const PADLOCK_THOUGHT := ["잠겨있다."]
const PADLOCK_GAP_MS := 6000
var _padlock_ms := -PADLOCK_GAP_MS

func padlock_thought() -> void:
	var now := Time.get_ticks_msec()
	if now - _padlock_ms < PADLOCK_GAP_MS:
		return
	_padlock_ms = now
	Events.subtitle.emit("self", PADLOCK_THOUGHT[0], 2.4)


## Swings a door ({root, leaf, block, use}) to `deg` into the room (0 = shut) over `time` s; its collider goes with it.
func swing_door(door: Dictionary, deg: float, time: float) -> Tween:
	(door.block as StaticBody3D).collision_layer = 0 if deg > 1.0 else Geo.LAYER_WORLD
	var leaf: Node3D = door.leaf
	var tw := leaf.create_tween()
	tw.tween_property(leaf, "rotation:y", deg_to_rad(deg), time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if deg > 1.0 else Tween.EASE_IN)
	return tw


func set_zone_light(zone_name: String, on: bool, instant := false) -> void:
	if zones.has(zone_name):
		zones[zone_name].set_on(on, instant)


func _process(_delta: float) -> void:
	_update_sec_view()


## The security office's big windows both ways. From the office (sec_view_panes) a PortalView renders the maze round
## it as if your eye stood at the same spot in the maze (ServiceHall.ORIGIN off: the maze is laid out in the office's
## own coordinates), at half resolution — live only while your eye is in the office. From the maze (its window panes)
## sec_inview renders the office from your spot taken back by the same offset, seeing nothing but the office's own
## layer (VIS_OFFICE: its walls, holed for the windows, hide everything round it) — live only while your eye is in
## the maze where those windows can be seen. Either is plain black when not live. Made the first frame there is a
## camera to look from.
func _update_sec_view() -> void:
	if sec_view_panes.is_empty() or service_hall == null:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	if sec_view == null:
		var env: Environment = null
		for we: WorldEnvironment in get_tree().root.find_children("*", "WorldEnvironment", true, false):
			env = we.environment
			break
		var src := Transform3D(Basis(), Vector3(SEC_LEG.position.x, 0, SEC_LEG.position.y))
		var dst := Transform3D(Basis(), src.origin + ServiceHall.ORIGIN)
		sec_view = PortalView.create(self, src, dst, cam, env)
		sec_view.res_scale = 0.5
		var m := sec_view.surface_material()
		for p in sec_view_panes:
			p.material_override = m
		sec_inview = PortalView.create(self, dst, src, cam, env)
		sec_inview.res_scale = 0.6
		sec_inview.set_cull_mask(VIS_OFFICE)
		sec_inview.set_volumetric_fog(false)           # the maze's haze stays in the maze, the aircraft hall's out of it
		var mi := sec_inview.surface_material()
		for p in service_hall.office_panes:
			p.material_override = mi
	sec_view.eye = cam
	sec_inview.eye = cam
	var q := cam.global_position
	var inside := q.y > -1.0 and q.y < SEC_CEIL + 1.0 and zone_at(q) == "secoffice"
	if inside != sec_view.is_processing():
		sec_view.set_active(inside)
	var looking_in := service_hall.sees_office(q)
	if looking_in != sec_inview.is_processing():
		sec_inview.set_active(looking_in)




## Reverb zones: the office is a mid-sized room (the corridors, the lift and the stairs build their own).
func _build_reverb() -> void:
	for r: Rect2 in zone_rects("secoffice"):
		_reverb_box("secoffice", "RevMid", 0.24, AABB(Vector3(r.position.x, 0, r.position.y), Vector3(r.size.x, SEC_CEIL, r.size.y)))


func _reverb_box(zn: String, bus: String, amount: float, box: AABB) -> void:
	var a := Area3D.new()
	a.name = "Reverb_" + zn
	a.collision_layer = Geo.LAYER_AUDIO
	a.collision_mask = 0
	a.monitoring = false
	a.reverb_bus_enabled = true
	a.reverb_bus_name = bus
	a.reverb_bus_amount = amount
	a.reverb_bus_uniformity = 0.4
	a.priority = 1 if bus in ["RevRoom", "RevTight"] else 0
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	cs.shape = shape
	a.add_child(cs)
	add_child(a)
	a.position = box.get_center()



func _define_spawns() -> void:
	# where the game world puts the player before a story places them: in the office, facing north up its south arm
	spawns["office"] = Transform3D(Basis(), Vector3(-17.4, 0.05, -15.9))


func zone_at(p: Vector3) -> String:
	for zn in ZONE_RECTS.keys():
		for r: Rect2 in zone_rects(zn):
			if r.has_point(Vector2(p.x, p.z)):
				return zn
	return "outside"
