# -*- coding: utf-8 -*-
"""T-593 (PROMPT 31, Parte 1): a OFICINA COM NIVEIS (6 categorias, N1..N5) no simulador da economia (T-432).

Nao muda o simulador aprovado: reusa o jogador simulado (modelo.Jogador, cenario 'proposta' = economia aprovada em
2026-11-16; cenario 'atual' = o jogo com os interruptores desligados, que e o da DEMO) e troca so o que a proposta
docs/PROGRESSAO.md muda:
  - motor/turbo/freio-motor/pneus esportivos saem da lista de compras: viram NIVEIS da Oficina (os escapamentos ficam,
    como peca de visual e som com Destaque);
  - chance de vitoria: em vez de +3% por nivel de motor/turbo, +K por nivel de VANTAGEM sobre o chefe/rival
    (vantagem = media dos niveis do jogador - nivel do rival naquela fase; o rival acompanha, ver NIVEL_RIVAL);
  - o jogador divide o dinheiro: depois dos encaixes vazios, gasta na Oficina enquanto o gasto dela for <= PARTE x o
    gasto em decoracao (PARTE = 1.0: metade/metade).

    python -I docs/economia/oficina_sim.py                 # precos do PROMPT_31 e as escalas, 3 perfis (~10 min)
    python -I docs/economia/oficina_sim.py --rapido        # 6 sementes
    python -I docs/economia/oficina_sim.py --escala=0.3    # so uma escala (ou varias: --escala=0.3,0.5)
    python -I docs/economia/oficina_sim.py --escala=0.3 --k=0.10 --parte=2.0   # sensibilidade (grava com sufixo)

Grava docs/economia/saida/oficina_resumo.json e oficina_marcos.csv.
"""
import copy
import csv
import json
import os
import statistics
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import simulador            # noqa: E402
from modelo import Economia, Jogador   # noqa: E402

SAIDA = os.path.join(AQUI, "saida")
CATS = ["pneus", "motor", "turbo_escape", "freios", "suspensao", "chassi"]
# PROMPT_31: ponto de partida em "vitorias medias do casual" (~44.000 ¥ na economia aprovada) para SUBIR para cada nivel
VITORIAS_PROMPT = {2: 2, 3: 5, 4: 12, 5: 25}
VITORIA_REF = 44000
TRAVA = {3: "f03", 4: "f06", 5: "f10"}       # nivel -> fase que precisa estar vencida
K_VITORIA = 0.05                              # chance de vitoria por nivel de vantagem (medido no Godot, ver PROGRESSAO.md)
VANTAGEM_MAX = 2.0
# O rival acompanha (PROGRESSAO.md 3f): nivel = media do jogador - 1, entre o piso e o teto da fase.
NIVEL_RIVAL = {"f01": (1, 2), "f02": (1, 2), "f03": (1, 2), "f04": (1, 3), "f05": (2, 3), "f06": (2, 4), "f07": (2, 4),
               "f08": (2, 4), "f09": (3, 5), "f10": (3, 5), "f11": (3, 5), "f12": (3, 5)}
PARTE = 1.0
EXH = ["exh_straight", "exh_stack", "exh_chrome_cut"]      # continuam a venda: visual e som (Destaque)


def precos(escala, mult_mecanica):
    """Preco em ¥ de cada nivel (o mesmo nas 6 categorias). escala 1.0 = os numeros do PROMPT_31 na economia aprovada.
    Na economia de hoje (interruptores desligados, demo) a mecanica custa 1/4: mesmo preco base x preco_mult_mecanica."""
    out = {}
    for n, v in VITORIAS_PROMPT.items():
        base = v * VITORIA_REF * escala / 4.0              # preco "base" (o .tres), como os motores de hoje
        out[n] = int(round(base * mult_mecanica / 500.0)) * 500
    return out


def nivel_rival(stage_id, media):
    lo, hi = NIVEL_RIVAL.get(stage_id, (1, 5))
    return max(lo, min(hi, int(round(media)) - 1))


class JogadorOficina(Jogador):
    def __init__(self, eco, perfil, params, seed, preco_nivel, demo=False):
        super().__init__(eco, perfil, params, seed)
        self.nv = {c: 1 for c in CATS}
        self.preco_nivel = preco_nivel
        self.demo = demo
        self.gasto_oficina = 0
        self.gasto_deco = 0
        self.nivel_max = 3 if demo else 5

    # ---------------------------------------------------------------- niveis
    def media(self):
        return sum(self.nv.values()) / len(CATS)

    def mech_level(self):
        return 0                                           # o bonus antigo (motor/turbo) nao existe mais

    def _vantagem(self, ch):
        if ch["kind"] == "treino":
            return 0.0
        m = self.media()
        if ch["kind"] == "etapa":
            rv = nivel_rival(ch["stage"]["id"], m)
        else:
            rv = max(1, min(5, int(round(m)) - 1))         # rival do frete acompanha do mesmo jeito (sem piso de fase)
        return max(-VANTAGEM_MAX, min(VANTAGEM_MAX, m - rv))

    def race(self, ch):
        base = self.pf
        self.pf = dict(base)
        self.pf["prob_vitoria"] = base["prob_vitoria"] + K_VITORIA * self._vantagem(ch)
        try:
            return super().race(ch)
        finally:
            self.pf = base

    def next_stage(self):
        st = super().next_stage()
        if st is not None and self.demo and st["id"] not in ("f01", "f02", "f03", "f04", "f05"):
            return None                                    # demo: so as fases 1 a 5
        return st

    def _trava_ok(self, n):
        f = TRAVA.get(n)
        return f is None or f in self.stages_won

    def _oficina_next(self):
        best = None
        for c in CATS:
            n = self.nv[c] + 1
            if n > self.nivel_max or not self._trava_ok(n):
                continue
            p = self.preco_nivel[n]
            if best is None or p < best[2] or (p == best[2] and self.nv[c] < self.nv[best[1]]):
                best = ("oficina", c, p)
        return best

    # ---------------------------------------------------------------- compras
    def _wish(self):
        e = self.e
        cands = [p for p in e.shop if p["id"] not in self.owned and p.get("fame_required", 0) <= self.fame]
        empty = [p for p in cands if p["slot"] not in self.installed]
        if empty:
            p = min(empty, key=lambda p: p["preco"])
            return ("slot", p["id"], p["preco"])
        of = self._oficina_next()
        if of is not None and self.gasto_oficina <= PARTE * self.gasto_deco:
            return of
        for m in EXH:
            if m in e.mech and m not in self.mech:
                return ("mech", m, e.mech[m]["preco"])
        tops = [e.best_in_slot[s] for s in e.slots if e.best_in_slot[s]["id"] not in self.owned
                and e.best_in_slot[s].get("fame_required", 0) <= self.fame]
        if tops:
            p = min(tops, key=lambda p: p["preco"])
            return ("part", p["id"], p["preco"])
        if of is not None:
            return of
        if cands:
            p = min(cands, key=lambda p: p["preco"])
            return ("part", p["id"], p["preco"])
        for b, v in sorted(e.bodies.items(), key=lambda kv: kv[1]["preco"]):
            if b not in self.bodies and self.fame >= v["fame_required"]:
                return ("body", b, v["preco"])
        return None

    def _buy(self):
        while True:
            item = self._wish()
            if item is None:
                return
            kind, key, price = item
            if self.money - price < self._reserve() and kind != "slot":
                return
            if self.money < price:
                return
            self.money -= price
            if kind == "oficina":
                self.nv[key] += 1
                self.gasto_oficina += price
                self._marcos_oficina()
            else:
                self.gasto_deco += price
                if kind in ("slot", "part"):
                    self.owned[key] = self._state()
                    p = self.e.by_id[key]
                    cur = self.installed.get(p["slot"])
                    if cur is None or self.part(cur).get("fame", 0) < p.get("fame", 0):
                        self.installed[p["slot"]] = key
                    self._mark("primeira_peca")
                    if p["rar"] in ("rara", "lendaria"):
                        self._mark("primeira_rara")
                elif kind == "mech":
                    self.mech.add(key)
                else:
                    self.bodies.add(key)
            self._check_full()

    def _marcos_oficina(self):
        lv = sorted(self.nv.values())
        if lv[-1] >= 2:
            self._mark("of_primeiro_n2")
        if lv[-1] >= 3:
            self._mark("of_primeiro_n3")
        if lv[0] >= 3:
            self._mark("of_todas_n3")
        if lv[0] >= 4:
            self._mark("of_todas_n4")
        if lv[0] >= 5:
            self._mark("of_todas_n5")

    def _check_full(self):
        e = self.e
        if all(s in self.installed for s in e.slots):
            self._mark("caminhao_cheio")
        deco_top = all(e.best_in_slot[s]["id"] in self.owned for s in e.slots)
        if deco_top:
            self._mark("deco_completa")
        if deco_top and min(self.nv.values()) >= self.nivel_max:
            self._mark("caminhao_completo")                # NOVO: decoracao no topo + Oficina toda no maximo

    def play_day(self, day):
        super().play_day(day)
        for f, k in (("f03", "fase_3"), ("f06", "fase_6"), ("f10", "fase_10")):
            if f in self.stages_won:
                self._mark(k)


MARCOS = ["fase_3", "fase_5", "fase_6", "fase_10", "campanha_completa", "of_primeiro_n2", "of_primeiro_n3", "of_todas_n3",
          "of_todas_n4", "of_todas_n5", "deco_completa", "caminhao_completo"]


def rodar(params, dados, med, cen_nome, perfil_nome, sementes, escala, demo=False, horizonte=None):
    cen = params["cenarios"][cen_nome]
    eco = Economia(dados, cen, med)
    pn = precos(escala, cen["preco_mult_mecanica"])
    js = []
    for s in range(sementes):
        j = JogadorOficina(eco, params["perfis"][perfil_nome], params, 1000 + s, pn, demo)
        for day in range(horizonte or params["horizonte_dias"]):
            j.play_day(day)
            if "caminhao_completo" in j.marcos and "campanha_completa" in j.marcos:
                break
            if demo and "of_todas_n3" in j.marcos and "fase_5" in j.marcos:
                break
        js.append(j)
    res = {"cenario": cen_nome, "perfil": perfil_nome, "escala": escala, "demo": demo, "precos": pn,
           "total_categoria": sum(pn[n] for n in pn if n <= (3 if demo else 5))}
    for m in MARCOS:
        dias = [j.marcos[m]["dia"] for j in js if m in j.marcos]
        res[m] = round(statistics.median(dias), 1) if len(dias) * 2 > len(js) else None
        res[m + "_n"] = f"{len(dias)}/{len(js)}"
    res["ganho_vitoria"] = round(statistics.mean(l["ganho"] for j in js for l in j.linhas if l["venceu"] and l["tipo"] != "treino") or 0)
    res["parte_oficina"] = round(statistics.mean(j.gasto_oficina / max(1, j.gasto_oficina + j.gasto_deco) for j in js), 2)
    return res


def main():
    global K_VITORIA, PARTE
    rapido = "--rapido" in sys.argv
    escalas = [1.0, 0.5, 0.35, 0.3, 0.25]
    sufixo = ""
    for a in sys.argv:
        if a.startswith("--escala="):
            escalas = [float(x) for x in a.split("=")[1].split(",")]
        elif a.startswith("--k="):
            K_VITORIA = float(a.split("=")[1])
            sufixo += "_k%s" % a.split("=")[1]
        elif a.startswith("--parte="):
            PARTE = float(a.split("=")[1])
            sufixo += "_parte%s" % a.split("=")[1]
    params, dados, med = simulador.carregar()
    n = 6 if rapido else 12
    rows = []
    for esc in escalas:
        for pf in ("casual", "regular", "intenso"):
            r = rodar(params, dados, med, "proposta", pf, n, esc)
            rows.append(r)
            print(json.dumps({k: r[k] for k in ["perfil", "escala", "precos", "fase_3", "fase_5", "fase_10", "campanha_completa",
                  "of_primeiro_n3", "of_todas_n3", "of_todas_n5", "deco_completa", "caminhao_completo", "parte_oficina"]}, ensure_ascii=False))
    # DEMO: economia de hoje (interruptores desligados: freeze_economy), fases 1 a 5, niveis 1 a 3
    for esc in escalas:
        for pf in ("casual", "regular", "intenso"):
            r = rodar(params, dados, med, "atual", pf, n, esc, demo=True, horizonte=60)
            rows.append(r)
            print("DEMO", json.dumps({k: r[k] for k in ["perfil", "escala", "precos", "fase_3", "fase_5", "of_primeiro_n3",
                  "of_todas_n3", "parte_oficina"]}, ensure_ascii=False))
    os.makedirs(SAIDA, exist_ok=True)
    with open(os.path.join(SAIDA, "oficina_resumo%s.json" % sufixo), "w", encoding="utf-8") as f:
        json.dump({"regras": {"vitorias_prompt": VITORIAS_PROMPT, "vitoria_ref": VITORIA_REF, "travas": TRAVA,
                              "k_vitoria": K_VITORIA, "nivel_rival": NIVEL_RIVAL, "parte": PARTE},
                   "sementes": n, "linhas": rows}, f, ensure_ascii=False, indent=1)
    campos = ["cenario", "perfil", "escala", "demo", "total_categoria"] + MARCOS + ["parte_oficina", "ganho_vitoria"]
    with open(os.path.join(SAIDA, "oficina_marcos%s.csv" % sufixo), "w", newline="", encoding="utf-8-sig") as f:
        w = csv.DictWriter(f, fieldnames=campos, delimiter=";", extrasaction="ignore")
        w.writeheader()
        for r in rows:
            w.writerow(r)
    print("gravado", os.path.join(SAIDA, "oficina_resumo%s.json" % sufixo))


if __name__ == "__main__":
    main()
