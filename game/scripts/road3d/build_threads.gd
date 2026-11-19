class_name BuildThreads
extends RefCounted
## T-462: the pure-arithmetic part of the heaviest scenery generators (RoadMesh, OppositeRoad3D geometry) runs on a
## WorkerThreadPool thread while the main thread builds the rest. Only arrays are filled there (no node, no
## RenderingServer, no lazy static cache); the nodes are made back on the main thread, in the same order.
## `-- --no-build-threads` turns it off (compare times; the geometry is the same either way).


static func enabled() -> bool:
	return OS.get_processor_count() > 1 and not "--no-build-threads" in OS.get_cmdline_user_args()
