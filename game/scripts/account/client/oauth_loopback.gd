class_name OAuthLoopback
extends Node
## T-456: the "return address" of the browser login: a tiny HTTP server on 127.0.0.1 (never on the network) that waits
## for ONE GET /auth/<nonce>?code=... (or ?error=...) sent by Supabase after the Google page, answers a short page
## "you can go back to the game" and finishes. Only the path with our random nonce counts; anything else gets 404.
## Polls inside _process (nothing blocks). Emits `finished(result)`:
##   {"ok": true, "code": String}  |  {"ok": false, "error": "timeout"|"cancelled"|"denied"|"already_linked"|"no_code"}

signal finished(result: Dictionary)

const MAX_REQUEST: int = 8192
const TIMEOUT_S: float = 300.0

var port: int = 0
var path_prefix: String = ""
var page_title: String = "Chrome Dynasty"
var page_text: String = "OK"

var _server: TCPServer
var _clients: Array[Dictionary] = []      # {peer: StreamPeerTCP, buf: PackedByteArray, t: float}
var _elapsed: float = 0.0
var _done: bool = false


## Tries each port; returns the port that is listening (0 = none free).
func open(ports: Array[int], nonce: String) -> int:
	path_prefix = "/auth/" + nonce
	for p in ports:
		var s := TCPServer.new()
		if s.listen(p, "127.0.0.1") == OK:
			_server = s
			port = p
			return p
	return 0


func redirect_uri() -> String:
	return "http://127.0.0.1:%d%s" % [port, path_prefix]


## T-554: frees the port at once (queue_free only does it at the end of the frame, and the next try may start before).
func close() -> void:
	_done = true
	if _server != null:
		_server.stop()
		_server = null
	_clients.clear()


func cancel() -> void:
	_finish({"ok": false, "error": "cancelled"})


func _process(delta: float) -> void:
	if _done or _server == null:
		return
	_elapsed += delta
	if _elapsed > TIMEOUT_S:
		_finish({"ok": false, "error": "timeout"})
		return
	while _server.is_connection_available():
		_clients.append({"peer": _server.take_connection(), "buf": PackedByteArray(), "t": 0.0})
	for c in _clients.duplicate():
		_poll_client(c, delta)


func _poll_client(c: Dictionary, delta: float) -> void:
	var peer: StreamPeerTCP = c["peer"]
	peer.poll()
	c["t"] = float(c["t"]) + delta
	if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED or float(c["t"]) > 10.0:
		_clients.erase(c)
		return
	# get_partial_data, not get_available_bytes: on Windows (Godot 4.7.2) the latter says 0 with bytes waiting
	var buf: PackedByteArray = c["buf"]
	var got: Array = peer.get_partial_data(MAX_REQUEST - buf.size())
	if int(got[0]) == OK and not (got[1] as PackedByteArray).is_empty():
		buf.append_array(got[1])
		c["buf"] = buf                       # packed arrays are values: store the grown copy back
	var text: String = buf.get_string_from_ascii()
	if not text.contains("\r\n\r\n") and buf.size() < MAX_REQUEST:
		return
	_clients.erase(c)
	var res: Dictionary = parse_request(text.get_slice("\r\n", 0), path_prefix)
	if res.is_empty():
		_reply(peer, 404, "")
		return
	_reply(peer, 200, page_text)
	_finish(res)


## Reads "GET /auth/<nonce>?code=... HTTP/1.1". {} = not our address (favicon, other path, other method).
static func parse_request(line: String, prefix: String) -> Dictionary:
	var parts: PackedStringArray = line.split(" ")
	if parts.size() < 2 or parts[0] != "GET":
		return {}
	var target: String = parts[1]
	var path: String = target.get_slice("?", 0)
	if path != prefix and path != prefix + "/":
		return {}
	var q: Dictionary = parse_query(target.substr(path.length() + 1) if target.contains("?") else "")
	if q.has("error") or q.has("error_code"):
		var ec: String = String(q.get("error_code", ""))
		var desc: String = String(q.get("error_description", "")).to_lower()
		if ec in ["identity_already_exists", "identity_already_linked"] or desc.contains("already linked") \
				or desc.contains("already exists"):
			return {"ok": false, "error": "already_linked"}
		return {"ok": false, "error": "denied", "detail": ec if ec != "" else String(q.get("error", ""))}
	var code: String = String(q.get("code", ""))
	if code == "" or code.length() > 512:
		return {"ok": false, "error": "no_code"}
	return {"ok": true, "code": code}


static func parse_query(q: String) -> Dictionary:
	var out: Dictionary = {}
	for pair in q.split("&", false):
		var k: String = pair.get_slice("=", 0).replace("+", " ").uri_decode()
		var v: String = pair.substr(pair.find("=") + 1).replace("+", " ").uri_decode() if pair.contains("=") else ""
		out[k] = v
	return out


func _reply(peer: StreamPeerTCP, status: int, text: String) -> void:
	var body: String = "" if status != 200 else \
			"<!doctype html><meta charset=utf-8><title>%s</title><body style='font-family:sans-serif;background:#07080c;color:#e9eef5;text-align:center;padding-top:15%%'><h2>%s</h2>" % [
			page_title.xml_escape(), text.xml_escape()]
	var raw: PackedByteArray = body.to_utf8_buffer()
	var head: String = "HTTP/1.1 %d %s\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: %d\r\nConnection: close\r\nCache-Control: no-store\r\n\r\n" % [
			status, "OK" if status == 200 else "Not Found", raw.size()]
	peer.put_data(head.to_utf8_buffer())
	peer.put_data(raw)
	peer.disconnect_from_host()


func _finish(res: Dictionary) -> void:
	if _done:
		return
	_done = true
	if _server != null:
		_server.stop()
	_clients.clear()
	finished.emit(res)
