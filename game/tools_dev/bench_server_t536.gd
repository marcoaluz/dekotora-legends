extends SceneTree
## T-536: server capacity benchmark. Runs N multiplayer rooms (the real Room + RaceSim of the dedicated server) racing
## at the same time, single thread, like ServerHost._process does, and reports:
##   - CPU: microseconds of server work per simulated second (= fraction of ONE core), mean/p99/max frame time;
##   - spikes: cost of building a race (Room.try_start: track, events, trucks) = one frame that stalls ALL rooms;
##   - memory: static memory per racing room and per cached profile (ProfileStore keeps one GameState per player);
##   - bandwidth: real snapshot size (Snapshot.pack), events/damage payload (var_to_bytes = upper bound of the RPC
##     encoding), commands upstream; per room and per player, with an ESTIMATED per-packet overhead (UDP/IP + ENet + RPC);
##   - the shared snapshot accumulator of ServerHost (_snap_acc is one float for ALL rooms): how many snapshots per
##     second each room would really get with N rooms racing.
## Humans are driven by BotDriver OUTSIDE the timed region (that work happens on the phones, not on the server).
## Run (one Godot process at a time on Marco's PC):
##   godot --headless --path game -s res://tools_dev/bench_server_t536.gd -- --rooms=1,8,32 --secs=60 --mode=4h
## Options: --rooms=list · --secs=simulated seconds per run · --mode=4h | 2h2b | 1h3b · --traffic=0..2 (room rule)
##          --profiles=N (profile memory probe, 0 = skip)

const FRAME_DT: float = 1.0 / 60.0            # ServerHost sets Engine.max_fps = 60
const ROUTES: Array[String] = ["kanto_1_coast", "kanto_2_viaduct", "kanto_3_mountain"]
const PACKET_OVERHEAD: int = 28 + 12 + 6     # ESTIMATE: IPv4+UDP 28 B, ENet header + command ~12 B, RPC header ~6 B


class Slot:
	extends RefCounted
	var room: Room
	var humans: Dictionary = {}              # peer -> BotDriver (plays the role of the phone)
	var tick: int = 0
	var snap_acc: float = 0.0                # per-room accumulator (what the server SHOULD do)
	var legacy_snaps: int = 0                # snapshots this room would get with the shared accumulator


var _mode: String = "4h"
var _traffic: int = 1
var _seed: int = 1000
var _build_us: Array[int] = []


func _initialize() -> void:
	var args: Dictionary = _args()
	_mode = String(args.get("mode", "4h"))
	_traffic = int(args.get("traffic", "1"))
	var secs: float = float(args.get("secs", "60"))
	var counts: Array[int] = []
	for s in String(args.get("rooms", "1,8,32")).split(","):
		counts.append(int(s))
	print("BENCH_T536 engine=%s debug_build=%s cpu=%s cores=%d mode=%s traffic=%d secs=%.0f" % [
		Engine.get_version_info()["string"], OS.is_debug_build(), OS.get_processor_name(), OS.get_processor_count(),
		_mode, _traffic, secs])
	for n in counts:
		_run(n, secs)
	var np: int = int(args.get("profiles", "200"))
	if np > 0:
		_profile_memory(np)
	quit(0)


func _args() -> Dictionary:
	var out: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			out[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	return out


func _humans() -> int:
	return {"4h": 4, "2h2b": 2, "1h3b": 1}.get(_mode, 4)


func _new_slot(i: int) -> Slot:
	var s := Slot.new()
	var r := Room.new("R%05d" % i)
	var nh: int = _humans()
	for h in nh:
		r.add_member(1000 * (i + 1) + h, "P%d" % h, "BENCH%d" % h, TruckConfig.basic_descriptor())
	r.set_rules(r.host_peer, {"route": ROUTES[i % ROUTES.size()], "bots": 4 - nh, "traffic": _traffic})
	for p in r.order:
		r.set_ready(p, true)
	_seed += 1
	var t0: int = Time.get_ticks_usec()
	r.try_start(r.host_peer, _seed)
	_build_us.append(Time.get_ticks_usec() - t0)
	for p in r.order:
		r.mark_loaded(p)
	r.advance(0.01)
	r.advance(r.countdown + 0.01)
	for p in r.order:
		var m: Room.Member = r.members[p]
		s.humans[p] = BotDriver.new(BotDriver.Difficulty.NORMAL, p, StartGrid.lane_x(m.truck_idx), false, true)
	s.room = r
	return s


func _run(n: int, secs: float) -> void:
	_build_us.clear()
	var mem0: int = OS.get_static_memory_usage()
	var slots: Array[Slot] = []
	for i in n:
		slots.append(_new_slot(i))
	var mem_built: int = OS.get_static_memory_usage()
	var frames: int = int(secs / FRAME_DT)
	var frame_us: PackedInt64Array = PackedInt64Array()
	frame_us.resize(frames)
	var total_us: int = 0
	var bytes_down: int = 0                  # payload bytes server -> clients (all rooms)
	var pkts_down: int = 0
	var snap_bytes_sum: int = 0
	var snap_count: int = 0
	var snap_max: int = 0
	var ev_msgs: int = 0
	var dmg_msgs: int = 0
	var restarts: int = 0
	var legacy_acc: float = 0.0
	var mem_peak: int = mem_built
	for f in frames:
		# --- untimed: the phones decide their commands (once per server tick is enough; 30/s)
		for s in slots:
			var r: Room = s.room
			if r.state != Protocol.RoomState.RACING:
				continue
			if f % 2 == 0:
				s.tick += 1
				for p in s.humans:
					var m: Room.Member = r.members[p]
					var cmd: Commands = (s.humans[p] as BotDriver).command_for(r.sim, m.truck_idx, RaceSim.FIXED_DT)
					r.apply_command(p, s.tick, cmd.steer, cmd.throttle, cmd.brake, cmd.passing, false)
		# --- timed: what ServerHost._process + _send_race_updates do (minus the socket)
		var t0: int = Time.get_ticks_usec()
		for s in slots:
			var r: Room = s.room
			r.advance(FRAME_DT)
			if r.state != Protocol.RoomState.RACING:
				continue
			var nconn: int = s.humans.size()
			var evs: Array[Dictionary] = r.drain_events()
			var dmg: Array[int] = r.drain_damage_updates()
			if not evs.is_empty():
				for k in nconn:                  # rpc_id per peer encodes again for each peer
					bytes_down += var_to_bytes(evs).size()
				pkts_down += nconn
				ev_msgs += 1
			for idx in dmg:
				var d: Dictionary = r.damage_of(idx)
				for k in nconn:
					bytes_down += var_to_bytes(d).size()
				pkts_down += nconn
				dmg_msgs += 1
			s.snap_acc += FRAME_DT
			if s.snap_acc >= 1.0 / Protocol.SNAPSHOT_RATE - 0.0001:
				s.snap_acc = 0.0
				var snap: PackedByteArray = r.snapshot()
				bytes_down += snap.size() * nconn
				pkts_down += nconn
				snap_bytes_sum += snap.size()
				snap_count += 1
				snap_max = maxi(snap_max, snap.size())
			legacy_acc += FRAME_DT              # ServerHost today: ONE accumulator shared by all rooms
			if legacy_acc >= 1.0 / Protocol.SNAPSHOT_RATE:
				legacy_acc = 0.0
				s.legacy_snaps += 1
		var dt_us: int = Time.get_ticks_usec() - t0
		frame_us[f] = dt_us
		total_us += dt_us
		# --- untimed: a finished race is replaced by a new one (keeps N rooms racing); build cost is recorded
		for i in slots.size():
			if slots[i].room.state == Protocol.RoomState.FINISHED:
				slots[i] = _new_slot(i)
				restarts += 1
		if f % 600 == 0:
			mem_peak = maxi(mem_peak, OS.get_static_memory_usage())
	mem_peak = maxi(mem_peak, OS.get_static_memory_usage())
	var sorted: PackedInt64Array = frame_us.duplicate()
	sorted.sort()
	var p99: float = float(sorted[int(frames * 0.99)]) / 1000.0
	var fmax: float = float(sorted[frames - 1]) / 1000.0
	var core_frac: float = float(total_us) / (secs * 1.0e6)
	var nh: int = _humans()
	var players: int = n * nh
	var down_bps: float = float(bytes_down + pkts_down * PACKET_OVERHEAD) / secs
	var cmd_payload: int = var_to_bytes([1234, 0.5, 1.0, 0.0, false, false]).size()   # upper bound of c_commands args
	var up_bps: float = float(players) * Protocol.COMMAND_RATE * float(cmd_payload + PACKET_OVERHEAD)
	var legacy_min: int = 1 << 30
	var legacy_max: int = 0
	for s in slots:
		legacy_min = mini(legacy_min, s.legacy_snaps)
		legacy_max = maxi(legacy_max, s.legacy_snaps)
	var b_sorted: Array[int] = _build_us.duplicate()
	b_sorted.sort()
	print("RUN rooms=%d players=%d bots_per_room=%d restarts=%d" % [n, players, 4 - nh, restarts])
	print("  CPU: %.1f ms of server work per second = %.2f%% of one core (%.3f%% per room); frame mean %.3f ms p99 %.3f ms max %.3f ms" % [
		total_us / 1000.0 / secs, core_frac * 100.0, core_frac * 100.0 / n, total_us / 1000.0 / frames, p99, fmax])
	print("  BUILD (try_start, stalls every room): mean %.1f ms max %.1f ms (%d builds)" % [
		_avg(b_sorted) / 1000.0, float(b_sorted[b_sorted.size() - 1]) / 1000.0, b_sorted.size()])
	print("  MEM: static %.1f MB before, +%.2f MB per room after build, peak +%.2f MB per room" % [
		mem0 / 1048576.0, (mem_built - mem0) / 1048576.0 / n, (mem_peak - mem0) / 1048576.0 / n])
	print("  SNAPSHOT: mean %.0f B max %d B (%d sent); events msgs %.1f/s/room, damage msgs %.1f/s/room" % [
		float(snap_bytes_sum) / maxi(snap_count, 1), snap_max, snap_count, ev_msgs / secs / n, dmg_msgs / secs / n])
	print("  NET (overhead %d B/packet ESTIMATED): down %.1f kB/s total = %.1f kbit/s per player; up %.1f kB/s total = %.1f kbit/s per player (cmd payload <= %d B)" % [
		PACKET_OVERHEAD, down_bps / 1000.0, down_bps * 8.0 / 1000.0 / players, up_bps / 1000.0, up_bps * 8.0 / 1000.0 / players, cmd_payload])
	print("  SHARED_ACC (ServerHost._snap_acc today): snapshots per room per second min %.1f max %.1f (should be 20)" % [
		legacy_min / secs, legacy_max / secs])
	slots.clear()


func _avg(a: Array[int]) -> float:
	var t: float = 0.0
	for v in a:
		t += v
	return t / maxf(1.0, a.size())


## ProfileStore._cache keeps one GameState (Node) per player code and never releases it on disconnect.
func _profile_memory(count: int) -> void:
	var script: GDScript = load("res://scripts/autoload/game_state.gd")
	var m0: int = OS.get_static_memory_usage()
	var list: Array[Node] = []
	for i in count:
		var gs: Node = script.new()
		gs.new_profile()
		list.append(gs)
	var m1: int = OS.get_static_memory_usage()
	var json_size: int = JSON.stringify(list[0].profile).length()
	print("PROFILES: %d GameState in cache = +%.1f KB each; new profile JSON %d B (s_profile/s_race_end send the whole profile)" % [
		count, (m1 - m0) / 1024.0 / count, json_size])
	for gs in list:
		gs.free()
