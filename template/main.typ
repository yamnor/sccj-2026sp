#import "@local/sccj-2026sp:0.1.0": *

#let m = meta(
  number: "2PXX",
  title: [講演タイトル],
  authors: [
    #author-presenter([発表者 氏名], 1),
    #author([共著者 氏名], 1),
  ],
  affiliations: (
    affil(1, [所属名（〒000-0000 住所）]),
  ),
)

#show: abstract.with(..m)

#scaffold()
