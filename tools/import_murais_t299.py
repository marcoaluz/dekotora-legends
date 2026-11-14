"""T-299: importa as imagens do Marco de docs/Murais para o jogo (murais, traseiras e tetos), REEXECUTAVEL.

Uso (raiz do projeto, Python do sistema):
  python -I tools/import_murais_t299.py [--scan] [--force] [--no-build] [--no-godot] [--sheet PASTA_ABS]
  --scan      so relata: o que ja esta no jogo, o que e duplicado, o que e de outra tarefa e o que e NOVO
  --force     regera todas as texturas (sem isso: so as imagens novas ou que mudaram; md5 guardado em
              game/assets/vehicles/dekotora/paint_t299/fontes.json)
  --no-build  nao chama o Blender; --no-godot nao reimporta as texturas no Godot
  --sheet     folhas de revisao dos recortes (recortes_<grupo>.jpg) nessa pasta
Passos: (1) varre docs/Murais e (T-397) cada docs/Personagens/<nome>/Pintura do caminhão (md5: copia repetida e
ignorada); (2) Blender gera a textura + emissao das imagens da
tabela que faltam (`blender/scripts/build_t299_murais.py`); (3) catalogo (`catalog.json`, fit "paint", recortes
`crop`), .tres e nome pt-BR de TODAS as pecas da tabela (idempotente; peca que ja existe so e atualizada);
(4) `tools/import_textures_3d.sh` (VRAM + mipmaps). Miniaturas da garagem: o comando sai no fim (precisa de janela).
Imagem nova que nao esta na tabela: o script lista com tamanho e sugestao; o Claude escolhe rosto/lado/brilho em
`blender/scripts/lib/t299_murais.py` (SOURCES + PIECES) e roda de novo.
"""
import hashlib
import json
import os
import struct
import subprocess
import sys
import unicodedata

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, ".."))
sys.path.insert(0, os.path.join(ROOT, "blender", "scripts"))
from lib import t299_murais as T  # noqa: E402

GAME = os.path.join(ROOT, "game")
CATALOG = os.path.join(GAME, "assets", "vehicles", "dekotora", "catalog.json")
I18N = os.path.join(GAME, "data", "i18n", "pt-BR.json")
I18N_EN = os.path.join(GAME, "data", "i18n", "en.json")
PARTS = os.path.join(GAME, "data", "parts")
EXTS = (".png", ".jpg", ".jpeg")
SLOT = {"mural": ("mural", "mural_r", "mural_l", "SOCKET_mural_r", "SOCKET_mural_l", 'left", "right'),
        "rear": ("rear_paint", "rear_paint", None, "SOCKET_rear_paint", None, "rear"),
        "roof": ("roof_paint", "roof_paint", None, "SOCKET_roof_paint", None, "roof")}
COMPAT = {"mural": "baús fechados, caçamba e tampas da graneleira/Lona verde (retângulo medido por caminhão: truck/sockets/*.json, rect)",
          "rear": "baús fechados, caçamba e tampa de trás da graneleira/Lona verde (retângulo medido por caminhão)",
          "roof": "só baú fechado (retângulo medido por caminhão: truck/sockets/*.json, rect)"}


try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")    # acentos no console do Windows
except (AttributeError, ValueError):
    pass


def say(*a):
    print(*a, flush=True)


def image_size(path):
    with open(path, "rb") as f:
        b = f.read()
    if b[:8] == b"\x89PNG\r\n\x1a\n":
        return struct.unpack(">II", b[16:24])
    i = 2
    while i < len(b) - 9:                               # JPEG: procura o quadro SOF
        if b[i] != 0xFF:
            i += 1
            continue
        m = b[i + 1]
        if m in (0xC0, 0xC1, 0xC2):
            h, w = struct.unpack(">HH", b[i + 5:i + 9])
            return w, h
        i += 2 + struct.unpack(">H", b[i + 2:i + 4])[0]
    raise ValueError("tamanho desconhecido: %s" % path)


def write_if_changed(path, text):
    """Grava so se mudou (reexecutar nao mexe em arquivo que outra tarefa esta editando). True se gravou."""
    if os.path.exists(path) and open(path, encoding="utf-8").read() == text:
        return False
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    return True


def md5(path):
    return hashlib.md5(open(path, "rb").read()).hexdigest()


def spec_hash(stem):
    """Muda quando a tabela daquela imagem muda (rosto, brilho, layout): a textura e regerada."""
    s = json.dumps(T.SOURCES[stem], sort_keys=True, ensure_ascii=True, default=str)
    if "compose" in T.SOURCES[stem]:                # T-337: a geometria da composicao tambem regera
        s += json.dumps(T.COMPOSE[T.SOURCES[stem]["compose"]], sort_keys=True)
    return hashlib.md5((s + json.dumps([T.MAX_W, T.MAX_H, T.EMIT_SCALE, T.DIM])).encode()).hexdigest()[:12]


# ------------------------------------------------------------------------------------------------ 1. varredura
def nfc(s):
    return unicodedata.normalize("NFC", s)


def scan_dirs():
    """docs/Murais e (T-397) cada docs/Personagens/<nome>/Pintura do caminhão (acento comparado em NFC; T-398: também
    "Pintura Caminhão", sem o "do", T.PERSON_PAINTS)."""
    out = [os.path.join(ROOT, T.SRC_DIR)]
    pdir = os.path.join(ROOT, T.PERSON_DIR)
    names = {nfc(n).lower() for n in getattr(T, "PERSON_PAINTS", (T.PERSON_PAINT,))}
    if os.path.isdir(pdir):
        for who in sorted(os.listdir(pdir)):
            d = os.path.join(pdir, who)
            if not os.path.isdir(d):
                continue
            for sub in sorted(os.listdir(d)):
                if nfc(sub).lower() in names and os.path.isdir(os.path.join(d, sub)):
                    out.append(os.path.join(d, sub))
    return out


def scan():
    murais = os.path.join(ROOT, T.SRC_DIR)
    by_src = {nfc(T.src_rel(k)): k for k in T.SOURCES}      # caminho a partir da raiz (T-337/T-397: `base` fora de docs/Murais)
    known_md5 = {}
    for stem, v in T.SOURCES.items():
        f = os.path.join(ROOT, T.src_rel(stem))
        if os.path.exists(f):
            known_md5[md5(f)] = stem
    rep = {"tabela": [], "duplicada": [], "outra": [], "nova": [], "faltando": []}
    for base in scan_dirs():
        for d, _dirs, files in os.walk(base):
            for name in sorted(files):
                _scan_file(rep, murais, base, os.path.join(d, name), by_src, known_md5)
    for stem, v in T.SOURCES.items():
        if not os.path.exists(os.path.join(ROOT, T.src_rel(stem))):
            rep["faltando"].append((T.src_rel(stem), stem))
    return rep


def _scan_file(rep, murais, base, path, by_src, known_md5):
    """Classifica uma imagem: na tabela, copia repetida (md5), de outra tarefa ou nova."""
    if not path.lower().endswith(EXTS):
        return
    root_rel = nfc(os.path.relpath(path, ROOT).replace(os.sep, "/"))
    # docs/Murais: relativo a ela (como antes); pastas de personagem (T-397): a partir da raiz
    rel = os.path.relpath(path, base).replace(os.sep, "/") if base == murais else root_rel
    if root_rel in by_src:
        rep["tabela"].append((rel, by_src[root_rel]))
        return
    h = md5(path)
    if h in known_md5:
        rep["duplicada"].append((rel, known_md5[h]))
        return
    other = next((why for k, why in T.OTHER.items() if base == murais and (rel == k or rel.startswith(k))), "")
    if other:
        rep["outra"].append((rel, other))
        return
    w, hh = image_size(path)
    a = w / hh
    hint = ("mural (lateral) + traseira" if a >= 2.4 else "traseira + mural (faixa 3:1 do meio)" if a >= 1.3
            else "traseira" if a >= 0.8 else "teto (vertical)")
    if base != murais:                                  # T-397: caminhao de personagem (left/right/rear/top no nome)
        hint += "; personagem: copiar o bloco T-397 de lib/t299_murais.py (sem recorte nem espelho)"
    rep["nova"].append((rel, "%dx%d (%.2f:1) -> sugestão: %s" % (w, hh, a, hint)))


def print_scan(rep):
    labels = {"tabela": "na tabela (T-299/T-303/T-397)", "duplicada": "cópia repetida (mesmos bytes; ignorada)",
              "outra": "de outra tarefa (não mexo)", "nova": "NOVA (falta escolher rosto/lado/brilho na tabela)",
              "faltando": "na tabela mas o arquivo sumiu"}
    for k in ("tabela", "duplicada", "outra", "nova", "faltando"):
        if rep[k]:
            say("== %s: %d" % (labels[k], len(rep[k])))
            for a, b in rep[k]:
                say("   %s  ->  %s" % (a, b))


# ------------------------------------------------------------------------------------------------ 2. texturas
def out_of(stem):
    """Pasta da textura (T-303: cada tarefa na sua pasta, com o seu fontes.json)."""
    return os.path.join(ROOT, T.out_dir(stem))


def fontes_of(stem):
    return os.path.join(out_of(stem), "fontes.json")


def _load(fp):
    return json.load(open(fp, encoding="utf-8")) if os.path.exists(fp) else {}


def pending(force):
    out = []
    for stem, v in T.SOURCES.items():
        src = os.path.join(ROOT, T.src_rel(stem))
        if not os.path.exists(src):
            continue
        rec = _load(fontes_of(stem)).get(stem, {})
        o = out_of(stem)
        have = os.path.exists(os.path.join(o, stem + ".jpg")) and os.path.exists(os.path.join(o, stem + "_emit.png"))
        if force or not have or rec.get("md5") != md5(src) or rec.get("spec") != spec_hash(stem):
            out.append(stem)
    return out


def build(stems, sheet):
    blender = os.environ.get("BLENDER", r"D:\Blender\blender.exe")
    cmd = [blender, "-b", "--factory-startup", "-P", os.path.join(ROOT, "blender", "scripts", "build_t299_murais.py"),
           "--", "--only", ",".join(stems)]
    if sheet:
        cmd += ["--sheet", sheet]
    say("Blender:", len(stems), "imagem(ns):", ", ".join(stems))
    r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, encoding="utf-8", errors="replace")
    for ln in r.stdout.splitlines():
        if ln.startswith("[t299]") or "Error" in ln or "Traceback" in ln:
            say("  " + ln)
    if r.returncode != 0 or "[t299] OK" not in r.stdout:
        say(r.stdout[-3000:], r.stderr[-3000:])
        raise SystemExit("o build do Blender falhou")
    for fp in sorted({fontes_of(s) for s in stems}):
        old = _load(fp)
        for stem in stems:
            if fontes_of(stem) == fp:
                src = os.path.join(ROOT, T.src_rel(stem))
                old[stem] = {"src": T.SOURCES[stem]["src"], "md5": md5(src), "spec": spec_hash(stem)}
        with open(fp, "w", encoding="utf-8", newline="\n") as f:
            json.dump(dict(sorted(old.items())), f, ensure_ascii=False, indent=1)
            f.write("\n")


# ------------------------------------------------------------------------------------------------ 3. dados
def tres(pid, slot, zone, fame, price, pc=None):
    pc = pc or {}
    extra = ('reward_of = "%s"\n' % pc["reward_of"]) if pc.get("reward_of") else ""   # T-337: premio do chefe
    return f'''[gd_resource type="Resource" script_class="PartDef" format=3]

[ext_resource type="Script" path="res://scripts/data/part_def.gd" id="1_pd"]

[resource]
script = ExtResource("1_pd")
id = &"{pid}"
display_key = "part.{pid}"
slot = &"{slot}"
zones = PackedStringArray("{zone}")
weight_kg = 0.0
durability = 0.0
fame = {fame}
price = {price}
accessory_id = "{pid}"
rarity = &"{pc.get("rarity", "incomum")}"
fame_min = {pc.get("fame_min", 20)}
{extra}'''


def entry(pc):
    slot, sock, sock_l, mp, mp_l, _zone = SLOT[pc["kind"]]
    paint = {}
    for side, (stem, flip, cell) in T.sides(pc).items():
        src = os.path.join(ROOT, T.src_rel(stem))
        w, h = image_size(src)
        res = "res://" + T.out_dir(stem)[len("game/"):] + "/" + stem
        paint[side] = [dict({"tex": res + ".jpg", "emit": res + "_emit.png"}, **a)
                       for a in T.arts(pc["kind"], stem, flip, w, h, cell)]
    e = {"id": pc["id"], "name": pc["name"], "category": "paint", "model": "", "mount_point": mp, "mount_point_left": mp_l,
         "mirror_for_left": sock_l is not None, "dimensions_m": None, "triangles": 2, "compatibility": [COMPAT[pc["kind"]]],
         "materials_used": ["paint_art"], "materials_available": {}, "customizable": None, "license": T.SOURCES[T.sides(pc)["R"][0]].get("origin", T.ORIGIN),
         "fit_warnings": [], "tier": "oficina", "socket": sock, "fit": "paint", "group": pc.get("group", T.GROUP), "paint": paint,
         "t299": {"src": sorted({T.SOURCES[s]["src"] for s, _f, _c in T.sides(pc).values()}),
                  "task": pc.get("task", "T-299")}}
    if sock_l:
        e["socket_left"] = sock_l
    return e


def gen_data():
    cat = json.load(open(CATALOG, encoding="utf-8"))
    tr = json.load(open(I18N, encoding="utf-8"))
    tr_en = json.load(open(I18N_EN, encoding="utf-8"))
    idx = {x["id"]: i for i, x in enumerate(cat["accessories"])}
    new, upd = [], []
    tr_changed = False
    en_changed = False
    for pc in T.PIECES:
        stems = [s for s, _f, _c in T.sides(pc).values()]
        if not all(os.path.exists(os.path.join(out_of(s), s + ".jpg")) for s in stems):
            say("  pulei %s: falta a textura (%s)" % (pc["id"], ", ".join(stems)))
            continue
        e = entry(pc)
        if pc["id"] in idx:
            cat["accessories"][idx[pc["id"]]] = e
            upd.append(pc["id"])
        else:
            cat["accessories"].append(e)
            new.append(pc["id"])
        slot, _s, _sl, _mp, _mpl, zone = SLOT[pc["kind"]]
        price, fame = T.PRICE[pc["kind"]]
        price, fame = pc.get("price", price), pc.get("fame", fame)     # T-337: pecas do chefe com valor proprio
        write_if_changed(os.path.join(PARTS, pc["id"] + ".tres"), tres(pc["id"], slot, zone, fame, price, pc))
        if ("part." + pc["id"]) not in tr:          # T-337: so se faltar (a T-309 tirou os kanji de 4 nomes; nao desfazer)
            tr["part." + pc["id"]] = pc["name"]
            tr_changed = True
        if pc.get("name_en") and ("part." + pc["id"]) not in tr_en:   # T-397: nome em ingles na tabela (so se faltar)
            tr_en["part." + pc["id"]] = pc["name_en"]
            en_changed = True
    if write_if_changed(CATALOG, json.dumps(cat, ensure_ascii=False, indent=2)):
        say("  catalog.json gravado")
    if tr_changed:                                  # o pt-BR pode estar sendo editado por outra tarefa: so se faltar nome
        write_if_changed(I18N, json.dumps(tr, ensure_ascii=False, indent=1) + "\n")
        say("  pt-BR.json gravado")
    if en_changed:
        write_if_changed(I18N_EN, json.dumps(tr_en, ensure_ascii=False, indent=1) + "\n")
        say("  en.json gravado")
    return new, upd


def main():
    args = sys.argv[1:]
    rep = scan()
    print_scan(rep)
    if "--scan" in args:
        return
    sheet = args[args.index("--sheet") + 1] if "--sheet" in args else ""
    todo = pending("--force" in args)
    if todo and "--no-build" not in args:
        build(todo, sheet)
    elif not todo:
        say("texturas: nada novo (use --force para regerar)")
    new, upd = gen_data()
    say("dados: %d peça(s) nova(s), %d atualizada(s)" % (len(new), len(upd)))
    if new:
        say("   novas: " + ", ".join(new))
    if "--no-godot" not in args and (todo or new):
        dirs = sorted({T.out_dir(s) for s in T.SOURCES})
        r = subprocess.run(["bash", "tools/import_textures_3d.sh"] + dirs, cwd=ROOT, capture_output=True, text=True)
        say("  " + (r.stdout.strip().splitlines() or ["(import sem saída)"])[-1])
    if new:
        say("Miniaturas da garagem (janela, ~1 min):\n  godot --path game --resolution 640x400 -s res://tools_dev/make_thumbs_t271.gd"
            " -- --kind=parts --only=" + ",".join(new))
        say("  depois: godot --headless --path game --import e, nos .import NOVOS de assets/ui/thumbs/parts,"
            " compress/mode=1 e lossy_quality=0.85 (ver skill godot-dekotora)")
    if rep["nova"]:
        say("ATENÇÃO: %d imagem(ns) nova(s) fora da tabela (ver acima)." % len(rep["nova"]))


main()
