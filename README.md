# sccj-2026sp

A Typst template package for SCCJ 2026 Spring Meeting abstracts.

日本コンピュータ化学会（SCCJ）2026 年春季大会の講演要旨を作成するための Typst テンプレート（非公式）です。

![](https://i.gyazo.com/85d2368b8d870af5322347e388e451ea.png)

## できること

- `typst init` で講演要旨のひな形をすぐに生成
- 著者・所属の表記を補助（発表者マーク、複数所属など）
- 単一図/複数図を `figs` で配置
- 参考文献の体裁を `ref` で統一

## 必要環境

- [Typst](https://typst.app/) 0.11 以上
- 日本語フォント（既定設定は `sccj_2026sp.typ` 内の `heading-fonts` / `text-fonts`）

## ローカルパッケージとしてインストールして使う

Typst は、パッケージを **データディレクトリ** 下の  
`{data-dir}/typst/packages/{namespace}/{name}/{version}/` に置くと import できます（[Typst Packages の README（Local packages）](https://github.com/typst/packages/blob/main/README.md)）。

`{data-dir}` の目安は次のとおりです。

| OS | 既定の `{data-dir}`（例） |
| --- | --- |
| Linux | `$XDG_DATA_HOME` があればそこ、なければ `~/.local/share` |
| macOS | `~/Library/Application Support` |
| Windows | `%APPDATA%`（例: `C:\Users\<ユーザー名>\AppData\Roaming`） |

実際のパスは環境で異なるため、`typst info` を実行し **Package path** を確認してください。

このリポジトリの **ルート一式**（`typst.toml`・`lib.typ`・`sccj_2026sp.typ`・`template/` など）を、次へコピーします。

`{data-dir}/typst/packages/local/sccj-2026sp/{version}/`

`version` は `typst.toml` の `[package].version`（現状 `0.1.0`）と一致させてください。`local` 名前空間に置くことで、`#import "@local/sccj-2026sp:0.1.0"` と `typst init "@local/sccj-2026sp:0.1.0"` の両方が動きます。

以下の `0.1.0` は、インストールしたバージョンに読み替えてください。

### Linux（Bash の例）

このリポジトリのルートで実行します。

```bash
VERSION=0.1.0
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/typst/packages/local/sccj-2026sp/$VERSION"
mkdir -p "$DEST"
rsync -a --exclude '.git' ./ "$DEST/"
```

### macOS（Bash / zsh の例）

このリポジトリのルートで実行します。

```bash
VERSION=0.1.0
DEST="$HOME/Library/Application Support/typst/packages/local/sccj-2026sp/$VERSION"
mkdir -p "$DEST"
rsync -a --exclude '.git' ./ "$DEST/"
```

### Windows（PowerShell の例）

このリポジトリのルートで実行します。

```powershell
$Version = "0.1.0"
$Dest = Join-Path $env:APPDATA "typst\packages\local\sccj-2026sp\$Version"
New-Item -ItemType Directory -Force -Path $Dest | Out-Null
Copy-Item -Path (Get-Item .).FullName\* -Destination $Dest -Recurse -Force
# .git を除外したい場合は robocopy などを利用してください。
```

### インストール後の手順（`typst init`）

1. 上記いずれかでパッケージを配置する。
2. 作業用の空ディレクトリで次を実行する。

```bash
typst init "@local/sccj-2026sp:0.1.0"
```

3. 生成されたディレクトリへ移動する。

```bash
cd sccj-2026sp
```

4. `main.typ` の次の項目を編集する。

- `number` - 講演番号（例: `"2P21"`）
- `title` - 講演タイトル
- `authors` - 著者配列（発表者は `author-presenter`）
- `affiliations` - 所属（`affil(番号, 内容)` を列挙）
- 本文（`scaffold` を使うか、`sec` / `refs` を手書き）

5. PDF を生成する。

```bash
typst compile main.typ
```

`main.pdf` が生成されます。編集中のプレビューは `typst watch main.typ` を利用できます。

## 使い方（既存 `.typ` から import）

`local` にインストール済みの場合の最小例です。

```typst
#import "@local/sccj-2026sp:0.1.0": *

#let m = meta(
  number: "2PXX",
  title: [講演タイトル],
  authors: [
    #author-presenter([発表者 氏名], 1),
    #author([共著者 氏名], "1,2"),
  ],
  affiliations: (
    affil(1, [千葉工業大学（〒275-0016 千葉県習志野市津田沼2-17-1）]),
    affil(2, [千葉電波大学（〒279-0031 千葉県浦安市舞浜1-1）]),
  ),
)

#show: abstract.with(..m)

#sec[緒言][
  ここに緒言を書く。
]

#sec[方法][
  ここに方法を書く。
]

#sec[結果・考察][
  ここに結果・考察を書く。
]

#refs[
  [1] #ref(
    authors: [Author, A.; Author, B.],
    journal: [J. Phys. Chem. C],
    year: 2024,
    volume: 128,
    issue: 12,
    pages: [5257-5270],
    doi: [10.1021/acs.jpcc.3c07183],
  )
]
```

## 主な API

- `meta(number:, title:, authors:, affiliations:)`
- `abstract(number:, title:, authors:, affiliations:, body)` または `#show: abstract.with(..m)`
- `sec(name, body)`
- `refs(body)`
- `author(name, idx, presenter: false)`, `author-presenter(name, idx)`
- `affil(idx, body)`
- `figs(items, labels: none, caption: [], gutter: 2mm, h: auto, w: 100%)`
- `ref(authors:, journal:, year:, volume:, issue:, pages:, doi:)`
- `scaffold(intro:, method:, result:, references:)`

## テンプレート固有の注意点

- 複数所属は `author([氏名], "1,2")` のように **文字列** で指定します。
- `figs` は 1 枚（文字列）でも複数枚（配列）でも利用できます。
- `labels: auto` は複数図に `(a), (b), ...` を自動付与します。
- フォント差で見た目が変わる場合は `sccj_2026sp.typ` の `heading-fonts` / `text-fonts` を調整してください。

## ライセンス

[LICENSE](LICENSE) を参照してください（MIT）。
