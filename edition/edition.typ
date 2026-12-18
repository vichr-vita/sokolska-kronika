#import "publication.typ": *

// Set a leaf identifier on one line even inside a narrow grid cell.
#let reference-text(id) = box(width: 15mm)[
  #set par(justify: false, first-line-indent: 0pt)
  #text(size: 7.5pt, hyphenate: false, style: "normal", fill: sokol-red, weight: "semibold", id)
]

// Anchor a reference or a short manuscript annotation to its line, even mid-paragraph.
#let at-left(body) = box(width: 0pt, height: 0pt)[
  #context {
    let x = here().position().x
    place(top + left, dx: 4mm - x, dy: -7.5pt, body)
  }
]

#let source-mark(id) = at-left(reference-text(id))

#let margin-note(below-mark: false, body) = at-left(box(width: 15mm)[
  #set par(justify: false, first-line-indent: 0pt, leading: .35em)
  #if below-mark { v(10pt, weak: false) }
  #text(size: 7.5pt, hyphenate: false, body)
])

#let reading(value) = {
  show regex("⟦[^⟧]+⟧"): set text(fill: sokol-red)
  show regex("⟨[^⟩]+⟩"): strike
  text(value)
}

// Keep the pagination of an inserted document separate from the edition folios.
#let original-folio(body) = align(center, text(size: 9pt, fill: dark-gray, body))

// Attach the leaf reference to the printed heading only, outside its reusable text.
#let page-heading(depth, id, body) = {
  show heading: it => block(sticky: true, breakable: false)[#source-mark(id)#it.body]
  heading(level: depth, body)
}

#let list-lines(body) = block(width: 100%, breakable: true)[
  #set par(justify: false, first-line-indent: 0pt, hanging-indent: 1.5em, leading: .48em)
  #body
]

// Keep each stanza and its line breaks together on the page.
#let stanza(body) = block(breakable: false, verse(body))

// Span the rows grouped by one handwritten brace. Leave its width on all later rows.
#let brace-gap() = h(.97em, weak: false)
#let row-brace(symbol, rows, accounts: false) = box(width: .97em, height: .66em)[
  #context {
    let pitch = .66em + if accounts { 6pt } else { 4pt }
    let height = .83em + (rows - 1) * pitch
    let brace = text(top-edge: "bounds", bottom-edge: "bounds", symbol)
    let size = measure(brace)
    place(top + left, dy: -.04em,
      scale(x: 125%, y: height.to-absolute() / size.height * 100%, origin: top + left, brace))
  }
]

// Keep manuscript columns aligned, preserving empty cells as empty cells.
#let columns-of-text(count, split: false, ..cells) = {
  set text(size: 10.5pt)
  set par(justify: false, leading: .35em, first-line-indent: 0pt)
  grid(
    columns: if split { (auto,) * (count - 2) + (1fr, 1.3fr) } else { (auto,) * (count - 1) + (1fr,) },
    column-gutter: 5mm, row-gutter: 4pt,
    inset: (x, y) => if split and x == count - 1 { (left: 5mm) } else { 0pt },
    ..if split { (grid.vline(x: count - 1, stroke: .4pt + luma(130)),) } else { () },
    ..cells.pos()
  )
}

// Keep entries in each account beside their amounts, with the original column order.
#let accounts(count, rules: (), ..cells) = {
  set text(size: 10pt, hyphenate: false)
  set par(justify: false, leading: .35em, first-line-indent: 0pt)
  table(
    columns: range(count).map(i => if count == 4 and calc.even(i) { 1fr } else { auto }),
    align: (col, row) => if col + 1 == count or (count == 4 and col == 1) { right } else { left },
    inset: (x, y) => (left: if count == 2 and x == 1 { 15mm } else { 4pt }, right: 4pt, y: 3pt),
    stroke: (x, y) => (
      left: if count == 4 and x == 2 { 0.4pt + luma(155) },
      bottom: if y + 1 in rules { 0.4pt + luma(130) },
      top: if y == 0 and 0 in rules { 0.4pt + luma(130) },
    ),
    ..cells.pos()
  )
}

// Set a divider at the corresponding break in a manuscript passage.
#let manuscript-rule() = align(center, line(length: 55%, stroke: 0.5pt + dark-gray))

#let caption(lead: false, body) = block(above: 4pt, below: 7pt, sticky: lead)[
  #set par(justify: false, first-line-indent: 0pt)
  #let label = text(size: 10pt, style: "italic", hyphenate: false, body)
  #if lead { align(center, label) } else { label }
]

#let detail(file, height) = block(width: 100%, sticky: true)[
  #align(center, image(file, width: 100%, height: height, fit: "contain"))
]

// Keep a clipping together if it fits a single sheet. Some cuttings are printouts.
#let clipping(news: true, body) = layout(area => {
  show "Novinový výstřižek": it => if news { it } else { [Výstřižek] }
  let item = newspaper-clipping(body)
  let fits(item) = measure(item, width: area.width).height <= area.height
  if fits(item) {
    block(breakable: false, item)
  } else {
    let compact = { set par(leading: 0.53em); item }
    if fits(compact) { block(breakable: false, compact) } else { item }
  }
})

#let document-start(volume, title, cover: none, draft: false) = {
  title-page(
    text(hyphenate: false, title), image-source: cover,
    edition: [#volume. díl #if draft { [· pracovní přepis] }],
  )
  publication-outline()
}

// Reproduce a rule around a passage when it is present in the manuscript.
#let manuscript-frame(body) = block(
  width: 100%, breakable: false, inset: 8pt, stroke: 0.6pt + dark-gray, body
)

// The two printed notices differ in their use of a cross and the position of the verse.
#let memorial(cross: false, ..parts) = {
  let groups = parts.pos()
  let verse = if cross { 1 } else { 0 }
  let notice = manuscript-frame({
    set text(size: 10.5pt, style: if cross { "normal" } else { "italic" })
    set par(first-line-indent: 0pt)
    if cross { align(center, text(size: 19pt, groups.first())) }
    if cross { align(right, text(size: 9pt, groups.at(verse))) } else { groups.at(verse) }
    for (i, group) in groups.slice(verse + 1).enumerate() {
      show strong: set text(size: if i == 1 { 18pt } else { 11pt })
      v(if cross { 1.5mm } else { 3mm })
      align(center, group)
    }
  })
  if cross { align(center, block(width: 112mm, notice)) } else { notice }
}

// A continuing annual record keeps its year. Independent leaves can use the volume title.
#let leaf-header(title: none) = context {
  let page-number = here().page()
  let headings = query(heading)
  let local = headings.filter(it => it.location().page() == page-number)
  let previous = headings.filter(it => it.level <= 2 and it.location().page() < page-number)
  set par(justify: false)
  set text(size: 9pt, fill: dark-gray)
  align(center, if local.len() > 0 {
    local.first().body
  } else if title != none {
    title
  } else if previous.len() > 0 {
    previous.last().body
  })
}

// Credit the club website below a record that was not taken from a chronicle leaf.
#let web-source(lead, url, details) = block(width: 100%, above: 6mm, breakable: false)[
  #set par(justify: false, first-line-indent: 0pt, leading: .45em)
  #set text(size: 9pt, fill: dark-gray, hyphenate: false)
  #lead#link(url)#linebreak()#details
]

// Separate a caption visible only before another photograph covered it.
#let prior-caption(source, body) = block(width: 100%, breakable: false)[
  #text(size: 9pt, fill: dark-gray)[Popisek před přelepením · #source]
  #v(3pt)
  #body
]

// Keep short inscriptions and their uncropped picture on the same A4 leaf.
#let plate(file, id, first: false, photo: false, wide: false, lead: none, body) = page(
  paper: "a4", margin: (x: 10mm, top: 12mm, bottom: 14mm),
  header: none, footer: none, numbering: none,
)[
  #set par(first-line-indent: 0pt, justify: false, leading: .4em, spacing: .5em)
  #set text(size: 10pt)
  #align(horizon, grid(
    columns: (100%,), rows: (auto, if wide { auto } else { 1fr }, auto), row-gutter: 5mm,
    if first { align(center, heading(level: 1)[Volné přílohy]) } else if lead != none {
      block(width: 100%, inset: (x: 13mm), align(center, lead))
    },
    image(file, width: 100%, height: if wide { auto } else { 100% }, fit: "contain"),
    if photo { align(center, reference-text(id)) } else {
      block(width: 100%, inset: (x: 13mm), body)
    },
  ))
]

// Align paired inscriptions across rows and keep larger groups in their original order.
#let inscriptions(spread: false, ..objects) = block(breakable: false, width: 100%, above: 3mm, below: 3mm)[
  #set text(size: 9pt, hyphenate: false)
  #set par(first-line-indent: 0pt, justify: false, leading: .35em, spacing: .5em)
  #let count = objects.pos().len()
  #let columns = if spread or count == 2 { (1fr,) * count } else { (auto,) * count }
  #grid(columns: columns, column-gutter: 9mm, ..objects.pos())
]

// Follow the rows on a display board or in a cabinet from left to right.
#let award-row(size: 9.5pt, ..labels) = block(breakable: false, width: 100%, above: 9mm)[
  #set text(size: size, hyphenate: false)
  #set par(first-line-indent: 0pt, justify: false, leading: .5em)
  #let cells = labels.pos()
  #grid(columns: (1fr,) * cells.len(), column-gutter: 4mm, ..cells)
]
