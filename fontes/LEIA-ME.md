# fontes/ — all the sources of this app

The Bible text is in [`../original/`](../original): an exact copy of the eBible.org files, **not one byte changed**
(the same files as the KJV site, `bible-king-james-version-kjv/original/`).
`.gitattributes` has `original/** -text`, so git never changes their line endings.

## Where it was downloaded

| Item | Value |
|---|---|
| Publisher | eBible.org (text courtesy of the Crosswire Bible Society and eBible.org) |
| Bible page | https://ebible.org/find/details.php?id=eng-kjv2006 |
| Download | https://ebible.org/Scriptures/eng-kjv2006_vpl.zip |
| Download date | 2026-12-10 |
| Date inside the about file | 2026-11-15 |
| Edition | King James (Authorized) Version, standardized text of 1769, only the 66 books |
| License | Public Domain (see the UK note below) |

## The files

| File | Size | SHA-256 | What it contains |
|---|---|---|---|
| `original/eng-kjv2006_vpl.txt` | 4,490,049 bytes | `68C5F764BF1C204868C3EB72592035C0947F057B608C2149DBFF765D8DDD86F6` | one verse per line, `GEN 1:1 text`; UTF-8 without BOM; 31,102 lines, 66 books, 1,189 chapters, 0 empty verses; 14,241 lines with [square brackets]; 2,970 lines start with "¶ " |
| `original/eng-kjv2006_about.htm` | 2,169 bytes | `C34589858EED5EEF0AF7C613115D3CF511424818C43C76074F0E643E61E14F77` | eBible.org's description: edition, license, the UK note, credits |

Book codes of the VPL that differ from the usual ones: SOL (Song of Solomon), EZE, JOE, NAH, MAR, JOH, PHI, JAM, 1JO, 2JO, 3JO.

To check a file yourself: `sha256sum original/eng-kjv2006_vpl.txt` (Linux) or
`Get-FileHash original\eng-kjv2006_vpl.txt` (Windows PowerShell). The builder and the checker stop if it differs.

## How the app uses the text

- `ferramentas/gerar_dados.py` checks the SHA-256 and copies every verse, as it is, into `ui/dados/biblia.js`.
- `ferramentas/conferir_dados.py` reads the VPL again and compares all 31,102 verses with `biblia.js`, byte by byte.
- Words in [square brackets] stay exactly as in the file: they are words the translators added.
- Psalm titles stay joined to verse 1, as in the file.
- **The paragraph mark ¶ (pilcrow):** in the old 1769 text it marked where a new paragraph begins; it is not part of
  the Scripture. The screen (`ui/js/leitor.js`) removes only the leading "¶ " and shows a small space above the verse
  (CSS class `paragrafo`), the same rule as the site. `biblia.js` and the original file keep it.
- `ferramentas/teste-texto.html` (run by `testes.ps1`) opens all 1,189 chapters in the real screen and checks that each
  verse shown is the VPL text minus only that "¶ ", and that the 2,970 paragraph spaces are on the right verses.

## Other sources (not Bible text)

- Book names, VPL codes and site folders: `ferramentas/livros_en.py` and `ferramentas/livros-urls.tsv`, copies of
  `scripts/livros_en.py` and `_docs/livros-urls.tsv` of the KJV site (CC0).
- Icon: `ui/imagens/icone.png`, copy of `assets/imagens/icone.png` of the KJV site (CC0).
- Screen words: the KJV site (`_docs/textos-en.md`, `scripts/gerar_site.py`, `assets/js/site.js`).
- Screen, style and Linux window: made for the author's Bible apps (CC0), copied here so the app needs no other folder.

## Note on the United Kingdom

A royal letters patent covers only printing the KJV, or importing printed copies, in the United Kingdom.
It has no effect outside the UK, where the text is firmly in the public domain.
Source: eBible.org (`original/eng-kjv2006_about.htm`).
