"""T-272 etapa 4a (P14 do Marco: faróis auxiliares só nos para-choques que têm lugar): grava `aux_room` (lista das
cabines onde o para-choque tem lugar; vazia = nenhuma) nas entradas de para-choque do catalog.json.

Uso (na raiz do projeto, Python do sistema, só biblioteca padrão):
  godot --headless --path game -s res://tools_dev/front_t272.gd -- --room=ABS.json
  python -I tools/apply_aux_room_t272.py ABS.json

Tem lugar = a conta do jogo achou lugar para o farol (ABS.json): na frente, sem luz da peça; pendurado embaixo do
para-choque; ou na frente com folga mínima (FrontShape.aux_place). T-281 (pedido do Marco: faróis em QUALQUER para-choque,
encaixados na estrutura dele): o filtro de desenho da etapa 4a (ROOM_DESIGN: só os de frente lisa) saiu; vale a medida.
"""
import json
import sys

CATALOG = "game/assets/vehicles/dekotora/catalog.json"


def main():
    room = json.load(open(sys.argv[1], encoding="utf-8"))
    data = json.load(open(CATALOG, encoding="utf-8"))
    n = 0
    block = room.pop("__stock_lip_block__", {})
    for e in data["accessories"]:
        if e.get("fit") == "lip":      # T-281: cabines onde a extensao no para-choque de FABRICA tira o lugar dos faróis
            e["aux_stock_block"] = sorted(block.get(e["id"], []))
            print(f"{e['id']:22s} bloqueia no de fábrica -> {e['aux_stock_block']}")
        if e["id"] in room:
            e["aux_room"] = sorted(room[e["id"]])
            n += 1
            print(f"{e['id']:22s} -> {e['aux_room']}")
    with open(CATALOG, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(f"OK apply_aux_room_t272: {n} para-choques")


main()
