# Holy Bible · King James Version (KJV) — Linux Computer

**Version 12/2026 · Public Domain**

The whole Holy Bible, King James Version, on your Linux computer: 66 books, 1,189 chapters and 31,102 verses,
in the standardized text of 1769, exactly as in the source file. Free, no ads, works without internet.

## [🐧 Download for Linux](https://github.com/RomuloCSR/bible-king-james-version-kjv-linux-app/releases/latest/download/BibleKingJamesVersionKJV-Linux.tar.gz)

**Free • No ads • Works without internet • No password needed**

---

## Use it in 3 steps (Ubuntu 24.04 or newer)

1. Click **🐧 Download for Linux** above. The file `BibleKingJamesVersionKJV-Linux.tar.gz` is downloaded.
2. In the *Downloads* folder, right-click the file → **Extract Here**.
3. Open the folder `BibleKingJamesVersionKJV` and **double-click** **`bible-king-james-version-kjv`** (if it asks, choose **Run**).

**To put it in the applications menu (no password):** right-click `instalar-menu.sh` → **Run as a Program**.
Then look for "King James Bible (KJV)" in the menu.

### If it does not open

Linux may block a program downloaded from the internet. This is a normal precaution; it does not mean the program has a problem.

* If it says the file is not executable, open the Terminal inside the folder and run (only once):
  ```
  chmod +x bible-king-james-version-kjv instalar-menu.sh desinstalar.sh
  ```
* If it still does not open, a piece of the system is missing. In the Terminal (only once):
  ```
  sudo apt install -y libwebkit2gtk-4.1-0
  ```

**To remove it from the menu and the computer**, in the Terminal:

```
~/.local/share/bible-king-james-version-kjv-app/desinstalar.sh
```

**Send it to someone who needs it:** copy this link:

```
https://github.com/RomuloCSR/bible-king-james-version-kjv-linux-app/releases/latest/download/BibleKingJamesVersionKJV-Linux.tar.gz
```

## Is it safe?

Yes. The project is free, non-profit and open source: everything inside the program is on this page, so anyone can check it.
It asks for no password, collects no data and uses the internet only if you click a link in **About**
(GitHub, eBible.org or the site), which opens in your browser.

---

## Screens

| Home | John 3 (verse 16 marked) | About |
|---|---|---|
| ![Home: the 66 books, Old and New Testament](docs/screenshots/home.png) | ![John 3 with verse 16 marked; bottom bar Prev., A−, A+, Copy, Share, Next](docs/screenshots/john-3.png) | ![About: version, source, open project, how to report an error](docs/screenshots/about.png) |

Dark mode: [docs/screenshots/john-3-dark.png](docs/screenshots/john-3-dark.png)

## What the program does

* The 66 books, 1,189 chapters and 31,102 verses of the King James Version (standardized 1769 text). The words are exactly those of the source file: nothing was changed.
* Words in **[square brackets]** stay as in the file: they are words the translators added to make the English clear.
* **The paragraph mark ¶ (pilcrow):** in the old 1769 text it marked where a new paragraph begins. It is not part of the Scripture, so the app shows it only as a small space above the verse (2,970 verses).
* Click the Bible icon (or the title) at the top to go Home, the list of the books.
* Old and New Testament, books, chapters and verses. **‹ Prev.** and **Next ›** buttons, or the keyboard arrows.
* Larger or smaller text (**A−** and **A+**, or `Ctrl` `+` and `Ctrl` `−`).
* **Copy** and **Share** the chapter or only the marked verses (click a verse to mark it), with the link to the chapter on the site and the links to the apps.
* 4 colors (Original, Blue, Wine, Green) and light or dark mode.
* Remembers the last chapter read.
* Free, no ads, no sign-up, no data collected. Works without internet.

## Links

* Read online: [biblialivre.app.br/bible-king-james-version-kjv](https://www.biblialivre.app.br/bible-king-james-version-kjv/)
* Site project: [bible-king-james-version-kjv](https://github.com/RomuloCSR/bible-king-james-version-kjv)
* Android phone: [bible-king-james-version-kjv-android-app-apk](https://github.com/RomuloCSR/bible-king-james-version-kjv-android-app-apk)
* Windows computer: [bible-king-james-version-kjv-windows-app](https://github.com/RomuloCSR/bible-king-james-version-kjv-windows-app)
* Versions: [Releases](https://github.com/RomuloCSR/bible-king-james-version-kjv-linux-app/releases) tab

Found an error? Please report it only on GitHub, in the [Issues](https://github.com/RomuloCSR/bible-king-james-version-kjv-linux-app/issues) tab.
Voluntary donations to the ministry via PayPal: `rocosari@gmail.com`

---

## For developers

Everything the program needs is in this repository. Nothing reads folders outside it.
Some names are in Portuguese, as in the author's other projects: `ferramentas` = tools, `fontes` = sources,
`gerar` = build, `conferir` = check, `compilar` = compile, `empacotar` = package, `instalar` = install,
`desinstalar` = uninstall, `testar`/`testes` = test/tests, `livros` = books, `dados` = data.

| Folder / file | What it is |
|---|---|
| [original/](original) | the eBible.org source files, exact copy (not one byte changed; `.gitattributes` keeps git from touching them) |
| [fontes/LEIA-ME.md](fontes/LEIA-ME.md) | all sources: links, download date, SHA-256, license, how the app shows the text |
| `ui/` | the screen (HTML, CSS and JavaScript). `ui/dados/biblia.js` is built by a script: do not edit it by hand |
| `ui/js/leitor.js` | the reader: books, chapters, Copy/Share, colors, mode, remembers the chapter (keys `kjv-app-*`) |
| `ferramentas/livros_en.py` / `livros-urls.tsv` | book names, VPL codes and site folders (copies from the KJV site) |
| `ferramentas/gerar_dados.py` / `conferir_dados.py` | build and check `ui/dados/biblia.js` against the VPL |
| `ferramentas/testes.ps1` + `teste-*.html` | Copy text, remember the chapter, all 1,189 chapters on screen, Home, forbidden words |
| `ferramentas/gerar-icones.ps1` | `linux/bible-king-james-version-kjv.png` from `ui/imagens/icone.png` (the KJV site icon, 256 px) |
| `linux/src/app_linux.c` | the Linux window (GTK 3 + WebKitGTK 4.1) |
| `linux/compilar.sh` / `empacotar.sh` | build the program `bible-king-james-version-kjv` and the `.tar.gz` |
| `linux/instalar-menu.sh` / `desinstalar.sh` | go inside the package: add and remove the app from the menu (no sudo) |
| `linux/testar-wslg.sh` | opens the packaged program in WSLg, saves a screenshot of each screen, tests install/remove |
| `docs/screenshots/` | the screenshots shown above |
| [CONTRIBUTING.md](CONTRIBUTING.md) / `.github/ISSUE_TEMPLATE/` | how to report an error or suggest a change |

### Build and test, step by step

Requirements: Windows with WSL Ubuntu (or a Linux computer for steps 1 to 3) with
`sudo apt install -y build-essential pkg-config libwebkit2gtk-4.1-dev python3`; Microsoft Edge for step 4.
Run the commands in PowerShell, in the repository folder:

| Step | Command | What it does | Expected |
|---|---|---|---|
| 1 | `wsl -e python3 -B ferramentas/gerar_dados.py` | checks the SHA-256 of the VPL, then builds `ui/dados/biblia.js` (text copied as it is) | `books=66 chapters=1189 verses=31102 paragraph_starts=2970 empty=0` |
| 2 | `wsl -e python3 -B ferramentas/conferir_dados.py` | reads the VPL again and compares all 31,102 verses with `biblia.js`, byte by byte; names and folders with the site | `RESULTADO: OK, iguales` |
| 3 | `wsl -e bash linux/empacotar.sh` | compiles and makes `release-1.0/BibleKingJamesVersionKJV-Linux.tar.gz` (outside git) | size and SHA-256 of the file |
| 4 | `wsl -e bash linux/testar-wslg.sh` | opens the program from the package on 11 screens (screenshots in `release-1.0/_capturas/`), tests the menu | `nothing missing`, `CAPTURA_OK` x11, `MENU_OK`, `REMOVE_OK` |
| 5 | `powershell -ExecutionPolicy Bypass -File ferramentas\testes.ps1` | headless Edge with its own profile (closes by itself): Copy text, remember, all chapters on screen, Home, forbidden words | every line `OK` and `Forbidden words ...: 0` |

The program saves the last chapter, text size, color and mode in `~/.local/share/bible-king-james-version-kjv`
(keys `kjv-app-*`); the menu install goes to `~/.local/share/bible-king-james-version-kjv-app/`.
App version 1.0 · text v.12/26.

**Change a screen text:** edit `ui/index.html` or `ui/js/leitor.js` with the same words as the site
(`_docs/textos-en.md` in the [site project](https://github.com/RomuloCSR/bible-king-james-version-kjv)), then run steps 3 to 5.
**The Bible text never changes** (see [CONTRIBUTING.md](CONTRIBUTING.md)).

## Where the text comes from

- Source: eBible.org, [King James (Authorized) Version](https://ebible.org/find/details.php?id=eng-kjv2006),
  file `eng-kjv2006_vpl.zip`, downloaded on 2026-12-10.
- `original/eng-kjv2006_vpl.txt` SHA-256: `68C5F764BF1C204868C3EB72592035C0947F057B608C2149DBFF765D8DDD86F6`.
- Details in [fontes/LEIA-ME.md](fontes/LEIA-ME.md).

## License

- **Bible text:** King James Version, public domain (source: eBible.org).
  **Note on the United Kingdom:** a royal letters patent there covers only printing the KJV, or importing printed copies, in the UK.
  It has no effect outside the UK, where the text is in the public domain.
  Source: the about file from eBible.org, kept in [original/eng-kjv2006_about.htm](original/eng-kjv2006_about.htm).
- **Code, screens and docs:** [CC0 1.0](LICENSE) (public domain). Anyone may copy, use, change and publish, without asking.
