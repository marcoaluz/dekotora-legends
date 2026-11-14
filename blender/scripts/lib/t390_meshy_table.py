"""T-390: tabela dos 29 modelos da Meshy (docs/Referencias/Novos Itens 3D). Só dados, sem bpy.

Campos:
  id      nome no jogo (nunca termina em _wheel/_col/_rigid/_vehicle/_navmesh/_occ/_loop: o Godot troca o tipo do nó)
  src     nome do modelo na Meshy (pasta Meshy_AI_<src>_3D_..._image-to-3d-texture_...)
  cls     INTERIOR DA CABINE | PEÇA EXTERNA | PROP DE GARAGEM/OFICINA | PROP DE CENÁRIO/FASE | PERSONAGEM
  dir     pasta de saída (relativa à raiz do projeto)
  size    (eixo, metros) depois de girar: w = largura (X), d = profundidade, h = altura, max = maior lado
  pivot   base | back | back_base | top | center | rim (ver build_t390_meshy.pivot_point)
  tris    orçamento de triângulos (props pequenos <= 2000, médios <= 5000, banco/painel/volante <= 6000)
  tex     "s" (cor 512, ORM 256, sem normal), "m" (cor 1024, ORM 512, normal 512), "l" (cor 1024, ORM 512, normal 1024)
  rot     giro extra (graus X, Y, Z) antes de virar a frente
  keep_facing  True = não vira 180° (peça de interior que olha para o motorista: a face fica em +Z do Godot)
  front   para onde a face "de ver" aponta no Godot
  lod     triângulos do LOD1 (só interior)
  card    espessura (m): troca a malha por uma placa com a frente gravada (objeto plano que não reduz bem)
  half    "+x": o original é um par de peças; fica só uma (a do lado +X)
  emit    True = guarda a emissão (lâmpadas); nos outros a emissão da Meshy é descartada
  skip    motivo de ficar de fora (não converte)
"""
from __future__ import annotations

LICENSE = "Meshy AI, plano pago (informado pelo Marco em 2026-11-14); guardar o comprovante do plano"
D_INT = "game/assets/vehicles/dekotora/interior/meshy"
D_ACC = "game/assets/vehicles/dekotora/accessories/meshy"
D_PROP = "game/assets/props/workshop"
TEX = {"s": {"base": 512, "orm": 256, "normal": 0, "emit_px": 256},
       "m": {"base": 1024, "orm": 512, "normal": 512, "emit_px": 512},
       "l": {"base": 1024, "orm": 512, "normal": 1024, "emit_px": 512}}
INT, EXT, GAR, SCN = "INTERIOR DA CABINE", "PEÇA EXTERNA", "PROP DE GARAGEM/OFICINA", "PROP DE CENÁRIO/FASE"

MODELS: list = [
    # ---- interior da cabine (T-391) ----
    {"id": "seat_t390", "src": "Truck_Driver_Seat", "cls": INT, "dir": D_INT, "size": ("h", 1.20), "pivot": "base",
     "tris": 6000, "tex": "l", "lod": 1500, "use": "banco do motorista",
     "mount": "base do banco no piso: (drv_x, floor_y, eye_z + 0,12) do CockpitLayout; frente -Z"},
    {"id": "steer_t390", "src": "Truck_Steering_Wheel", "cls": INT, "dir": D_INT, "size": ("w", 0.51),
     "pivot": "rim", "tris": 6000, "tex": "l", "lod": 1500, "keep_facing": True, "front": [0, 0, 1],
     "use": "volante", "mount": "centro do aro em CockpitLayout.wheel_c, girar wheel_tilt_deg em X; face para +Z "
     "(motorista); aro externo 0,51 m (WHEEL_R 0,235 + tubo)"},
    {"id": "dash_t390", "src": "Truck_Dashboard_Console", "cls": INT, "dir": D_INT, "size": ("h", 0.75),
     "pivot": "back_base", "tris": 6000, "tex": "l", "lod": 1500, "keep_facing": True, "front": [0, 0, 1],
     "use": "console do painel"},
    {"id": "cluster_digital_t390", "src": "Truck_Cluster_Digital", "cls": INT, "dir": D_INT, "size": ("w", 0.55),
     "pivot": "back", "tris": 5000, "tex": "l", "lod": 1200, "keep_facing": True, "front": [0, 0, 1],
     "use": "quadro de instrumentos digital",
     "mount": "costas no painel em CockpitLayout.cluster_c; mostradores para +Z (motorista)"},
    {"id": "cluster_hybrid_t390", "src": "Truck_Cluster_Hybrid", "cls": INT, "dir": D_INT, "size": ("w", 0.55),
     "pivot": "back", "tris": 5000, "tex": "l", "lod": 1200, "keep_facing": True, "front": [0, 0, 1],
     "use": "quadro de instrumentos analógico + tela",
     "mount": "costas no painel em CockpitLayout.cluster_c; mostradores para +Z (motorista)"},
    {"id": "cb_radio_t390", "src": "Vintage_CB_Radio", "cls": INT, "dir": D_INT, "size": ("w", 0.22),
     "pivot": "base", "tris": 3000, "tex": "m", "lod": 800, "keep_facing": True, "front": [0, 0, 1],
     "use": "rádio PX no teto/painel da cabine; também serve de prop na mesa do escritório"},
    # ---- peças externas (propor encaixe; NÃO entram no sistema de peças nesta tarefa) ----
    {"id": "bumper_meshy", "src": "Dekotora_Bumper", "cls": EXT, "dir": D_ACC, "size": ("w", 2.50), "pivot": "back",
     "tris": 4500, "tex": "m", "use": "para-choque dianteiro",
     "mount": "MOUNT_FRONT_BUMPER / SOCKET_front_bumper (costas na frente da cabine)"},
    {"id": "chrome_rim", "src": "Dekotora_Chrome_Wheel", "cls": EXT, "dir": D_ACC, "size": ("max", 0.62),
     "pivot": "center", "tris": 3000, "tex": "m", "rot": (0, 0, -90), "front": [1, 0, 0],
     "use": "aro de roda (sem pneu); face (ponteira) para +X = roda do lado direito",
     "mount": "MOUNT_WHEEL_*_FACE_* (centro no eixo da roda); o jogo põe o pneu"},
    {"id": "stack_single", "src": "Dekotora_Exhaust_Stacks", "cls": EXT, "dir": D_ACC, "size": ("h", 1.80),
     "pivot": "base", "half": "+x", "tris": 4500, "tex": "m",
     "use": "escapamento vertical (silencioso com proteção furada e ponteira cromada); o original é um PAR, fica 1",
     "mount": "SOCKET_exhaust_stacks_r (base no pé do encaixe, frente -Z); o lado esquerdo é o espelho em X"},
    {"id": "grille_meshy", "src": "Dekotora_Front_Grille", "cls": EXT, "dir": D_ACC, "size": ("w", 1.60),
     "pivot": "back", "tris": 4500, "tex": "m", "use": "frente inteira (grade + molduras), não só a grade",
     "mount": "SOCKET_grille / MOUNT_FRONT_GRILLE"},
    {"id": "turbo_meshy", "src": "Truck_Turbocharger", "cls": EXT, "dir": D_ACC, "size": ("max", 0.35),
     "pivot": "base", "tris": 3000, "tex": "m", "use": "turbina (fica escondida no motor; melhor como prop)"},

    {"id": "airbag_meshy", "src": "Air_Suspension_Bag", "cls": EXT, "dir": D_ACC, "size": ("h", 0.30),
     "pivot": "base", "tris": 2500, "tex": "m", "use": "bolsa da suspensão a ar (fica atrás da roda; melhor como prop)"},
    # ---- props de garagem / escritório (T-392) ----
    {"id": "air_compressor", "src": "Air_Compressor", "cls": GAR, "dir": D_PROP, "size": ("h", 1.05),
     "pivot": "base", "tris": 4000, "tex": "m",
     "use": "compressor de ar de OFICINA (tanque vertical com rodas e mangueira), não peça de caminhão"},
    {"id": "desk_lamp", "src": "Adjustable_Desk_Lamp", "cls": GAR, "dir": D_PROP, "size": ("h", 0.55),
     "pivot": "base", "tris": 3000, "tex": "s", "use": "luminária de mesa com grampo (escritório)"},
    {"id": "soda_can", "src": "Crushed_Soda_Can", "cls": GAR, "dir": D_PROP, "size": ("h", 0.115), "pivot": "base",
     "tris": 1200, "tex": "s", "use": "lata amassada (mesa, chão)"},
    {"id": "enamel_mug", "src": "Enamel_Mug", "cls": GAR, "dir": D_PROP, "size": ("h", 0.09), "pivot": "base",
     "tris": 1200, "tex": "s", "use": "caneca esmaltada (mesa; também cabine)"},
    {"id": "fire_ext", "src": "Fire_Extinguisher", "cls": GAR, "dir": D_PROP, "size": ("h", 0.55), "pivot": "base",
     "tris": 2000, "tex": "s", "use": "extintor (parede, chão; também cabine)"},
    {"id": "fuel_jug", "src": "Fuel_Jug", "cls": GAR, "dir": D_PROP, "size": ("h", 0.47), "pivot": "base",
     "tris": 2000, "tex": "s", "use": "galão de combustível (oficina; serve no cenário)"},
    {"id": "factory_lamp", "src": "Hanging_Factory_Light", "cls": GAR, "dir": D_PROP, "size": ("w", 0.45),
     "pivot": "top", "tris": 2500, "tex": "m", "use": "luminária pendurada (teto da oficina)"},
    {"id": "floor_jack", "src": "Hydraulic_Floor_Jack", "cls": GAR, "dir": D_PROP, "size": ("w", 0.75),
     "pivot": "base", "tris": 3500, "tex": "m", "use": "macaco jacaré"},
    {"id": "metal_shelf", "src": "Industrial_Metal_Shelf", "cls": GAR, "dir": D_PROP, "size": ("h", 1.85),
     "pivot": "base", "tris": 5000, "tex": "m", "use": "estante de metal",
     "skip": "as prateleiras de grade de arame não sobrevivem à redução: com 5 mil triângulos viram lâminas "
     "triangulares atravessando a estante (folha blender/renders/t390/sheet/metal_shelf.png); melhor uma estante "
     "por código (4 colunas + 5 chapas) com a textura gravada desta"},
    {"id": "oil_drum", "src": "Industrial_Oil_Drum", "cls": GAR, "dir": D_PROP, "size": ("h", 0.88),
     "pivot": "base", "tris": 2000, "tex": "m", "use": "tambor de 200 L (oficina; serve no cenário)"},
    {"id": "wall_fan", "src": "Industrial_Wall_Fan", "cls": GAR, "dir": D_PROP, "size": ("w", 0.50),
     "pivot": "back", "tris": 4000, "tex": "m", "use": "ventilador de parede"},
    {"id": "route_map", "src": "Route_Map", "cls": GAR, "dir": D_PROP, "size": ("w", 0.90), "pivot": "back",
     "rot": (90, 0, 0), "tris": 1500, "tex": "m", "use": "mapa de rotas (parede do escritório)"},
    {"id": "worktable", "src": "Tactical_Worktable", "cls": GAR, "dir": D_PROP, "size": ("w", 1.80),
     "pivot": "base", "tris": 3000, "tex": "m", "use": "bancada de trabalho"},
    {"id": "tool_cabinet", "src": "Tool_Cabinet", "cls": GAR, "dir": D_PROP, "size": ("h", 1.00), "pivot": "base",
     "tris": 4000, "tex": "m", "use": "armário/carrinho de ferramentas"},
    {"id": "pegboard", "src": "Tool_Pegboard", "cls": GAR, "dir": D_PROP, "size": ("w", 1.20), "pivot": "back",
     "tris": 5000, "card": 0.03, "tex": "l", "use": "painel de ferramentas (parede)",
     "notes": "a chapa furada e as ferramentas finas não sobrevivem à redução (virou trapo com 9,6 mil tri): virou "
     "placa de 3 cm com a frente original gravada na textura 1024 + normal 1024 (12 triângulos)"},
    {"id": "wall_clock", "src": "Vintage_Workshop_Clock", "cls": GAR, "dir": D_PROP, "size": ("w", 0.35),
     "pivot": "back", "tris": 2000, "tex": "m", "use": "relógio de parede"},
    {"id": "ashtray", "src": "Workshop_Ashtray", "cls": GAR, "dir": D_PROP, "size": ("w", 0.15), "pivot": "base",
     "tris": 2000, "tex": "s", "use": "cinzeiro com isqueiro (mesa; também cabine)"},
]


def tex_spec(m: dict) -> dict:
    out = dict(TEX[m["tex"]])
    out["emit"] = bool(m.get("emit", False))
    return out


def selected(only: str) -> list:
    ids = [s for s in only.split(",") if s]
    out = [m for m in MODELS if (not ids and not m.get("skip")) or m["id"] in ids]
    if ids and len(out) != len(ids):
        known = {m["id"] for m in MODELS}
        raise SystemExit("ERRO: id desconhecido: %s" % ",".join(i for i in ids if i not in known))
    return out
