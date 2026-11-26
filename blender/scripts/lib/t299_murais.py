"""T-299: imagens do Marco em docs/Murais/Pinturas (Animal, Demon, Dragon, Mascara) viram murais (um desenho por lado),
pinturas da traseira e do teto. Python puro (sem bpy): lido pelo build do Blender (`build_t299_murais.py`) e pela
ferramenta que importa e gera os dados (`tools/import_murais_t299.py`).

UMA textura por imagem (`game/assets/vehicles/dekotora/paint_t299/<stem>.jpg` + `_emit.png`) e as pecas usam RECORTES
dela (`crop` no catalogo; PaintFit.tex_uv): a mesma imagem no mural e na traseira (e no teto) nao pesa nada a mais no APK.
Cada peca leva variantes de recorte por proporcao (o jogo escolhe a mais perto da face de cada carga): mural 3:1 (baus e
cacamba) e faixa 20:1 (tampas da graneleira/Lona verde); traseira 1,17:1 (portas), 2,2:1 (cacamba) e 5:1 (tampa de tras);
teto 1:3 (recorte 3:1 girado).

Coordenadas: fracoes da imagem ORIGINAL (x da esquerda, y de cima). `focus` = rosto/olho (o corte fica centrado nele);
`mural_fy` = altura do centro da faixa do mural; `rear_focus` = centro do recorte da traseira (quando deve pegar o kanji).
`text` = a imagem tem texto/kanji/simbolo: NUNCA espelhar (flip). `glow` = pontos que acendem a noite, por COR dentro de
uma elipse: (x, y, rx, ry, cor alvo, tolerancia, forca), rx/ry em fracoes da ALTURA (elipse redonda), como na T-266.

Lados do mural: no lado direito a direita da imagem e a frente do caminhao; no esquerdo, a esquerda. Rosto/cabeca a
direita vai no lado direito; no esquerdo vai uma imagem com o rosto a esquerda ou (sem texto) a mesma espelhada.
"""
from __future__ import annotations

SRC_DIR = "docs/Murais"
OUT_DIR = "game/assets/vehicles/dekotora/paint_t299"
ORIGIN = ("arte do Marco (imagem gerada por IA por ele, docs/Murais/Pinturas), uso por decisão dele "
          "(T-299; ver docs/CREDITOS_MURAIS.md)")
GROUP = "pinturas"              # pasta "Pinturas" do Marco (T-258: os grupos sao Pinturas / Wallpapers)
MAX_W, MAX_H = 1536, 1024       # mesma densidade dos murais da T-232/T-266 (512 px de altura na faixa 3:1)
JPG_QUALITY = 92               # cor da textura (o jogo comprime para ETC2/S3TC; JPG so deixa o Git leve)
EMIT_SCALE = 4                  # emissao em 1/4 (a luz e suave; o APK agradece)
DIM = 0.2                       # a arte inteira a noite (luzinhas do bau), como T-232/T-258/T-266
PRICE = {"mural": (30000, 22), "rear": (14000, 12), "roof": (12000, 10)}     # PROPOSTA (faixa da T-266)
# variantes por tipo: (proporcao da arte como aparece, keep)
VARIANTS = {"mural": [(3.0, 0.45), (20.0, 0.6)], "rear": [(1.17, None), (2.2, None), (5.0, 0.7)], "roof": [(3.0, 0.45)]}
UPRIGHT_ROOF = [(1.0 / 3.0, 0.45)]    # T-337: teto de imagem ja em pe (sem giro)

YEL = (1.0, 0.82, 0.25)         # olhos amarelos
WARM = (1.0, 0.62, 0.18)        # lanternas
MOON = (0.86, 0.9, 1.0)         # lua branca-azulada
GOLD_MOON = (1.0, 0.88, 0.55)
RED = (1.0, 0.16, 0.12)
CYAN = (0.35, 0.95, 1.0)
BLUE_EYE = (0.45, 0.9, 1.0)
PINK = (1.0, 0.32, 0.72)
MAGENTA = (0.92, 0.38, 0.95)
GOLD = (0.92, 0.68, 0.28)
CREAM = (0.92, 0.86, 0.74)
WHITE = (0.95, 0.94, 0.9)

SOURCES = {
    # ---------------------------------------------------------------- Animal
    "pantera_lua": {"src": "Pinturas/Animal/Pantera Lunar no Bosque de Bambu.png", "group": "Animal", "text": True,
                    "focus": (0.615, 0.45), "mural_fy": 0.48,
                    "glow": [(0.565, 0.412, 0.05, 0.04, YEL, 0.38, 1.3), (0.664, 0.425, 0.05, 0.04, YEL, 0.38, 1.3),
                             (0.806, 0.143, 0.15, 0.15, None, None, 0.75), (0.06, 0.51, 0.07, 0.1, WARM, 0.34, 1.1),
                             (0.977, 0.553, 0.04, 0.06, WARM, 0.34, 1.1), (0.939, 0.77, 0.04, 0.05, WARM, 0.34, 1.1)]},
    "pantera_negra": {"src": "Pinturas/Animal/Pantera Negra sob a Lua na Floresta.png", "group": "Animal", "text": False,
                      "focus": (0.62, 0.40), "mural_fy": 0.45,
                      "glow": [(0.571, 0.34, 0.05, 0.04, YEL, 0.38, 1.3), (0.669, 0.343, 0.05, 0.04, YEL, 0.38, 1.3),
                               (0.748, 0.143, 0.14, 0.14, None, None, 0.75), (0.051, 0.34, 0.02, 0.02, WARM, 0.4, 1.2),
                               (0.882, 0.409, 0.02, 0.02, WARM, 0.4, 1.2), (0.944, 0.829, 0.02, 0.02, WARM, 0.4, 1.2)]},
    "tigre_branco": {"src": "Pinturas/Animal/Tigre Branco Sob a Lua Mística.png", "group": "Animal", "text": False,
                     "focus": (0.61, 0.42), "mural_fy": 0.45,
                     "glow": [(0.565, 0.379, 0.04, 0.035, BLUE_EYE, 0.36, 1.4), (0.658, 0.379, 0.04, 0.035, BLUE_EYE, 0.36, 1.4),
                              (0.807, 0.146, 0.19, 0.19, None, None, 0.7), (0.964, 0.527, 0.04, 0.05, WARM, 0.34, 1.1),
                              (0.911, 0.674, 0.04, 0.05, WARM, 0.34, 1.1), (0.45, 0.5, 0.7, 0.5, CYAN, 0.32, 0.45)]},
    # ---------------------------------------------------------------- Demon (todas com kanji 鬼: nunca espelhar)
    "oni_lua_cheia": {"src": "Pinturas/Demon/Oni Samurai sob a Lua Cheia.png", "group": "Demon", "text": True,
                      "focus": (0.48, 0.30), "mural_fy": 0.45, "rear_focus": (0.36, 0.5),
                      "glow": [(0.475, 0.26, 0.03, 0.03, (1.0, 0.95, 0.75), 0.4, 1.3),
                               (0.505, 0.268, 0.03, 0.03, (1.0, 0.95, 0.75), 0.4, 1.3), (0.748, 0.202, 0.2, 0.2, None, None, 0.7),
                               (0.04, 0.66, 0.06, 0.09, WARM, 0.34, 1.1), (0.79, 0.625, 0.04, 0.05, WARM, 0.34, 1.1),
                               (0.866, 0.73, 0.04, 0.06, WARM, 0.34, 1.1), (0.97, 0.88, 0.04, 0.06, WARM, 0.34, 1.1)]},
    "oni_sakura": {"src": "Pinturas/Demon/Oni Samurai sob a Lua de Sakura.png", "group": "Demon", "text": True,
                   "focus": (0.52, 0.33), "mural_fy": 0.40, "rear_focus": (0.61, 0.5),
                   "glow": [(0.485, 0.322, 0.04, 0.03, YEL, 0.4, 1.3), (0.563, 0.337, 0.04, 0.03, YEL, 0.4, 1.3),
                            (0.221, 0.137, 0.19, 0.19, None, None, 0.7), (0.2, 0.39, 0.1, 0.06, WARM, 0.34, 0.9),
                            (0.5, 0.55, 0.7, 0.5, CYAN, 0.3, 0.45)]},
    "oni_templo": {"src": "Pinturas/Demon/Oni Sob a Lua no Templo Japonês.png", "group": "Demon", "text": True,
                   "focus": (0.58, 0.28), "mural_fy": 0.40, "rear_focus": (0.39, 0.5),
                   "glow": [(0.553, 0.264, 0.04, 0.03, YEL, 0.4, 1.3), (0.625, 0.273, 0.04, 0.03, YEL, 0.4, 1.3),
                            (0.768, 0.122, 0.17, 0.17, None, None, 0.7), (0.03, 0.547, 0.05, 0.06, WARM, 0.34, 1.1),
                            (0.964, 0.508, 0.05, 0.06, WARM, 0.34, 1.1), (0.111, 0.25, 0.13, 0.25, CREAM, 0.2, 0.6)]},
    "oni_lua_vermelha": {"src": "Pinturas/Demon/Oni sob a Lua Vermelha.png", "group": "Demon", "text": True,
                         "focus": (0.64, 0.35), "mural_fy": 0.45, "rear_focus": (0.58, 0.5),
                         "glow": [(0.622, 0.318, 0.03, 0.03, YEL, 0.4, 1.3), (0.664, 0.341, 0.03, 0.03, YEL, 0.4, 1.3),
                                  (0.339, 0.174, 0.25, 0.25, None, None, 0.35),
                                  (0.046, 0.8, 0.05, 0.08, WARM, 0.34, 1.1), (0.957, 0.654, 0.05, 0.08, WARM, 0.34, 1.1)]},
    # ---------------------------------------------------------------- Dragon (sem texto)
    "dragao_montanhas": {"src": "Pinturas/Dragon/Dragão Celestial Entre Montanhas e Nuvens.png", "group": "Dragon",
                         "text": False, "focus": (0.66, 0.43), "mural_fy": 0.45,
                         "glow": [(0.657, 0.368, 0.04, 0.04, CYAN, 0.38, 1.4), (0.713, 0.247, 0.3, 0.3, None, None, 0.45),
                                  (0.4, 0.5, 0.9, 0.5, CYAN, 0.28, 0.4)]},
    "dragao_templos": {"src": "Pinturas/Dragon/Dragão Celestial entre Templos e Nuvens.png", "group": "Dragon",
                       "text": False, "focus": (0.75, 0.37), "mural_fy": 0.42,
                       "glow": [(0.736, 0.287, 0.035, 0.035, (1.0, 0.45, 0.2), 0.36, 1.4),
                                (0.902, 0.192, 0.2, 0.2, None, None, 0.55), (0.4, 0.55, 0.9, 0.5, (1.0, 0.85, 0.3), 0.22, 0.4)]},
    "dragao_lua_dourada": {"src": "Pinturas/Dragon/Dragão Oriental Sob a Lua Dourada.png", "group": "Dragon",
                           "text": False, "focus": (0.63, 0.42), "mural_fy": 0.5,
                           "glow": [(0.612, 0.311, 0.035, 0.04, RED, 0.36, 1.4), (0.76, 0.283, 0.23, 0.23, None, None, 0.65),
                                    (0.87, 0.456, 0.05, 0.12, RED, 0.3, 0.8)]},
    "dragao_sol_vermelho": {"src": "Pinturas/Dragon/Dragão oriental diante do sol vermelho.png", "group": "Dragon",
                            "text": False, "focus": (0.30, 0.37), "mural_fy": 0.42,
                            "glow": [(0.355, 0.327, 0.03, 0.03, RED, 0.36, 1.4), (0.195, 0.322, 0.29, 0.29, (0.92, 0.1, 0.1), 0.3, 0.5)]},
    # ---------------------------------------------------------------- Mascara (mascaras simetricas, sem texto)
    "mascara_fumaca": {"src": "Pinturas/Mascara/Máscara Oni entre Sakura e Fumaça.png", "group": "Mascara", "text": False,
                       "focus": (0.5, 0.5), "mural_fy": 0.5,
                       "glow": [(0.437, 0.477, 0.05, 0.05, RED, 0.38, 1.3), (0.559, 0.49, 0.05, 0.05, RED, 0.38, 1.3),
                                (0.318, 0.477, 0.06, 0.08, GOLD, 0.3, 0.7), (0.679, 0.477, 0.06, 0.08, GOLD, 0.3, 0.7),
                                (0.5, 0.25, 0.05, 0.05, RED, 0.38, 0.9)]},
    "mascara_nevoa": {"src": "Pinturas/Mascara/Máscara Oni entre Sakura e Névoa.png", "group": "Mascara", "text": False,
                      "focus": (0.5, 0.48), "mural_fy": 0.5,
                      "glow": [(0.433, 0.407, 0.05, 0.05, PINK, 0.38, 1.3), (0.562, 0.414, 0.05, 0.05, PINK, 0.38, 1.3),
                               (0.866, 0.33, 0.06, 0.12, RED, 0.3, 0.9), (0.5, 0.235, 0.05, 0.05, PINK, 0.35, 0.9)]},
    "mascara_neon": {"src": "Pinturas/Mascara/Máscara Oni Neon com Flores de Cerejeira.png", "group": "Mascara",
                     "text": False, "focus": (0.5, 0.48), "mural_fy": 0.5,
                     "glow": [(0.437, 0.394, 0.05, 0.05, MAGENTA, 0.38, 1.3), (0.564, 0.394, 0.05, 0.05, MAGENTA, 0.38, 1.3),
                              (0.499, 0.117, 0.05, 0.06, MAGENTA, 0.38, 1.1), (0.5, 0.5, 0.35, 0.5, CYAN, 0.3, 0.5)]},
    "mascara_sol": {"src": "Pinturas/Mascara/Máscara Oni sob o Sol Vermelho.png", "group": "Mascara", "text": False,
                    "focus": (0.505, 0.5), "mural_fy": 0.5,
                    "glow": [(0.505, 0.45, 0.3, 0.42, WHITE, 0.16, 0.45), (0.5, 0.45, 0.5, 0.5, RED, 0.25, 0.4)]},
    "mascara_ondas": {"src": "Pinturas/Mascara/Oni Samurái Entre Ondas Tempestuosas.png", "group": "Mascara",
                      "text": False, "focus": (0.5, 0.52), "mural_fy": 0.5,
                      "glow": [(0.428, 0.497, 0.05, 0.05, BLUE_EYE, 0.36, 1.4), (0.566, 0.497, 0.05, 0.05, BLUE_EYE, 0.36, 1.4)]},
    # Galeria (6 paineis 3 x 2, ~2:1 cada): REARRUMADA em 2 colunas x 3 linhas (proporcao 1,34:1, quase a das portas;
    # a fresta das portas cai na separacao das colunas). `layout` = ordem dos paineis (indice 0..5 lido da esquerda para a
    # direita, de cima para baixo na original): linha 1 = oni vermelho e oni negro (simbolo dourado no meio da testa),
    # linha 2 = kitsune e hannya, linha 3 = oni neon e oni azul das ondas. O simbolo dourado parece um kanji: sem espelho.
    # `focus`/`glow` da galeria sao da imagem REARRUMADA; os paineis sozinhos usam `cells`.
    "mascara_galeria": {"src": "Pinturas/Mascara/Galeria de Máscaras Oni e Kitsune.png", "group": "Mascara", "text": True,
                        "layout": [[2, 5], [3, 1], [0, 4]], "gutter": 8, "focus": (0.5, 0.5),
                        # paineis que so existem na galeria (os outros 3 sao as imagens sozinhas, com mais resolucao)
                        "cells": {"oni_ouro": (0, 0), "oni_negro": (0, 1), "kitsune": (1, 0)},
                        "glow_panels": {  # (x, y) do painel (0..1), mesmas regras dos outros
                            0: [(0.41, 0.48, 0.08, 0.08, MAGENTA, 0.38, 1.2), (0.61, 0.48, 0.08, 0.08, MAGENTA, 0.38, 1.2),
                                (0.5, 0.13, 0.07, 0.08, MAGENTA, 0.38, 1.1)],
                            2: [(0.43, 0.5, 0.07, 0.06, YEL, 0.4, 1.3), (0.58, 0.5, 0.07, 0.06, YEL, 0.4, 1.3),
                                (0.5, 0.24, 0.06, 0.1, GOLD, 0.3, 0.9)],
                            3: [(0.5, 0.5, 0.6, 0.5, (0.85, 0.1, 0.1), 0.3, 0.4)],
                            4: [(0.42, 0.5, 0.07, 0.06, BLUE_EYE, 0.36, 1.4), (0.58, 0.5, 0.07, 0.06, BLUE_EYE, 0.36, 1.4)],
                            5: [(0.42, 0.49, 0.07, 0.06, YEL, 0.4, 1.3), (0.57, 0.49, 0.07, 0.06, YEL, 0.4, 1.3),
                                (0.5, 0.28, 0.06, 0.1, GOLD, 0.3, 0.9)],
                        }},
}

# Imagens de docs/Murais que NAO sao desta tarefa (a ferramenta so relata): ja tratadas ou esperando o Marco.
OTHER = {
    "Paria/": "T-266 (tema Praia, no jogo: grupo Wallpapers)",
    "wallpaper/": "T-258 (pasta dos wallpapers do Marco; build_t258_wallpapers.py)",
}

# Pecas. Mural: "R"/"L" = (fonte, espelhar?). Traseira/teto: "src" (+ "cell" = painel da galeria).
PIECES = [
    # murais (um desenho por lado)
    {"id": "mural_pantera_lua", "kind": "mural", "name": "Panteras negras sob a lua",
     "R": ("pantera_lua", False), "L": ("pantera_negra", True)},
    {"id": "mural_tigre_branco", "kind": "mural", "name": "Tigre branco sob a lua mística",
     "R": ("tigre_branco", False), "L": ("tigre_branco", True)},
    {"id": "mural_oni_lua", "kind": "mural", "name": "Oni sob a lua (cheia e vermelha)",
     "R": ("oni_lua_vermelha", False), "L": ("oni_lua_cheia", False)},
    {"id": "mural_oni_templo", "kind": "mural", "name": "Oni do templo e da sakura",
     "R": ("oni_templo", False), "L": ("oni_sakura", False)},
    {"id": "mural_dragao_lua", "kind": "mural", "name": "Dragão da lua dourada e do sol vermelho",
     "R": ("dragao_lua_dourada", False), "L": ("dragao_sol_vermelho", False)},
    {"id": "mural_dragao_celeste", "kind": "mural", "name": "Dragões celestiais (verde e vermelho)",
     "R": ("dragao_montanhas", False), "L": ("dragao_templos", True)},
    {"id": "mural_mascara_sakura", "kind": "mural", "name": "Máscaras oni de sakura",
     "R": ("mascara_fumaca", False), "L": ("mascara_nevoa", False)},
    {"id": "mural_mascara_azul", "kind": "mural", "name": "Máscaras oni: ondas e neon",
     "R": ("mascara_ondas", False), "L": ("mascara_neon", False)},
    {"id": "mural_mascara_hannya", "kind": "mural", "name": "Hannya sob o sol vermelho",
     "R": ("mascara_sol", False), "L": ("mascara_sol", False)},
    # traseiras (uma por imagem; a galeria inteira e os 3 paineis que so existem nela)
    {"id": "rearpaint_pantera_lua", "kind": "rear", "name": "Traseira: pantera da lua e do torii", "src": "pantera_lua"},
    {"id": "rearpaint_pantera_negra", "kind": "rear", "name": "Traseira: pantera negra na floresta", "src": "pantera_negra"},
    {"id": "rearpaint_tigre_branco", "kind": "rear", "name": "Traseira: tigre branco", "src": "tigre_branco"},
    {"id": "rearpaint_oni_lua_cheia", "kind": "rear", "name": "Traseira: oni da lua cheia 鬼", "src": "oni_lua_cheia"},
    {"id": "rearpaint_oni_sakura", "kind": "rear", "name": "Traseira: oni azul da sakura 鬼", "src": "oni_sakura"},
    {"id": "rearpaint_oni_templo", "kind": "rear", "name": "Traseira: oni do templo 鬼神", "src": "oni_templo"},
    {"id": "rearpaint_oni_lua_vermelha", "kind": "rear", "name": "Traseira: oni da lua vermelha 鬼", "src": "oni_lua_vermelha"},
    {"id": "rearpaint_dragao_montanhas", "kind": "rear", "name": "Traseira: dragão verde das montanhas", "src": "dragao_montanhas"},
    {"id": "rearpaint_dragao_templos", "kind": "rear", "name": "Traseira: dragão vermelho dos templos", "src": "dragao_templos"},
    {"id": "rearpaint_dragao_lua_dourada", "kind": "rear", "name": "Traseira: dragão da lua dourada", "src": "dragao_lua_dourada"},
    {"id": "rearpaint_dragao_sol_vermelho", "kind": "rear", "name": "Traseira: dragão do sol vermelho", "src": "dragao_sol_vermelho"},
    {"id": "rearpaint_mascara_fumaca", "kind": "rear", "name": "Traseira: máscara oni entre sakura e fumaça", "src": "mascara_fumaca"},
    {"id": "rearpaint_mascara_nevoa", "kind": "rear", "name": "Traseira: máscara oni entre sakura e névoa", "src": "mascara_nevoa"},
    {"id": "rearpaint_mascara_neon", "kind": "rear", "name": "Traseira: máscara oni neon", "src": "mascara_neon"},
    {"id": "rearpaint_mascara_sol", "kind": "rear", "name": "Traseira: hannya sob o sol vermelho", "src": "mascara_sol"},
    {"id": "rearpaint_mascara_ondas", "kind": "rear", "name": "Traseira: oni samurai das ondas", "src": "mascara_ondas"},
    {"id": "rearpaint_mascara_galeria", "kind": "rear", "name": "Traseira: galeria de máscaras (6)", "src": "mascara_galeria"},
    {"id": "rearpaint_mascara_oni_ouro", "kind": "rear", "name": "Traseira: máscara oni vermelha e dourada",
     "src": "mascara_galeria", "cell": "oni_ouro"},
    {"id": "rearpaint_mascara_oni_negro", "kind": "rear", "name": "Traseira: máscara oni negra e dourada",
     "src": "mascara_galeria", "cell": "oni_negro"},
    {"id": "rearpaint_mascara_kitsune", "kind": "rear", "name": "Traseira: máscara kitsune", "src": "mascara_galeria",
     "cell": "kitsune"},
    # tetos (o corpo comprido do dragao serve de cima; o alto da imagem fica no lado esquerdo, a cabeca na frente)
    {"id": "roofpaint_dragao_lua_dourada", "kind": "roof", "name": "Teto: dragão da lua dourada", "src": "dragao_lua_dourada"},
    {"id": "roofpaint_dragao_montanhas", "kind": "roof", "name": "Teto: dragão verde das montanhas", "src": "dragao_montanhas"},
]


# ------------------------------------------------------------------------------------------------ T-303
# Murais anime soltos de docs/Murais (T-242, gerados pelo Marco no Gemini; aprovados por ele em 2026-11-05) no grupo
# Wallpapers. Mesmos pares da proposta (docs/capturas_t242/anime_proposta.png); o lado de cada imagem segue o rosto
# (espelho so sem texto: a imagem com o carro tem placa). Coordenadas em fracoes da imagem ORIGINAL inteira; `box` = so
# esse pedaco vai para a textura (tarja preta fora); `regions` = faixas dentro da imagem (lateral 3 tem 4), cada uma com o
# seu rosto (`focus`, fracoes da imagem) e a proporcao do mural (`mural_aspect`). `rear: False` = sem traseira (baixa demais).
ORIGIN_T303 = ("arte do Marco (imagem gerada por IA por ele no Gemini, docs/Murais), uso por decisão dele "
               "(grupo Wallpapers, T-303; ver docs/CREDITOS_MURAIS.md)")
OUT_T303 = "game/assets/vehicles/dekotora/paint_t303"
NEON_C = (0.25, 0.95, 0.95)
NEON_P = (1.0, 0.35, 0.85)
LANT = (1.0, 0.62, 0.22)
_A = {"group": "Anime", "task": "T-303", "out": OUT_T303, "origin": ORIGIN_T303}
SOURCES.update({
    "anime_neon_a": dict(_A, src="laterado D.jpeg", text=False, focus=(0.594, 0.235), mural_fy=0.5, mural_aspect=4.0,
                         glow=[(0.33, 0.35, 0.95, 0.42, NEON_C, 0.36, 0.9), (0.33, 0.35, 0.95, 0.42, NEON_P, 0.36, 0.9),
                               (0.09, 0.42, 0.12, 0.12, LANT, 0.32, 0.8)]),
    "anime_neon_b": dict(_A, src="lateral esquerdo.jpeg", text=False, focus=(0.574, 0.215), mural_fy=0.5, mural_aspect=4.0,
                         glow=[(0.38, 0.4, 0.8, 0.4, NEON_C, 0.36, 0.9), (0.38, 0.4, 0.8, 0.4, NEON_P, 0.36, 0.9),
                               (0.09, 0.45, 0.12, 0.12, LANT, 0.32, 0.8)]),
    "anime_quimono_a": dict(_A, src="lateral 4.jpeg", text=False, focus=(0.42, 0.225), mural_fy=0.5, mural_aspect=4.0,
                            glow=[(0.25, 0.4, 0.7, 0.4, NEON_C, 0.36, 0.9), (0.25, 0.4, 0.7, 0.4, NEON_P, 0.36, 0.9)]),
    "anime_quimono_b": dict(_A, src="lateral esquerdo 2.jpeg", text=False, focus=(0.327, 0.185), mural_fy=0.5,
                            mural_aspect=4.0,
                            glow=[(0.16, 0.35, 0.35, 0.35, NEON_C, 0.36, 0.9), (0.16, 0.35, 0.35, 0.35, NEON_P, 0.36, 0.9),
                                  (0.6, 0.3, 0.12, 0.25, NEON_P, 0.36, 0.8)]),
    "anime_lua": dict(_A, src="lateral.png", text=False, box=(0.0, 0.16, 1.0, 0.84), focus=(0.348, 0.31), mural_fy=0.42,
                      glow=[(0.796, 0.21, 0.075, 0.075, None, None, 0.8), (0.8, 0.4, 0.3, 0.1, (1.0, 0.25, 0.2), 0.3, 0.8),
                            (0.98, 0.37, 0.05, 0.06, LANT, 0.32, 0.9)]),
    # placa do carro (letras): nunca espelhar
    "anime_cyber": dict(_A, src="lateral 2.png", text=True, box=(0.0, 0.15, 1.0, 0.845), focus=(0.355, 0.293),
                        mural_fy=0.42,
                        glow=[(0.661, 0.186, 0.05, 0.05, None, None, 0.8), (0.928, 0.488, 0.04, 0.03, (1.0, 0.2, 0.3), 0.35, 1.2),
                              (0.68, 0.4, 0.25, 0.16, (0.85, 0.35, 1.0), 0.32, 0.9), (0.8, 0.25, 0.3, 0.12, NEON_P, 0.34, 0.8),
                              (0.8, 0.25, 0.3, 0.12, NEON_C, 0.34, 0.8)]),
    # 4 faixas de ~6:1 (1536 x ~250 cada): so murais (baixas demais para a porta de tras)
    "anime_faixas": dict(_A, src="lateral 3.png", text=False, focus=(0.5, 0.5), rear=False, regions={
        "kitsune_raposa": {"box": (0.0, 0.0, 1.0, 0.244), "focus": (0.24, 0.12), "mural_aspect": 5.8},
        "cyber_glicinias": {"box": (0.0, 0.25, 1.0, 0.248), "focus": (0.293, 0.322), "mural_aspect": 5.8},
        "lua_vermelha": {"box": (0.0, 0.504, 1.0, 0.246), "focus": (0.273, 0.576), "mural_aspect": 5.8},
        "kitsune_borboleta": {"box": (0.0, 0.756, 1.0, 0.244), "focus": (0.075, 0.84), "mural_aspect": 5.8}},
        glow=[(0.148, 0.145, 0.025, 0.02, (1.0, 0.15, 0.15), 0.4, 1.4), (0.21, 0.125, 0.025, 0.02, (1.0, 0.15, 0.15), 0.4, 1.4),
              (0.77, 0.02, 0.04, 0.04, None, None, 0.7), (0.6, 0.12, 0.25, 0.1, (1.0, 0.2, 0.2), 0.3, 0.7),
              (0.736, 0.293, 0.02, 0.02, None, None, 0.8), (0.45, 0.36, 0.05, 0.06, LANT, 0.32, 1.0),
              (0.84, 0.39, 0.3, 0.06, LANT, 0.32, 0.9), (0.658, 0.542, 0.045, 0.045, None, None, 0.6),
              (0.081, 0.82, 0.03, 0.03, (0.3, 0.6, 1.0), 0.36, 1.4), (0.45, 0.81, 0.04, 0.06, LANT, 0.32, 1.0),
              (0.62, 0.81, 0.04, 0.06, LANT, 0.32, 1.0), (0.97, 0.86, 0.04, 0.07, LANT, 0.32, 1.0),
              (0.856, 0.796, 0.045, 0.045, None, None, 0.7)]),
})
_W = {"group": "wallpapers", "task": "T-303"}
PIECES += [
    dict(_W, id="wall_anime_neon", kind="mural", name="Wallpaper: Dama do quimono na cidade neon",
         R=("anime_neon_a", False), L=("anime_neon_b", True)),
    dict(_W, id="wall_anime_quimono", kind="mural", name="Wallpaper: Dama do quimono vermelho e ondas",
         R=("anime_quimono_a", True), L=("anime_quimono_b", False)),
    dict(_W, id="wall_anime_lua", kind="mural", name="Wallpaper: Damas da lua",
         R=("anime_lua", True), L=("anime_faixas", False, "lua_vermelha")),
    dict(_W, id="wall_anime_cyber", kind="mural", name="Wallpaper: Dama cyber e glicínias",
         R=("anime_faixas", True, "cyber_glicinias"), L=("anime_cyber", False)),
    dict(_W, id="wall_anime_kitsune", kind="mural", name="Wallpaper: Dama da raposa e borboleta azul",
         R=("anime_faixas", True, "kitsune_raposa"), L=("anime_faixas", False, "kitsune_borboleta")),
    dict(_W, id="wallrear_anime_neon_a", kind="rear", name="Traseira (wallpaper): Dama do quimono na cidade neon (1)",
         src="anime_neon_a"),
    dict(_W, id="wallrear_anime_neon_b", kind="rear", name="Traseira (wallpaper): Dama do quimono na cidade neon (2)",
         src="anime_neon_b"),
    dict(_W, id="wallrear_anime_quimono_a", kind="rear", name="Traseira (wallpaper): Dama do quimono vermelho (1)",
         src="anime_quimono_a"),
    dict(_W, id="wallrear_anime_quimono_b", kind="rear", name="Traseira (wallpaper): Dama do quimono vermelho (2)",
         src="anime_quimono_b"),
    dict(_W, id="wallrear_anime_lua", kind="rear", name="Traseira (wallpaper): Dama da lua e do torii", src="anime_lua"),
    dict(_W, id="wallrear_anime_cyber", kind="rear", name="Traseira (wallpaper): Dama cyber e o dekotora", src="anime_cyber"),
    dict(_W, id="wallroof_anime_neon", kind="roof", name="Teto (wallpaper): Cidade neon e a dama do quimono",
         src="anime_neon_a"),
]


# ------------------------------------------------------------------------------------------------ T-337
# Pinturas EXCLUSIVAS do Chefe 1 (Daigo Tanaka, boss_kanto_02): as 4 imagens que o Marco fez para o caminhao dele
# (docs/Referencias/chefe_01/Chefe1 - Imagens do Caminhão). Premio da 1a vitoria contra o chefe (`reward_of`), como as
# da T-313. As laterais sao 3:2 e o bau e 3,5-4:1: um recorte simples cortaria o kanji ao meio. Por isso as duas
# laterais sao COMPOSTAS (`compose`, pixels em lib/t337_compose.py; geometria em COMPOSE abaixo):
#   esquerda = faixa de cima do Esquerdo.png (cabeca do dragao, lua, pagode), ESPELHADA para o dragao olhar para a
#              frente do caminhao (no lado esquerdo a frente e a esquerda da imagem), com o kanji 龍 recortado da
#              original e colado SEM espelho na ponta da frente, menor, para caber inteiro em todo bau;
#   direita  = faixa do kanji 決意 do Direito.png alargada so nas bordas (arvore e torii esticam, o kanji quase nao).
# `focus`/`glow` das compostas sao fracoes da imagem COMPOSTA (como a galeria da T-299). Traseira e teto = a imagem
# inteira (o olho do dragao serve como porta; o teto ja e 1:3 e fica EM PE: cabeca na frente, kanji 力 atras).
SRC_T337 = "docs/Referencias/chefe_01/Chefe1 - Imagens do Caminhão"
OUT_T337 = "game/assets/vehicles/dekotora/paint_t337"
ORIGIN_T337 = ("arte do Marco (imagens do caminhão do Chefe 1, docs/Referencias/chefe_01), uso por decisão dele "
               "(peças exclusivas do chefe 1, Daigo Tanaka, T-337; ver docs/CREDITOS_MURAIS.md)")
EYE_RED = (1.0, 0.25, 0.12)
LAVA = (1.0, 0.5, 0.1)
KGOLD = (0.98, 0.78, 0.3)
COMPOSE = {
    # band = (x0, y0, x1, y1) da original; erase = onde apagar o topo do kanji original que entra na faixa;
    # paste = kanji (caixa da original) colado com altura `h` (fracao da faixa), canto esquerdo em `x`, centro em `cy`
    "ryu_left": {"band": (0.0, 0.0, 1.0, 0.5), "mirror": True, "erase": (0.66, 0.42, 1.0, 0.5),
                 "paste": {"box": (0.68, 0.42, 0.995, 0.915), "h": 0.62, "x": 0.012, "cy": 0.5}},
    # widen = proporcao final; keep = trecho da original (x0, x1) que estica so `center` vezes (o resto vai para as bordas)
    "ryu_right": {"band": (0.0, 0.13, 1.0, 0.72), "widen": 3.4, "keep": (0.22, 0.82), "center": 1.12},
}
_K = {"group": "Chefe1", "task": "T-337", "out": OUT_T337, "origin": ORIGIN_T337, "base": SRC_T337}
SOURCES.update({
    "ryu_mural_l": dict(_K, src="Esquerdo.png", text=True, compose="ryu_left", focus=(0.41, 0.5), mural_fy=0.5,
                        glow=[(0.41, 0.56, 0.035, 0.03, EYE_RED, 0.38, 1.4), (0.2, 0.36, 0.46, 0.46, None, None, 0.35),
                              (0.115, 0.5, 0.14, 0.3, KGOLD, 0.34, 1.2), (0.5, 0.95, 1.6, 0.12, LAVA, 0.3, 0.6)]),
    "ryu_mural_r": dict(_K, src="Direito.png", text=True, compose="ryu_right", focus=(0.5, 0.47), mural_fy=0.5,
                        glow=[(0.5, 0.47, 0.8, 0.5, KGOLD, 0.34, 1.1), (0.5, 0.5, 1.0, 0.7, (0.75, 0.12, 0.08), 0.28, 0.45)]),
    "ryu_rear": dict(_K, src="Traseiro.png", text=False, max=(768, 640), focus=(0.575, 0.47),
                     glow=[(0.575, 0.48, 0.27, 0.29, LAVA, 0.4, 1.2), (0.575, 0.48, 0.27, 0.29, (1.0, 0.85, 0.35), 0.3, 1.0),
                           (0.6, 0.95, 0.9, 0.1, LAVA, 0.3, 0.6)]),
    "ryu_roof": dict(_K, src="CIma.png", text=True, max=(320, 960), roof_upright=True, focus=(0.55, 0.55),
                     glow=[(0.72, 0.215, 0.012, 0.01, EYE_RED, 0.38, 1.4), (0.6, 0.11, 0.1, 0.1, None, None, 0.35),
                           (0.5, 0.82, 0.16, 0.11, KGOLD, 0.34, 1.2)]),
})
# reward_of/price/fame/rarity/fame_min: PROPOSTA (docs/BALANCEAMENTO.md, T-337), no padrao das pecas do chefe da T-313
_R = {"group": "pinturas", "task": "T-337", "reward_of": "boss_kanto_02", "rarity": "lendaria", "fame_min": 60}
PIECES += [
    dict(_R, id="mural_ryu_t337", kind="mural", name="Mural: Dragão de Daigo e Determinação (exclusivo)",
         R=("ryu_mural_r", False), L=("ryu_mural_l", False), price=90000, fame=52),
    dict(_R, id="rearpaint_ryu_t337", kind="rear", name="Traseira: Olho do Dragão de Daigo (exclusiva)", src="ryu_rear",
         price=45000, fame=30),
    dict(_R, id="roofpaint_ryu_t337", kind="roof", name="Teto: Dragão de Daigo e a Força (exclusivo)", src="ryu_roof",
         price=36000, fame=24),
]   # nomes em ingles: game/data/i18n/en.json (a ferramenta so confere o pt-BR)


# ------------------------------------------------------------------------------------------------ T-397
# Pinturas que o Marco fez para o caminhao de uma PERSONAGEM (pasta docs/Personagens/<nome>/Pintura do caminhão), para
# ele montar o caminhao dela depois (garagem e editor de rivais). As imagens ja vem no tamanho das texturas do jogo
# (mural 1536x512 = 3:1, traseira 768x640, teto 320x960): a textura e a imagem inteira, SEM espelho e SEM recorte nosso
# (o 3:1 do mural e o 1:3 do teto pegam a imagem toda; o resto e o encaixe de sempre por caminhao: PaintFit estica ate
# 25% e corta so a sobra das bordas em bau mais comprido, e a faixa 20:1 das tampas da graneleira).
# Lado esquerdo = a imagem "left", lado direito = a "right" (como o Marco deu; nao seguimos a regra do rosto para a frente).
# Grupo Wallpapers; nome comeca com o nome da personagem. Regra do Marco (T-397): pintura de CHEFE e lendaria e so sai
# depois de vencer o chefe pela 2a vez (`reward_of` = id do chefe; GameState/BossRewards da de graca na vitoria da revanche,
# RivalDef.reward_wins). Bots e rivais aleatorios NAO usam (listas fixas em TruckConfig).
PERSON_DIR = "docs/Personagens"          # a ferramenta varre <PERSON_DIR>/*/Pintura do caminhão
PERSON_PAINT = "Pintura do caminhão"
SRC_T397 = PERSON_DIR + "/Reika Nakamura - Gotica/" + PERSON_PAINT
OUT_T397 = "game/assets/vehicles/dekotora/paint_t397"
ORIGIN_T397 = ("arte do Marco (pintura do caminhão da Reika Nakamura, docs/Personagens/Reika Nakamura - Gotica), uso por "
               "decisão dele (grupo Wallpapers, T-397; ver docs/CREDITOS_MURAIS.md)")
GOTH_PINK = (1.0, 0.45, 0.8)            # janelas do pagode
GOTH_RED = (0.92, 0.12, 0.14)           # coracao costurado, olho do ursinho
LANT_RED = (1.0, 0.32, 0.22)            # lanternas 夢 do torii
_G = {"group": "Nakamura", "task": "T-397", "out": OUT_T397, "origin": ORIGIN_T397, "base": SRC_T397}
SOURCES.update({
    # gato de pelucia preto sentado: olho amarelo, X no outro olho, coleira, coracao costurado; lua, pagode, torii, correntes
    "reika_gato_l": dict(_G, src="gothic_cat_left_1536x512.png", text=False, max=(1536, 512), focus=(0.55, 0.32),
                         mural_fy=0.5,
                         glow=[(0.483, 0.23, 0.12, 0.13, YEL, 0.38, 1.3), (0.27, 0.07, 0.3, 0.3, None, None, 0.45),
                               (0.19, 0.4, 0.1, 0.12, GOTH_PINK, 0.38, 1.0), (0.609, 0.73, 0.12, 0.13, GOTH_RED, 0.34, 1.0)]),
    # gato de pelucia preto deitado: rosto a esquerda (olho amarelo), leque com sakura, coracao, medalha da patinha
    "reika_gato_r": dict(_G, src="gothic_cat_right_1536x512.png", text=False, max=(1536, 512), focus=(0.36, 0.6),
                         mural_fy=0.5,
                         glow=[(0.306, 0.766, 0.13, 0.14, YEL, 0.38, 1.3), (0.713, 0.84, 0.13, 0.14, GOTH_RED, 0.34, 1.0),
                               (0.068, 0.1, 0.11, 0.11, GOLD, 0.34, 0.9)]),
    # ursinho de pelucia preto com cachecol vermelho, katana, torii com 2 lanternas 夢 (kanji: nunca espelhar), lua, rosas
    "reika_urso_rear": dict(_G, src="gothic_bear_rear_768x640.png", text=True, max=(768, 640), focus=(0.47, 0.45),
                            glow=[(0.436, 0.39, 0.035, 0.035, GOTH_RED, 0.36, 1.4), (0.508, 0.2, 0.24, 0.24, None, None, 0.45),
                                  (0.71, 0.47, 0.07, 0.1, LANT_RED, 0.38, 1.2), (0.927, 0.42, 0.07, 0.1, LANT_RED, 0.38, 1.2),
                                  (0.09, 0.43, 0.09, 0.1, LANT_RED, 0.38, 0.9)]),
    # ursinho com cachecol xadrez sentado numa caveira; lua, pagode, sakura, rosas (ja em pe, 1:3: lua na frente)
    "reika_urso_top": dict(_G, src="gothic_bear_top_320x960.png", text=False, max=(320, 960), roof_upright=True,
                           focus=(0.5, 0.5),
                           glow=[(0.297, 0.47, 0.03, 0.03, YEL, 0.38, 1.3), (0.5, 0.156, 0.115, 0.115, None, None, 0.45),
                                 (0.73, 0.28, 0.06, 0.08, LANT_RED, 0.38, 0.9)]),
})
# price/fame = PROPOSTA (lendaria, a mesma faixa das pinturas do chefe 1 da T-337): o Marco pode mudar. A peca vem de
# graca; o preco so vale para vender/valor e o Destaque conta no caminhao.
_Wr = {"group": "wallpapers", "task": "T-397", "reward_of": "boss_punk", "rarity": "lendaria", "fame_min": 60}
PIECES += [
    dict(_Wr, id="wall_reika_gatos", kind="mural", name="Nakamura · Gatos de pelúcia (laterais)",
         name_en="Nakamura · Plush cats (sides)", R=("reika_gato_r", False), L=("reika_gato_l", False), price=90000, fame=52),
    dict(_Wr, id="wallrear_reika_urso", kind="rear", name="Nakamura · Ursinho do torii (traseira)",
         name_en="Nakamura · Teddy bear at the torii (rear)", src="reika_urso_rear", price=45000, fame=30),
    dict(_Wr, id="wallroof_reika_urso", kind="roof", name="Nakamura · Ursinho da caveira (teto)",
         name_en="Nakamura · Teddy bear on the skull (roof)", src="reika_urso_top", price=36000, fame=24),
]


# ------------------------------------------------------------------------------------------------ T-398
# Pinturas que o Marco fez para o caminhao do Takeshi Mori (chefe boss_veteran, f03 e revanche f07), pasta
# docs/Personagens/Takeshi Mori - Gordinho/Pintura Caminhão (sem o "do": a ferramenta aceita os dois nomes, PERSON_PAINTS).
# JPEG, tinta azul-marinho sobre papel: esquerdo = vale dos templos com o Fuji e grous (sem tigre), direito = tigre branco
# no penhasco, atras = tigre branco de frente numa moldura de sakura e seigaiha, topo = tigre branco descendo entre nuvens
# e montanhas (1:3, EM PE: o alto da imagem vai na frente do caminhao, como a T-397). Mesma regra da T-397: SEM espelho e
# SEM recorte nosso (lado esquerdo = esquerdo.jpeg, direito = direito.jpeg); lendaria, sai na 2a vitoria contra o chefe.
# Sem texto/kanji nas imagens (podia espelhar, mas a regra do Marco e nao espelhar).
PERSON_PAINTS = ("Pintura do caminhão", "Pintura Caminhão")   # nomes de pasta aceitos (comparados em NFC, sem caixa)
SRC_T398 = PERSON_DIR + "/Takeshi Mori - Gordinho/Pintura Caminhão"
OUT_T398 = "game/assets/vehicles/dekotora/paint_t398"
ORIGIN_T398 = ("arte do Marco (pintura do caminhão do Takeshi Mori, docs/Personagens/Takeshi Mori - Gordinho), uso por "
               "decisão dele (grupo Wallpapers, T-398; ver docs/CREDITOS_MURAIS.md)")
INK_EYE = (0.72, 0.84, 0.95)           # olhos claros do tigre (azul-acinzentado)
INK_SNOW = (0.93, 0.93, 0.95)          # neve do Fuji, pelo branco
_T8 = {"group": "Mori", "task": "T-398", "out": OUT_T398, "origin": ORIGIN_T398, "base": SRC_T398}
SOURCES.update({
    # vale dos templos: torii e lanternas de pedra a esquerda, ponte, pagodes, grous voando, Fuji nevado a direita
    "mori_vale_l": dict(_T8, src="esquerdo.jpeg", text=False, max=(1536, 512), focus=(0.5, 0.45), mural_fy=0.5,
                        mural_aspect=1792 / 592,       # (a propria proporcao: o mural pega a imagem inteira)
                        glow=[(0.81, 0.15, 0.13, 0.12, INK_SNOW, 0.16, 0.5), (0.36, 0.45, 0.08, 0.08, INK_SNOW, 0.16, 0.5),
                              (0.225, 0.8, 0.03, 0.05, CREAM, 0.2, 0.6), (0.11, 0.85, 0.03, 0.05, CREAM, 0.2, 0.6)]),
    # tigre branco em pe no penhasco, rosto olhando para quem ve (cabeca em x ~0,59, y ~0,25)
    "mori_tigre_r": dict(_T8, src="direito.jpeg", text=False, max=(1536, 512), focus=(0.62, 0.42), mural_fy=0.5,
                         mural_aspect=1792 / 592,
                         glow=[(0.575, 0.245, 0.02, 0.02, INK_EYE, 0.3, 1.2), (0.606, 0.245, 0.02, 0.02, INK_EYE, 0.3, 1.2),
                               (0.68, 0.45, 0.3, 0.5, INK_SNOW, 0.14, 0.45)]),
    # tigre branco de frente numa moldura prateada com sakura e seigaiha
    "mori_tigre_rear": dict(_T8, src="atras.jpeg", text=False, max=(768, 640), focus=(0.5, 0.45),
                            glow=[(0.465, 0.375, 0.02, 0.02, INK_EYE, 0.3, 1.2), (0.545, 0.375, 0.02, 0.02, INK_EYE, 0.3, 1.2),
                                  (0.5, 0.55, 0.25, 0.5, INK_SNOW, 0.14, 0.45)]),
    # tigre branco descendo entre nuvens e montanhas (1:3, em pe)
    "mori_tigre_top": dict(_T8, src="topo.jpeg", text=False, max=(320, 960), roof_upright=True, roof_own_aspect=True,
                           focus=(0.5, 0.5),
                           glow=[(0.54, 0.47, 0.02, 0.02, INK_EYE, 0.3, 1.1), (0.62, 0.47, 0.02, 0.02, INK_EYE, 0.3, 1.1),
                                 (0.55, 0.45, 0.12, 0.25, INK_SNOW, 0.14, 0.45)]),
})
# price/fame = PROPOSTA (lendaria, a mesma faixa das pinturas de chefe da T-337/T-397). Vem de graca na 2a vitoria.
_Wm = {"group": "wallpapers", "task": "T-398", "reward_of": "boss_veteran", "rarity": "lendaria", "fame_min": 60}
PIECES += [
    dict(_Wm, id="wall_mori_tigre", kind="mural", name="Mori · Tigre branco e o vale dos templos (laterais)",
         name_en="Mori · White tiger and the temple valley (sides)", R=("mori_tigre_r", False), L=("mori_vale_l", False),
         price=90000, fame=52),
    dict(_Wm, id="wallrear_mori_tigre", kind="rear", name="Mori · Tigre branco na moldura de sakura (traseira)",
         name_en="Mori · White tiger in the sakura frame (rear)", src="mori_tigre_rear", price=45000, fame=30),
    dict(_Wm, id="wallroof_mori_tigre", kind="roof", name="Mori · Tigre branco entre as nuvens (teto)",
         name_en="Mori · White tiger among the clouds (roof)", src="mori_tigre_top", price=36000, fame=24),
]
# (2026-11-15, commit c4d72b3d: as pinturas de chefe subiram para 90.000/+52, 45.000/+30, 36.000/+24 nos .tres; a tabela
# acompanha desde a T-458 para a ferramenta nao voltar os valores antigos ao regravar os .tres.)


# ------------------------------------------------------------------------------------------------ T-458
# Pinturas que o Marco fez para os caminhoes de 3 chefes (pastas "Pintura_caminhao" / "pintura_Caminhão", PNG de IA):
#   Miyuki Kanzaki (boss_geisha, f05 + revanche f10), Ren Kurogane (boss_drift, f04 + revanche f09) e
#   Renji Kuroda (boss_suit, f11, um encontro so: reward_wins = 1).
# Cada pasta tem 4 imagens que ja vem nas proporcoes do jogo: 2 de 3:1 (2172x724, os dois lados), 1 de 1,2:1 (1374x1145,
# traseira) e 1 de 1:3 (724x2172, teto EM PE: o alto da imagem vai na frente do caminhao). Nenhuma sobra.
# Mesma regra da T-397/T-398: SEM espelho e SEM recorte nosso. Os nomes dos arquivos nao dizem o lado, entao o lado segue a
# regra do mural (cabeca/rosto para a FRENTE do caminhao: no lado esquerdo a frente e a esquerda da imagem):
#   Kanzaki: "Elegancia..." (kanji 美 a esquerda, rosto virado a esquerda) = esquerdo; "Gueixa..." (kanji 雅 a direita) =
#            direito -> o kanji fica na frente nos dois lados. Kanji (美, 雅, 姫): nunca espelhar.
#   Kurogane: "...sob a Lua Cheia" (fenix voando para a esquerda) = esquerdo; "...Lua Japonesa" (para a direita) = direito.
#   Kuroda: "...Montanhas e Nuvens" (cabeca a esquerda) = esquerdo; "...Lua Tempestuosa" (cabeca a direita) = direito.
PERSON_PAINTS += ("Pintura_caminhao", "Pintura_Caminhão")   # (comparados sem caixa: "pintura_Caminhão" tambem entra)
OUT_T458 = "game/assets/vehicles/dekotora/paint_t458"
SRC_T458_MIYUKI = PERSON_DIR + "/Miyuki Kanzaki - Queixa/Pintura_caminhao"
SRC_T458_REN = PERSON_DIR + "/Ren Kurogane - Jovem/pintura_Caminhão"
SRC_T458_RENJI = PERSON_DIR + "/Renji Kuroda - Homem com terno/Pintura_caminhao"


def _origin_t458(who: str, folder: str) -> str:
    return ("arte do Marco (pintura do caminhão d%s, docs/Personagens/%s), uso por decisão dele (grupo Wallpapers, T-458; "
            "ver docs/CREDITOS_MURAIS.md)" % (who, folder))


NEON_EYE = (0.55, 0.85, 1.0)            # olho azul-ciano da fenix
NEON_CYAN = (0.3, 0.85, 1.0)
NEON_VIOLET = (0.72, 0.3, 1.0)
DRAGON_EYE = (0.3, 1.0, 0.45)           # olho verde do dragao
_KZ = {"group": "Kanzaki", "task": "T-458", "out": OUT_T458, "base": SRC_T458_MIYUKI,
       "origin": _origin_t458("a Miyuki Kanzaki", "Miyuki Kanzaki - Queixa")}
_KG = {"group": "Kurogane", "task": "T-458", "out": OUT_T458, "base": SRC_T458_REN,
       "origin": _origin_t458("o Ren Kurogane", "Ren Kurogane - Jovem")}
_KD = {"group": "Kuroda", "task": "T-458", "out": OUT_T458, "base": SRC_T458_RENJI,
       "origin": _origin_t458("o Renji Kuroda", "Renji Kuroda - Homem com terno")}
SOURCES.update({
    # ---- Miyuki Kanzaki: gueixa de quimono verde e ouro, cerejeiras, casa de cha, Fuji; kanji dourados
    # gueixa a direita com leque, kanji 美 dourado a esquerda, cascata e Fuji a esquerda, lanternas acesas na varanda
    "kanzaki_gueixa_l": dict(_KZ, src="Elegância sob as cerejeiras do Japão.png", text=True, max=(1536, 512),
                             focus=(0.59, 0.3), mural_fy=0.5,
                             glow=[(0.2, 0.47, 0.3, 0.4, KGOLD, 0.34, 0.9), (0.436, 0.56, 0.035, 0.05, WARM, 0.34, 1.1),
                                   (0.355, 0.635, 0.03, 0.04, WARM, 0.34, 1.0), (0.825, 0.58, 0.035, 0.05, WARM, 0.34, 1.1),
                                   (0.89, 0.64, 0.03, 0.05, WARM, 0.34, 1.0), (0.925, 0.8, 0.04, 0.05, WARM, 0.34, 1.0)]),
    # gueixa a esquerda com leque, kanji 雅 dourado a direita, ponte vermelha e cascata, lanternas
    "kanzaki_gueixa_r": dict(_KZ, src="Gueixa sob Cerejeiras Douradas.png", text=True, max=(1536, 512),
                             focus=(0.42, 0.3), mural_fy=0.5,
                             glow=[(0.81, 0.43, 0.36, 0.32, KGOLD, 0.34, 0.9), (0.195, 0.53, 0.035, 0.05, WARM, 0.34, 1.1),
                                   (0.636, 0.67, 0.035, 0.05, WARM, 0.34, 1.1), (0.715, 0.7, 0.035, 0.05, WARM, 0.34, 1.0),
                                   (0.79, 0.88, 0.03, 0.04, WARM, 0.34, 1.0)]),
    # retrato da princesa (rosto de frente), kanji 姫 dourado a esquerda, lanterna a direita
    "kanzaki_princesa_rear": dict(_KZ, src="Retrato da Princesa sob as Cerejeiras.png", text=True, max=(768, 640),
                                  focus=(0.56, 0.45),
                                  glow=[(0.17, 0.54, 0.18, 0.17, KGOLD, 0.34, 0.9),
                                        (0.945, 0.645, 0.05, 0.07, WARM, 0.34, 1.1)]),
    # jardim ao luar: cerejeira, Fuji com a lua, casa de cha, escada de pedra, lanternas (em pe: a cerejeira na frente)
    "kanzaki_jardim_top": dict(_KZ, src="Jardim Japonês ao Luar com Cerejeiras.png", text=False, max=(320, 960),
                               roof_upright=True, roof_own_aspect=True, focus=(0.5, 0.5),
                               glow=[(0.6, 0.464, 0.02, 0.02, None, None, 0.6), (0.22, 0.68, 0.035, 0.03, WARM, 0.34, 1.1),
                                     (0.81, 0.705, 0.015, 0.02, WARM, 0.34, 1.0), (0.66, 0.64, 0.05, 0.03, WARM, 0.34, 0.9)]),
    # ---- Ren Kurogane: fenix de neon violeta e ciano sob a lua cheia
    # fenix voando para a esquerda (olho ciano), lua cheia e pagode a esquerda
    "kurogane_fenix_l": dict(_KG, src="Fênix Neon sob a Lua Cheia.png", text=False, max=(1536, 512), focus=(0.27, 0.45),
                             mural_fy=0.5,
                             glow=[(0.271, 0.437, 0.03, 0.03, NEON_EYE, 0.36, 1.4), (0.164, 0.178, 0.2, 0.2, None, None, 0.45),
                                   (0.073, 0.52, 0.06, 0.12, PINK, 0.36, 0.8), (0.55, 0.5, 1.5, 0.6, NEON_CYAN, 0.32, 0.5),
                                   (0.55, 0.5, 1.5, 0.6, NEON_VIOLET, 0.3, 0.4)]),
    # fenix voando para a direita (olho ciano), lua cheia e pagode a direita
    "kurogane_fenix_r": dict(_KG, src="Fênix Neon Sob a Lua Japonesa.png", text=False, max=(1536, 512), focus=(0.72, 0.5),
                             mural_fy=0.5,
                             glow=[(0.721, 0.519, 0.03, 0.03, NEON_EYE, 0.36, 1.4), (0.755, 0.205, 0.2, 0.2, None, None, 0.45),
                                   (0.936, 0.63, 0.06, 0.12, PINK, 0.36, 0.8), (0.45, 0.5, 1.5, 0.6, NEON_CYAN, 0.32, 0.5),
                                   (0.45, 0.5, 1.5, 0.6, NEON_VIOLET, 0.3, 0.4)]),
    # fenix de frente, asas abertas, lua cheia atras da cabeca
    "kurogane_fenix_rear": dict(_KG, src="Fênix Elétrica Sob a Lua Cheia.png", text=False, max=(768, 640), focus=(0.5, 0.4),
                                glow=[(0.4745, 0.371, 0.02, 0.02, NEON_EYE, 0.36, 1.4),
                                      (0.527, 0.371, 0.02, 0.02, NEON_EYE, 0.36, 1.4), (0.5, 0.164, 0.22, 0.22, None, None, 0.4),
                                      (0.5, 0.5, 0.7, 0.6, NEON_CYAN, 0.32, 0.5), (0.5, 0.5, 0.7, 0.6, NEON_VIOLET, 0.3, 0.4)]),
    # fenix subindo para a lua (em pe: a cabeca e a lua na frente)
    "kurogane_fenix_top": dict(_KG, src="Fênix Neon Ascendendo sob a Lua Celestial.png", text=False, max=(320, 960),
                               roof_upright=True, roof_own_aspect=True, focus=(0.5, 0.45),
                               glow=[(0.732, 0.439, 0.012, 0.012, NEON_EYE, 0.36, 1.4),
                                     (0.615, 0.177, 0.07, 0.07, None, None, 0.4), (0.5, 0.5, 0.2, 0.55, NEON_CYAN, 0.32, 0.5),
                                     (0.5, 0.5, 0.2, 0.55, NEON_VIOLET, 0.3, 0.4)]),
    # ---- Renji Kuroda: dragao oriental preto e dourado de olhos verdes, montanhas, Fuji, pagode, tempestade
    # cabeca do dragao a esquerda (olho verde), Fuji e pagode aceso a direita
    "kuroda_dragao_l": dict(_KD, src="Dragão Oriental Entre Montanhas e Nuvens.png", text=False, max=(1536, 512),
                            focus=(0.2, 0.4), mural_fy=0.5,
                            glow=[(0.221, 0.342, 0.04, 0.04, DRAGON_EYE, 0.38, 1.5),
                                  (0.755, 0.38, 0.1, 0.2, WARM, 0.34, 1.0)]),
    # cabeca do dragao a direita (olho verde), lua, Fuji e pagode aceso a esquerda
    "kuroda_dragao_r": dict(_KD, src="Dragão Oriental sob a Lua Tempestuosa.png", text=False, max=(1536, 512),
                            focus=(0.8, 0.38), mural_fy=0.5,
                            glow=[(0.78, 0.333, 0.04, 0.04, DRAGON_EYE, 0.38, 1.5),
                                  (0.327, 0.137, 0.17, 0.17, None, None, 0.45), (0.214, 0.478, 0.08, 0.16, WARM, 0.34, 1.0)]),
    # cara do dragao de frente, olhos verdes
    "kuroda_dragao_rear": dict(_KD, src="Dragão Oriental entre Montanhas Tempestuosas.png", text=False, max=(768, 640),
                               focus=(0.5, 0.45),
                               glow=[(0.405, 0.398, 0.045, 0.035, DRAGON_EYE, 0.38, 1.5),
                                     (0.595, 0.398, 0.045, 0.035, DRAGON_EYE, 0.38, 1.5)]),
    # escamas do dragao e nuvens douradas (padrao; sem frente/tras)
    "kuroda_escamas_top": dict(_KD, src="Escamas de Dragão e Nuvens Douradas.png", text=False, max=(320, 960),
                               roof_upright=True, roof_own_aspect=True, focus=(0.5, 0.5),
                               glow=[(0.5, 0.5, 0.2, 0.55, KGOLD, 0.3, 0.45)]),
})
# price/fame: o padrao atual das pinturas de chefe (Daigo Tanaka, Reika Nakamura, Takeshi Mori). Vem de graca na vitoria que libera.
_Wk = {"group": "wallpapers", "task": "T-458", "rarity": "lendaria", "fame_min": 60}
PIECES += [
    dict(_Wk, reward_of="boss_geisha", id="wall_kanzaki_gueixa", kind="mural",
         name="Kanzaki · Gueixa dourada sob as cerejeiras (laterais)",
         name_en="Kanzaki · Golden geisha under the cherry blossoms (sides)",
         R=("kanzaki_gueixa_r", False), L=("kanzaki_gueixa_l", False), price=90000, fame=52),
    dict(_Wk, reward_of="boss_geisha", id="wallrear_kanzaki_princesa", kind="rear",
         name="Kanzaki · Princesa das cerejeiras (traseira)", name_en="Kanzaki · Cherry blossom princess (rear)",
         src="kanzaki_princesa_rear", price=45000, fame=30),
    dict(_Wk, reward_of="boss_geisha", id="wallroof_kanzaki_jardim", kind="roof",
         name="Kanzaki · Jardim ao luar (teto)", name_en="Kanzaki · Moonlit garden (roof)",
         src="kanzaki_jardim_top", price=36000, fame=24),
    dict(_Wk, reward_of="boss_drift", id="wall_kurogane_fenix", kind="mural",
         name="Kurogane · Fênix neon sob a lua (laterais)", name_en="Kurogane · Neon phoenix under the moon (sides)",
         R=("kurogane_fenix_r", False), L=("kurogane_fenix_l", False), price=90000, fame=52),
    dict(_Wk, reward_of="boss_drift", id="wallrear_kurogane_fenix", kind="rear",
         name="Kurogane · Fênix elétrica na lua cheia (traseira)",
         name_en="Kurogane · Electric phoenix at the full moon (rear)", src="kurogane_fenix_rear", price=45000, fame=30),
    dict(_Wk, reward_of="boss_drift", id="wallroof_kurogane_fenix", kind="roof",
         name="Kurogane · Fênix subindo para a lua (teto)", name_en="Kurogane · Phoenix rising to the moon (roof)",
         src="kurogane_fenix_top", price=36000, fame=24),
    dict(_Wk, reward_of="boss_suit", id="wall_kuroda_dragao", kind="mural",
         name="Kuroda · Dragão oriental entre as montanhas (laterais)",
         name_en="Kuroda · Eastern dragon among the mountains (sides)",
         R=("kuroda_dragao_r", False), L=("kuroda_dragao_l", False), price=90000, fame=52),
    dict(_Wk, reward_of="boss_suit", id="wallrear_kuroda_dragao", kind="rear",
         name="Kuroda · Olhar do dragão na tempestade (traseira)", name_en="Kuroda · Dragon's gaze in the storm (rear)",
         src="kuroda_dragao_rear", price=45000, fame=30),
    dict(_Wk, reward_of="boss_suit", id="wallroof_kuroda_escamas", kind="roof",
         name="Kuroda · Escamas de dragão e nuvens douradas (teto)",
         name_en="Kuroda · Dragon scales and golden clouds (roof)", src="kuroda_escamas_top", price=36000, fame=24),
]


# ------------------------------------------------------------------------------------------------ T-477
# Pinturas que o Marco fez para o caminhao do Daichi Shirogane (chefe boss_oyabun, f12, um encontro so: reward_wins = 1),
# pasta "docs/Personagens/Daichi Shirogane - Yakuza/Pintura Caminha" (sem o "o" final: entra em PERSON_PAINTS).
# Mesmo padrao da T-458: 2 imagens 3:1 (2172x724, os dois lados), 1 de 1,2:1 (1374x1145, traseira) e 1 de 1:3 (724x2172,
# teto EM PE: o alto da imagem vai na frente do caminhao). Nenhuma sobra. SEM espelho e SEM recorte nosso; kanji nunca
# espelhado. Lado = regra do mural (cabeca/rosto para a FRENTE; no lado esquerdo a frente e a esquerda da imagem):
#   "Samurai Oni sob a Lua Cheia" (kanji 鬼神 a esquerda, samurai e espada virados para a esquerda) = esquerdo;
#   "Samurai Oni Sob o Kanji Dourado" (kanji 修羅 a direita, samurai e espada para a direita) = direito.
#   Nos dois lados o kanji e o olhar do samurai ficam na frente do caminhao.
PERSON_PAINTS += ("Pintura Caminha",)
OUT_T477 = "game/assets/vehicles/dekotora/paint_t477"
SRC_T477 = PERSON_DIR + "/Daichi Shirogane - Yakuza/Pintura Caminha"
ONI_EYE = (1.0, 0.74, 0.22)             # olhos dourados acesos da mascara oni
_SH = {"group": "Shirogane", "task": "T-477", "out": OUT_T477, "base": SRC_T477,
       "origin": ("arte do Marco (pintura do caminhão do Daichi Shirogane, docs/Personagens/Daichi Shirogane - Yakuza), uso "
                  "por decisão dele (grupo Wallpapers, T-477; ver docs/CREDITOS_MURAIS.md)")}
SOURCES.update({
    # samurai oni de armadura preta e ouro a direita (olhos dourados), kanji 鬼神 dourado a esquerda, templo com lanternas,
    # lua cheia e pagoda acesa a direita, sakura roxa
    "shirogane_samurai_l": dict(_SH, src="Samurai Oni sob a Lua Cheia.png", text=True, max=(1536, 512),
                                focus=(0.61, 0.35), mural_fy=0.5,
                                glow=[(0.604, 0.294, 0.025, 0.02, ONI_EYE, 0.36, 1.4),
                                      (0.625, 0.294, 0.025, 0.02, ONI_EYE, 0.36, 1.4),
                                      (0.168, 0.456, 0.46, 0.35, KGOLD, 0.34, 0.9),
                                      (0.783, 0.159, 0.16, 0.16, None, None, 0.45),
                                      (0.368, 0.477, 0.03, 0.04, WARM, 0.34, 1.1), (0.368, 0.635, 0.03, 0.04, WARM, 0.34, 1.0),
                                      (0.415, 0.6, 0.06, 0.12, WARM, 0.34, 0.8), (0.865, 0.42, 0.1, 0.14, WARM, 0.34, 0.9)]),
    # samurai oni a esquerda (olhos dourados), kanji 修羅 dourado a direita, templo com lanternas, lua e pagoda a esquerda,
    # lanternas de pedra acesas nos cantos
    "shirogane_samurai_r": dict(_SH, src="Samurai Oni Sob o Kanji Dourado.png", text=True, max=(1536, 512),
                                focus=(0.37, 0.35), mural_fy=0.5,
                                glow=[(0.350, 0.294, 0.025, 0.02, ONI_EYE, 0.36, 1.4),
                                      (0.386, 0.294, 0.025, 0.02, ONI_EYE, 0.36, 1.4),
                                      (0.829, 0.497, 0.44, 0.28, KGOLD, 0.34, 0.9),
                                      (0.152, 0.083, 0.12, 0.12, None, None, 0.45),
                                      (0.506, 0.442, 0.035, 0.05, WARM, 0.34, 1.1), (0.647, 0.366, 0.035, 0.05, WARM, 0.34, 1.1),
                                      (0.032, 0.69, 0.04, 0.05, WARM, 0.34, 1.1), (0.96, 0.815, 0.04, 0.05, WARM, 0.34, 1.1)]),
    # mascara do Oni Rei de frente (olhos dourados), kanji 鬼王 dourado embaixo, duas luas, lanternas de pedra nos cantos
    "shirogane_oni_rear": dict(_SH, src="Máscara do Oni Rei Sob a Lua.png", text=True, max=(768, 640), focus=(0.5, 0.42),
                               glow=[(0.429, 0.349, 0.04, 0.03, ONI_EYE, 0.36, 1.4),
                                     (0.582, 0.349, 0.04, 0.03, ONI_EYE, 0.36, 1.4),
                                     (0.495, 0.79, 0.375, 0.18, KGOLD, 0.34, 0.9),
                                     (0.218, 0.114, 0.12, 0.12, None, None, 0.4), (0.779, 0.114, 0.12, 0.12, None, None, 0.4),
                                     (0.033, 0.742, 0.04, 0.05, WARM, 0.34, 1.1), (0.96, 0.742, 0.04, 0.05, WARM, 0.34, 1.1)]),
    # duas mascaras oni (em cima e embaixo) e o kanji 血 dourado com sangue no meio, nuvens douradas e cordas roxas
    # (em pe: a mascara de cima na frente; o sangue escorre para tras)
    "shirogane_sangue_top": dict(_SH, src="Máscara Oni e Kanji do Sangue.png", text=True, max=(320, 960),
                                 roof_upright=True, roof_own_aspect=True, focus=(0.5, 0.5),
                                 glow=[(0.525, 0.53, 0.15, 0.15, KGOLD, 0.34, 0.9),
                                       (0.5, 0.5, 0.2, 0.55, KGOLD, 0.3, 0.35)]),
})
# price/fame: o padrao atual das pinturas de chefe (90.000/+52, 45.000/+30, 36.000/+24). Vem de graca na vitoria da f12.
_Ws = {"group": "wallpapers", "task": "T-477", "rarity": "lendaria", "fame_min": 60, "reward_of": "boss_oyabun"}
PIECES += [
    dict(_Ws, id="wall_shirogane_samurai", kind="mural", name="Shirogane · Samurai oni sob a lua (laterais)",
         name_en="Shirogane · Oni samurai under the moon (sides)",
         R=("shirogane_samurai_r", False), L=("shirogane_samurai_l", False), price=90000, fame=52),
    dict(_Ws, id="wallrear_shirogane_oni", kind="rear", name="Shirogane · Máscara do Oni Rei (traseira)",
         name_en="Shirogane · Mask of the Oni King (rear)", src="shirogane_oni_rear", price=45000, fame=30),
    dict(_Ws, id="wallroof_shirogane_sangue", kind="roof", name="Shirogane · Máscaras oni e o kanji do sangue (teto)",
         name_en="Shirogane · Oni masks and the blood kanji (roof)", src="shirogane_sangue_top", price=36000, fame=24),
]


# ------------------------------------------------------------------------------------------------ contas (sem bpy)
def src_rel(stem: str) -> str:
    """Caminho da imagem original relativo a raiz do projeto (T-337: `base` = outra pasta que nao docs/Murais)."""
    spec = SOURCES[stem]
    return spec.get("base", SRC_DIR) + "/" + spec["src"]


def tex_size(w: int, h: int, mx=None) -> tuple:
    """Tamanho da textura de uma imagem w x h: cabe em MAX_W x MAX_H (T-337: ou no `max` da imagem) sem ampliar,
    multiplo de 4 (blocos do ETC2)."""
    mw, mh = mx if mx else (MAX_W, MAX_H)
    k = min(1.0, mw / w, mh / h)
    return max(4, int(round(w * k / 4.0)) * 4), max(4, int(round(h * k / 4.0)) * 4)


def compose_size(spec: dict, src_w: int, src_h: int) -> tuple:
    """T-337: tamanho da imagem composta (antes de reduzir)."""
    c = COMPOSE[spec["compose"]]
    x0, y0, x1, y1 = c["band"]
    bw, bh = src_w * (x1 - x0), src_h * (y1 - y0)
    if "widen" in c:
        bw = bh * c["widen"]
    return int(round(bw)), int(round(bh))


def gallery_size(src_w: int, src_h: int, spec: dict) -> tuple:
    """Imagem rearrumada da galeria (antes de reduzir): paineis do tamanho original, `gutter` px entre eles."""
    rows, cols = len(spec["layout"]), len(spec["layout"][0])
    pw, ph = src_w / 3.0, src_h / 2.0
    g = spec["gutter"]
    return int(round(cols * pw + (cols - 1) * g)), int(round(rows * ph + (rows - 1) * g))


def box(aspect: float, focus: tuple, img_aspect: float, region=(0.0, 0.0, 1.0, 1.0)) -> tuple:
    """Maior recorte de proporcao `aspect` dentro de `region` (fracoes x, y, w, h da imagem), centrado no `focus`
    (fracoes da imagem) o quanto der. Devolve (x, y, w, h) em fracoes da imagem."""
    rx, ry, rw, rh = region
    reg_aspect = img_aspect * rw / rh
    if aspect >= reg_aspect:                        # largura inteira da regiao, altura menor
        w, h = rw, rw * img_aspect / aspect
    else:
        w, h = rh * aspect / img_aspect, rh
    x = min(max(focus[0] - w / 2.0, rx), rx + rw - w)
    y = min(max(focus[1] - h / 2.0, ry), ry + rh - h)
    return x, y, w, h


def cell_region(spec: dict, cell: tuple, src_w: int, src_h: int) -> tuple:
    """Regiao (fracoes, x, y, w, h) de um painel (linha, coluna) da galeria rearrumada (fracoes nao mudam ao reduzir)."""
    gw, gh = gallery_size(src_w, src_h, spec)
    g = spec["gutter"]
    pw, ph = src_w / 3.0, src_h / 2.0
    r, c = cell
    return c * (pw + g) / gw, r * (ph + g) / gh, pw / gw, ph / gh


def layout_size(stem: str, src_w: int, src_h: int) -> tuple:
    """Tamanho da imagem antes de reduzir (a galeria e rearrumada; as outras sao a propria imagem)."""
    spec = SOURCES[stem]
    if "layout" in spec:
        return gallery_size(src_w, src_h, spec)
    if "compose" in spec:                           # T-337: lateral composta (faixa + kanji colado / alargada)
        return compose_size(spec, src_w, src_h)
    if "box" in spec:                               # T-303: so o pedaco `box` (x0, y0, x1, y1) vai para a textura
        b = spec["box"]
        return int(round(src_w * (b[2] - b[0]))), int(round(src_h * (b[3] - b[1])))
    return src_w, src_h


def out_dir(stem: str) -> str:
    return SOURCES[stem].get("out", OUT_DIR)


def local(spec: dict, x: float, y: float) -> tuple:
    """Fracao da imagem original -> fracao da textura (T-303: imagens com `box`)."""
    if "box" not in spec:
        return x, y
    b = spec["box"]
    return (x - b[0]) / (b[2] - b[0]), (y - b[1]) / (b[3] - b[1])


def local_glow(spec: dict) -> list:
    """Pontos de brilho em fracoes da textura (rx/ry continuam em fracoes da altura)."""
    if "box" not in spec:
        return spec.get("glow", [])
    bh = spec["box"][3] - spec["box"][1]
    out = []
    for x, y, rx, ry, col, tol, k in spec["glow"]:
        lx, ly = local(spec, x, y)
        out.append((lx, ly, rx / bh, ry / bh, col, tol, k))
    return out


def arts(piece_kind: str, stem: str, flip: bool, src_w: int, src_h: int, cell: str = "") -> list:
    """Variantes da arte (dicionarios do catalogo, sem tex/emit) de uma peca; src_w x src_h = imagem original."""
    spec = SOURCES[stem]
    if flip and spec["text"]:
        raise ValueError("%s tem texto/kanji: nao pode espelhar" % stem)
    img_w, img_h = tex_size(*layout_size(stem, src_w, src_h), spec.get("max"))
    lw, lh = layout_size(stem, src_w, src_h)
    ia = lw / lh                                    # proporcao real (a textura arredonda para multiplo de 4)
    region = (0.0, 0.0, 1.0, 1.0)
    fx, fy = local(spec, *spec["focus"])
    mfy = local(spec, 0.0, spec["mural_fy"])[1] if "mural_fy" in spec else fy
    rfocus = local(spec, *spec["rear_focus"]) if "rear_focus" in spec else None
    mural_aspect = spec.get("mural_aspect", 0.0)
    if cell and cell in spec.get("regions", {}):    # T-303: faixa dentro da imagem, com o seu rosto
        rg = spec["regions"][cell]
        region = rg["box"]
        fx, fy = rg["focus"]
        mfy = fy
        mural_aspect = rg.get("mural_aspect", mural_aspect)
    elif cell:
        region = cell_region(spec, spec["cells"][cell], src_w, src_h)
        fx, fy = region[0] + region[2] * 0.5, region[1] + region[3] * 0.5
        mfy = fy
    if "compose" in spec and not mural_aspect:      # T-337: a composta ja tem a proporcao do mural (recorte = ela toda)
        mural_aspect = ia
    upright = piece_kind == "roof" and bool(spec.get("roof_upright", False))
    out = []
    for aspect, keep in (UPRIGHT_ROOF if upright else VARIANTS[piece_kind]):
        if upright and spec.get("roof_own_aspect"):  # T-398: teto em pe com a propria proporcao (imagem inteira)
            aspect = ia
        if piece_kind == "mural" and aspect < 10 and mural_aspect:
            aspect = mural_aspect                   # T-303: imagem larga (4:1, 6:1) usa a propria proporcao
        if piece_kind == "mural":
            f = (fx, mfy) if aspect < 10 else (fx, fy)
            x, y, w, h = box(aspect, f, ia, region)
        elif piece_kind == "rear":
            f = rfocus if (rfocus and aspect < 2 and not cell) else (fx, fy)
            x, y, w, h = box(aspect, f, ia, region)
        elif upright:                               # T-337: imagem em pe (1:3), sem giro: o alto da imagem vai na frente
            x, y, w, h = box(aspect, (fx, fy), ia, region)
        else:                                       # teto: recorte 3:1 da imagem, girado (1:3 como aparece)
            x, y, w, h = box(aspect, (fx, mfy), ia, region)
        # foco como aparece (fracoes do recorte; espelho/giro aplicados)
        u, v = (fx - x) / w, (fy - y) / h
        u, v = min(max(u, 0.0), 1.0), min(max(v, 0.0), 1.0)
        if flip:
            u = 1.0 - u
        a = {"aspect": round(w * lw / (h * lh), 4), "px": [img_w, img_h],
             "crop": [round(x, 5), round(y, 5), round(w, 5), round(h, 5)], "focus": [round(u, 3), round(v, 3)]}
        if piece_kind == "roof" and not upright:
            a["aspect"] = round(1.0 / a["aspect"], 4)
            a["rot"] = True
            a["focus"] = [round(v, 3), round(1.0 - u, 3)]   # giro anti-horario: (u, v) -> (v, 1 - u)
        if flip:
            a["flip"] = True
        if keep:
            a["keep"] = keep
        out.append(a)
    return out


def sides(piece: dict) -> dict:
    """{lado: (fonte, espelhar, painel)} de uma peca."""
    if piece["kind"] == "mural":
        return {k: (piece[k][0], piece[k][1], piece[k][2] if len(piece[k]) > 2 else "") for k in ("R", "L")}
    return {"R": (piece["src"], False, piece.get("cell", ""))}
