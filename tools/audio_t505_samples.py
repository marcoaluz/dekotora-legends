"""T-505: medidas das amostras de cada cabine com os loops PROPRIOS (docs/audio_t505/cab_*.wav, tools/render_t505_audio.sh)
contra as da T-501 (docs/audio_t501/cab_*.wav: o som padrao com o ajuste por codigo, mesmo roteiro).

Uso (raiz do projeto):  "$BLENDER" -b -P tools/audio_t505_samples.py   (numpy do Python do Blender)
Grava docs/audio_t505/medidas.txt: por trecho (lenta, acelerando, soltando) volume, "centro" do som, grave (< 200 Hz) e
brilho (> 2 kHz), e a diferenca para a chata (o som padrao) e para a mesma cabine na T-501.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.argv = sys.argv[:1]
sys.path.insert(0, HERE)
import importlib.util  # noqa: E402

_spec = importlib.util.spec_from_file_location("m501", os.path.join(HERE, "audio_t501_measure.py"))
_src = open(os.path.join(HERE, "audio_t501_measure.py"), encoding="utf-8").read().replace("\nmain()\n", "\n")
m501 = importlib.util.module_from_spec(_spec)
exec(compile(_src, "audio_t501_measure.py", "exec"), m501.__dict__)

ROOT = os.path.dirname(HERE)
NEW = os.path.join(ROOT, "docs", "audio_t505")
OLD = os.path.join(ROOT, "docs", "audio_t501")
CABS = ["chata", "jac", "curta", "americana", "flat_wide", "flat_quad", "canter"]


def main():
    lines = ["T-505: amostras por cabine com os loops proprios (som real do jogo, modo el, 6 cil. turbina simples escape",
             "padrao; Canter = motor leve sem turbo). Refazer: \"$BLENDER\" -b -P tools/audio_t505_samples.py", "",
             "%-14s %-11s %7s %7s %7s %7s   %-44s %s" % ("cabine", "trecho", "RMS dB", "centro", "grave%", "brilho%",
                                                       "dif. p/ chata (padrao)", "dif. p/ a mesma cabine na T-501")]
    res = {}
    for cab in CABS:
        for tag, d in (("new", NEW), ("old", OLD)):
            p = os.path.join(d, "cab_%s.wav" % cab)
            if not os.path.exists(p):
                continue
            x, sr = m501.load(p)
            for seg, a, b in m501.SEGS:
                res[(tag, cab, seg)] = m501.stats(x[int(a * sr):int(b * sr)], sr)

    def diff(a, b):
        return "%+5.1f dB centro %+5d Hz grave %+5.1f brilho %+5.1f" % (a[0] - b[0], a[1] - b[1], 100 * (a[2] - b[2]), 100 * (a[3] - b[3]))
    for cab in CABS:
        for seg, _a, _b in m501.SEGS:
            r = res.get(("new", cab, seg))
            if r is None:
                lines.append("%-14s %-11s (falta o arquivo)" % (cab, seg))
                continue
            ch = res.get(("new", "chata", seg))
            old = res.get(("old", cab, seg))
            lines.append("%-14s %-11s %7.1f %7d %7.1f %7.1f   %-44s %s" % (
                cab, seg, r[0], r[1], 100 * r[2], 100 * r[3], diff(r, ch) if ch and cab != "chata" else "",
                diff(r, old) if old else ""))
        lines.append("")
    with open(os.path.join(NEW, "medidas.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("\n".join(lines))


main()
