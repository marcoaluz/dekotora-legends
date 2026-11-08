"""T-339 (pedido do Marco: "colocar as placas na carroceria em cima, como tinha antes, no início e fim da carroceria"):
encaixe `cargo_sign` = placas/andons em pé sobre o TETO DA CARGA, na frente e atrás (como os andons de fábrica antigos,
tirados do padrão na T-272 etapa 2).

Puro Python (sem bpy): o `build_sockets.py` chama `add(sk)` depois de medir tudo, e `tools/gen_t339_sockets.py` aplica a
mesma conta nos JSON que já existem (sem regerar os outros encaixes).

A conta parte do retângulo do teto já medido por raios (`roof_paint`, T-232; só baú fechado: cargas abertas e tanque não
têm, então não ganham o encaixe e a loja diz "só para baú fechado"):
  - largura útil: até 2 cm antes do foguete (`rocket_r/l`) ou 10 cm antes da borda do teto;
  - frente/trás: 10 cm para dentro da borda e depois da faixa do contorno do teto (`box_light_top`, as faixas de lado a
    lado), com 2 cm de folga;
  - caixa: do teto (+4 mm) até `MAX_H` acima, ao longo do teto entre as duas pontas.
Godot: x direita, y cima, frente = -z. Determinístico.
"""

NOM_D = 0.36          # fundo nominal da placa com os pés (m); o jogo centraliza a placa nesse fundo
MAX_H = 0.70          # altura máxima acima do teto da carga (m)
EDGE = 0.10           # folga da borda do teto (m)
STRIP_GAP = 0.02      # folga da faixa do contorno do teto (m)
SIDE_GAP = 0.02       # folga do foguete (m)
SIDE_EDGE = 0.10      # folga da lateral do teto quando não há foguete (m)


def _r(v):
    return round(float(v), 3)


def socket(sk: dict):
    """Encaixe `cargo_sign` a partir dos outros encaixes do caminhão (None = sem teto de baú)."""
    rp = (sk.get("roof_paint") or {}).get("rect")
    if not rp:
        return None
    cx, y, cz = (float(v) for v in rp["c"])
    zf, zr = cz - float(rp["h"]) / 2.0, cz + float(rp["h"]) / 2.0
    half = float(rp["w"]) / 2.0 - SIDE_EDGE
    for k in ("rocket_r", "rocket_l"):
        b = (sk.get(k) or {}).get("box")
        if b:
            inner = min(abs(float(b[0][0])), abs(float(b[1][0])))
            half = min(half, inner - SIDE_GAP)
    f0, r1 = zf + EDGE, zr - EDGE
    for b in (sk.get("box_light_top") or {}).get("boxes", []):
        (x0, _y0, z0), (x1, _y1, z1) = b
        if float(x1) - float(x0) < 1.0:                # (faixas dos lados)
            continue
        if (float(z0) + float(z1)) / 2.0 < cz:
            f0 = max(f0, float(z1) + STRIP_GAP)
        else:
            r1 = min(r1, float(z0) - STRIP_GAP)
    if r1 - f0 < 2.0 * NOM_D + 0.5:
        return None
    fc, rc = f0 + NOM_D / 2.0, r1 - NOM_D / 2.0
    y0 = y + 0.004
    return {
        "fit": "cargo_sign", "anchor": [_r(cx), _r(y), _r(fc)],
        "box": [[_r(cx - half), _r(y0), _r(f0)], [_r(cx + half), _r(y + MAX_H), _r(r1)]],
        "roof_y": _r(y), "half_w": _r(half), "depth": NOM_D, "max_h": MAX_H,
        "front": [_r(cx), _r(y), _r(fc)], "rear": [_r(cx), _r(y), _r(rc)],
    }


def add(sk: dict) -> bool:
    """Põe (ou tira) o encaixe `cargo_sign` no dicionário de encaixes. Devolve True se ficou."""
    s = socket(sk)
    if s is None:
        sk.pop("cargo_sign", None)
        return False
    sk["cargo_sign"] = s
    return True
