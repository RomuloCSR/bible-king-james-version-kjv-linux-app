# Contributing

Thank you for helping. This project exists to help people find salvation through faith in Jesus Christ,
and to give free tools to anyone who shares the Gospel.

## The one rule

**The Bible text never changes.** The app shows the King James Version exactly as in
`original/eng-kjv2006_vpl.txt` (eBible.org). We do not change spelling, fix "typos" in the text,
remove the [square brackets] or add notes. Pull requests that change the Bible text, the files in
`original/` or `ui/dados/biblia.js` by hand will be closed.

Pull requests are welcome only for **code and design**: layout, accessibility, the Linux window, scripts, tests, docs.

## Report an error

Open an issue in the [Issues](https://github.com/RomuloCSR/bible-king-james-version-kjv-linux-app/issues) tab and choose
**Bug report**. Write the book, chapter and verse (or the screen), what you expected and what you saw, and your Linux
(e.g. Ubuntu 24.04).

## Propose a change

1. Open an issue and choose **Suggestion**, so we can talk before you write code.
2. Fork the repository and create a branch.
3. Make the change in `ui/`, `linux/` or `ferramentas/`. Screen words must be the same as the site
   (`_docs/textos-en.md` in the site project).
4. Run the 5 steps of the README "For developers": the checker must say `RESULTADO: OK, iguales` and every test line `OK`.
5. Open a pull request saying what changed and why, with a screenshot for visual changes.

## Style

- Python 3 standard library only; plain JavaScript without libraries; C with GTK 3 + WebKitGTK 4.1.
- Short comments that say what a block does. Clear names. Every script starts with what it does and how to run it.
- No ads, no trackers, no internet access inside the app, no sign-up.

By contributing you agree that your contribution is released under [CC0 1.0](LICENSE) (public domain).
