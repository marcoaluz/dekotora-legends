"""T-272 etapa 4a (P14 do Marco: faróis auxiliares só nos para-choques que têm lugar): grava `aux_room` (lista das
cabines onde o para-choque tem lugar; vazia = nenhuma) nas entradas de para-choque do catalog.json.

Uso (na raiz do projeto, Python do sistema, só biblioteca padrão):
  godot --headless --path game -s res://tools_dev/front_t272.gd -- --room=ABS.json
  python -I tools/apply_aux_room_t272.py ABS.json

Tem lugar = (1) a conta do jogo achou lugar plano, sem luz da peça, para o farol nas 7 cabines (ABS.json) E (2) o
desenho da frente da peça não tem luzes/painéis de enfeite (ROOM_DESIGN, olhando cada peça: os de leque, as caixas de
lâmpadas, os deques com grade/neon e os grandes com painéis de luz já têm luzes — P14).
"""
import json
import sys

CATALOG = "game/assets/vehicles/dekotora/catalog.json"
# frente lisa (só seta e placa): kw_bumper, cromado liso, caixa alta com degraus (lâmpadas só em cima), cromado envolvente
# e o simples de fábrica (fb_basic = fb_standard_chrome, vem em todo perfil novo: as lâmpadas dele ficam no meio)
ROOM_DESIGN = {"kw_bumper", "fb_smooth_chrome", "fb_box_steps", "fb_wrap_chrome", "fb_standard_chrome"}


def main():
    room = json.load(open(sys.argv[1], encoding="utf-8"))
    data = json.load(open(CATALOG, encoding="utf-8"))
    n = 0
    for e in data["accessories"]:
        if e["id"] in room:
            e["aux_room"] = sorted(room[e["id"]]) if e["id"] in ROOM_DESIGN else []
            n += 1
            print(f"{e['id']:22s} medida={room[e['id']]!s:5s} desenho={e['id'] in ROOM_DESIGN!s:5s} -> {e['aux_room']}")
    with open(CATALOG, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(f"OK apply_aux_room_t272: {n} para-choques")


main()
