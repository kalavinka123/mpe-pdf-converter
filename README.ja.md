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

## 日本語フォントの変更

デフォルトでは、手動の MPE エクスポートに合わせて、かなは Noto Sans JP、漢字は Microsoft YaHei を使用します。
日本語全体に別のフォントを使う場合は、クローンした `global.css` を編集します。

1. フォントの正確なファミリー名を確認します。このツールは `C:\Windows\Fonts` のフォントのみを参照します。
   自分でインストールしたフォントは「すべてのユーザーに対してインストール」でインストールしてください。

   ```bash
   FONTCONFIG_FILE="$PWD/fonts.conf" fc-list : family | grep -iE 'meiryo|kyokasho'
   ```

   表示された名前をそのまま使用してください。ファイル名など似た名前では動作しません。
   たとえば `UD Digi Kyokasho N-R` は使えず、`UD Digi Kyokasho N` は使えます。
   `fc-list` がない場合は `sudo apt install fontconfig` でインストールしてください。

2. `global.css` の 2 行目 (本文) の日本語フォントを置き換えます。

   メイリオ:

   ```bash
   sed -i '2s/"KanaJP","Microsoft YaHei"/"Meiryo"/' global.css
   ```

   UD デジタル 教科書体 N (手書き風の教科書体。テスト時に違いがすぐ分かります):

   ```bash
   sed -i '2s/"KanaJP","Microsoft YaHei"/"UD Digi Kyokasho N"/' global.css
   ```

   コード内の日本語も変更する場合は、`2s` を `3s` に変えて同じコマンドを実行します。
   英数字のフォント (Segoe UI または Arial、コードは Consolas) は、リストの前の方にあるため変わりません。

3. 行が変更されたことを確認します。文字列が一致しなかった場合、`sed` は何も変更せず、エラーも表示しません。

   ```bash
   sed -n 2p global.css
   ```

4. テストファイルをエクスポートし、PDF を Acrobat Reader で開きます。
   ファイル → プロパティ (Ctrl+D) → フォント で、実際に使用されたフォントを確認できます。

デフォルトのフォントに戻すには `git restore global.css` を実行します。

注意:

- フォントを変えると改行位置や改ページ位置が変わるため、手動の MPE エクスポートとは一致しなくなります。
- `global.css` を編集していると、`git pull` で競合することがあります。pull の前に `git stash`、後に `git stash pop` を実行してください。

## ファイル一覧

| ファイル | 役割 |
|---|---|
| `mpe-pdf` | 環境を設定してエクスポートを実行するコマンド |
| `run.mjs` | crossnote を呼び出すエクスポートスクリプト |
| `global.css` | プレビューに適用するフォント設定 |
| `fonts.conf` | Fontconfig の設定 (フォントフォルダ、ヒンティング) |
| `setup.sh` | 初回セットアップ用スクリプト |
