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

## Files

| File | Purpose |
|---|---|
| `mpe-pdf` | Command wrapper that sets up the environment |
| `run.mjs` | Export script that calls crossnote |
| `global.css` | Font rules applied to the preview |
| `fonts.conf` | Fontconfig settings (font folder, hinting) |
| `setup.sh` | One-time installer |
