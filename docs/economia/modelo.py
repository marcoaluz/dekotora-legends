# -*- coding: utf-8 -*-
"""T-432: um jogador simulado jogando a economia do Chrome Dynasty, corrida a corrida, dia a dia.

As regras de dinheiro copiam o jogo (RaceRules.payment, Contracts.reward/generate, GameState.part_repair_cost,
CampaignProgress.record, BossRewards); o que o jogo NAO tem (combustivel, tempo de reparo, rendimento decrescente,
nivel do caminhao) so liga no cenario 'proposta'. A habilidade (vitoria, dano, carga) vem do perfil + da medicao.
"""
import math
import random

PAINT_SLOTS = ("mural", "rear_paint", "roof_paint")
MECH_ORDER = ["turbo_single", "eng_i6_tuned", "exh_straight", "jake_brake", "turbo_twin", "tires_sport", "eng_v8",
              "exh_stack", "exh_chrome_cut"]
MECH_LEVEL = {"eng_i6_tuned": 1, "eng_v8": 2, "turbo_single": 1, "turbo_twin": 2}
PAID_BODIES = ("alubox", "tarp", "dump", "tanker", "pinkbox")


def rarity_of(p):
    r = p.get("rarity", "") or ""
    if r == "raro":
        return "rara"
    if r in ("comum", "incomum", "rara", "lendaria"):
        return r
    return "comum" if p.get("price", 0) < 15000 else "incomum"     # classica: pelo preco


class Economia:
    """Dados do jogo + um cenario de parametros (precos ja multiplicados)."""

    def __init__(self, dados, cen, med):
        self.d = dados
        self.c = cen
        self.med = med
        pm = cen["preco_mult_raridade"]
        self.shop = []
        for p in dados["shop"]:
            q = dict(p)
            q["rar"] = rarity_of(p)
            q["preco"] = int(round(p["price"] * pm[q["rar"]] / 500.0)) * 500
            self.shop.append(q)
        self.by_id = {p["id"]: p for p in self.shop}
        self.slots = sorted({p["slot"] for p in self.shop})
        self.best_in_slot = {s: max((p for p in self.shop if p["slot"] == s), key=lambda p: (p.get("fame", 0), -p["preco"]))
                             for s in self.slots}
        mm = cen["preco_mult_mecanica"]
        self.mech = {}
        for k, v in list(dados["engines"].items()) + list(dados["upgrades"].items()):
            if int(v.get("price", 0)) > 0:
                self.mech[k] = {"preco": int(round(v["price"] * mm / 500.0)) * 500, "fame": v.get("fame", 0)}
        self.bodies = {k: {"preco": int(round(dados["bodies"][k].get("price", 0) * cen["preco_mult_modelos"] / 500.0)) * 500,
                           "fame_required": dados["bodies"][k].get("fame_required", 0)} for k in PAID_BODIES if k in dados["bodies"]}
        self.routes = sorted(dados["routes"].values(), key=lambda r: r.get("freight", 0))
        self.cargos = list(dados["cargo"].values())
        self.boss_paints = {}
        for pid, p in dados["parts_all"].items():
            if p.get("reward_of") and p.get("slot") in PAINT_SLOTS:
                self.boss_paints.setdefault(p["reward_of"], []).append(p)
        self.total_colecao = len(self.shop) + len(self.mech) + len(self.bodies)


class Jogador:
    def __init__(self, eco, perfil, params, seed):
        self.e = eco
        self.pf = perfil
        self.pv = params["vitoria"]
        self.c = eco.c
        self.rng = random.Random(seed)
        self.money = self.c["dinheiro_inicial"]
        self.fame = 0
        self.owned = {}                    # id -> {"miss": 0..1, "broken": bool, "scratch": 0..1, "pronto_em": min}
        self.installed = {}                # slot -> id
        for pid in eco.d["const"]["default_parts"]:
            p = eco.d["parts_all"].get(pid)
            if p:
                self.owned[pid] = self._state()
                self.installed[p["slot"]] = pid
        self.mech = set()
        self.bodies = set()
        self.systems = {"engine": 100.0, "steering": 100.0}
        self.stages_won = set()
        self.boss_wins = {}
        self.fuel = self.c["combustivel"]["tanque"]
        self.clock = 0.0                   # minutos de relogio real desde o comeco
        self.play_min = 0.0                # minutos jogados
        self.races = 0
        self.route_today = {}
        self.wins_today = 0
        self.board = []
        self.marcos = {}
        self.linhas = []
        self.gasto_reparo = 0
        self.reparos_gratis = 0
        self.ganho = 0

    @staticmethod
    def _state():
        return {"miss": 0.0, "broken": False, "scratch": 0.0, "pronto_em": 0.0}

    # ---------------------------------------------------------------- estado
    def part(self, pid):
        return self.e.by_id.get(pid) or self.e.d["parts_all"].get(pid, {})

    def _price(self, pid):
        p = self.part(pid)
        return p.get("preco", p.get("price", 0))

    def usable(self, pid):
        s = self.owned[pid]
        return not s["broken"] and s["pronto_em"] <= self.clock

    def destaque(self):
        f = 6 * self.pf["adesivos"]                    # adesivos: +6 cada (gratis), ate 4
        for slot, pid in self.installed.items():
            if self.usable(pid):
                f += round(self.part(pid).get("fame", 0) * (1.0 - self.owned[pid]["scratch"]))
        for m in self.mech:
            if m.startswith("exh_") and m == self._exhaust():
                f += self.e.mech[m]["fame"]
        return f

    def _exhaust(self):
        best = None
        for m in self.mech:
            if m.startswith("exh_") and (best is None or self.e.mech[m]["fame"] > self.e.mech[best]["fame"]):
                best = m
        return best

    def mech_level(self):
        eng = max([MECH_LEVEL.get(m, 0) for m in self.mech if m.startswith("eng_")] or [0])
        tur = max([MECH_LEVEL.get(m, 0) for m in self.mech if m.startswith("turbo_")] or [0])
        return eng + tur

    def level_mult(self):
        n = self.c["nivel_caminhao"]
        if not n["ativo"]:
            return 1.0
        lvl = min(n["nivel_max"], 1 + self.destaque() // n["destaque_por_nivel"])
        return 1.0 + n["ganho_por_nivel"] * (lvl - 1)

    # ---------------------------------------------------------------- escolha da corrida
    def _rival_ok(self, rid):
        rv = self.e.d["rivals"].get(rid, {})
        return self.fame >= rv.get("min_fame", 0) and self.destaque() >= rv.get("min_destaque", 0)

    def _reward(self, route, cargo, w):
        span = max(cargo["weight_max_t"] - cargo["weight_min_t"], 0.001)
        rel = min(max((w - cargo["weight_min_t"]) / span, 0.0), 1.0)
        v = route["freight"] * self.c["multiplicador_frete"] * cargo["pay_mult"] * (0.8 + 0.6 * rel)
        return int(round(v / 50.0)) * 50

    def _fits(self, cargo, cap=12.0):
        return cargo["weight_min_t"] <= cap and cargo.get("needs", "any") in ("any", "box")

    def refresh_board(self):
        """Contracts.generate: 2 contratos por trecho liberado, o 1o sempre cabe no bau medio (12 t)."""
        self.board = []
        for r in self.e.routes:
            if self.fame < r.get("fame_required", 0):
                continue
            for k in range(2):
                cg = self.rng.choice(self.e.cargos)
                hi = cg["weight_max_t"]
                if k == 0:
                    tries = 0
                    while not self._fits(cg) and tries < 64:
                        cg = self.rng.choice(self.e.cargos)
                        tries += 1
                    hi = max(min(hi, 12.0), cg["weight_min_t"])
                w = round(self.rng.uniform(cg["weight_min_t"], hi) * 2) / 2
                if not (self._fits(cg) and w <= 12.0):
                    continue
                self.board.append({"route": r, "cargo": cg, "reward": self._reward(r, cg, w)})

    def next_stage(self):
        for s in self.e.d["stages"]:
            if s["id"] in self.stages_won:
                continue
            if any(q not in self.stages_won for q in s.get("requires", [])):
                return None
            if self.fame < s["fame_required"] or not self._rival_ok(s["rival_id"]):
                return None
            if self.destaque() < self.c.get("destaque_minimo_etapas", {}).get(s["id"], 0):
                return None                                  # proposta: Destaque minimo por etapa (campo novo)
            return s
        return None

    def _best_contract(self, route_id=None):
        best = None
        for c in self.board:
            if route_id and c["route"]["id"] != route_id:
                continue
            if not route_id and not self._rival_ok(c["route"].get("rival_id", "")):
                continue
            if best is None or self._value(c) > self._value(best):
                best = c
        return best

    def _value(self, c):
        loss = self.e.med["perda_carga"] * self.pf["fator_carga"] * (0.5 + 0.5 * c["cargo"]["fragility"])
        return c["reward"] * self._decay(c["route"]["id"]) * (1.0 - min(loss, 0.4))

    def _decay(self, rid):
        rd = self.c["rendimento_decrescente"]
        if not rd["ativo"]:
            return 1.0
        return max(rd["piso"], 1.0 - rd["passo"] * self.route_today.get(rid, 0))

    def choose(self):
        if not self.board:
            self.refresh_board()
        cb = self.c["combustivel"]
        if cb["ativo"] and self.fuel < 1:
            return {"kind": "treino", "route": self.e.routes[0], "freight": cb["treino_frete"], "fragility": 1.0}
        st = self.next_stage()
        if st is not None:
            route = self.e.d["routes"][st["route_id"]]
            c = self._best_contract(st["route_id"])
            return {"kind": "etapa", "stage": st, "route": route, "contract": c,
                    "freight": c["reward"] if c else int(route["freight"] * self.c["multiplicador_frete"]),
                    "fragility": c["cargo"]["fragility"] if c else 1.0, "rival": st["rival_id"], "boss": st.get("boss", False)}
        for _ in range(self.pf["atualiza_quadro"]):          # ATUALIZAR e de graca: o intenso procura o melhor frete
            c = self._best_contract()
            if c and c["cargo"]["pay_mult"] >= 1.35 and c["route"]["id"] == self.e.routes[-1]["id"]:
                break
            self.refresh_board()
        c = self._best_contract()
        if c is None:
            return {"kind": "treino", "route": self.e.routes[0], "freight": cb["treino_frete"], "fragility": 1.0}
        return {"kind": "frete", "route": c["route"], "contract": c, "freight": int(c["reward"] * self._decay(c["route"]["id"])),
                "fragility": c["cargo"]["fragility"], "rival": c["route"].get("rival_id", ""), "boss": False}

    # ---------------------------------------------------------------- corrida
    def race(self, ch):
        pv = self.pv
        rid = ch.get("rival", "")
        diff = self.e.d["rivals"].get(rid, {}).get("difficulty", 1) if rid else 0
        p = self.pf["prob_vitoria"] + pv["ajuste_dificuldade"][diff] + (pv["ajuste_chefe"] if ch.get("boss") else 0.0)
        p += pv["por_nivel_mecanica"] * self.mech_level()
        if ch["kind"] == "treino":
            p = max(p, 0.7)
        win = self.rng.random() < min(0.95, max(0.10, p))
        dest_start = self.destaque()
        broken_fame = self._damage()
        dest = max(dest_start - broken_fame, 0)
        med = self.e.med
        loss = min(0.4, med["perda_carga"] * self.pf["fator_carga"] * (0.5 + 0.5 * ch["fragility"]))
        freight = int(ch["freight"] * (self.level_mult() if ch["kind"] != "treino" else 1.0))
        c = self.c
        bd = c.get("bonus_diario", {"vitorias": 0, "mult": 1.0})
        if ch["kind"] != "treino" and self.wins_today < bd["vitorias"]:
            freight = int(freight * bd["mult"])             # proposta: as primeiras vitorias do dia pagam mais
        ri = [r["id"] for r in self.e.routes].index(ch["route"]["id"])
        if win:
            fame = round(c["fama_base_vitoria"][ri] + dest * c["fama_por_destaque"] + self.pf["ultrapassagens"] * c["fama_por_ultrapassagem"])
            combo = min(round(self.pf["combo"] * self.rng.uniform(0.6, 1.4)) * c["combo_iene_por_ponto"], c["combo_teto"])
            pay = round(freight * (1.0 - loss)) + round(freight * c["bonus_posicao_1"]) + fame * c["fama_para_iene"] + combo
        else:
            fame = c["fama_derrota"]
            pay = round(freight * (1.0 - loss) * c["pagamento_derrota"])
        if ch["kind"] == "treino":
            fame = 0 if not win else min(fame, 2)
        self.money += pay
        self.fame += fame
        self.ganho += pay
        if win and ch["kind"] != "treino":
            self.wins_today += 1
        extra = 0
        if ch["kind"] == "etapa" and win:
            st = ch["stage"]
            self.stages_won.add(st["id"])
            extra = int(st["reward_money"] * c["multiplicador_premio_etapa"])
            self.money += extra
            self.ganho += extra
            self.fame += int(st["reward_fame"] * c["multiplicador_fama_etapa"])
            if st.get("boss"):
                self.boss_wins[rid] = self.boss_wins.get(rid, 0) + 1
                need = self.e.d["rivals"].get(rid, {}).get("reward_wins", 2)
                if self.boss_wins[rid] == need:
                    for bp in self.e.boss_paints.get(rid, []):
                        self.owned.setdefault(bp["id"], self._state())
        if ch["kind"] in ("frete", "etapa") and win and ch.get("contract"):
            self.refresh_board()
        if ch["kind"] != "treino":
            self.route_today[ch["route"]["id"]] = self.route_today.get(ch["route"]["id"], 0) + 1
            if c["combustivel"]["ativo"]:
                self.fuel -= 1
        mins = ch["route"]["deadline_s"] / 60.0 * med["tempo_sobre_prazo"] + self.pf["extra_min"] + (0.7 if ch["kind"] == "etapa" else 0.0)
        self.races += 1
        return {"win": win, "pay": pay + extra, "fame": fame, "min": mins}

    def _damage(self):
        """Dano por corrida sorteado com a medicao por zona (x fator_dano do perfil). Devolve a Fama perdida (quebradas)."""
        med = self.e.med
        k = self.pf["fator_dano"]
        lost = 0
        for slot, pid in list(self.installed.items()):
            if not self.usable(pid):
                continue
            p = self.part(pid)
            st = self.owned[pid]
            if p.get("durability", 0) <= 0:
                st["scratch"] = min(1.0, st["scratch"] + 0.1 * med["batidas_laterais"] * k * self.rng.uniform(0.5, 1.5))
                continue
            zs = self._zone_stats(p)
            pq = zs["p_quebra"] * k
            dg = zs["desgaste"] * k
            if self.rng.random() < pq:
                st["broken"] = True
                st["miss"] = 1.0
                lost += p.get("fame", 0)
            else:
                st["miss"] = min(1.0, st["miss"] + dg * self.rng.uniform(0.3, 1.7))
                if st["miss"] >= 1.0:
                    st["broken"] = True
                    lost += p.get("fame", 0)
        for s, key in (("engine", "motor_perda"), ("steering", "direcao_perda")):
            self.systems[s] = max(0.0, self.systems[s] - med[key] * k * self.rng.uniform(0.3, 1.7))
        return lost

    def _zone_stats(self, p):
        """Medicao pela assinatura de zonas da peca; sem medicao: a media das zonas dela (ou do teto)."""
        z = self.e.med["zonas"]
        zl = p.get("zones") or ["roof"]
        key = "+".join(sorted(zl))
        if key in z:
            return z[key]
        got = [z[k] for k in zl if k in z] or [z.get("roof", {"p_quebra": 0.0, "desgaste": 0.0})]
        return {"p_quebra": sum(g["p_quebra"] for g in got) / len(got), "desgaste": sum(g["desgaste"] for g in got) / len(got)}

    # ---------------------------------------------------------------- garagem
    def repair_cost(self, pid):
        p = self.part(pid)
        st = self.owned[pid]
        price = self._price(pid)
        if p.get("durability", 0) <= 0:
            return round(price * self.c["repintura_fator"] * st["scratch"])
        miss = 1.0 if st["broken"] else st["miss"]
        return round(price * miss * self.c["reparo_fator"])

    def garage(self):
        c = self.c
        free = c["reparo_estrada_gratis_ate"]
        for s in self.systems:                               # reparo de estrada gratis (proposta): nunca fica sem andar
            if free and self.systems[s] < free:
                self.systems[s] = float(free)
        for s in self.systems:
            if self.systems[s] < self.pf["sistema_minimo"]:
                cost = round(c["reparo_sistema"][s] * (1.0 - self.systems[s] / 100.0))
                if self.money >= cost:
                    self.money -= cost
                    self.gasto_reparo += cost
                    self.systems[s] = 100.0
        items = []
        for pid, st in self.owned.items():
            if pid not in self.installed.values() or st["pronto_em"] > self.clock:
                continue
            if st["broken"] or (self.pf["conserta"] == "tudo" and (st["miss"] > 0.25 or st["scratch"] > 0.2)):
                items.append((self.repair_cost(pid), pid))
        gratis = c.get("reparo_gratis_espera", False)
        for cost, pid in sorted(items):
            st = self.owned[pid]
            t = c["tempo_reparo_min"].get(rarity_of(self.part(pid)), 0) * (1.0 if st["broken"] else max(st["miss"], st["scratch"]))
            pay = cost > 0 and self.money >= cost * (self.pf["paga_reparo_se_tem"] if gratis else 1.0)
            if pay:                                          # paga em ¥: pronto na hora
                self.money -= cost
                self.gasto_reparo += cost
                st.update({"miss": 0.0, "broken": False, "scratch": 0.0})
            elif gratis:                                     # proposta: oficina de graca, fica pronta depois de t minutos
                st.update({"miss": 0.0, "broken": False, "scratch": 0.0, "pronto_em": self.clock + t})
                self.reparos_gratis += 1
        self._buy()

    def _reserve(self):
        if self.c.get("reparo_gratis_espera", False) and self.pf["paga_reparo_se_tem"] >= 99:
            return 0.0                                       # reparo de graca (espera): nao precisa guardar dinheiro
        inst = sum(self._price(pid) for pid in self.installed.values())
        return self.pf["reserva_reparo"] * inst * 0.08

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

    def _wish(self):
        """Regra simples: 1) encaixe vazio (a mais barata liberada); 2) motor/turbo/escape na ordem; 3) a melhor peca de
        cada encaixe; 4) o resto da colecao, da mais barata para a mais cara; 5) os modelos pagos."""
        e = self.e
        cands = [p for p in e.shop if p["id"] not in self.owned and p.get("fame_required", 0) <= self.fame]
        empty = [p for p in cands if p["slot"] not in self.installed]
        if empty:
            p = min(empty, key=lambda p: p["preco"])
            return ("slot", p["id"], p["preco"])
        for m in MECH_ORDER:
            if m in e.mech and m not in self.mech:
                return ("mech", m, e.mech[m]["preco"])
        tops = [e.best_in_slot[s] for s in e.slots if e.best_in_slot[s]["id"] not in self.owned
                and e.best_in_slot[s].get("fame_required", 0) <= self.fame]
        if tops:
            p = min(tops, key=lambda p: p["preco"])
            return ("part", p["id"], p["preco"])
        if cands:
            p = min(cands, key=lambda p: p["preco"])
            return ("part", p["id"], p["preco"])
        for b, v in sorted(e.bodies.items(), key=lambda kv: kv[1]["preco"]):
            if b not in self.bodies and self.fame >= v["fame_required"]:
                return ("body", b, v["preco"])
        return None

    def _check_full(self):
        e = self.e
        if all(s in self.installed for s in e.slots):
            self._mark("caminhao_cheio")
        if all(e.best_in_slot[s]["id"] in self.owned for s in e.slots) and {"eng_v8", "turbo_twin"} <= self.mech:
            self._mark("caminhao_completo")
        n = sum(1 for p in e.shop if p["id"] in self.owned) + len(self.mech) + len(self.bodies)
        if n >= e.total_colecao:
            self._mark("colecao_100")

    def _mark(self, key):
        if key not in self.marcos:
            self.marcos[key] = {"dia": self.clock / 1440.0, "horas": self.play_min / 60.0, "corridas": self.races}

    # ---------------------------------------------------------------- dias
    def play_day(self, day):
        self.clock = day * 1440.0
        self.route_today = {}
        self.wins_today = 0
        cb = self.c["combustivel"]
        if cb["ativo"]:
            self.fuel = cb["tanque"]                         # 24 h depois o tanque esta cheio de novo
        left = self.pf["minutos_dia"]
        while left > 0:
            if cb["ativo"] and self.fuel < 1 and not self.pf["joga_sem_combustivel"]:
                break
            ch = self.choose()
            r = self.race(ch)
            left -= r["min"]
            self.clock += r["min"]
            self.play_min += r["min"]
            if cb["ativo"] and cb["recarga_min"] > 0:
                gain = r["min"] / cb["recarga_min"]
                self.fuel = min(cb["tanque"], self.fuel + gain)
            self.garage()
            if "f05" in self.stages_won:
                self._mark("fase_5")
            if len(self.stages_won) >= len(self.e.d["stages"]):
                self._mark("campanha_completa")
            self.linhas.append({"dia": day + 1, "horas": round(self.play_min / 60.0, 2), "corrida": self.races,
                                "tipo": ch["kind"], "rota": ch["route"]["id"], "venceu": int(r["win"]), "ganho": r["pay"],
                                "saldo": self.money, "fama": self.fame, "destaque": self.destaque(),
                                "pecas": sum(1 for p in self.e.shop if p["id"] in self.owned),
                                "reparo_total": self.gasto_reparo, "etapas": len(self.stages_won),
                                "combustivel": round(self.fuel, 2) if cb["ativo"] else ""})
