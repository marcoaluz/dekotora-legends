# -*- coding: utf-8 -*-
"""T-487 (desenho da loja): quantas GEMAS um jogador ganha JOGANDO, usando o simulador da economia (T-432).

O enunciado da T-487 cita "o simulador do PROMPT_24"; esse prompt nao existe no repositorio. O simulador que existe e
o da T-432 (docs/economia/simulador.py + modelo.py, cenario 'proposta', aprovado pelo Marco). Este script reusa o
jogador simulado dele sem mudar nada e so CONTA as gemas por cima (as regras de gema abaixo sao PROPOSTA).

    python -I docs/economia/gemas_sim.py            # 16 sementes por perfil (~2-4 min)
    python -I docs/economia/gemas_sim.py --rapido   # 4 sementes

Grava docs/economia/saida/gemas_resumo.json e gemas_diario_<perfil>.csv.
Fontes de gema (nada por repetir fase):
  1) 1a vitoria contra cada chefe (7 chefes, uma vez cada);
  2) conquistas (lista fixa, uma vez cada);
  3) faixa GRATIS do Passe (gemas em niveis fixos; o XP do Passe tem teto por dia).
"""
import csv
import json
import os
import statistics
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import simulador            # noqa: E402
from modelo import Jogador, rarity_of   # noqa: E402

SAIDA = os.path.join(AQUI, "saida")

# ------------------------------------------------------------------ regras de gema (PROPOSTA)
BOSS_GEMS = {"boss_kanto": 30, "boss_punk": 30, "boss_veteran": 40, "boss_drift": 40, "boss_geisha": 50,
             "boss_suit": 60, "boss_oyabun": 100}
# (id, texto, gemas). A condicao fica em _achievements().
ACHIEVEMENTS = [
    ("first_win", "1a vitória", 10),
    ("wins_10", "10 vitórias", 10),
    ("wins_50", "50 vitórias", 20),
    ("wins_150", "150 vitórias", 30),
    ("races_100", "100 corridas", 15),
    ("days_7", "jogou em 7 dias diferentes", 10),
    ("days_30", "jogou em 30 dias diferentes", 20),
    ("first_rare", "1a peça rara", 15),
    ("first_legend", "1a peça lendária", 25),
    ("dest_100", "Destaque 100", 10),
    ("dest_200", "Destaque 200", 20),
    ("dest_300", "Destaque 300", 30),
    ("all_slots", "todos os encaixes com peça", 20),
    ("campaign", "Campanha completa (12/12)", 50),
    ("full_truck", "caminhão completo", 40),
]
PASS = {
    "dias": 56,                 # 8 semanas
    "niveis": 50,
    "xp_nivel": 600,            # 30.000 XP no total
    "xp_vitoria": 100,          # frete ou fase vencida
    "xp_derrota": 50,           # frete ou fase perdida (correu ate o fim)
    "xp_treino": 20,            # corrida rapida (sem combustivel)
    "xp_1a_vitoria_dia": 100,   # bonus da 1a vitoria do dia
    "teto_dia": 700,            # XP maximo por dia (o intenso nao termina o Passe na 1a semana)
    "ultima_semana_mult": 2.0,  # XP em dobro nos ultimos 7 dias (quem jogou pouco ainda termina)
    # faixa GRATIS: nivel -> gemas
    "gemas_gratis": {5: 10, 10: 10, 15: 10, 20: 10, 25: 15, 30: 10, 35: 10, 40: 15, 45: 10, 50: 50},
    # faixa PREMIUM (so para contar; quem paga): nivel -> gemas
    "gemas_premium": {3: 20, 8: 20, 13: 20, 18: 30, 23: 20, 28: 30, 33: 20, 38: 30, 43: 30, 48: 30, 50: 100},
}
STAGE_BOSS_ORDER = ["boss_kanto", "boss_punk", "boss_veteran", "boss_drift", "boss_geisha", "boss_suit", "boss_oyabun"]


class JogadorGemas(Jogador):
    """O jogador da T-432, sem mudar a decisao; so anota o que cada corrida deu de gema."""

    def __init__(self, *a, **k):
        super().__init__(*a, **k)
        self.gem_events = []          # (dia_float, fonte, gemas, texto)
        self.bosses_beaten = set()
        self.ach = set()
        self.wins = 0
        self.days_played = set()
        self.xp = 0
        self.xp_day = {}
        self.pass_level = 0
        self.first_win_day = set()

    def race(self, ch):
        r = super().race(ch)
        day_f = self.clock / 1440.0
        day = int(day_f)
        self.days_played.add(day)
        if r["win"]:
            self.wins += 1
        # 1) chefes: 1a vitoria contra cada um
        if ch["kind"] == "etapa" and r["win"] and ch.get("boss"):
            rid = ch.get("rival", "")
            if rid in BOSS_GEMS and rid not in self.bosses_beaten:
                self.bosses_beaten.add(rid)
                self.gem_events.append((day_f, "chefe", BOSS_GEMS[rid], rid))
        # 3) Passe (temporada 1 = dias 0..55)
        if day < PASS["dias"]:
            if ch["kind"] == "treino":
                xp = PASS["xp_treino"] if True else 0
            else:
                xp = PASS["xp_vitoria"] if r["win"] else PASS["xp_derrota"]
                if r["win"] and day not in self.first_win_day:
                    self.first_win_day.add(day)
                    xp += PASS["xp_1a_vitoria_dia"]
            if day >= PASS["dias"] - 7:
                xp = int(xp * PASS["ultima_semana_mult"])
            room = PASS["teto_dia"] * (PASS["ultima_semana_mult"] if day >= PASS["dias"] - 7 else 1) - self.xp_day.get(day, 0)
            xp = max(0, min(xp, int(room)))
            self.xp_day[day] = self.xp_day.get(day, 0) + xp
            self.xp += xp
            lv = min(PASS["niveis"], self.xp // PASS["xp_nivel"])
            while self.pass_level < lv:
                self.pass_level += 1
                g = PASS["gemas_gratis"].get(self.pass_level, 0)
                if g:
                    self.gem_events.append((day_f, "passe", g, "nivel %d" % self.pass_level))
        return r

    def _achievements(self):
        day_f = self.clock / 1440.0
        owned_r = {rarity_of(p) for p in self.e.shop if p["id"] in self.owned}
        cond = {
            "first_win": self.wins >= 1, "wins_10": self.wins >= 10, "wins_50": self.wins >= 50,
            "wins_150": self.wins >= 150, "races_100": self.races >= 100,
            "days_7": len(self.days_played) >= 7, "days_30": len(self.days_played) >= 30,
            "first_rare": "rara" in owned_r, "first_legend": "lendaria" in owned_r,
            "dest_100": self.destaque() >= 100, "dest_200": self.destaque() >= 200, "dest_300": self.destaque() >= 300,
            "all_slots": "caminhao_cheio" in self.marcos, "campaign": "campanha_completa" in self.marcos,
            "full_truck": "caminhao_completo" in self.marcos,
        }
        for aid, txt, g in ACHIEVEMENTS:
            if aid not in self.ach and cond.get(aid):
                self.ach.add(aid)
                self.gem_events.append((day_f, "conquista", g, txt))

    def garage(self):
        super().garage()
        self._achievements()

    def gems_until(self, day_f, fonte=None):
        return sum(g for d, f, g, _ in self.gem_events if d <= day_f and (fonte is None or f == fonte))


def rodar(perfil_nome, sementes, params, dados, med):
    from modelo import Economia
    cen = params["cenarios"]["proposta"]
    perfil = params["perfis"][perfil_nome]
    eco = Economia(dados, cen, med)
    out = []
    for s in range(sementes):
        j = JogadorGemas(eco, perfil, params, 1000 + s)
        for day in range(max(PASS["dias"], 120)):
            j.play_day(day)
            if "campanha_completa" in j.marcos and day >= PASS["dias"]:
                break
        out.append(j)
    return out


def med(xs):
    xs = [x for x in xs if x is not None]
    return round(statistics.median(xs), 1) if xs else None


def resumo(js):
    camp = [j.marcos.get("campanha_completa", {}).get("dia") for j in js]
    res = {
        "dia_campanha_completa": med(camp),
        "gemas_ate_fim_campanha": med([j.gems_until(j.marcos["campanha_completa"]["dia"]) for j in js if "campanha_completa" in j.marcos]),
        "gemas_fim_temporada_56d": med([j.gems_until(PASS["dias"]) for j in js]),
        "por_fonte_56d": {f: med([j.gems_until(PASS["dias"], f) for j in js]) for f in ("chefe", "conquista", "passe")},
        "nivel_passe_fim": med([j.pass_level for j in js]),
        "dia_passe_completo": med([next((d for d, f, g, t in j.gem_events if f == "passe" and t == "nivel 50"), None) for j in js]),
        "xp_medio_dia": med([j.xp / max(1, len([d for d in j.days_played if d < PASS["dias"]])) for j in js]),
        "gemas_por_semana": [med([j.gems_until(7 * (w + 1)) for j in js]) for w in range(8)],
        "premium_gemas_se_comprasse": med([sum(g for lv, g in PASS["gemas_premium"].items() if lv <= j.pass_level) for j in js]),
    }
    return res


def main():
    rapido = "--rapido" in sys.argv
    params, dados, medc = simulador.carregar()
    n = 4 if rapido else params.get("sementes", 16)
    tudo = {"regras": {"chefes": BOSS_GEMS, "conquistas": ACHIEVEMENTS, "passe": {k: v for k, v in PASS.items()}},
            "sementes": n, "perfis": {}}
    os.makedirs(SAIDA, exist_ok=True)
    for pf in ("casual", "regular", "intenso"):
        js = rodar(pf, n, params, dados, medc)
        tudo["perfis"][pf] = resumo(js)
        with open(os.path.join(SAIDA, "gemas_diario_%s.csv" % pf), "w", newline="", encoding="utf-8-sig") as f:
            w = csv.writer(f, delimiter=";")
            w.writerow(["dia", "gemas_total_mediana", "chefe", "conquista", "passe", "nivel_passe"])
            for d in range(1, 91):
                lv = med([min(PASS["niveis"], sum(j.xp_day.get(x, 0) for x in range(d)) // PASS["xp_nivel"]) for j in js])
                w.writerow([d, med([j.gems_until(d) for j in js]), med([j.gems_until(d, "chefe") for j in js]),
                            med([j.gems_until(d, "conquista") for j in js]), med([j.gems_until(d, "passe") for j in js]), lv])
        print(pf, json.dumps(tudo["perfis"][pf], ensure_ascii=False))
    tudo["regras"]["passe"]["gemas_gratis"] = {str(k): v for k, v in PASS["gemas_gratis"].items()}
    tudo["regras"]["passe"]["gemas_premium"] = {str(k): v for k, v in PASS["gemas_premium"].items()}
    with open(os.path.join(SAIDA, "gemas_resumo.json"), "w", encoding="utf-8") as f:
        json.dump(tudo, f, ensure_ascii=False, indent=1)
    print("totais possiveis: chefes=%d conquistas=%d passe_gratis=%d passe_premium=%d" % (
        sum(BOSS_GEMS.values()), sum(a[2] for a in ACHIEVEMENTS), sum(PASS["gemas_gratis"].values()),
        sum(PASS["gemas_premium"].values())))


if __name__ == "__main__":
    main()
