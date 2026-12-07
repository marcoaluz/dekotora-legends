"""T-515: monta o trailer (PT/EN), a versao curta de 15 s, a vertical 9:16 e o poster a partir das gravacoes de video/raw/.

Uso (Git Bash, na raiz):  "$PY" -I tools/cinema/trailer.py titles|full|short|vertical|poster|qc|all [--lang pt|en] [--h 1080|1440]
  titles   letreiros PNG pelo Godot (fontes do jogo) em video/work/titles/<lang>_<WxH>/
  full     trailer de 75 s -> video/work/trailer-<lang>[-1440].mp4
  short    15 s -> video/work/trailer-<lang>-15s.mp4      vertical  20 s 1080x1920 -> video/work/trailer-<lang>-vertical.mp4
  poster   video/work/trailer-poster.webp (1280x720)       qc  folha (1 quadro/2 s), quadros pretos, volume, duracao
  t30      T-608: trailer de 30 s da corrida intensa -> video/work/trailer-30s-<lang>[-1440].mp4 (gravacoes s0N/v0N)
  qc --file ARQ.mp4   so esse arquivo
Roteiro: docs/TRAILER_ROTEIRO.md. Musica: f12_daichi (opcao A aprovada), som do jogo por baixo, -14 LUFS.
"""
import json
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RAW = os.path.join(ROOT, "video", "raw")
WORK = os.path.join(ROOT, "video", "work")
GODOT = os.environ.get("GODOT_EXE", r"D:\DEV\Godot\Godot_v4.7.2-stable_win64.exe")
FFMPEG = os.environ.get("FFMPEG", r"C:\Program Files\DownloadHelper CoApp\ffmpeg.exe")
MUSIC = os.path.join(ROOT, "game", "assets", "audio", "music", "f12_daichi.ogg")
FPS = 60
TITLES = "titles"          # T-608: o t30 usa video/work/titles_t608/ (nao reescreve os letreiros dos trailers antigos)

TEXT = {
    "pt": {"kanto": "AS ESTRADAS DE KANTŌ TÊM DONOS.", "lanes": "TRÊS FAIXAS. UM PRAZO.", "rain": "CHUVA, TÚNEL, PEDÁGIO.",
           "crash": "CADA BATIDA COBRA O SEU PREÇO.", "build": "MONTE O SEU DEKOTORA.", "bosses": "7 CHEFES. 12 FASES.",
           "multi": "MULTIPLAYER ENTRE CELULAR E PC.", "illus": "imagem ilustrativa", "freight": "FRETES POR TODO O KANTŌ.",
           "end": "Demo em desenvolvimento · Android e PC",
           "tight": "PASSE RENTE.", "replay": "REVEJA O MELHOR MOMENTO."},
    "en": {"kanto": "KANTŌ'S HIGHWAYS HAVE KINGS.", "lanes": "THREE LANES. ONE DEADLINE.", "rain": "RAIN, TUNNELS, TOLL GATES.",
           "crash": "EVERY CRASH HAS A PRICE.", "build": "BUILD YOUR DEKOTORA.", "bosses": "7 BOSSES. 12 STAGES.",
           "multi": "CROSS-PLAY BETWEEN PHONE AND PC.", "illus": "illustrative footage", "freight": "FREIGHT RUNS ACROSS KANTŌ.",
           "end": "Demo in development · Android & PC",
           "tight": "PASS IT CLOSE.", "replay": "RELIVE YOUR BEST MOMENT."},
}

# (fonte | "black", inicio s, duracao no trailer s, velocidade, letreiros [ids])  -> 75 s
FULL = [
    ("m01_menu_parada", 0.5, 5.0, 1.0, []),
    ("black", 0, 3.0, 1.0, ["kanto"]),
    ("a01_noite_costa", 0.0, 6.0, 1.0, ["lanes"]),
    ("a01_noite_costa", 5.0, 4.0, 1.0, []),
    ("a04_chuva_viaduto_tunel_semhud", 3.0, 4.0, 1.0, ["rain"]),
    ("a02_dia_montanha_semhud", 13.0, 2.0, 1.0, []),
    ("a01_noite_costa", 15.5, 5.0, 1.0, ["crash"]),
    ("g01_montagem", 0.0, 10.0, 2.0, ["build"]),
    ("g01_montagem", 23.5, 2.0, 1.0, []),
    ("black", 0, 3.0, 1.0, ["bosses"]),
    ("a07_duelo_chefe1", 5.5, 2.3, 1.0, []),
    ("a08_duelo_chefe5", 5.5, 2.3, 1.0, []),
    ("a09_duelo_daichi", 5.5, 2.3, 1.0, []),
    ("photo:boss-truck-01-n2", 0, 0.525, 1.0, []),
    ("photo:boss-truck-05-n2", 0, 0.525, 1.0, []),
    ("photo:boss-truck-06-n1", 0, 0.525, 1.0, []),
    ("photo:boss-truck-07-n1", 0, 0.525, 1.0, []),
    ("a09_duelo_daichi", 12.0, 6.0, 1.0, []),
    ("a10_quatro_caminhoes", 6.0, 5.0, 1.0, ["multi", "illus"]),
    ("m02_mercado_fretes", 2.0, 4.0, 1.0, ["freight"]),
    ("g01_montagem", 26.5, 5.0, 1.0, ["logo"]),
    ("black", 0, 2.0, 1.0, ["logo", "end"]),
]
# T-579: versao para o canal do YouTube e a ficha da Play: so o que a DEMO tem (sem Multiplayer, sem menu com Online/Loja)
CANAL = [
    ("a02_dia_montanha_semhud", 9.0, 5.0, 1.0, []),
    ("black", 0, 3.0, 1.0, ["kanto"]),
    ("a01_noite_costa", 0.0, 6.0, 1.0, ["lanes"]),
    ("a01_noite_costa", 5.0, 4.0, 1.0, []),
    ("a04_chuva_viaduto_tunel_semhud", 3.0, 4.0, 1.0, ["rain"]),
    ("a03_entardecer_ponte", 14.0, 2.0, 1.0, []),
    ("a01_noite_costa", 15.5, 5.0, 1.0, ["crash"]),
    ("g01_montagem", 0.0, 10.0, 2.0, ["build"]),
    ("g01_montagem", 23.5, 2.0, 1.0, []),
    ("black", 0, 3.0, 1.0, ["bosses"]),
    ("a07_duelo_chefe1", 5.5, 2.3, 1.0, []),
    ("a08_duelo_chefe5", 5.5, 2.3, 1.0, []),
    ("a09_duelo_daichi", 5.5, 2.3, 1.0, []),
    ("photo:boss-truck-01-n2", 0, 0.525, 1.0, []),
    ("photo:boss-truck-05-n2", 0, 0.525, 1.0, []),
    ("photo:boss-truck-06-n1", 0, 0.525, 1.0, []),
    ("photo:boss-truck-07-n1", 0, 0.525, 1.0, []),
    ("a09_duelo_daichi", 12.0, 6.0, 1.0, []),
    ("a11_frete_corrida", 12.5, 5.0, 1.0, []),
    ("m02_mercado_fretes", 2.0, 4.0, 1.0, ["freight"]),
    ("g01_montagem", 26.5, 5.0, 1.0, ["logo"]),
    ("black", 0, 2.0, 1.0, ["logo", "end"]),
]
SHORT = [
    ("m01_menu_parada", 0.5, 2.0, 1.0, []),
    ("a01_noite_costa", 0.5, 3.0, 1.0, ["lanes"]),
    ("a01_noite_costa", 16.0, 4.0, 1.0, ["crash"]),
    ("g01_montagem", 27.0, 3.0, 1.0, ["build"]),
    ("black", 0, 3.0, 1.0, ["logo", "end"]),
]
# T-608: 30 s da corrida intensa (6 interruptores ligados), gravacoes de 2026-12-06 em 1920x1080 (vitrine s0N + v0N)
# T-624: mesmas tomadas regravadas (_t623) com o caminhao do Marco, rivais arrumados e whoosh v2
T30 = [
    ("s06_largada_t623", 0.3, 3.0, 1.0, ["kanto"]),               # contagem e largada contra o Daichi (sem HUD)
    ("v01_duelo_sakura_t623", 5.0, 3.2, 1.0, []),                  # abertura do duelo: foto grande da Sakura Tachibana
    ("v02_duelo_tetsuji_t623", 5.4, 1.5, 1.0, []),                 # ... e do Tetsuji Tatsumi
    ("v04_duelo_daichi_t623", 5.2, 2.5, 1.0, []),                  # chefe 7 com o quadro ESTILO DO CHEFE
    ("s09_rente_rival_t623", 1.8, 2.3, 1.0, ["tight"]),            # T-624: a Sakura passa rente pela esquerda e corta para o mural do Marco
    ("s04_duelo_chuva_t623", 1.0, 3.5, 1.0, ["rain"]),             # duelo na chuva com a Reika Nakamura (vitrine)
    ("a04_chuva_viaduto_tunel_semhud_t623", 16.2, 2.5, 1.0, []),   # tunel na chuva
    ("s08_vacuo_transito_t623", 4.9, 3.0, 1.0, ["crash"]),         # T-624: o carro roxo bate ao lado (faisca e fumaca ~6,5 s) no vacuo
    ("v05_replay_t623", 30.5, 3.0, 1.0, ["replay"], {"crop": "912:513:0:400"}),   # o replay atras do resultado (so o lado esquerdo)
    ("g01_montagem", 27.0, 2.5, 1.0, ["build"]),
    ("black", 0, 3.0, 1.0, ["logo", "end"]),
]
VERTICAL = [
    ("a04_chuva_viaduto_tunel_semhud", 3.0, 4.0, 1.0, ["rain"]),
    ("a01_noite_costa_semhud", 15.5, 4.0, 1.0, ["crash"]),
    ("g01_montagem", 27.0, 4.0, 1.0, ["build"]),
    ("a09_duelo_daichi", 5.5, 4.0, 1.0, ["bosses"]),
    ("black", 0, 4.0, 1.0, ["logo", "end"]),
]


def ff(args):
    subprocess.run([FFMPEG, "-hide_banner", "-loglevel", "error", "-y"] + args, check=True)


def titles_dir(lang, w, h):
    return os.path.join(WORK, TITLES, "%s_%dx%d" % (lang, w, h))


def make_titles(lang, w, h):
    t = TEXT[lang]
    items = [{"id": k, "title": v, "pos": "center" if k in ("kanto", "bosses") else "low"} for k, v in t.items()
             if k not in ("illus", "end")]
    items.append({"id": "illus", "small": t["illus"]})
    items.append({"id": "logo", "title": "CHROME DYNASTY", "line": "TRUCK DEKOTORA", "pos": "center"})
    items.append({"id": "end", "line": t["end"], "pos": "low"})
    d = titles_dir(lang, w, h)
    os.makedirs(d, exist_ok=True)
    js = os.path.join(d, "titles.json")
    json.dump(items, open(js, "w", encoding="utf-8"), ensure_ascii=False)
    subprocess.run([GODOT, "--path", os.path.join(ROOT, "game"), "-s", "res://tools_dev/video_titles_t515.gd", "--",
                    "--json=" + js.replace("\\", "/"), "--out=" + d.replace("\\", "/"), "--w=%d" % w, "--h=%d" % h],
                   capture_output=True, text=True)
    print("LETREIROS", d, len([f for f in os.listdir(d) if f.endswith(".png")]))


def segment(i, seg, lang, w, h, vertical, tmp):
    src, start, dur, speed, tids = seg[:5]
    opts = seg[5] if len(seg) > 5 else {}        # T-608: {"crop": "w:h:x:y"} recorta a gravacao antes de escalar
    out = os.path.join(tmp, "s%02d.mkv" % i)
    if "--reuse" in sys.argv and os.path.exists(out):
        return out
    if vertical:
        geo = "crop=ih*9/16:ih,scale=%d:%d:flags=lanczos" % (w, h)
    else:
        geo = "scale=%d:%d:force_original_aspect_ratio=increase:flags=lanczos,crop=%d:%d" % (w, h, w, h)
    if src == "black":
        inp = ["-f", "lavfi", "-i", "color=c=0x07080c:s=%dx%d:r=%d:d=%.3f" % (w, h, FPS, dur),
               "-f", "lavfi", "-i", "anullsrc=r=48000:cl=stereo"]
        vchain = "[0:v]format=yuv420p"
        achain = "[1:a]atrim=0:%.3f" % dur
    elif src.startswith("photo:"):
        p = os.path.join(ROOT, "video", "raw", "fotos_chefes", src[6:] + ".png")
        inp = ["-loop", "1", "-framerate", str(FPS), "-t", "%.3f" % dur, "-i", p, "-f", "lavfi", "-i", "anullsrc=r=48000:cl=stereo"]
        vchain = "[0:v]%s,format=yuv420p" % geo
        achain = "[1:a]atrim=0:%.3f" % dur
    else:
        p = os.path.join(RAW, src + ".avi")
        inp = ["-ss", "%.3f" % start, "-t", "%.3f" % (dur * speed), "-i", p]
        if opts.get("crop"):
            geo = "crop=%s,%s" % (opts["crop"], geo)
        vchain = "[0:v]setpts=PTS/%g,fps=%d,%s,format=yuv420p" % (speed, FPS, geo)
        achain = "[0:a]atempo=%g,aresample=48000" % speed if speed != 1.0 else "[0:a]aresample=48000"
    fc = vchain + "[v0]"
    last = "v0"
    extra = []
    for k, tid in enumerate(tids):
        extra += ["-i", os.path.join(titles_dir(lang, w, h), tid + ".png")]
        n = len([x for x in inp if x == "-i"]) + k
        fc += ";[%s][%d:v]overlay=0:0[v%d]" % (last, n, k + 1)
        last = "v%d" % (k + 1)
    fc += ";" + achain + ",apad,atrim=0:%.3f[a]" % dur
    ff(inp + extra + ["-filter_complex", fc, "-map", "[%s]" % last, "-map", "[a]", "-t", "%.3f" % dur,
                      "-c:v", "libx264", "-preset", "veryfast", "-crf", "12", "-r", str(FPS), "-c:a", "pcm_s16le", out])
    return out


def build(plan, lang, w, h, out, music_parts, vertical=False, tag="", game_vol=0.40):
    tmp = os.path.join(WORK, "tmp%s_%s_%dx%d" % (tag, lang, w, h))
    os.makedirs(tmp, exist_ok=True)
    segs = [segment(i, s, lang, w, h, vertical, tmp) for i, s in enumerate(plan)]
    lst = os.path.join(tmp, "list.txt")
    with open(lst, "w", encoding="utf-8") as f:
        for s in segs:
            f.write("file '%s'\n" % s.replace("\\", "/"))
    body = os.path.join(tmp, "body.mkv")
    ff(["-f", "concat", "-safe", "0", "-i", lst, "-c", "copy", body])
    total = sum(s[2] for s in plan)
    # musica: trechos de f12_daichi emendados com 1 s de fusao, saida suave nos 2,5 s finais
    n = len(music_parts)
    mf = ["[1:a]asplit=%d%s" % (n, "".join("[src%d]" % k for k in range(n)))] if n > 1 else ["[1:a]anull[src0]"]
    for k, (a, b) in enumerate(music_parts):
        mf.append("[src%d]atrim=%.3f:%.3f,asetpts=PTS-STARTPTS[m%d]" % (k, a, b, k))
    chain = "[m0]"
    for k in range(1, len(music_parts)):
        mf.append("%s[m%d]acrossfade=d=1.0[x%d]" % (chain, k, k))
        chain = "[x%d]" % k
    mf.append("%satrim=0:%.3f,afade=t=in:d=0.6,afade=t=out:st=%.3f:d=2.5,volume=1.0[mus]" % (chain, total, total - 2.5))
    mf.append("[0:a]volume=%.2f[game]" % game_vol)
    mf.append("[mus][game]amix=inputs=2:duration=first:normalize=0,loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000,aformat=channel_layouts=stereo[a]")
    ff(["-i", body, "-i", MUSIC, "-filter_complex", ";".join(mf), "-map", "0:v", "-map", "[a]",
        "-c:v", "libx264", "-preset", "slow", "-crf", "18", "-pix_fmt", "yuv420p", "-r", str(FPS),
        "-movflags", "+faststart", "-c:a", "aac", "-b:a", "192k", "-t", "%.3f" % total, out])
    print("PRONTO", out, "%.1f s" % total)


def qc(path):
    sheet = os.path.splitext(path)[0] + "_qc.png"
    subprocess.run([sys.executable, "-I", os.path.join(ROOT, "tools", "cinema", "sheet.py"), path, "--every", "2",
                    "--cols", "6", "--w", "320", "--out", sheet])
    r = subprocess.run([FFMPEG, "-hide_banner", "-i", path, "-vf", "blackdetect=d=0.4:pix_th=0.06", "-af", "ebur128=peak=true",
                        "-f", "null", "-"], capture_output=True, text=True).stderr
    blacks = [l.split("]")[-1].strip() for l in r.splitlines() if "black_start" in l]
    summ = [l.strip() for l in r.splitlines()[-14:] if any(k in l for k in ("I:", "Peak:", "LRA:"))]
    print("QC", os.path.basename(path), "| pretos:", blacks or "nenhum", "|", " ".join(summ))


def main():
    a = sys.argv[1:]
    what = a[0] if a else "all"
    lang = a[a.index("--lang") + 1] if "--lang" in a else "pt"
    h = int(a[a.index("--h") + 1]) if "--h" in a else 1080
    w = h * 16 // 9
    os.makedirs(WORK, exist_ok=True)
    suf = "" if h == 1080 else "-%d" % h
    global TITLES
    if what in ("t30", "t30titles", "t30poster"):
        TITLES = "titles_t608"
    if what == "t30titles":
        make_titles(lang, w, h)
    if what in ("titles", "all"):
        make_titles(lang, w, h)
        make_titles(lang, 1080, 1920)
    if what in ("full", "all"):
        build(FULL, lang, w, h, os.path.join(WORK, "trailer-%s%s.mp4" % (lang, suf)), [(0.0, 8.5), (125.0, 193.0)])
    if what == "t30":
        build(T30, lang, w, h, os.path.join(WORK, "trailer-30s-%s%s.mp4" % (lang, suf)), [(171.0, 201.0)], tag="_t30",
              game_vol=0.55)
    if what == "canal":
        build(CANAL, lang, w, h, os.path.join(WORK, "trailer-canal-%s%s.mp4" % (lang, suf)), [(0.0, 8.5), (125.0, 193.0)], tag="_canal")
    if what in ("short", "all"):
        build(SHORT, lang, w, h, os.path.join(WORK, "trailer-%s-15s.mp4" % lang), [(185.0, 201.0)])
    if what in ("vertical", "all"):
        build(VERTICAL, lang, 1080, 1920, os.path.join(WORK, "trailer-%s-vertical.mp4" % lang), [(180.0, 201.0)], vertical=True)
    if what in ("poster", "all"):
        tmp = os.path.join(WORK, "poster.png")
        ff(["-ss", "29.0", "-i", os.path.join(RAW, "g01_montagem.avi"),
            "-i", os.path.join(titles_dir(lang, 1920, 1080), "logo.png"), "-frames:v", "1",
            "-filter_complex", "[0:v]scale=1920:1080:flags=lanczos[b];[b][1:v]overlay=0:0,scale=1280:720:flags=lanczos", tmp])
        ff(["-i", tmp, "-c:v", "libwebp", "-quality", "85", os.path.join(WORK, "trailer-poster.webp")])
        print("POSTER", os.path.join(WORK, "trailer-poster.webp"))
    if what == "t30poster":                       # T-608: poster do trailer de 30 s (passada rente com a Sakura + logo)
        tmp = os.path.join(WORK, "trailer-30s-poster.png")
        ff(["-ss", "4.3", "-i", os.path.join(RAW, "s09_rente_rival_t623.avi"),
            "-i", os.path.join(titles_dir(lang, 1920, 1080), "logo.png"), "-frames:v", "1",
            "-filter_complex", "[0:v]scale=1920:1080:flags=lanczos[b];[b][1:v]overlay=0:0", tmp])
        out = os.path.join(WORK, "trailer-30s-poster.webp")
        ff(["-i", tmp, "-vf", "scale=1280:720:flags=lanczos", "-c:v", "libwebp", "-quality", "85", out])
        print("POSTER", out)
    if what == "qc" and "--file" in a:
        qc(os.path.abspath(a[a.index("--file") + 1]))
    elif what == "qc":
        for f in sorted(os.listdir(WORK)):
            if f.startswith("trailer-") and f.endswith(".mp4"):
                qc(os.path.join(WORK, f))


if __name__ == "__main__":
    main()
