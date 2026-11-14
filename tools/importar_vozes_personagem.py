#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""T-393: importa as vozes refeitas que o Marco coloca na pasta de cada personagem e liga ao personagem no jogo.

Convenção (detalhes e tabela por personagem em docs/VOZES_POR_PERSONAGEM.md):
  docs/Personagens/<Nome - Apelido>/voz/<código>.mp3      (também .wav, .ogg, .flac, .m4a)
  <código> = T-394: o id da fala NOVA do chefe (intro_1, taunt_2, rematch_1, final_1 ...; lista em
  game/data/voices/<voz>/falas.tres e docs/AUDIO_VOZES.md); também 01 a 30 e boss_intro/boss_defeat/boss_win (banco da
  T-375, reserva) ou o id da fala do mecânico (enter_1, tab_model_1, ...). Pode vir texto depois de um espaço: "15 venha.mp3" = fala 15.
  Também aceita o nome completo do jogo: "chefe_03_15.mp3", "mechanic_enter_1.mp3".
  O mp3 solto na raiz da pasta (ex.: "Homem_Adulto_gord.mp3") é a AMOSTRA do timbre: só aparece no relatório.

Uso (raiz do projeto, Git Bash ou PowerShell):
  python -I tools/importar_vozes_personagem.py                 # SÓ MOSTRA o que faria (padrão, não mexe em nada)
  python -I tools/importar_vozes_personagem.py --aplicar       # converte, copia e liga
  opções: --so Takeshi          só as pastas cujo nome contém o texto
          --forcar              converte de novo mesmo o que já está igual (destino mais novo que a origem)
          --sem-ligar           só grava o áudio (não muda voice_id do personagem / voice do rival / status da voz)
          --jogo PASTA          projeto Godot (padrão game/; para testes)
          --personagens PASTA   pasta das pastas dos personagens (padrão docs/Personagens; para testes)

O que o --aplicar faz:
  1. Arquivo de destino que já existe vai antes para docs/backup_vozes_<data>/<voz>/ (nada é apagado).
  2. Converte com o Python do Blender (tools/voice_post.py: mono 44,1 kHz, corta silêncio, volume igual, OGG Vorbis)
     para game/assets/audio/voices/<voz>/<voz>_<código>.ogg.
  3. Chefe: grava as durações em game/data/voices/<voz>/voz.tres (audio_durations), status "pronta", e liga a voz ao
     personagem (characters/<id>.tres voice_id) e aos rivais dele (rivals/<rival_id>*/rival.tres voice). A voz antiga
     NÃO é apagada: continua no banco (as vozes de jogador ficam como reserva) e fica anotada em ligacoes.json no backup.
  4. Roda `godot --headless --path game --import` (se achar o Godot) para o jogo enxergar os .ogg novos.
ATENÇÃO: `python -I tools/gen_voices_t375.py` reescreve os voz.tres dos chefes (status volta a "aguardando" e as
durações somem). Se rodar esse gerador, rode este importador de novo com --aplicar --forcar.
"""
from __future__ import annotations

import datetime
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUDIO_EXTS = (".mp3", ".wav", ".ogg", ".flac", ".m4a")
BOSS_LINES = ("boss_intro", "boss_defeat", "boss_win")
MECHANIC = "mechanic"
# Pasta do personagem -> id do personagem quando o nome da pasta não começa pelo nome dele.
FOLDER_ALIASES = {"Mecanico": "oyassan", "Mecânico": "oyassan"}
# Voz de destino por personagem quando não for a voz de chefe sugerida para ele (suggested_for) na T-375.
TARGET_OVERRIDE: dict[str, str] = {}


# ------------------------------------------------------------------------------------------------ leitura
def tres_fields(path: str) -> dict:
    """Campos simples `nome = "texto"` / `nome = &"texto"` / `nome = PackedStringArray(...)` de um .tres."""
    out: dict = {}
    with open(path, encoding="utf-8") as f:
        txt = f.read()
    for m in re.finditer(r'^(\w+) = &?"((?:[^"\\]|\\.)*)"\s*$', txt, re.M):
        out[m.group(1)] = m.group(2)
    m = re.search(r"^lines = PackedStringArray\((.*)\)\s*$", txt, re.M)
    if m:
        out["lines"] = re.findall(r'"([^"]*)"', m.group(1))
    return out


def load_characters(game: str) -> dict:
    d = os.path.join(game, "data", "characters")
    out = {}
    for f in sorted(os.listdir(d)):
        if f.endswith(".tres"):
            c = tres_fields(os.path.join(d, f))
            c["_path"] = os.path.join(d, f)
            out[c.get("id", f[:-5])] = c
    return out


def load_voices(game: str) -> dict:
    """Vozes de chefe/rival comum (data/voices/<id>/voz.tres)."""
    d = os.path.join(game, "data", "voices")
    out = {}
    for sub in sorted(os.listdir(d)):
        p = os.path.join(d, sub, "voz.tres")
        if os.path.isfile(p):
            v = tres_fields(p)
            v["_path"] = p
            out[v.get("id", sub)] = v
    return out


def own_line_ids(game: str, voice: str) -> list[str]:
    """T-394: ids das falas próprias da voz (data/voices/<voz>/falas.tres), na ordem; [] = a voz não tem."""
    p = os.path.join(game, "data", "voices", voice, "falas.tres")
    if not voice or not os.path.isfile(p):
        return []
    with open(p, encoding="utf-8") as f:
        return re.findall(r'^id = "([^"]+)"\s*$', f.read(), re.M)


def bank_line_ids(game: str) -> list[str]:
    d = os.path.join(game, "data", "voices", "lines")
    ids = []
    for f in sorted(os.listdir(d)):
        if f.endswith(".tres"):
            ids.append(tres_fields(os.path.join(d, f)).get("id", ""))
    return [i for i in ids if i]


def mechanic_line_ids(game: str) -> list[str]:
    with open(os.path.join(game, "data", "i18n", "pt-BR.json"), encoding="utf-8") as f:
        keys = json.load(f).keys()
    return sorted(k[len("mechanic."):] for k in keys if re.fullmatch(r"mechanic\.[a-z_]+_\d+", k))


def character_of_folder(folder: str, chars: dict) -> str:
    if folder in FOLDER_ALIASES:
        return FOLDER_ALIASES[folder]
    for cid, c in chars.items():
        name = c.get("display_name", "")
        if name and (folder == name or folder.startswith(name + " ")):
            return cid
    return ""


def target_of(cid: str, chars: dict, voices: dict) -> str:
    if cid in TARGET_OVERRIDE:
        return TARGET_OVERRIDE[cid]
    c = chars.get(cid, {})
    if c.get("role") == "mentor":
        return MECHANIC
    for vid, v in voices.items():
        if v.get("uso") == "chefe" and v.get("suggested_for") == cid:
            return vid
    return ""


def code_of(stem: str, target: str, allowed: list[str]) -> str:
    """Código da fala a partir do nome do arquivo ("" = não reconhecido)."""
    s = stem.strip()
    for pre in (target + "_",):
        if s.startswith(pre):
            s = s[len(pre):]
    first = re.split(r"\s+|\s*-\s+", s, maxsplit=1)[0]
    if first in allowed:
        return first
    if re.fullmatch(r"\d", first) and ("0" + first) in allowed:
        return "0" + first
    return ""


# ------------------------------------------------------------------------------------------------ plano
def build_plan(args: dict) -> dict:
    game, src_root = args["jogo"], args["personagens"]
    chars, voices = load_characters(game), load_voices(game)
    bank, mech = bank_line_ids(game), mechanic_line_ids(game)
    plan: dict = {"folders": [], "jobs": []}
    for folder in sorted(os.listdir(src_root)):
        fpath = os.path.join(src_root, folder)
        if not os.path.isdir(fpath) or (args["so"] and args["so"].lower() not in folder.lower()):
            continue
        cid = character_of_folder(folder, chars)
        target = target_of(cid, chars, voices) if cid else ""
        own = own_line_ids(game, target) if target != MECHANIC else []
        allowed = mech if target == MECHANIC else own + bank + list(BOSS_LINES)
        if target == MECHANIC:
            profile = mech
        elif own:                                  # T-394: o chefe fala só as falas novas dele na corrida
            profile = own
        else:
            profile = voices.get(target, {}).get("lines", []) + list(BOSS_LINES)
        samples = [f for f in sorted(os.listdir(fpath))
                   if f.lower().endswith(AUDIO_EXTS) and not re.match(r"^\d+\s*-", f)]
        info = {"folder": folder, "character": cid, "target": target, "samples": samples, "files": [],
                "voice_now": chars.get(cid, {}).get("voice_id", ""), "rivals": rivals_of(game, chars.get(cid, {}))}
        vdir = os.path.join(fpath, "voz")
        if os.path.isdir(vdir):
            for f in sorted(os.listdir(vdir)):
                p = os.path.join(vdir, f)
                stem, ext = os.path.splitext(f)
                if not os.path.isfile(p):
                    continue
                row = {"src": p, "file": f}
                if ext.lower() not in AUDIO_EXTS:
                    row["status"] = "IGNORADO (não é áudio)"
                elif not target:
                    row["status"] = "ERRO: pasta sem personagem/voz de destino"
                else:
                    code = code_of(stem, target, allowed)
                    if not code:
                        row["status"] = "ERRO: código da fala não reconhecido"
                    else:
                        dst = os.path.join(game, "assets", "audio", "voices", target, "%s_%s.ogg" % (target, code))
                        row.update({"code": code, "dst": dst})
                        if os.path.exists(dst) and os.path.getmtime(dst) >= os.path.getmtime(p) and not args["forcar"]:
                            row["status"] = "IGUAL (já importado; --forcar refaz)"
                        else:
                            row["status"] = "SUBSTITUI (antigo vai para o backup)" if os.path.exists(dst) else "NOVO"
                            if code not in profile:
                                row["status"] += " · fora do perfil da voz (o jogo não sorteia esta fala)"
                            plan["jobs"].append(row)
                info["files"].append(row)
        plan["folders"].append(info)
    plan["chars"], plan["voices"] = chars, voices
    return plan


def rivals_of(game: str, c: dict) -> list[str]:
    rid = c.get("rival_id", "")
    if not rid:
        return []
    d = os.path.join(game, "data", "rivals")
    return sorted(r for r in os.listdir(d) if r == rid or re.fullmatch(re.escape(rid) + r"_\d+", r))


def show(plan: dict, apply: bool) -> None:
    print("== Vozes por personagem (%s) ==" % ("APLICANDO" if apply else "só mostrando o que faria; use --aplicar"))
    for f in plan["folders"]:
        print("\n[%s] personagem=%s  voz de destino=%s  voz atual=%s  rivais=%s" % (
            f["folder"], f["character"] or "?", f["target"] or "?", f["voice_now"] or "(nenhuma)",
            ",".join(f["rivals"]) or "-"))
        for s in f["samples"]:
            print("   amostra do timbre (não importa): %s" % s)
        if not f["files"]:
            print("   (sem pasta voz/ ou vazia: nada a importar)")
        for r in f["files"]:
            print("   %-28s -> %-30s %s" % (r["file"], os.path.basename(r.get("dst", "")) or "-", r["status"]))
    print("\nTotal a converter: %d arquivo(s)." % len(plan["jobs"]))


# ------------------------------------------------------------------------------------------------ aplicar
def local_tool(name: str, default: str) -> str:
    if os.environ.get(name):
        return os.environ[name]
    try:
        with open(os.path.join(ROOT, "tools", "env.sh"), encoding="utf-8") as f:
            m = re.search(r'%s="([^"]+)"' % name, f.read())
        if m:
            p = m.group(1)
            p = re.sub(r"^/([a-zA-Z])/", lambda k: k.group(1).upper() + ":/", p)
            return p
    except OSError:
        pass
    return default


def rel(p: str) -> str:
    try:
        return os.path.relpath(p, ROOT)
    except ValueError:
        return p


def set_line(path: str, key: str, value: str) -> bool:
    """Troca só a linha `key = "..."` (o resto do arquivo fica igual). False = não existia ou já era igual."""
    with open(path, encoding="utf-8") as f:
        txt = f.read()
    new, n = re.subn(r'^(%s = )&?"[^"]*"\s*$' % re.escape(key), lambda m: '%s"%s"' % (m.group(1), value), txt,
                     count=1, flags=re.M)
    if n == 0 or new == txt:
        return False
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(new)
    return True


def merge_durations(path: str, durs: dict) -> None:
    with open(path, encoding="utf-8") as f:
        txt = f.read()
    m = re.search(r"^audio_durations = \{(.*?)\}\s*$", txt, re.M | re.S)
    old = dict(re.findall(r'"([^"]+)":\s*([0-9.]+)', m.group(1))) if m else {}
    old = {k: float(v) for k, v in old.items()}
    old.update(durs)
    body = ",\n".join('"%s": %s' % (k, round(v, 3)) for k, v in sorted(old.items()))
    block = "audio_durations = {\n%s\n}" % body if old else "audio_durations = {}"
    txt = txt[:m.start()] + block + txt[m.end():] if m else txt.rstrip("\n") + "\n" + block + "\n"
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(txt if txt.endswith("\n") else txt + "\n")


def apply(plan: dict, args: dict) -> int:
    jobs = plan["jobs"]
    if not jobs:
        print("Nada a converter.")
        return 0
    stamp = datetime.date.today().isoformat()
    backup = os.path.join(os.path.dirname(args["jogo"]), "docs", "backup_vozes_%s" % stamp)
    for j in jobs:
        if os.path.exists(j["dst"]):
            bdir = os.path.join(backup, os.path.basename(os.path.dirname(j["dst"])))
            os.makedirs(bdir, exist_ok=True)
            shutil.copy2(j["dst"], os.path.join(bdir, os.path.basename(j["dst"])))
        os.makedirs(os.path.dirname(j["dst"]), exist_ok=True)
    tmp = tempfile.mkdtemp(prefix="vozes_t393_")
    jf, rf = os.path.join(tmp, "jobs.json"), os.path.join(tmp, "result.json")
    with open(jf, "w", encoding="utf-8") as f:
        json.dump([{"src": j["src"], "dst": j["dst"]} for j in jobs], f, ensure_ascii=False)
    blender = local_tool("BLENDER", "D:/Blender/blender.exe")
    cmd = [blender, "-b", "--factory-startup", "-P", os.path.join(ROOT, "tools", "voice_post.py"), "--", jf, rf]
    print("Convertendo %d arquivo(s) com o Blender..." % len(jobs))
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode != 0 or not os.path.exists(rf):
        print(r.stdout[-3000:], r.stderr[-3000:])
        print("ERRO na conversão (nada foi ligado).")
        return 1
    with open(rf, encoding="utf-8") as f:
        res = {os.path.normcase(os.path.abspath(x["dst"])): x for x in json.load(f)}
    links: list = []
    by_target: dict[str, dict] = {}
    for j in jobs:
        x = res.get(os.path.normcase(os.path.abspath(j["dst"])))
        if x:
            by_target.setdefault(os.path.basename(os.path.dirname(j["dst"])), {})[j["code"]] = float(x["dur"])
            print("  OK %s (%.2f s)" % (rel(j["dst"]), float(x["dur"])))
    if not args["sem_ligar"]:
        for f in plan["folders"]:
            t, cid = f["target"], f["character"]
            if t not in by_target or t == MECHANIC:
                continue
            v = plan["voices"].get(t)
            if v:
                merge_durations(v["_path"], by_target[t])
                set_line(v["_path"], "status", "pronta")
            c = plan["chars"].get(cid)
            if c and set_line(c["_path"], "voice_id", t):
                links.append({"character": cid, "old": f["voice_now"], "new": t})
            for rid in f["rivals"]:
                rp = os.path.join(args["jogo"], "data", "rivals", rid, "rival.tres")
                old = tres_fields(rp).get("voice", "")
                if set_line(rp, "voice", t):
                    links.append({"rival": rid, "old": old, "new": t})
        if links:
            os.makedirs(backup, exist_ok=True)
            lf = os.path.join(backup, "ligacoes.json")
            prev = json.load(open(lf, encoding="utf-8")) if os.path.exists(lf) else []
            with open(lf, "w", encoding="utf-8") as fh:
                json.dump(prev + links, fh, ensure_ascii=False, indent=1)
            for k in links:
                print("  LIGOU %s: %s -> %s (a antiga continua no banco)" % (k.get("character") or k.get("rival"),
                                                                            k["old"] or "(nenhuma)", k["new"]))
    godot = local_tool("GODOT", "D:/DEV/Godot/Godot_v4.7.2-stable_win64.exe")
    if os.path.exists(godot) and os.path.exists(os.path.join(args["jogo"], "project.godot")):
        subprocess.run([godot, "--headless", "--path", args["jogo"], "--import"], capture_output=True)
        print("Godot --import feito.")
    else:
        print("Rode: godot --headless --path game --import")
    return 0


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, ValueError):
        pass
    a = sys.argv[1:]

    def opt(name: str, default: str) -> str:
        return a[a.index(name) + 1] if name in a and a.index(name) + 1 < len(a) else default

    args = {"aplicar": "--aplicar" in a, "forcar": "--forcar" in a, "sem_ligar": "--sem-ligar" in a,
            "so": opt("--so", ""), "jogo": os.path.abspath(opt("--jogo", os.path.join(ROOT, "game"))),
            "personagens": os.path.abspath(opt("--personagens", os.path.join(ROOT, "docs", "Personagens")))}
    plan = build_plan(args)
    show(plan, args["aplicar"])
    return apply(plan, args) if args["aplicar"] else 0


if __name__ == "__main__":
    sys.exit(main())
