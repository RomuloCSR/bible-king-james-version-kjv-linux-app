#!/usr/bin/env python3
"""King James Bible (KJV) - Linux app 1.0: builds ui/dados/biblia.js.

Only source (read-only): original/eng-kjv2006_vpl.txt in this repository (eBible.org, one verse per line,
"GEN 1:1 text", 31,102 lines). The SHA-256 is checked first; if the file changed, the script stops.
Each verse is copied EXACTLY as in the file, including a leading "¶ " (2,970 verses): the reader
(ui/js/leitor.js) hides only that "¶ " and shows a small space above the verse.
Book names and site folders: ferramentas/livros_en.py (copy of the KJV site's scripts/livros_en.py).
Run (WSL, in the repository folder):  python3 -B ferramentas/gerar_dados.py
Expected: "books=66 chapters=1189 verses=31102 paragraph_starts=2970 empty=0".
Then run conferir_dados.py (it must say "RESULTADO: OK, iguales").
"""
import hashlib
import json
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
APP = os.path.dirname(AQUI)  # repository root
sys.path.insert(0, AQUI)
from livros_en import LIVROS, slug  # noqa: E402

VPL = os.path.join(APP, "original", "eng-kjv2006_vpl.txt")
SHA_VPL = "68C5F764BF1C204868C3EB72592035C0947F057B608C2149DBFF765D8DDD86F6"
SAIDA = os.path.join(APP, "ui", "dados", "biblia.js")
PILCROW = "\u00b6 "


def ler():
    with open(VPL, "rb") as fh:
        bruto = fh.read()
    if hashlib.sha256(bruto).hexdigest().upper() != SHA_VPL:
        sys.exit("original/eng-kjv2006_vpl.txt is not the eBible.org file (SHA-256 differs)")
    linhas = bruto.decode("utf-8").split("\n")
    if linhas and linhas[-1] == "":
        linhas.pop()
    if len(linhas) != 31102:
        sys.exit(f"expected 31102 lines, found {len(linhas)}")
    versos = {}
    for n, linha in enumerate(linhas, 1):
        m = re.match(r"^(\w{3}) (\d+):(\d+) (.*)$", linha)
        if not m:
            sys.exit(f"line {n} is not in the VPL format")
        cap = versos.setdefault(m.group(1), {}).setdefault(int(m.group(2)), {})
        cap[int(m.group(3))] = m.group(4)
    livros = []
    for _n, cod, nome, ref in LIVROS:
        caps = versos.pop(cod)
        if sorted(caps) != list(range(1, len(caps) + 1)):
            sys.exit(f"{cod}: missing chapters")
        lista = []
        for c in sorted(caps):
            vs = caps[c]
            if sorted(vs) != list(range(1, len(vs) + 1)):
                sys.exit(f"{cod} {c}: verses out of order")
            lista.append([vs[v] for v in sorted(vs)])
        # n = name on buttons, r = name in the chapter heading ("Psalm 23"), s = site folder
        livros.append({"n": nome, "r": ref, "s": slug(nome), "c": lista})
    if versos or len(livros) != 66:
        sys.exit("expected 66 books")
    return livros


def main():
    livros = ler()
    os.makedirs(os.path.dirname(SAIDA), exist_ok=True)
    partes = [json.dumps(l, ensure_ascii=False, separators=(",", ":")) for l in livros]
    texto = ("/* Holy Bible - King James Version (KJV). BUILT by ferramentas/gerar_dados.py\n"
             "   from original/eng-kjv2006_vpl.txt (eBible.org), text unchanged. Do not edit by hand. */\n"
             "window.BIBLIA = {\"livros\":[\n" + ",\n".join(partes) + "\n]};\n")
    with open(SAIDA, "wb") as fh:
        fh.write(texto.encode("utf-8"))
    todos = [v for l in livros for cap in l["c"] for v in cap]
    caps = sum(len(l["c"]) for l in livros)
    par = sum(1 for v in todos if v.startswith(PILCROW))
    vaz = sum(1 for v in todos if not v.strip())
    print(f"built {SAIDA}")
    print(f"books={len(livros)} chapters={caps} verses={len(todos)} paragraph_starts={par} empty={vaz}")


if __name__ == "__main__":
    main()
