"""T-339: acrescenta o encaixe `cargo_sign` (placas no teto da carga, frente e trás) nos JSON de encaixe que já existem,
com a MESMA conta que o build_sockets.py usa (blender/scripts/lib/t339_cargo_sign.py), sem regerar os outros encaixes
(que levariam ~1 h de Blender e poderiam mudar por outros motivos).

Uso (raiz do projeto): python -I tools/gen_t339_sockets.py [--check]
  --check: só confere (sai com código 1 se algum JSON estiver diferente do que a conta daria).
Mantém o formato do build_sockets.py (indent=1, ensure_ascii=False, "\\n"). Determinístico e idempotente.
"""
import glob
import importlib.util
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOCK_DIR = os.path.join(ROOT, "game", "assets", "vehicles", "dekotora", "truck", "sockets")
LIB = os.path.join(ROOT, "blender", "scripts", "lib", "t339_cargo_sign.py")


def _lib():
    spec = importlib.util.spec_from_file_location("t339_cargo_sign", LIB)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def main() -> int:
    check = "--check" in sys.argv[1:]
    T339 = _lib()
    files = sorted(f for f in glob.glob(os.path.join(SOCK_DIR, "*.json")) if not f.endswith(".surf.json"))
    changed, with_sock = [], []
    for f in files:
        with open(f, encoding="utf-8") as fh:
            txt = fh.read()
        data = json.loads(txt)
        sk = data["sockets"]
        before = json.dumps(sk.get("cargo_sign"), sort_keys=True)
        T339.add(sk)
        after = json.dumps(sk.get("cargo_sign"), sort_keys=True)
        if "cargo_sign" in sk:
            s = sk["cargo_sign"]
            with_sock.append(os.path.basename(f))
            print(f"[t339] {os.path.basename(f)[15:-5]:22s} teto y {s['roof_y']:.3f} meia larg {s['half_w']:.3f}"
                  f" frente z {s['front'][2]:.3f} tras z {s['rear'][2]:.3f}")
        if before != after:
            changed.append(f)
            if not check:
                out = json.dumps(data, ensure_ascii=False, indent=1)
                with open(f, "w", encoding="utf-8", newline="\n") as fh:
                    fh.write(out)
    print(f"[t339] {len(with_sock)} caminhoes com o encaixe, {len(files) - len(with_sock)} sem (sem teto de bau);"
          f" {len(changed)} JSON {'diferentes' if check else 'gravados'}")
    return 1 if (check and changed) else 0


if __name__ == "__main__":
    sys.exit(main())
