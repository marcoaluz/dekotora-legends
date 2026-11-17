class_name HttpQueue
extends Node
## T-454: small HTTPS client with a queue, a parallel limit and a timeout per request. Built on HTTPRequest nodes,
## which poll inside _process: nothing here blocks the server loop (DNS, TLS and the transfer all run in steps).
## Every answer arrives in the callback as one Dictionary (see response()). Never logs headers (they carry keys).
## Tests set `fake` (Callable(req: Dictionary) -> Dictionary) and the answer comes back synchronously, without network.

const MAX_PARALLEL: int = 2
const MAX_QUEUE: int = 64
const BODY_LIMIT: int = 2 * 1024 * 1024

var timeout_s: float = 8.0
var fake: Callable = Callable()

var _queue: Array[Dictionary] = []
var _busy: int = 0
var _idle: Array[HTTPRequest] = []


## Starts (or queues) a request. `done` receives response(). Returns false when the queue is full (done still runs).
func request(method: int, url: String, headers: PackedStringArray, body: String, done: Callable) -> bool:
	var req: Dictionary = {"method": method, "url": url, "headers": headers, "body": body, "done": done}
	if fake.is_valid():
		var r: Variant = fake.call(req)
		done.call(r if r is Dictionary else response(false, 0, "", "fake_no_answer"))
		return true
	if _queue.size() >= MAX_QUEUE:
		done.call(response(false, 0, "", "queue_full"))
		return false
	_queue.append(req)
	_pump()
	return true


func pending() -> int:
	return _queue.size() + _busy


## {ok, code, text, json, error}: ok = transfer finished and HTTP 2xx; json = parsed body (null if not JSON);
## error = "" | "timeout" | "connect" | "tls" | "http_<code>" | "queue_full" | "request_failed" | "result_<n>".
static func response(ok: bool, code: int, text: String, error: String) -> Dictionary:
	var parsed: Variant = null
	if text != "":
		var j := JSON.new()
		if j.parse(text) == OK:
			parsed = j.data
	return {"ok": ok, "code": code, "text": text, "json": parsed, "error": error}


func _pump() -> void:
	while not _queue.is_empty() and _busy < MAX_PARALLEL:
		var req: Dictionary = _queue.pop_front()
		var hr: HTTPRequest = _take()
		_busy += 1
		var cb: Callable = _on_completed.bind(hr, req)
		hr.request_completed.connect(cb, CONNECT_ONE_SHOT)
		var err: int = hr.request(String(req["url"]), req["headers"], int(req["method"]), String(req["body"]))
		if err != OK:
			hr.request_completed.disconnect(cb)
			_release(hr)
			(req["done"] as Callable).call(response(false, 0, "", "request_failed"))


func _take() -> HTTPRequest:
	if not _idle.is_empty():
		var hr: HTTPRequest = _idle.pop_back()
		hr.timeout = timeout_s
		return hr
	var n := HTTPRequest.new()
	n.timeout = timeout_s
	n.body_size_limit = BODY_LIMIT
	n.accept_gzip = true
	add_child(n)
	return n


func _release(hr: HTTPRequest) -> void:
	_busy = maxi(0, _busy - 1)
	_idle.append(hr)


func _on_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray,
		hr: HTTPRequest, req: Dictionary) -> void:
	_release(hr)
	var text: String = body.get_string_from_utf8()
	var r: Dictionary
	match result:
		HTTPRequest.RESULT_SUCCESS:
			var ok: bool = code >= 200 and code < 300
			r = response(ok, code, text, "" if ok else "http_%d" % code)
		HTTPRequest.RESULT_TIMEOUT:
			r = response(false, 0, "", "timeout")
		HTTPRequest.RESULT_CANT_CONNECT, HTTPRequest.RESULT_CANT_RESOLVE, HTTPRequest.RESULT_CONNECTION_ERROR:
			r = response(false, 0, "", "connect")
		HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR:
			r = response(false, 0, "", "tls")
		_:
			r = response(false, 0, "", "result_%d" % result)
	(req["done"] as Callable).call(r)
	_pump()
