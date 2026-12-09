# mpe-pdf

Command-line Markdown to PDF export for WSL. It runs the same engine
([crossnote](https://github.com/shd101wyy/crossnote)) as the VS Code extension
Markdown Preview Enhanced (MPE), headlessly. The output matches
MPE → Export → Chrome (Puppeteer) → PDF.

[日本語](README.ja.md)

## Requirements

- Windows with WSL (the tool reads fonts from `/mnt/c/Windows/Fonts`)
- Node.js 18 or later (tested with Node 22)
- Noto Sans JP installed in Windows. It is free from
  [Google Fonts](https://fonts.google.com/noto/specimen/Noto+Sans+JP).
  Without it, Japanese kana are rendered in a different font.
- `apt` access for downloading `libnss3` and `libnspr4`, only if they are
  not already installed (no sudo needed)

Microsoft fonts (such as Microsoft YaHei and Arial) are not included in this
repository. The tool uses the copies already installed in Windows.

## Setup

```bash
git clone https://github.com/kalavinka123/mpe-pdf-converter.git
cd mpe-pdf-converter
./setup.sh
```

`setup.sh` does the following:

1. Installs the pinned npm dependencies (`npm ci`).
2. Downloads the pinned Chrome headless shell into `browsers/`.
3. Unpacks `libnss3` and `libnspr4` into `libs/` if the system does not have them.
4. Links `mpe-pdf` into `~/.local/bin`. Make sure that folder is in your `PATH`.

## Usage

```bash
mpe-pdf <file.md|dir> [more files or dirs...]
```

- A file argument exports that file.
- A directory argument exports every `*.md` directly inside it (not subfolders).
- Each PDF is written next to its `.md` file. An existing PDF is overwritten.
- The exit code is 1 if any file fails.

## Notes

- Close the PDF in any viewer before exporting, or the export fails with `EACCES`.
- MPE settings used: `enableExtendedTableSyntax: true`, `codeBlockTheme: default.css`,
  `printBackground: true`.
- Fonts: Latin text uses Helvetica Neue, Helvetica, Segoe UI or Arial. Kana use
  Noto Sans JP. Other characters fall back to Microsoft YaHei. See `global.css`
  and `fonts.conf`.
- Chrome is pinned in `setup.sh` so that every machine produces the same output.

## Changing the Japanese font

By default, kana use Noto Sans JP and kanji use Microsoft YaHei, matching a
manual MPE export. To use a different font for all Japanese text, edit
`global.css` in your clone.

1. Find the exact family name of the font. The tool only sees fonts in
   `C:\Windows\Fonts`, so a font you installed yourself must be installed with
   "Install for all users".

   ```bash
   FONTCONFIG_FILE="$PWD/fonts.conf" fc-list : family | grep -iE 'meiryo|kyokasho'
   ```

   Use a name exactly as printed. Names that look similar, such as file names,
   do not work. For example, `UD Digi Kyokasho N-R` fails and
   `UD Digi Kyokasho N` works. If `fc-list` is missing, install it with
   `sudo apt install fontconfig`.

2. Replace the Japanese fonts on line 2 (normal text) of `global.css`.

   Meiryo:

   ```bash
   sed -i '2s/"KanaJP","Microsoft YaHei"/"Meiryo"/' global.css
   ```

   UD Digi Kyokasho N (a textbook handwriting style, easy to spot when testing):

   ```bash
   sed -i '2s/"KanaJP","Microsoft YaHei"/"UD Digi Kyokasho N"/' global.css
   ```

   To change Japanese text inside code as well, run the same command with `3s`
   instead of `2s`. Latin text keeps its fonts (Segoe UI or Arial, and Consolas
   for code), because they come earlier in the list.

3. Check that the line changed. If the text did not match, `sed` changes
   nothing and reports no error.

   ```bash
   sed -n 2p global.css
   ```

4. Export a test file and open the PDF in Acrobat Reader. File → Properties
   (Ctrl+D) → Fonts lists the fonts actually used.

To go back to the default fonts, run `git restore global.css`.

Notes:

- Different fonts change line and page breaks, so the PDF will no longer match
  a manual MPE export.
- An edited `global.css` can conflict with `git pull`. Run
  `git stash` before pulling and `git stash pop` after.

## Files

| File | Purpose |
|---|---|
| `mpe-pdf` | Command wrapper that sets up the environment |
| `run.mjs` | Export script that calls crossnote |
| `global.css` | Font rules applied to the preview |
| `fonts.conf` | Fontconfig settings (font folder, hinting) |
| `setup.sh` | One-time installer |
