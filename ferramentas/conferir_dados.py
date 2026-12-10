#!/usr/bin/env python3
"""King James Bible (KJV) - Linux app 1.0: checks, verse by verse, that ui/dados/biblia.js is
identical to original/eng-kjv2006_vpl.txt (book, chapter, verse and text, byte by byte).
It reads the VPL again on its own (it does not reuse gerar_dados.py), and also checks:
  - the SHA-256 of the VPL (eBible.org file, not one byte changed);
  - 66 books, 1,189 chapters, 31,102 verses, 0 empty, 2,970 verses starting with "¶ ",
    14,241 verses with [square brackets];
  - the text the app shows (VPL text minus only the leading "¶ ") has no "¶" left;
  - book names, chapter counts and site folders equal to ferramentas/livros-urls.tsv (copy of the site's table).
Run (WSL, in the repository folder):  python3 -B ferramentas/conferir_dados.py
Last line: "RESULTADO: OK, iguales" (all equal) or "RESULTADO: FALLÓ" (failed).
"""
import hashlib
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
APP = os.path.dirname(AQUI)  # repository root
VPL = os.path.join(APP, "original", "eng-kjv2006_vpl.txt")
SHA_VPL = "68C5F764BF1C204868C3EB72592035C0947F057B608C2149DBFF765D8DDD86F6"
DADOS = os.path.join(APP, "ui", "dados", "biblia.js")
URLS_SITE = os.path.join(AQUI, "livros-urls.tsv")
TOTAL, CAPS, VAZIOS, PARAGRAFOS, COLCHETES = 31102, 1189, 0, 2970, 14241
PILCROW = "\u00b6 "


def main():
    erros = []
    with open(VPL, "rb") as fh:
        bruto = fh.read()
    sha = hashlib.sha256(bruto).hexdigest().upper()
    if sha != SHA_VPL:
        erros.append(f"VPL SHA-256 {sha} differs")
    vpl = []  # (code, chapter, verse, text) in file order
    for linha in bruto.decode("utf-8").splitlines():
        cod, resto = linha.split(" ", 1)
        ref, texto = resto.split(" ", 1)
        c, v = ref.split(":")
        vpl.append((cod, int(c), int(v), texto))

    with open(DADOS, "rb") as fh:
        js = fh.read().decode("utf-8")
    ini = js.index("window.BIBLIA = ") + len("window.BIBLIA = ")
    app = json.loads(js[ini:js.rindex(";")])["livros"]

    # Same order: book by book, chapter by chapter, verse by verse
    planos = [(lv, c + 1, v + 1, t) for lv in app for c, cap in enumerate(lv["c"]) for v, t in enumerate(cap)]
    if len(planos) != len(vpl):
        erros.append(f"verses: vpl={len(vpl)} app={len(planos)}")
    codigos = []
    for (cod, c, v, t), (lv, ca, va, ta) in zip(vpl, planos):
        if not codigos or codigos[-1][0] != cod:
            codigos.append((cod, lv["n"]))
        if (c, v) != (ca, va) or t != ta:
            erros.append(f"{cod} {c}:{v} differs in the app ({lv['n']} {ca}:{va})")
    mostrado = [t[len(PILCROW):] if t.startswith(PILCROW) else t for _, _, _, t in vpl]
    vazios = sum(1 for t in mostrado if not t.strip())
    paragrafos = sum(1 for _, _, _, t in vpl if t.startswith(PILCROW))
    colchetes = sum(1 for t in mostrado if "[" in t)
    sobra = sum(1 for t in mostrado if "\u00b6" in t)
    if sobra:
        erros.append(f"{sobra} verses would still show a ¶")
    caps = sum(len(l["c"]) for l in app)

    # Names, chapters and folders equal to the site
    with open(URLS_SITE, encoding="utf-8") as fh:
        linhas = fh.read().splitlines()[1:]
    if len(linhas) != 66 or len(app) != 66 or len(codigos) != 66:
        erros.append(f"books: tsv={len(linhas)} app={len(app)} vpl={len(codigos)}")
    for i, ln in enumerate(linhas[:66]):
        col = ln.split("\t")
        if codigos[i][0] != col[0]:
            erros.append(f"order: vpl={codigos[i][0]} site={col[0]}")
        if app[i]["n"] != col[1]:
            erros.append(f"name: app={app[i]['n']} site={col[1]}")
        if app[i]["s"] != col[2].rstrip("/"):
            erros.append(f"folder: {app[i]['n']} app={app[i]['s']} site={col[2]}")
        if len(app[i]["c"]) != int(col[4]):
            erros.append(f"chapters: {app[i]['n']} app={len(app[i]['c'])} site={col[4]}")
    print(f"VPL SHA-256: {sha}")
    print(f"names, chapters and folders checked against the site: {len(linhas)} books")
    print(f"books={len(app)} chapters={caps} verses checked={len(vpl)} empty={vazios} "
          f"paragraph_starts={paragrafos} with_brackets={colchetes}")
    for e in erros[:30]:
        print("ERROR:", e)
    ok = (not erros and len(vpl) == TOTAL and caps == CAPS and vazios == VAZIOS
          and paragrafos == PARAGRAFOS and colchetes == COLCHETES)
    print("RESULTADO: OK, iguales" if ok else "RESULTADO: FALLÓ")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
