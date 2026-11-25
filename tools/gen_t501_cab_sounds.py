#!/usr/bin/env python
"""T-501: som do motor de cada cabine, DERIVADO do som principal (T-404), sem áudio novo.

Uso (raiz do projeto, Python do sistema, só biblioteca padrão):  python -I tools/gen_t501_cab_sounds.py
Idempotente. Esta tabela é a FONTE: para mudar o som de uma cabine, mude aqui e rode de novo. Grava:
  - game/data/audio/cabsnd_<cabine>.tres (CabSoundDef, lido por CabSound / EngineSounds / EngineAudio)
  - docs/audio_t501/perfis.md (o quadro dos 7 perfis, em português, e a distância entre eles)
Cada número mexe numa peça que já existe (ver game/scripts/data/cab_sound_def.gd):
  tom (semitons, lenta -> corte) | EQ grave/corpo/latido/brilho (dB) | abafador (x do passa-baixa) e ressonância |
  aspereza (distorção) | acelerando / soltando / escape aberto / turbina / volume (dB) | ronco grave (dB, Hz)
"""
import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "game", "data", "audio")
DOC = os.path.join(ROOT, "docs", "audio_t501", "perfis.md")

FIELDS = ["pitch_idle_st", "pitch_top_st", "boom_db", "body_db", "bark_db", "air_db", "lp_mul", "lp_res_add", "drive",
          "on_db", "off_db", "open_db", "turbo_db", "gain_db", "sub_db", "sub_hz"]
DEFAULTS = {"lp_mul": 1.0, "sub_db": -80.0, "sub_hz": 140.0}
# T-505: loops PROPRIOS de cada cabine (o motor padrao recriado no ElevenLabs, tools/gen_engine_t505.py +
# tools/el_cab_t505.py). cabine: (conjunto de loops "el_<conjunto>_<on|off>_<rpm>", voz que ele substitui). A cara chata
# (padrao) usa os loops da T-404 (el_i6_*). Com os loops proprios tocando, a cor da T-501 (tabela CABS) vira reserva:
# so OWN_FX_SCALE dela continua por cima (0 = nada: a cara chata soa exatamente como o som padrao).
LOOPS = {"chata": ("i6", "i6"), "jac": ("cab_jac", "i6"), "curta": ("cab_curta", "i6"),
         "americana": ("cab_americana", "i6"), "flat_wide": ("cab_flat_wide", "i6"),
         "flat_quad": ("cab_flat_quad", "i6"), "canter": ("cab_canter", "i4")}
OWN_FX_SCALE = {}

# id, nome na garagem, personalidade (pt-BR, para o quadro), nota (inglês, no .tres), números
CABS = [
    ("chata", "Cara chata",
     "Abafada e encorpada: o motor fica debaixo da cabine, o som sai por baixo, cheio no corpo e sem brilho.",
     "Flat nose cab-over: engine under the cab, muffled and full-bodied, little top end.",
     dict(pitch_idle_st=0.0, pitch_top_st=-0.5, boom_db=1.5, body_db=2.5, bark_db=-2.5, air_db=-3.0, lp_mul=0.55,
          lp_res_add=0.05, off_db=0.5, open_db=-2.0, turbo_db=-1.5, gain_db=1.5)),
    ("jac", "Japonesa alta",
     "Fina, rápida e limpa: cabine moderna, o giro sobe e o tom sobe junto, a turbina aparece mais.",
     "Japanese high modern cab: thin, quick and clean, the pitch climbs with the revs, turbo whine more present.",
     dict(pitch_idle_st=0.5, pitch_top_st=2.5, boom_db=-2.0, body_db=-1.5, bark_db=1.5, air_db=2.0, lp_mul=1.2,
          off_db=-1.5, turbo_db=2.0, gain_db=0.8)),
    ("curta", "Curta japonesa",
     "Nervosa e anasalada: caminhão curto, nota aguda com um 'honk' no médio e solta rápido.",
     "Japanese short cab: nervous and nasal, high note with a mid-range honk, light on the overrun.",
     dict(pitch_idle_st=1.5, pitch_top_st=3.0, boom_db=-2.5, body_db=1.0, bark_db=3.5, air_db=0.5, lp_res_add=0.2,
          drive=0.06, on_db=0.5, off_db=-2.5, open_db=1.0, gain_db=1.2)),
    ("americana", "Americana",
     "Grave e rouca: capô comprido, nota baixa, aspereza no escape e um rugido grave por baixo (uma oitava abaixo).",
     "American long-nose: deep and raspy, low note, rasp on the pipe and a sub-octave rumble underneath.",
     dict(pitch_idle_st=-2.5, pitch_top_st=-1.0, boom_db=4.0, body_db=1.0, bark_db=1.0, air_db=-1.5, lp_mul=0.9,
          lp_res_add=0.05, drive=0.22, on_db=1.0, open_db=2.0, turbo_db=-1.0, gain_db=0.5, sub_db=-6.0, sub_hz=150.0)),
    ("flat_wide", "Plana larga",
     "Redonda e larga: grave cheio de estrada, sem aspereza, com um ronco grave leve; o caminhão de viagem.",
     "Wide flat cab: round and broad, full highway bass, no rasp, a light low rumble.",
     dict(pitch_idle_st=-1.0, pitch_top_st=-0.5, boom_db=2.5, body_db=3.0, bark_db=-1.5, air_db=-1.0, lp_mul=0.8,
          lp_res_add=-0.05, off_db=1.0, open_db=-1.0, gain_db=1.0, sub_db=-13.0, sub_hz=110.0)),
    ("flat_quad", "Plana de 4 faróis",
     "Clássica de obra: metálica e rouca no médio, cano que 'canta' (ressonância) e escape aberto mais alto.",
     "4-headlight flat cab: classic work truck, metallic and raspy in the mids, a singing pipe, louder open exhaust.",
     dict(pitch_idle_st=0.0, pitch_top_st=1.0, body_db=-2.0, bark_db=2.5, air_db=2.5, lp_mul=1.15, lp_res_add=0.22,
          drive=0.12, open_db=3.0, gain_db=0.6)),
    ("canter", "Curta do Canter",
     "Leve e zunida: caminhão pequeno, a mais aguda, cabine de lata que ressoa e chiado em cima.",
     "Canter short cab: light and buzzy, the highest pitch, a tinny cab resonance and some hiss on top.",
     dict(pitch_idle_st=1.5, pitch_top_st=3.5, boom_db=-3.0, body_db=1.5, bark_db=0.5, air_db=3.0, lp_mul=1.05,
          lp_res_add=0.15, drive=0.04, off_db=-1.0, gain_db=1.2)),
]


def val(d, k):
    return float(d.get(k, DEFAULTS.get(k, 0.0)))


def tres(cid, note, d):
    lines = ['[gd_resource type="Resource" script_class="CabSoundDef" format=3]', "",
             '[ext_resource type="Script" path="res://scripts/data/cab_sound_def.gd" id="1_csd"]', "", "[resource]",
             'script = ExtResource("1_csd")', 'id = &"%s"' % cid, 'note = "%s"' % note.replace('"', "'")]
    for k in FIELDS:
        v = val(d, k)
        if v != DEFAULTS.get(k, 0.0):
            lines.append("%s = %s" % (k, repr(round(v, 3))))
    if cid in LOOPS:
        lines.append('loops = "%s"' % LOOPS[cid][0])
        lines.append('loops_voice = "%s"' % LOOPS[cid][1])
    if OWN_FX_SCALE.get(cid, 0.0):
        lines.append("own_fx_scale = %s" % repr(round(OWN_FX_SCALE[cid], 3)))
    return "\n".join(lines) + "\n"


# Mesma conta de CabSound.distance (teste: test_cab_sound_t501.gd).
def distance(a, b):
    s = (val(a, "pitch_idle_st") - val(b, "pitch_idle_st")) ** 2 + (val(a, "pitch_top_st") - val(b, "pitch_top_st")) ** 2
    for k in ["boom_db", "body_db", "bark_db", "air_db"]:
        s += ((val(a, k) - val(b, k)) / 3.0) ** 2
    s += (math.log2(val(a, "lp_mul") / val(b, "lp_mul")) / 0.25) ** 2
    s += ((val(a, "lp_res_add") - val(b, "lp_res_add")) / 0.15) ** 2
    s += ((val(a, "drive") - val(b, "drive")) / 0.1) ** 2
    for k in ["on_db", "off_db", "open_db", "turbo_db"]:
        s += ((val(a, k) - val(b, k)) / 3.0) ** 2
    sa = val(a, "sub_db") if val(a, "sub_db") > -60 else -30.0
    sb = val(b, "sub_db") if val(b, "sub_db") > -60 else -30.0
    s += ((sa - sb) / 8.0) ** 2
    return math.sqrt(s)


def fmt(v, unit="", plus=True):
    if abs(v) < 1e-9:
        return "0"
    t = ("%+.1f" if plus else "%.2f") % v
    return t.replace(".", ",") + unit


def doc():
    out = ["# T-501: som do motor de cada cabine (quadro dos 7 perfis)", "",
           "Gerado por `python -I tools/gen_t501_cab_sounds.py` (a tabela do script é a fonte). Base = o som principal do",
           "motor (T-404, loops do ElevenLabs afinados pelo giro) com o escapamento de cada caminhão por cima (T-347).",
           "Nenhum áudio novo: a cabine só muda tom, filtro, mistura e efeitos em tempo de execução.", "",
           "**T-505 (2026-11-25):** cada cabine ganhou loops PRÓPRIOS (o motor padrão recriado no ElevenLabs, "
           "`docs/audio_t505/README.md`). Com eles tocando (modo \"el\", motor padrão ou o leve do Canter), este ajuste "
           "vira **reserva**: só entra quando faltam os arquivos, em outro modo do som, com o 6 cil. preparado ou o V8, "
           "e nos rivais do celular. A cara chata usa os loops do som padrão (T-404) sem ajuste por cima.", "",
           "| Cabine | Personalidade | Tom lenta → corte | Grave / corpo / latido / brilho | Abafador | Aspereza | Ronco grave | Outros |",
           "| --- | --- | --- | --- | --- | --- | --- | --- |"]
    for cid, name, pers, _note, d in CABS:
        tone = " / ".join(fmt(val(d, k)) for k in ["boom_db", "body_db", "bark_db", "air_db"]) + " dB"
        lp = "x%s" % ("%.2f" % val(d, "lp_mul")).replace(".", ",")
        if val(d, "lp_res_add"):
            lp += ", resson. %s" % fmt(val(d, "lp_res_add"))
        sub = "%s dB até %d Hz" % (fmt(val(d, "sub_db")), int(val(d, "sub_hz"))) if val(d, "sub_db") > -60 else "—"
        other = []
        for k, lab in [("on_db", "acelerando"), ("off_db", "soltando"), ("open_db", "escape aberto"), ("turbo_db", "turbina"),
                       ("gain_db", "volume")]:
            if val(d, k):
                other.append("%s %s dB" % (lab, fmt(val(d, k))))
        out.append("| **%s** (`%s`) | %s | %s → %s st | %s | %s | %s | %s | %s |" % (
            name, cid, pers, fmt(val(d, "pitch_idle_st")), fmt(val(d, "pitch_top_st")), tone, lp,
            ("%.2f" % val(d, "drive")).replace(".", ",") if val(d, "drive") else "—", sub, ", ".join(other) or "—"))
    out += ["", "st = semitons (12 = uma oitava). Abafador = multiplica o passa-baixa do escape (menor = mais abafado).",
            "Aspereza = distorção no PC; no celular vira mais latido/brilho no equalizador (mais barato).",
            "Ronco grave = o mesmo loop do motor uma oitava abaixo, só os graves (só no caminhão do jogador).", "",
            "## Distância entre os perfis", "",
            "1 = claramente diferente (1 semitom, 3 dB, um quarto do abafador...). O teste exige pelo menos 1,2 entre quaisquer dois.", ""]
    ids = [c[0] for c in CABS]
    out.append("| | " + " | ".join(ids) + " |")
    out.append("| --- " * (len(ids) + 1) + "|")
    for a in CABS:
        out.append("| %s | " % a[0] + " | ".join(("%.1f" % distance(a[4], b[4])).replace(".", ",") if a is not b else "—"
                                                 for b in CABS) + " |")
    return "\n".join(out) + "\n"


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(os.path.dirname(DOC), exist_ok=True)
    for cid, _name, _pers, note, d in CABS:
        for k in d:
            assert k in FIELDS, k
        with open(os.path.join(OUT, "cabsnd_%s.tres" % cid), "w", encoding="utf-8", newline="\n") as f:
            f.write(tres(cid, note, d))
    with open(DOC, "w", encoding="utf-8", newline="\n") as f:
        f.write(doc())
    mind = min(distance(a[4], b[4]) for a in CABS for b in CABS if a is not b)
    print("7 perfis gravados; menor distancia entre dois = %.2f" % mind)


if __name__ == "__main__":
    main()
