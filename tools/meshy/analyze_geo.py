"""T-364: a mão está ligada ao quadril pela superfície da malha? (distância geodésica)"""
import heapq, sys
import bpy, numpy as np
path = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=path)
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
m = max([o for o in bpy.data.objects if o.type == "MESH"], key=lambda o: len(o.data.vertices))
pos = np.array([(m.matrix_world @ v.co)[:] for v in m.data.vertices])
key = {}; node = np.zeros(len(pos), int)
for i, p in enumerate(pos):
    node[i] = key.setdefault(tuple(np.round(p, 5)), len(key))
P = np.zeros((len(key), 3))
for i in range(len(pos)): P[node[i]] = pos[i]
adj = [dict() for _ in P]
for poly in m.data.polygons:
    vs = [node[v] for v in poly.vertices]
    for a, b in zip(vs, vs[1:] + vs[:1]):
        if a != b:
            d = float(np.linalg.norm(P[a] - P[b])); adj[a][b] = d; adj[b][a] = d
# componentes conexos
comp = -np.ones(len(P), int); nc = 0
for s in range(len(P)):
    if comp[s] >= 0: continue
    st = [s]; comp[s] = nc
    while st:
        u = st.pop()
        for w in adj[u]:
            if comp[w] < 0: comp[w] = nc; st.append(w)
    nc += 1
sizes = np.bincount(comp)
print("NODES", len(P), "COMPONENTES", nc, "tamanhos", sorted(sizes)[::-1][:8])
def dij(seeds):
    dist = np.full(len(P), np.inf); h = []
    for s in seeds: dist[s] = 0; h.append((0.0, s))
    heapq.heapify(h)
    while h:
        d, u = heapq.heappop(h)
        if d > dist[u]: continue
        for w, c in adj[u].items():
            if d + c < dist[w]: dist[w] = d + c; heapq.heappush(h, (d + c, w))
    return dist
def near(bone, r):
    b = arm.data.bones[bone]; h = np.array((arm.matrix_world @ b.head_local)[:])
    return np.nonzero(np.linalg.norm(P - h, axis=1) < r)[0]
for bn in ("LeftHand","LeftForeArm","LeftArm","Hips","LeftUpLeg"):
    b = arm.data.bones[bn]; h = np.array((arm.matrix_world @ b.head_local)[:])
    print("DIST", bn, "mais perto %.3f" % np.linalg.norm(P - h, axis=1).min(), "obj scale", tuple(m.scale), "arm scale", tuple(arm.scale), "mesh loc", tuple(m.location))
for side in ("Left", "Right"):
    hand = near(side + "Hand", 0.12); hip = near("Hips", 0.12); sh = near(side + "Arm", 0.08)
    d_hand_from_sh = dij(sh)[hand].min() if len(hand) else None
    d_hand_from_hip = dij(hip)[hand].min() if len(hand) else None
    e = np.linalg.norm(P[hand].mean(0) - P[hip].mean(0)) if len(hand) else None
    print(side, "mão nós", len(hand), "euclid mão-quadril %.3f" % e, "geodésica ombro->mão %.3f" % d_hand_from_sh, "geodésica quadril->mão %.3f" % d_hand_from_hip)
