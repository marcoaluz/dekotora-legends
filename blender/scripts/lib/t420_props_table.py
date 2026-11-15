"""T-420: tabela dos modelos da Meshy dos lotes 2 (placas), 3 (detalhes de caminhão) e 4 (objetos de fase).

Cada entrada: lote, pasta do refino em docs/Referencias/Meshy t420/lote<N>/<nome>_refine, medida real usada para
escalar (eixo "h" altura, "w" largura, "d" profundidade, "max" maior lado; em metros), giro em Z (graus, para a frente do
objeto ficar em +Y do Blender = -Z do Godot), orçamento de triângulos do LOD0, alvo do LOD1, tamanho das texturas e
ajustes ("flip_plate": vira a placa de cabeça para baixo acima de uma altura, em fração da altura).
"""

LICENSE = "Meshy AI, plano pago (autorizado pelo Marco: 'ok, tudo entra', T-420, 2026-11-15)"

# classe -> pasta em game/assets/props/meshy_t420/
CLASS_DIR = {"PLACA DE ESTRADA": "signs", "DETALHE DE CAMINHÃO": "truck", "OBJETO DE FASE": "stage"}

MODELS = {
    # ---------------------------------------------------------------- lote 2: placas em branco (texto vem do Godot)
    # "plate": a frente da placa é repintada lisa (sem texto nem sujeira da Meshy): z0 = fração da altura onde a placa
    # começa; bands = faixas da borda para dentro (largura relativa ao meio-lado, cor); fill = fundo.
    "sign_round_t420": {"lot": 2, "src": "s1_round", "cls": "PLACA DE ESTRADA", "measure": ("h", 2.9), "rot": 180,
                        "tris": 3200, "lod": 500, "tex": 1024, "ntex": 512,
                        "plate": {"z0": 0.45, "fill": "white", "bands": [(0.03, "white"), (0.19, "red")]},
                        # T-425: placa de 1,47 m era grande demais: só a placa (z >= zb) encolhe (disco de ~0,76 m) e o
                        # poste estica para a altura total continuar 2,9 m (pivô e topo iguais)
                        "shrink": {"zb": 0.45, "za": 0.05, "diam": 0.76},
                        "use": "placa redonda de regulamentação (anel vermelho, centro branco): velocidade, proibido"},
    "sign_diamond_t420": {"lot": 2, "src": "s2_diamond", "cls": "PLACA DE ESTRADA", "measure": ("h", 3.0), "rot": 180,
                          "tris": 3200, "lod": 500, "tex": 1024, "ntex": 512,
                          "plate": {"z0": 0.55, "fill": "yellow", "bands": [(0.06, "yellow"), (0.05, "black")]},
                          "use": "placa de advertência amarela em losango: curva, obra, animais (ícone do Godot)"},
    "sign_stop_t420": {"lot": 2, "src": "s3_stop", "cls": "PLACA DE ESTRADA", "measure": ("h", 2.6), "rot": 180,
                       "tris": 3200, "lod": 500, "tex": 1024, "ntex": 512, "flip": {"z0": 0.40, "y0": 0.034},
                       "plate": {"z0": 0.40, "fill": "red", "bands": [(0.16, "white")]},
                       "use": "placa 'pare' japonesa (triângulo vermelho de ponta para baixo; o texto vem do Godot)"},
    "sign_blue_guide_t420": {"lot": 2, "src": "s4_blue_guide", "cls": "PLACA DE ESTRADA", "measure": ("w", 2.4),
                             "rot": 180, "tris": 3200, "lod": 500, "tex": 1024, "ntex": 512,
                             "plate": {"z0": 0.35, "fill": "blue", "bands": [(0.07, "blue"), (0.06, "white")]},
                             "use": "placa azul de direção de estrada nacional (cidades e distâncias pelo Godot)"},
    "sign_green_arm_t420": {"lot": 2, "src": "s5_green_cantilever", "cls": "PLACA DE ESTRADA", "measure": ("h", 6.0),
                            "rot": 180, "tris": 3500, "lod": 550, "tex": 1024, "ntex": 512,
                            "plate": {"z0": 0.35, "fill": "green", "bands": [(0.07, "green"), (0.06, "white")]},
                            "use": "placa verde de via expressa num braço lateral (saídas e distâncias pelo Godot)"},
    "sign_message_t420": {"lot": 2, "src": "s6_message_board", "cls": "PLACA DE ESTRADA", "measure": ("w", 3.6),
                          "rot": 180, "tris": 3500, "lod": 550, "tex": 1024, "ntex": 512,
                          "plate": {"z0": 0.30, "fill": "black", "bands": []},
                          "use": "painel de mensagens variáveis (LED) da via expressa: avisos do Godot na tela preta"},

    # ---------------------------------------------------------------- lote 3: detalhes de caminhão (props; viram peça
    # da oficina numa etapa própria, com encaixe medido)
    "truck_antenna_t420": {"lot": 3, "chrome": True, "src": "d1_antenna", "cls": "DETALHE DE CAMINHÃO", "measure": ("h", 1.2),
                           "rot": 180, "tris": 2700, "lod": 500, "tex": 512,
                           "use": "antena de rádio PX cromada com mola (teto da cabine ou espelho)"},
    "truck_exhaust_t420": {"lot": 3, "chrome": True, "src": "d2_exhaust", "cls": "DETALHE DE CAMINHÃO", "measure": ("h", 1.8),
                           "rot": 180, "tris": 3700, "lod": 600, "tex": 512,
                           "use": "escapamento vertical cromado com protetor furado (quina da cabine)"},
    "truck_fog_lamp_t420": {"lot": 3, "chrome": True, "src": "d3_fog_lamp", "cls": "DETALHE DE CAMINHÃO", "measure": ("max", 0.28),
                            "rot": 180, "tris": 2700, "lod": 500, "tex": 512,
                            "use": "farol de milha redondo cromado com barra de proteção (para-choque)"},
    "truck_fuel_tank_t420": {"lot": 3, "chrome": True, "src": "d4_fuel_tank", "cls": "DETALHE DE CAMINHÃO", "measure": ("w", 1.4),
                             "rot": 180, "tris": 3800, "lod": 600, "tex": 512,
                             "use": "tanque de combustível cromado com cintas (lateral do chassi)"},
    "truck_chain_t420": {"lot": 3, "chrome": True, "src": "d5_chain", "cls": "DETALHE DE CAMINHÃO", "measure": ("w", 1.2),
                         "rot": 180, "tris": 4300, "lod": 800, "tex": 512,
                         "use": "corrente cromada pendurada (enfeite de para-choque)"},
    "truck_roof_lamp_t420": {"lot": 3, "chrome": True, "src": "d6_roof_lamp", "cls": "DETALHE DE CAMINHÃO", "measure": ("h", 0.30),
                             "rot": 180, "tris": 2300, "lod": 450, "tex": 512,
                             "use": "lanterna de teto âmbar com moldura cromada (andon pequeno; teto ou deque)"},
    "truck_emblem_t420": {"lot": 3, "src": "d7_emblem", "cls": "DETALHE DE CAMINHÃO", "measure": ("max", 0.45),
                          "rot": 180, "tris": 3300, "lod": 600, "tex": 512,
                          "use": "medalhão em relevo (onda e sakura, ouro sobre laca vermelha) para colar na lataria"},
    # ---------------------------------------------------------------- lote 4: objetos de fase
    "cone_t420": {"lot": 4, "src": "p01_cone", "cls": "OBJETO DE FASE", "measure": ("h", 0.7), "rot": 180,
           "tris": 1700, "lod": 300, "tex": 512,
           "use": "cone de obra laranja com faixas refletivas"},
    "drum_t420": {"lot": 4, "src": "p02_drum", "cls": "OBJETO DE FASE", "measure": ("h", 0.9), "rot": 180,
           "tris": 2200, "lod": 400, "tex": 512,
           "use": "tambor de sinalização laranja e branco (obras, acostamento)"},
    "barricade_t420": {"lot": 4, "src": "p03_barricade", "cls": "OBJETO DE FASE", "measure": ("w", 1.2), "rot": 180,
           "tris": 2700, "lod": 450, "tex": 512,
           "use": "cavalete de obra listrado amarelo e preto"},
    "toll_booth_t420": {"lot": 4, "src": "p04_toll_booth", "cls": "OBJETO DE FASE", "measure": ("h", 3.0), "rot": 180,
           "tris": 6000, "lod": 1000, "tex": 1024,
           "use": "cabine de pedágio com vidros na ilha de concreto"},
    "vending_t420": {"lot": 4, "src": "p05_vending", "cls": "OBJETO DE FASE", "measure": ("h", 1.83), "rot": 180,
           "tris": 4400, "lod": 700, "tex": 1024,
           # T-425: a lateral tinha pseudo-letras (texto inventado): retângulo da textura (pixels 1024, origem no canto
           # superior esquerdo) repintado com a cor média da amostra (chapa lisa; texto, se houver, vem do Godot)
           "tex_fix": [{"rect": (296, 520, 512, 1000), "sample": (530, 520, 710, 900)}],
           "use": "máquina de bebidas japonesa (sem marca)"},
    "phone_booth_t420": {"lot": 4, "src": "p06_phone_booth", "cls": "OBJETO DE FASE", "measure": ("h", 2.3), "rot": 180,
           "tris": 4400, "lod": 700, "tex": 512,
           "use": "cabine de telefone público verde e vidro"},
    "street_lamp_t420": {"lot": 4, "src": "p07_street_lamp", "cls": "OBJETO DE FASE", "measure": ("h", 10.0), "rot": 180,
           "tris": 3000, "lod": 450, "tex": 512,
           # T-425: a Meshy deixou só um gancho curto: o topo (acima de ztop m) é cortado e vira um braço curvo com
           # luminária (geometria própria, cor do poste); axis = centro do poste, reach = alcance do braço (m)
           "pivot": "pole_axis", "arm": {"ztop": 8.7, "axis": (0.0, -0.44), "reach": 2.1, "apex": 10.1, "end_z": 9.55},
           "use": "poste de luz da via expressa com braço curvo e luminária"},
    "billboard_t420": {"lot": 4, "src": "p09_billboard", "cls": "OBJETO DE FASE", "measure": ("w", 8.0), "rot": 180,
           "tris": 3300, "lod": 550, "tex": 1024, "plate": {"z0": 0.45, "fill": "white", "bands": []},
           "use": "outdoor em branco com passarela (a imagem vem do Godot)"},
    "container_t420": {"lot": 4, "src": "p10_container", "cls": "OBJETO DE FASE", "measure": ("box", (6.06, 2.59, 2.44)), "rot": 180,
           "tris": 3300, "lod": 550, "tex": 1024,
           "use": "contêiner de 20 pés azul desbotado"},
    "tire_stack_t420": {"lot": 4, "src": "p11_tire_stack", "cls": "OBJETO DE FASE", "measure": ("h", 1.2), "rot": 180,
           "tris": 3300, "lod": 550, "tex": 512,
           "use": "pilha de 5 pneus velhos de caminhão"},
    "sand_dune_t420": {"lot": 4, "src": "p12_sand_dune", "cls": "OBJETO DE FASE", "measure": ("max", 4.0), "rot": 180,
           "tris": 3300, "lod": 550, "tex": 512,
           "use": "monte de areia / duna pequena (praia, deserto, obra)"},
    "jersey_t420": {"lot": 4, "src": "p13_jersey", "cls": "OBJETO DE FASE", "measure": ("box", (2.0, 0.81, 0.62)), "rot": 180,
           "tris": 1700, "lod": 300, "tex": 512,
           "use": "barreira de concreto tipo New Jersey"},
    "stone_lantern_t420": {"lot": 4, "src": "p14_stone_lantern", "cls": "OBJETO DE FASE", "measure": ("h", 1.8), "rot": 180,
           "tris": 3300, "lod": 550, "tex": 512,
           "use": "lanterna de pedra japonesa (tōrō)"},
    "shrine_t420": {"lot": 4, "src": "p15_shrine", "cls": "OBJETO DE FASE", "measure": ("h", 1.6), "rot": 180,
           "tris": 4400, "lod": 700, "tex": 1024,
           "use": "santuário de beira de estrada (hokora) com torii e raposas"},
    "crates_t420": {"lot": 4, "src": "p16_crates", "cls": "OBJETO DE FASE", "measure": ("max", 2.0), "rot": 180,
           "tris": 3300, "lod": 550, "tex": 512,
           "use": "pallets com caixotes e caixas amarradas (carga, porto)"},
    "truck_mud_flap_t420": {"lot": 3, "src": "d8_mud_flap_v2", "cls": "DETALHE DE CAMINHÃO", "chrome": True,
                            "measure": ("h", 0.9), "rotx": -90, "rot": 0, "sx": 1.10 / 1.7614, "tris": 1700, "lod": 350, "tex": 512,
                            "use": "para-barro (afinado em X na T-425: 1,10 m) de borracha com friso cromado e olhos-de-gato (atrás das rodas de trás)"},
}
