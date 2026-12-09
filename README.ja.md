# mpe-pdf

WSL 用の Markdown → PDF コマンドラインツールです。VS Code 拡張機能 Markdown Preview Enhanced (MPE) と同じエンジン
([crossnote](https://github.com/shd101wyy/crossnote)) をヘッドレスで実行します。
出力は MPE の Export → Chrome (Puppeteer) → PDF と同じになります。

[English](README.md)

## 必要なもの

- WSL が使える Windows 環境 (フォントを `/mnt/c/Windows/Fonts` から読み込みます)
- Node.js 18 以上 (Node 22 で動作確認済み)
- Windows にインストールされた Noto Sans JP。
  [Google Fonts](https://fonts.google.com/noto/specimen/Noto+Sans+JP) から無料で入手できます。
  未インストールの場合、かなは別のフォントで表示されます。
- `libnss3` と `libnspr4` をダウンロードするための `apt` (未インストールの場合のみ。sudo は不要)

Microsoft のフォント (Microsoft YaHei、Arial など) はこのリポジトリに含まれていません。
Windows にインストール済みのものを使用します。

## セットアップ

```bash
git clone https://github.com/kalavinka123/mpe-pdf-converter.git
cd mpe-pdf-converter
./setup.sh
```

`setup.sh` は次の処理を行います。

1. バージョン固定された npm の依存パッケージをインストールします (`npm ci`)。
2. バージョン固定された Chrome headless shell を `browsers/` にダウンロードします。
3. システムに `libnss3` と `libnspr4` がない場合、`libs/` に展開します。
4. `mpe-pdf` を `~/.local/bin` にリンクします。このフォルダが `PATH` に含まれていることを確認してください。

## 使い方

```bash
mpe-pdf <file.md|dir> [さらに file や dir ...]
```

- ファイルを指定すると、そのファイルを変換します。
- ディレクトリを指定すると、直下の `*.md` をすべて変換します (サブフォルダは対象外)。
- PDF は各 `.md` ファイルと同じ場所に出力されます。既存の PDF は上書きされます。
- 1 つでも失敗したファイルがあると、終了コードは 1 になります。

## 注意事項

- 変換前に、PDF ビューアで該当の PDF を閉じてください。開いたままだと `EACCES` で失敗します。
- 使用している MPE の設定: `enableExtendedTableSyntax: true`、`codeBlockTheme: default.css`、
  `printBackground: true`。
- フォント: 英数字は Helvetica Neue、Helvetica、Segoe UI、Arial の順で使用します。かなは
  Noto Sans JP、それ以外の文字は Microsoft YaHei にフォールバックします。詳細は `global.css` と
  `fonts.conf` を参照してください。
- どの環境でも同じ出力になるよう、Chrome のバージョンは `setup.sh` で固定しています。

## ファイル一覧

| ファイル | 役割 |
|---|---|
| `mpe-pdf` | 環境を設定してエクスポートを実行するコマンド |
| `run.mjs` | crossnote を呼び出すエクスポートスクリプト |
| `global.css` | プレビューに適用するフォント設定 |
| `fonts.conf` | Fontconfig の設定 (フォントフォルダ、ヒンティング) |
| `setup.sh` | 初回セットアップ用スクリプト |
