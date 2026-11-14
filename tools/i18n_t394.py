# -*- coding: utf-8 -*-
"""T-394: chaves de texto do editor (vozes dos chefes). Aplica no arquivo de trabalho e, com --blob, imprime o blob
(HEAD + só estas chaves) para commitar sem levar as mudanças de outras sessões. Uso: python -I tools/i18n_t394.py [--blob]"""
import json
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANCHOR = '"creator.voice.issue.rival_provisional"'
NEW = {
    "pt-BR": {
        "creator.voice.sample": "Amostra da voz",
        "creator.voice.sample_hint": "Toca a amostra que o Marco criou no ElevenLabs (%s), direto da pasta do personagem.",
        "creator.voice.sample_playing": "Tocando a amostra %s (ElevenLabs).",
        "creator.voice.sample_missing": "Sem amostra: o mp3 da voz não está na pasta do personagem (docs/Personagens).",
        "creator.voice.similar_raw": "parecida no original com: %s (o jogo separa com o pós-processamento)",
        "creator.voice.status.escolhida": "escolhida, áudio a gravar",
        "creator.voice.sit.intro": "Entrada",
        "creator.voice.sit.taunt": "Provocação",
        "creator.voice.sit.boost": "Acelerada",
        "creator.voice.sit.pass": "Ultrapassou",
        "creator.voice.sit.passed": "Foi ultrapassado",
        "creator.voice.sit.hit": "Batida",
        "creator.voice.sit.win": "Vitória",
        "creator.voice.sit.lose": "Derrota",
        "creator.voice.sit.rematch": "Revanche",
        "creator.voice.sit.final": "Último chefe",
        "creator.sec.level_single": "O caminhão (nível único)",
    },
    "en": {
        "creator.voice.sample": "Voice sample",
        "creator.voice.sample_hint": "Plays the sample Marco made in ElevenLabs (%s), straight from the character folder.",
        "creator.voice.sample_playing": "Playing the sample %s (ElevenLabs).",
        "creator.voice.sample_missing": "No sample: the voice mp3 is not in the character folder (docs/Personagens).",
        "creator.voice.similar_raw": "alike in the original: %s (the game keeps them apart with post-processing)",
        "creator.voice.status.escolhida": "chosen, audio to record",
        "creator.voice.sit.intro": "Entrance",
        "creator.voice.sit.taunt": "Taunt",
        "creator.voice.sit.boost": "Boost",
        "creator.voice.sit.pass": "Overtook",
        "creator.voice.sit.passed": "Overtaken",
        "creator.voice.sit.hit": "Crash",
        "creator.voice.sit.win": "Win",
        "creator.voice.sit.lose": "Defeat",
        "creator.voice.sit.rematch": "Rematch",
        "creator.voice.sit.final": "Last boss",
        "creator.sec.level_single": "The truck (single level)",
    },
}
CHANGED = {
    "pt-BR": {"creator.voice.bank_hint": "Todas as vozes: as 7 de chefe (a voz de cada chefe, feita pelo Marco no ElevenLabs, com as falas dele), as de rival comum (provisórias) e as de jogador (o jogador escolhe na garagem). Amostra = o mp3 do ElevenLabs. Amarelo = parecida com outra; cinza = parecida só no original; vermelho = voz de chefe repetida."},
    "en": {"creator.voice.bank_hint": "Every voice: the 7 boss voices (each boss's own voice, made by Marco in ElevenLabs, with his lines), the common rival voices (provisional) and the player voices (picked in the garage). Sample = the ElevenLabs mp3. Yellow = alike another one; grey = alike only in the original; red = boss voice used twice."},
}


def patch(text, lang):
    lines = text.split("\n")
    out = []
    keys = {l.strip().split('":', 1)[0][1:] for l in lines if l.startswith(' "') and '": ' in l}
    for l in lines:
        k = l.split('":', 1)[0].strip()[1:] if l.startswith(' "') else ""
        if k in CHANGED[lang]:
            l = ' %s: %s,' % (json.dumps(k, ensure_ascii=False), json.dumps(CHANGED[lang][k], ensure_ascii=False))
        out.append(l)
        if l.startswith(" " + ANCHOR):
            for nk, nv in NEW[lang].items():
                if nk not in keys:
                    out.append(' %s: %s,' % (json.dumps(nk, ensure_ascii=False), json.dumps(nv, ensure_ascii=False)))
    res = "\n".join(out)
    json.loads(res)
    return res


def main():
    blob = "--blob" in sys.argv
    for lang in ("pt-BR", "en"):
        rel = "game/data/i18n/%s.json" % lang
        p = os.path.join(ROOT, rel)
        with open(p, encoding="utf-8") as f:
            cur = f.read()
        new = patch(cur, lang)
        if new != cur:
            with open(p, "w", encoding="utf-8", newline="\n") as f:
                f.write(new)
        if blob:
            head = subprocess.run(["git", "show", "HEAD:" + rel], cwd=ROOT, capture_output=True).stdout.decode("utf-8")
            hb = patch(head, lang)
            h = subprocess.run(["git", "hash-object", "-w", "--stdin"], cwd=ROOT, input=hb.encode("utf-8"),
                               capture_output=True).stdout.decode().strip()
            subprocess.run(["git", "update-index", "--cacheinfo", "100644,%s,%s" % (h, rel)], cwd=ROOT, check=True)
            print("T394_I18N blob %s %s" % (rel, h))
    print("T394_I18N ok")


main()
