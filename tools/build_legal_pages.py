"""T-535: turns docs/legal/{pt,en}/*.md into the site pages (site/.../legal/*.html) plus the credits page and the
THIRD_PARTY_NOTICES.txt shipped by the Windows installer. Standard library only.
T-542: also writes game/data/legal/credits.json (the same credits and notices, read by the game's "Créditos e
licenças" screen; *.json goes into every export, so the texts ship without any source code).

Usage (project root): python tools/build_legal_pages.py
Placeholders {{name}} come from docs/legal/dados.json; empty ones are highlighted. While revisado_por_advogado is false
every page carries the "draft" banner. Godot notices come from tools/installer/godot_notices.txt when it exists
(regenerate with tools/dump_godot_notices.gd).
"""
import html
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "docs", "legal")
SITE = os.path.join(ROOT, "site", "chrome-dynasty-site-v3", "chrome-dynasty-site")
OUT = os.path.join(SITE, "legal")
INSTALLER = os.path.join(ROOT, "tools", "installer")
GAME_CREDITS = os.path.join(ROOT, "game", "data", "legal", "credits.json")
PAGES = ["termos", "privacidade", "compras", "responsavel", "excluir-conta"]
NAMES = {
    "pt": {"termos": "Termos de Uso", "privacidade": "Privacidade", "compras": "Compras e VIP",
           "responsavel": "Responsáveis", "excluir-conta": "Excluir conta", "creditos": "Créditos"},
    "en": {"termos": "Terms of Use", "privacidade": "Privacy", "compras": "Purchases & VIP",
           "responsavel": "Guardians", "excluir-conta": "Delete account", "creditos": "Credits"},
}
BANNER = {"pt": "MINUTA: aguardando revisão de advogado. Este texto ainda pode mudar.",
          "en": "DRAFT: pending legal review. This text may still change."}

CSS = """:root{color-scheme:dark}*{box-sizing:border-box}
body{margin:0;background:#07080c;color:#e9eef5;font:17px/1.6 "Barlow Semi Condensed","Segoe UI",Roboto,system-ui,sans-serif}
header,main,footer{max-width:860px;margin:0 auto;padding:18px 16px}
nav{display:flex;flex-wrap:wrap;gap:8px 16px;font-size:.95rem}
a{color:#21e6ff}a:hover{color:#fff1b8}
h1,h2{font-family:"Saira Extra Condensed","Arial Narrow",Impact,sans-serif;letter-spacing:.03em;line-height:1.15}
h1{color:#f5cc5a;font-size:2.3rem;margin:.4em 0}h2{color:#fff;font-size:1.45rem;margin:1.6em 0 .4em}
.draft{background:#ffb347;color:#07080c;font-weight:700;padding:10px 14px;border-radius:5px}
mark{background:#ffe14d;color:#000;padding:0 4px;border-radius:3px}
table{width:100%;border-collapse:collapse;font-size:.95rem;display:block;overflow-x:auto}
th,td{border:1px solid #2d3754;padding:8px 10px;text-align:left;vertical-align:top}th{background:#14234a}
blockquote{margin:0;padding:10px 16px;border-left:4px solid #f5cc5a;background:#0b1222}
pre{white-space:pre-wrap;background:#0b1222;border:1px solid #2d3754;padding:12px;font-size:.8rem;overflow-wrap:anywhere}
footer{border-top:1px solid #2d3754;color:#9aa3c0;font-size:.9rem}"""


def load_data():
    with open(os.path.join(SRC, "dados.json"), encoding="utf-8") as fh:
        return json.load(fh)


def inline(text, data, missing):
    """Escapes and applies links, bold and placeholders."""
    out = html.escape(text, quote=False)

    def link(match):
        url = match.group(2).replace('"', "%22")
        url = re.sub(r"\{\{email\}\}", data.get("email", ""), url)
        return '<a href="%s">%s</a>' % (url, match.group(1))

    # the e-mail inside a mailto link is filled before the visible placeholders
    out = re.sub(r"\[([^\]]+)\]\(((?:[^()\s]|\{\{\w+\}\})+)\)", link, out)
    out = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", out)

    def fill(match):
        key = match.group(1)
        value = str(data.get(key, "")).strip()
        if value:
            return html.escape(value)
        missing.add(key)
        return "<mark>[preencher: %s]</mark>" % key

    return re.sub(r"\{\{(\w+)\}\}", fill, out)


def markdown(text, data, missing):
    """Small subset: # and ##, paragraphs, - and 1. lists, > quotes, | tables."""
    out, lines, i = [], text.split("\n"), 0
    while i < len(lines):
        line = lines[i].rstrip()
        if not line:
            i += 1
        elif line.startswith("#"):
            level = len(line) - len(line.lstrip("#"))
            out.append("<h%d>%s</h%d>" % (level, inline(line[level:].strip(), data, missing), level))
            i += 1
        elif line.startswith("|"):
            rows = []
            while i < len(lines) and lines[i].startswith("|"):
                cells = [c.strip() for c in lines[i].strip().strip("|").split("|")]
                if not all(set(c) <= set("-: ") for c in cells):
                    rows.append(cells)
                i += 1
            head = "".join("<th>%s</th>" % inline(c, data, missing) for c in rows[0])
            body = "".join("<tr>%s</tr>" % "".join("<td>%s</td>" % inline(c, data, missing) for c in r) for r in rows[1:])
            out.append("<table><thead><tr>%s</tr></thead><tbody>%s</tbody></table>" % (head, body))
        elif re.match(r"(- |\d+\. )", line):
            tag = "ul" if line.startswith("- ") else "ol"
            items = []
            while i < len(lines) and re.match(r"(- |\d+\. )", lines[i]):
                items.append("<li>%s</li>" % inline(re.sub(r"^(- |\d+\. )", "", lines[i].rstrip()), data, missing))
                i += 1
            out.append("<%s>%s</%s>" % (tag, "".join(items), tag))
        elif line.startswith(">"):
            out.append("<blockquote><p>%s</p></blockquote>" % inline(line.lstrip("> "), data, missing))
            i += 1
        else:
            out.append("<p>%s</p>" % inline(line, data, missing))
            i += 1
    return "\n".join(out)


def file_name(page, lang):
    return page + ("-en" if lang == "en" and page != "creditos" else "") + ".html"


def page_html(page, lang, title, body, data):
    other = "en" if lang == "pt" else "pt"
    nav = ['<a href="../index.html">%s</a>' % ("Voltar ao jogo" if lang == "pt" else "Back to the game")]
    nav += ['<a href="%s">%s</a>' % (file_name(p, lang), NAMES[lang][p]) for p in PAGES + ["creditos"]]
    if page != "creditos":
        nav.append('<a href="%s" lang="%s">%s</a>' % (file_name(page, other), other, "English" if lang == "pt" else "Português"))
    banner = "" if data.get("revisado_por_advogado") else '<p class="draft">%s</p>' % BANNER[lang]
    robots = "" if data.get("revisado_por_advogado") else '<meta name="robots" content="noindex">\n'
    return """<!doctype html>
<html lang="%s">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
%s<title>%s - Chrome Dynasty: Truck Dekotora</title>
<link rel="icon" type="image/png" href="../a/favicon-64.png">
<link rel="stylesheet" href="../a/fonts/fonts.css">
<style>
%s
</style>
</head>
<body>
<header><nav>%s</nav>%s</header>
<main>
%s
</main>
<footer>Chrome Dynasty: Truck Dekotora</footer>
</body>
</html>
""" % ("pt-BR" if lang == "pt" else "en", robots, html.escape(title), CSS, "".join(nav), banner, body)


def read(path):
    with open(path, encoding="utf-8") as fh:
        return fh.read()


def write(path, text):
    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(text)


def credits():
    """Returns (html body, plain text notices, data for the game)."""
    fonts = os.path.join(ROOT, "game", "assets", "fonts")
    ofl = sorted(f for f in os.listdir(fonts) if f.endswith("OFL.txt"))
    intro = [
        "Motor: Godot Engine (licença MIT / MIT licence), godotengine.org.",
        "Fontes / fonts (SIL Open Font License 1.1): Rajdhani, Saira Extra Condensed, Barlow Semi Condensed, "
        "Share Tech Mono, Noto Sans JP, Yuji Syuku.",
        "Ícones / icons: Lucide (ISC), lucide.dev.",
        "Texturas CC0 / CC0 textures: Poly Haven (Rob Tuytel, Dario Barresi, Charlotte Baglioni), ambientCG.",
        "Sons de motor / engine sounds (CC0): Joseph Sardin, BigSoundBank.com.",
        "Arte de domínio público / public-domain art (CC0): The Metropolitan Museum of Art e Cleveland Museum of Art.",
        "Modelos 3D de bancos, licenciados e modificados / licensed and modified stock 3D models (CGTrader, Sketchfab "
        "e outros): Henry S, dany-sanchez, foad3d, T3STAR, illustros, Vladek, JoTrain The Aussie, entre outros.",
        "Ferramentas de criação com IA / AI creation tools: Suno (música), ElevenLabs (vozes e sons), Meshy (modelos).",
        "Personagens, empresas, placas e marcas do jogo são fictícios. / All characters, companies and brands are fictional.",
    ]
    isc = ("ISC License. Copyright (c) Lucide Contributors. Permission to use, copy, modify, and/or distribute this "
           "software for any purpose with or without fee is hereby granted, provided that the above copyright notice and "
           "this permission notice appear in all copies. THE SOFTWARE IS PROVIDED \"AS IS\" AND THE AUTHOR DISCLAIMS ALL "
           "WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO "
           "EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES "
           "WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER "
           "TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.")
    blocks = [("Lucide", isc)]
    blocks += [(name, read(os.path.join(fonts, name))) for name in ofl]
    godot = os.path.join(INSTALLER, "godot_notices.txt")
    if os.path.exists(godot):
        blocks.insert(0, ("Godot Engine", read(godot)))
    else:
        print("AVISO: falta tools/installer/godot_notices.txt (avisos do Godot)")
    body = "<h1>Créditos e licenças / Credits and licences</h1>\n<ul>%s</ul>\n" % "".join(
        "<li>%s</li>" % html.escape(t) for t in intro)
    body += "\n".join("<h2>%s</h2>\n<pre>%s</pre>" % (html.escape(n), html.escape(t)) for n, t in blocks)
    text = "Chrome Dynasty: Truck Dekotora - THIRD PARTY NOTICES\n\n" + "\n".join(intro)
    text += "".join("\n\n==== %s ====\n\n%s" % (n, t.strip()) for n, t in blocks) + "\n"
    game = {"_info": "T-542: gerado por tools/build_legal_pages.py (nao editar a mao).", "intro": intro,
            "notices": [{"name": n, "text": t.strip()} for n, t in blocks]}
    return body, text, game


def main():
    data = load_data()
    os.makedirs(OUT, exist_ok=True)
    missing = set()
    count = 0
    for lang in ("pt", "en"):
        for page in PAGES:
            body = markdown(read(os.path.join(SRC, lang, page + ".md")), data, missing)
            if "{{" in body:
                sys.exit("marcador nao trocado em %s/%s" % (lang, page))
            write(os.path.join(OUT, file_name(page, lang)), page_html(page, lang, NAMES[lang][page], body, data))
            count += 1
    body, notices, game = credits()
    write(os.path.join(OUT, "creditos.html"), page_html("creditos", "pt", "Créditos", body, data))
    write(os.path.join(INSTALLER, "THIRD_PARTY_NOTICES.txt"), notices)
    write(GAME_CREDITS, json.dumps(game, ensure_ascii=False, indent=1) + "\n")
    print("PAGINAS", count + 1, "em", OUT)
    print("FALTA PREENCHER:", ", ".join(sorted(missing)) or "nada")
    if data.get("revisado_por_advogado") and missing:
        sys.exit("ERRO: marcado como revisado mas ha campos vazios")


if __name__ == "__main__":
    main()
