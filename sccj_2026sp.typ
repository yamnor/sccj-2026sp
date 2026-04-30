// SCCJ 2026 Spring Meeting abstract style for Typst
// Usage:
//   #import "sccj_2026sp.typ" as sccj
//   #let m = sccj.meta(
//     number: "2P21",
//     title: [計算化学による赤外スペクトルの予測],
//     // 著者間は半角カンマ + スペースで区切る (SCCJ 雛形に準拠)。
//     // 複数所属の著者は idx に文字列 "1,2" のように渡す。
//     authors: [#sccj.author-presenter([計算 好子], 1), #sccj.author([化学 一郎], "1,2")],
//     affiliations: (
//       sccj.affil(1, [計算大学工学部計算化学科(〒123-4567 東京都練馬区北 1-2-3)]),
//       sccj.affil(2, [計算化学研究所(〒321-7654 つくば市南 1-1-1)]),
//     ),
//   )
//   #show: sccj.abstract.with(..m)
//   #sccj.sec[緒言][本文...]
//   #sccj.sec[方法][本文...]
//   #sccj.sec[結果][本文...]
//   #sccj.refs[文献リスト...]
//   // 図は枚数に関わらず `figs` のみで指定する。
//   #sccj.figs("assets/one.png", h: 45mm, caption: [単一図の説明])
//   #sccj.figs(
//     ("assets/a.png", "assets/b.png"),
//     labels: auto,
//     h: 40mm,
//     caption: [比較図の説明],
//   )
//
// Note: figure は既定で中央寄せされる。個別に寄せを変えたい場合は
//       原稿側で `#align(left, figure(...))` のように上書きする。

#let heading-fonts = (
  "Noto Sans CJK JP",
  "YuGothic",
  "Hiragino Kaku Gothic ProN",
  "Arial",
)

#let text-fonts = (
  "Noto Serif CJK JP",
  "YuMincho",
  "Hiragino Mincho ProN",
)

#let meta(
  number: none,
  title: [],
  authors: [],
  affiliations: [],
) = (
  number: number,
  title: title,
  authors: authors,
  affiliations: affiliations,
)

#let format-affiliations(affiliations) = {
  if type(affiliations) == array {
    if affiliations.len() == 0 {
      []
    } else {
      stack(dir: ttb, spacing: 1em, ..affiliations)
    }
  } else {
    affiliations
  }
}

#let abstract(
  number: none,
  title: [],
  authors: [],
  affiliations: [],
  body,
) = [
  #set page(
    paper: "a4",
    margin: (top: 25mm, bottom: 25mm, left: 25mm, right: 25mm),
    numbering: none,
  )
  #set text(font: text-fonts, size: 10pt, lang: "ja")
  #set par(justify: true, first-line-indent: 1em, leading: 0.58em)
  #set figure(gap: 0.5em)
  #show figure: it => align(center, it)

  // Headings and header lines should be Gothic/Arial-like.
  #show strong: it => text(font: heading-fonts, weight: "bold", it)

  // 講演番号: 左上、Arial またはゴシック 14 pt 相当。
  #if number != none {
    text(font: heading-fonts, size: 14pt)[#number]
    v(0.5em)
  }

  #align(center)[
    #text(font: heading-fonts, size: 12.5pt, weight: "bold")[#title]
    #v(0.25em)

    #text(font: heading-fonts, size: 10.5pt)[#authors]
    #v(0.25em)

    #{
      set text(font: heading-fonts, size: 9.5pt)
      format-affiliations(affiliations)
    }
  ]

  #body
]

// Japanese section block: 【緒言】, 【方法】, 【結果】など。
#let sec(name, body) = {
  v(0.75em)
  set par(first-line-indent: 0em)
  strong[【#name】]
  parbreak()
  set par(justify: true, first-line-indent: 1em, leading: 0.58em)
  body
}

// References block. 章見出し (sec) と統一感を持たせるため太字ゴシック表記。
#let refs(body) = {
  v(0.75em)
  set par(first-line-indent: 0em)
  strong[参考文献]
  parbreak()
  set par(justify: true, first-line-indent: 0em, leading: 0.58em)
  body
}

// Explicit superscript marker for affiliation numbers.
#let aff-mark(idx) = text(size: 7pt, baseline: -0.45em)[#idx]

// Author helper for concise presenter/affiliation marker handling.
#let author(name, idx, presenter: false) = {
  if presenter {
    [○#name#aff-mark(idx)]
  } else {
    [#name#aff-mark(idx)]
  }
}

#let author-presenter(name, idx) = author(name, idx, presenter: true)

// Affiliation helper to keep superscript marker consistent.
#let affil(idx, body) = [#aff-mark(idx)#body]

// Figure helper: keep image sizing concise in manuscripts.
#let img(path, w: 100%, h: auto) = {
  if h == auto {
    image(path, width: w)
  } else {
    image(path, width: w, height: h, fit: "contain")
  }
}

// 1 枚でも複数枚でも同じ関数で指定する。
// - `items`: 画像パス文字列（1 枚）または文字列配列（複数）。
// - `labels`: 省略可。単一ラベル/配列/auto。
#let figs(
  items,
  labels: none,
  caption: [],
  gutter: 2mm,
  h: auto,
  w: 100%,
) = {
  let paths = if type(items) == str {
    (items,)
  } else {
    items
  }
  if paths.len() == 0 {
    panic("figs: 少なくとも 1 枚の画像を指定してください")
  }
  let label-list = if labels == auto {
    if paths.len() == 1 {
      ()
    } else {
      if paths.len() > 26 {
        panic("figs: labels:auto は 26 枚まで対応")
      }
      let letters = (
        "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m",
        "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z",
      )
      paths.enumerate().map(((i, _)) => [ (#letters.at(i)) ])
    }
  } else if labels == none {
    ()
  } else if type(labels) == array {
    labels
  } else {
    (labels,)
  }
  if label-list.len() > 0 and label-list.len() != paths.len() {
    panic("figs: labels の数は画像枚数と一致させてください")
  }
  let blocks = paths.enumerate().map(((i, path)) => [
    #img(path, w: w, h: h)
    #if i < label-list.len() { align(center, label-list.at(i)) }
  ])
  figure(
    if paths.len() == 1 {
      blocks.first()
    } else {
      grid(columns: paths.len(), gutter: gutter, ..blocks)
    },
    caption: caption,
  )
}

// Reference formatter in ACS-like order/punctuation.
#let ref(
  authors: [],
  journal: [],
  year: none,
  volume: none,
  issue: none,
  pages: none,
  doi: none,
) = {
  if year == none {
    panic("ref: year を指定してください")
  }
  let journal-name = text(
    font: ("Times New Roman", "Times", "Helvetica"),
    style: "italic",
  )[#journal]
  let journal-year = [#journal-name #year]
  let vol-iss = if volume == none {
    none
  } else if issue == none {
    [#strong[#volume]]
  } else {
    [#strong[#volume]#("(")#issue#(")")]
  }
  let body = (journal-year,)
  if vol-iss != none { body.push(vol-iss) }
  if pages != none { body.push(pages) }
  if doi == none {
    [#authors. #body.join(", ").]
  } else {
    [#authors. #body.join(", "). DOI: #doi.]
  }
}

// Section skeleton for quick draft start.
#let scaffold(
  intro: [（緒言本文をここに記述）],
  method: [（方法本文をここに記述）],
  result: [（結果・考察本文をここに記述）],
  references: [[1] （参考文献をここに記述）],
) = [
  #sec[緒言][#intro]
  #sec[方法][#method]
  #sec[結果・考察][#result]
  #refs[#references]
]

