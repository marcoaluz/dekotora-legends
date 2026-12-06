# -*- coding: utf-8 -*-
"""T-604 (PROMPT 32 Parte 2): FONTE dos dados da corrida intensa (game/data/ai/). Deterministico.

    python -I tools/gen_ai_data_t604.py

Grava:
  game/data/ai/dispute.tres, adaptation.tres         (regras: DisputeRules / AdaptationRules, valores padrao do script)
  game/data/ai/behavior_<id>.tres                    (4 perfis de rival comum, docs/CORRIDA_E_CHEFES.md secao 4)
  game/data/ai/bosses/<rival>_n1.tres, _n2.tres, _p2 (comportamento de cada chefe por nivel; Daichi: 2a fase)
  game/data/ai/bosses/<rival>.tres                   (BossProfile: caminhao, textos, gancho de recompensa)
Mude os numeros AQUI e rode de novo; docs/BALANCEAMENTO.md (secao T-604) explica cada um.
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AI = os.path.join(RAIZ, "game", "data", "ai")
BOSSES = os.path.join(AI, "bosses")

BEHAVIOR_SCRIPT = "res://scripts/data/rival_behavior.gd"
PROFILE_SCRIPT = "res://scripts/data/boss_profile.gd"

# campos de RivalBehavior na ordem do script (valores padrao de lá quando omitidos)
CAMPOS = ["aggression", "lane_defense", "patience", "draft_use", "risk", "error_pressure", "horn_reaction", "temperament",
          "persistence_s", "can_block", "block_range_m", "defend_every_s", "defend_moves", "adapt_scale", "forget_mult",
          "outside_react_add_s", "both_sides", "defend_inside", "punish_error_s", "weave", "phase2_at"]

COMUNS = {
    # agress, defesa, paciencia, vacuo, risco, erro, buzina, temperamento, persistencia
    "estradeiro": dict(aggression=0.5, lane_defense=0.5, patience=0.5, draft_use=0.5, risk=0.03, error_pressure=0.3,
                       horn_reaction=0.0, temperament="balanced", persistence_s=30.0),
    "esquentado": dict(aggression=0.8, lane_defense=0.4, patience=0.2, draft_use=0.4, risk=0.06, error_pressure=0.6,
                       horn_reaction=1.0, temperament="hot", persistence_s=60.0),
    "frio": dict(aggression=0.3, lane_defense=0.7, patience=0.8, draft_use=0.8, risk=0.02, error_pressure=0.1,
                 horn_reaction=-1.0, temperament="cold", persistence_s=45.0),
    "bloqueador": dict(aggression=0.6, lane_defense=0.9, patience=0.6, draft_use=0.2, risk=0.01, error_pressure=0.3,
                       horn_reaction=0.0, temperament="balanced", persistence_s=30.0, can_block=True, block_range_m=32.0),
}

# Chefes: comportamento por nivel. N1 um pouco mais facil que N2; Renji e Daichi (nivel unico) dificeis; Daichi o mais
# dificil (decisao do Marco, 2026-12-04). Os numeros vem da medicao (docs/CORRIDA_RESULTADO.md).
CHEFES = {
    "boss_kanto_02": {   # 1 Daigo Tanaka, "O muro"
        "n1": dict(aggression=0.45, lane_defense=0.85, patience=0.6, draft_use=0.3, risk=0.02, error_pressure=0.35,
                   horn_reaction=-1.0, temperament="cold", persistence_s=40.0, can_block=True, block_range_m=30.0,
                   defend_every_s=3.0, adapt_scale=0.8, outside_react_add_s=0.3),
        "n2": dict(aggression=0.55, lane_defense=0.95, patience=0.6, draft_use=0.4, risk=0.05, error_pressure=0.25,
                   horn_reaction=-1.0, temperament="cold", persistence_s=60.0, can_block=True, block_range_m=34.0,
                   defend_every_s=2.5, defend_moves=2, adapt_scale=1.0, both_sides=True),
        "truck": dict(damage_mult=0.85, draft_range_m=30.0),
        "power_add": [-0.05, 0.09], "top_add": [0.0, 0.03], "bars": (0.5, 0.5, 0.6), "kit": "kit_daigo",
    },
    "boss_punk": {       # 2 Reika Nakamura, "A assombracao"
        "n1": dict(aggression=0.6, lane_defense=0.4, patience=0.3, draft_use=0.95, risk=0.05, error_pressure=0.45,
                   horn_reaction=1.0, temperament="hot", persistence_s=60.0, defend_every_s=3.5, adapt_scale=0.8),
        "n2": dict(aggression=0.7, lane_defense=0.6, patience=0.3, draft_use=0.95, risk=0.07, error_pressure=0.35,
                   horn_reaction=1.0, temperament="hot", persistence_s=80.0, defend_every_s=3.0, adapt_scale=1.0,
                   defend_inside=True),
        "truck": dict(top_speed_mult=1.02, damage_mult=1.15, rain_grip_mult=0.92, draft_range_m=26.0),
        "power_add": [-0.04, 0.07], "top_add": [0.0, 0.01], "bars": (0.6, 0.5, 0.4), "kit": "kit_reika",
    },
    "boss_veteran": {    # 3 Takeshi Mori, "O touro"
        "n1": dict(aggression=0.5, lane_defense=0.75, patience=0.7, draft_use=0.2, risk=0.01, error_pressure=0.35,
                   horn_reaction=0.5, temperament="provoker", persistence_s=30.0, can_block=True, block_range_m=30.0,
                   defend_every_s=3.5, adapt_scale=0.8),
        "n2": dict(aggression=0.6, lane_defense=0.85, patience=0.7, draft_use=0.3, risk=0.02, error_pressure=0.3,
                   horn_reaction=0.5, temperament="provoker", persistence_s=45.0, can_block=True, block_range_m=36.0,
                   defend_every_s=3.0, adapt_scale=1.0),
        "truck": dict(damage_mult=0.8, draft_range_m=34.0),
        "power_add": [-0.14, -0.04], "top_add": [-0.02, 0.01], "bars": (0.45, 0.5, 0.7), "kit": "kit_takeshi",
    },
    "boss_drift": {      # 4 Ren Kurogane, "O relampago" (Canter)
        "n1": dict(aggression=0.8, lane_defense=0.3, patience=0.15, draft_use=0.5, risk=0.08, error_pressure=0.6,
                   horn_reaction=1.0, temperament="hot", persistence_s=60.0, defend_every_s=4.0, adapt_scale=0.8, weave=0.25),
        "n2": dict(aggression=0.85, lane_defense=0.4, patience=0.15, draft_use=0.6, risk=0.08, error_pressure=0.35,
                   horn_reaction=1.0, temperament="hot", persistence_s=80.0, defend_every_s=3.5, adapt_scale=1.0, weave=0.3),
        "truck": dict(top_speed_mult=1.03, grip_mult=0.85, brake_mult=0.55, escape_add=-0.05, damage_mult=1.25,
                      draft_range_m=20.0),
        "power_add": [-0.10, -0.03], "bars": (0.6, 0.9, 0.2), "kit": "kit_ren",
    },
    "boss_geisha": {     # 5 Miyuki Kanzaki, "A precisa"
        "n1": dict(aggression=0.5, lane_defense=0.5, patience=0.3, draft_use=0.85, risk=0.04, error_pressure=0.15,
                   horn_reaction=-1.0, temperament="precise", persistence_s=45.0, defend_every_s=3.0, adapt_scale=0.8,
                   punish_error_s=3.0),
        "n2": dict(aggression=0.6, lane_defense=0.6, patience=0.3, draft_use=0.9, risk=0.05, error_pressure=0.05,
                   horn_reaction=-1.0, temperament="precise", persistence_s=60.0, defend_every_s=2.5, adapt_scale=1.0,
                   punish_error_s=5.0),
        "truck": dict(grip_mult=1.05, draft_range_m=30.0),
        "power_add": [-0.03, 0.06], "top_add": [0.0, 0.01], "bars": (0.5, 0.7, 0.5), "kit": "kit_miyuki",
    },
    "boss_suit": {       # 6 Renji Kuroda, "O executivo" (nivel unico)
        "n1": dict(aggression=0.65, lane_defense=0.8, patience=0.6, draft_use=0.7, risk=0.07, error_pressure=0.15,
                   horn_reaction=-1.0, temperament="cold", persistence_s=90.0, can_block=True, block_range_m=30.0,
                   defend_every_s=2.5, defend_moves=2, adapt_scale=1.5, forget_mult=2.0),
        "truck": dict(top_speed_mult=1.02, damage_mult=0.9, escape_add=0.04, draft_range_m=32.0),
        "power_add": [0.16], "bars": (0.6, 0.6, 0.8), "kit": "kit_renji",
    },
    "boss_oyabun": {     # 7 Daichi Shirogane, "O Oyabun" (nivel unico; 2a fase aos 60%)
        "n1": dict(aggression=0.85, lane_defense=0.8, patience=0.3, draft_use=0.7, risk=0.08, error_pressure=0.15,
                   horn_reaction=1.0, temperament="provoker", persistence_s=120.0, can_block=True, block_range_m=36.0,
                   defend_every_s=2.5, defend_moves=2, adapt_scale=1.2, phase2_at=0.6),
        "p2": dict(aggression=0.6, lane_defense=0.95, patience=0.7, draft_use=0.9, risk=0.06, error_pressure=0.1,
                   horn_reaction=-1.0, temperament="cold", persistence_s=120.0, can_block=True, block_range_m=40.0,
                   defend_every_s=2.0, defend_moves=2, adapt_scale=1.2, both_sides=True),
        "truck": dict(top_speed_mult=1.04, grip_mult=1.03, damage_mult=0.85, brake_mult=0.9, escape_add=0.03, draft_range_m=34.0),
        "power_add": [0.18], "bars": (0.7, 0.6, 0.9), "kit": "kit_daichi",
    },
}


INTS = ("defend_moves",)


def val(v, k_int=False):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, str):
        return '&"%s"' % v
    if isinstance(v, int) and not k_int:
        v = float(v)
    if isinstance(v, int):
        return str(v)
    return repr(round(v, 4))


def behavior_tres(bid, d, phase2_path=None):
    ext = ['[ext_resource type="Script" path="%s" id="1_rb"]' % BEHAVIOR_SCRIPT]
    if phase2_path:
        ext.append('[ext_resource type="Resource" path="%s" id="2_p2"]' % phase2_path)
    out = ['[gd_resource type="Resource" script_class="RivalBehavior" load_steps=%d format=3]' % (len(ext) + 1), ""]
    out += ext + ["", "[resource]", 'script = ExtResource("1_rb")', 'id = &"%s"' % bid]
    for k in CAMPOS:
        if k in d:
            out.append("%s = %s" % (k, val(d[k], k in INTS)))
    if phase2_path:
        out.append('phase2 = ExtResource("2_p2")')
    return "\n".join(out) + "\n"


def profile_tres(rid, c, files):
    ext = ['[ext_resource type="Script" path="%s" id="1_bp"]' % PROFILE_SCRIPT,
           '[ext_resource type="Resource" path="%s" id="2_n1"]' % files["n1"]]
    if "n2" in files:
        ext.append('[ext_resource type="Resource" path="%s" id="3_n2"]' % files["n2"])
    out = ['[gd_resource type="Resource" script_class="BossProfile" load_steps=%d format=3]' % (len(ext) + 1), ""]
    out += ext + ["", "[resource]", 'script = ExtResource("1_bp")', 'rival_id = &"%s"' % rid]
    for k in ["style", "hint", "signature", "weakness"]:
        out.append('%s_key = "boss.%s.%s"' % (k, rid, k))
    out.append('behavior_n1 = ExtResource("2_n1")')
    if "n2" in files:
        out.append('behavior_n2 = ExtResource("3_n2")')
    for k, v in c["truck"].items():
        out.append("%s = %s" % (k, val(v)))
    out.append("power_add = PackedFloat32Array(%s)" % ", ".join(val(x) for x in c["power_add"]))
    if "top_add" in c:
        out.append("top_speed_add = PackedFloat32Array(%s)" % ", ".join(val(x) for x in c["top_add"]))
    out.append("bars = Vector3(%s)" % ", ".join(val(x) for x in c["bars"]))
    hook = '{\n"diary": "diary.%s",\n"frame": "%s",\n"kit": "%s",\n"title": "title.%s"\n}' % (rid, rid, c["kit"], rid)
    out.append("reward_hook = %s" % hook)
    return "\n".join(out) + "\n"


def write(path, txt):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(txt)


def main():
    write(os.path.join(AI, "dispute.tres"), '[gd_resource type="Resource" script_class="DisputeRules" load_steps=2 format=3]\n\n'
          '[ext_resource type="Script" path="res://scripts/data/dispute_rules.gd" id="1_dr"]\n\n[resource]\nscript = ExtResource("1_dr")\n')
    write(os.path.join(AI, "adaptation.tres"), '[gd_resource type="Resource" script_class="AdaptationRules" load_steps=2 format=3]\n\n'
          '[ext_resource type="Script" path="res://scripts/data/adaptation_rules.gd" id="1_ar"]\n\n[resource]\nscript = ExtResource("1_ar")\n')
    for bid, d in COMUNS.items():
        write(os.path.join(AI, "behavior_%s.tres" % bid), behavior_tres(bid, d))
    for rid, c in CHEFES.items():
        files = {}
        p2 = None
        if "p2" in c:
            p2 = "res://data/ai/bosses/%s_p2.tres" % rid
            write(os.path.join(BOSSES, "%s_p2.tres" % rid), behavior_tres(rid + "_p2", c["p2"]))
        files["n1"] = "res://data/ai/bosses/%s_n1.tres" % rid
        write(os.path.join(BOSSES, "%s_n1.tres" % rid), behavior_tres(rid + "_n1", c["n1"], p2))
        if "n2" in c:
            files["n2"] = "res://data/ai/bosses/%s_n2.tres" % rid
            write(os.path.join(BOSSES, "%s_n2.tres" % rid), behavior_tres(rid + "_n2", c["n2"]))
        write(os.path.join(BOSSES, "%s.tres" % rid), profile_tres(rid, c, files))
    print("T604 dados gravados em", AI)


if __name__ == "__main__":
    main()
