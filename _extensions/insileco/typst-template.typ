// inSileco Typst document template, for the insileco-typst format. Colours
// and type come from references/guidelines.md in the insileco-brand skill.

#let ins-dark-800 = rgb("#07485e")
#let ins-dark-700 = rgb("#396d7e")
#let ins-dark-600 = rgb("#6a919e")
#let ins-light-200 = rgb("#edf3f7")
#let ins-yellow-500 = rgb("#ceee60")
#let ins-yellow-200 = rgb("#ebf8bf")
#let ins-border = ins-dark-800.transparentize(80%)
#let ins-warning-bg = rgb("#ffeed7")
#let ins-warning = rgb("#df9733")
#let ins-error-bg = rgb("#ffe2e8")
#let ins-error = rgb("#923448")

// Callouts: the dark ramp for notes, tips, and important points; the status
// colours for warnings (warning) and cautions (error). Quarto passes the
// callout's type only as its icon colour. Keeps the structure of Quarto's
// callout, which its cross-reference show rule takes apart.
#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black, body_background_color: white) = {
  let (rule, head) = if icon_color == rgb("#EB9113") {
    (ins-warning, ins-warning-bg)
  } else if icon_color == rgb("#FC5300") {
    (ins-error, ins-error-bg)
  } else {
    (ins-dark-800, ins-light-200)
  }
  block(
    breakable: false,
    fill: white,
    stroke: (left: 3pt + rule, rest: 0.5pt + ins-border),
    width: 100%,
    radius: 8pt,
    clip: true,
    block(
      inset: 0pt,
      width: 100%,
      below: 0pt,
      block(fill: head, width: 100%, inset: 8pt)[#text(fill: ins-dark-800, weight: 600)[#title]]) +
      if (body != []) {
        block(
          inset: 0pt,
          width: 100%,
          block(fill: white, width: 100%, inset: 8pt, body))
      }
  )
}

// The plain text of content, for the PDF properties, which take strings.
#let to-string(it) = {
  if it == none { "" }
  else if type(it) == str { it }
  else if it == [ ] { " " }
  else if it.has("text") { it.text }
  else if it.has("children") { it.children.map(to-string).join() }
  else if it.has("body") { to-string(it.body) }
  else { "" }
}

#let article(
  title: none,
  subtitle: none,
  authors: none,
  date: none,
  abstract: none,
  abstract-title: none,
  logo: none,
  cols: 1,
  lang: "en",
  region: "US",
  font: ("Poppins",),
  fontsize: 11pt,
  justify: false,
  sectionnumbering: none,
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  doc,
) = {
  // Title and authors in the PDF properties, as accessibility checklists
  // require.
  set document(
    title: title,
    author: if authors == none { () } else { authors.map(author => to-string(author.name)) },
  )
  set page(
    footer: context {
      set text(size: 9pt, fill: ins-dark-700)
      if counter(page).get().first() > 1 {
        align(right, counter(page).display("1 / 1", both: true))
      }
    },
  )
  // Body text left-aligned, or justified with `insileco-justify: true`; Typst
  // then hyphenates in the document's language (lang). Lines 1.5 apart:
  // leading runs from the baseline to the cap height of the next line, and
  // Poppins's cap height is 0.7 em.
  set par(justify: justify, leading: 0.8em, spacing: 1.2em)
  set text(lang: lang, region: region, font: font, size: fontsize, fill: ins-dark-800)
  set heading(numbering: sectionnumbering)
  show heading: set text(weight: 600, fill: ins-dark-800)
  show heading.where(level: 1): it => {
    set text(size: 1.4em)
    v(0.8em)
    block(below: 0.8em, stroke: (bottom: 0.5pt + ins-border), inset: (bottom: 0.4em), width: 100%, it)
  }
  show heading.where(level: 2): set text(size: 1.15em)
  show heading.where(level: 3): set text(size: 1.05em)
  // Links: underlined in the text colour, so that they stand out from it.
  show link: it => underline(offset: 2pt, stroke: 0.6pt + ins-dark-800, it)
  show figure.caption: set text(size: 0.85em, fill: ins-dark-700)

  set table(
    inset: 6pt,
    stroke: (x, y) => (
      top: if y == 0 { 1pt + ins-dark-800 } else { 0.5pt + ins-border },
      bottom: 1pt + ins-dark-800,
    ),
    fill: (x, y) => if y == 0 { ins-light-200 },
  )
  show table.cell.where(y: 0): set text(weight: 600)
  show table: set text(size: 0.9em)

  if logo != none {
    block(below: 1.5em, image(logo, height: 0.9cm, alt: "inSileco"))
  }

  if title != none {
    // std.title tags the title as the document's Title in the PDF.
    block(below: 1.2em)[
      #set par(leading: 0.4em, justify: false)
      #show std.title: set text(size: 2.2em, weight: 600, tracking: -0.02em)
      #std.title()
    ]
    if subtitle != none {
      block(below: 1.8em)[
        #set par(justify: false)
        #text(size: 1.2em, fill: ins-dark-700)[#subtitle]
      ]
    }
  }

  if authors != none {
    set text(size: 0.9em)
    grid(
      columns: (1fr,) * calc.min(authors.len(), 3),
      row-gutter: 1em,
      column-gutter: 1em,
      ..authors.map(author => [
        #text(weight: 600)[#author.name] \
        #text(fill: ins-dark-700)[#author.affiliation]
        #if author.email != [] [\ #author.email]
      ])
    )
  }

  if date != none {
    block(above: 1.4em, below: 1.5em)[#text(size: 0.9em, fill: ins-dark-700)[#date]]
  }

  if abstract != none {
    block(fill: ins-light-200, inset: 12pt, radius: 8pt, width: 100%)[
      #text(weight: 600)[#abstract-title] #h(1em) #abstract
    ]
  }

  if toc {
    let title = if toc_title == none { auto } else { toc_title }
    block(above: 1em, below: 2em)[
      #show outline.entry.where(level: 1): set text(weight: 600)
      #outline(title: toc_title, depth: toc_depth, indent: toc_indent)
    ]
  }

  if cols == 1 {
    doc
  } else {
    columns(cols, doc)
  }
}
