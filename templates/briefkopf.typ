// Steffen Uhlig · 01 Plex Stack — DIN A4 Briefkopf (DIN 5008 Form B)
//
// Variante „Werkstatt“: Icon-Siegel + gesetzte Wortmarke im Kopf,
// reduzierter Folgeseitenkopf, Fußzeile mit Adresse / Werkstatt / Kontakt
// und Seitenzahl (nur bei mehrseitigen Dokumenten).
//
// Konstruktive Abstände stehen auf einem 5-mm-Raster; das Anschriftfeld
// folgt DIN 5008 Form B (50–95 mm von der Blattoberkante, Rücksendezone
// 17,7 mm, Anschriftzone 27,3 mm), Falzmarken bei 105/210 mm, Lochmarke
// bei 148,5 mm.
//
// Der gesamte Briefbogen liegt absolut positioniert im Seitenhintergrund
// (page-chrome); der Textfluss beginnt auf Seite 1 unterhalb des
// Anschriftfelds, ab Seite 2 am oberen Rand.

// ---------------------------------------------------------------- Typografie
#let typeface = (
  sans: "IBM Plex Sans",
  mono: "IBM Plex Mono",
)

#let type-scale = (
  body: 11pt,
  name: 22pt,
  craft: 7pt,
  sender-line: 7pt,
  recipient: 11pt,
  continuation-name: 9.5pt,
  continuation-meta: 8pt,
  footer-value: 7.5pt,
  footer-label: 6pt,
  page-number: 8pt,
)

#let tracking = (
  label: 0.12em,
  // Versal-Craft-Zeile unter der Wortmarke
  craft: 0.15em,
  // Laufweite der gesetzten Wortmarke, passend zum umrissenen Logo
  name: -0.008em,
)

// Zeilenabstände zwischen Typo-Boxen (keine optischen Ink-Abstände)
#let spacing = (
  wordmark: 2.5mm,
  footer-label: 1mm,
)

// ------------------------------------------------------------------ Geometrie
#let metrics = (
  page: (
    width: 210mm,
    height: 297mm,
    margin: (left: 25mm, right: 20mm, top: 25mm, bottom: 30mm),
  ),
  header: (
    lockup-top: 20mm,
    icon: 20mm,
    icon-gutter: 5mm,
    rule-y: 45mm,
  ),
  address: (
    top: 50mm,
    width: 85mm,
    sender-row: 17.7mm,
    recipient-row: 27.3mm,
    recipient-top: 1.5mm,
    sender-pad-bottom: 0.65em,
  ),
  body: (
    header-gap: 5mm,
    date-gap: 5mm,
    subject-gap: 8mm,
    text-gap: 5mm,
  ),
  continuation: (
    icon: 6.5mm,
    icon-top: 10.5mm,
    icon-gutter: 3mm,
    rule-y: 20mm,
  ),
  footer: (
    rule-gap: 5mm,
    content-gap: 4mm,
    column-gutter: 5mm,
  ),
  folding: (
    mark1: 105mm,
    mark2: 210mm,
    hole: 148.5mm,
    mark-length: 5mm,
    hole-length: 7mm,
    stroke: 0.25pt,
  ),
)

#let margins = metrics.page.margin
#let content-width = metrics.page.width - margins.left - margins.right

// Ende des DIN-Anschriftfelds (95 mm) = Textbeginn auf Seite 1
#let address-bottom = metrics.address.top + metrics.address.sender-row + metrics.address.recipient-row

#let footer-rule-y = metrics.page.height - margins.bottom + metrics.footer.rule-gap
#let footer-top = footer-rule-y + metrics.footer.content-gap

// -------------------------------------------------------------------- Farben
#let ink = rgb("#141414")
#let forest = rgb("#143B32")

// ------------------------------------------------------------------- Daten
#let logo-icon = "../assets/logo/01-plex-stack-icon.svg"

#let default-sender = (
  name: "Steffen Uhlig",
  craft: "Hobbytischler",
  street: "Reutiner Weg 3",
  city: "71149 Bondorf",
  workshop: "Hindenburgstr. 20",
  workshop-city: "71149 Bondorf",
  phone: "+49 7457 948100",
  phone-href: "tel:+497457948100",
  email: "steffen@familie-uhlig.net",
  email-href: "mailto:steffen@familie-uhlig.net",
)

// Generische Variante ohne Handwerk und Werkstatt: Kopf ohne Craft-Zeile,
// Folgekopf ohne Werkstattzeile, Fußzeile ohne Werkstattspalte. Der Briefkopf
// leitet das ganze Seitenchrom aus dem Sender ab — was fehlt, wird nicht
// gesetzt.
#let privat-sender = (
  name: "Steffen Uhlig",
  street: "Reutiner Weg 3",
  city: "71149 Bondorf",
  phone: "+49 7457 948100",
  phone-href: "tel:+497457948100",
  email: "steffen@familie-uhlig.net",
  email-href: "mailto:steffen@familie-uhlig.net",
)

// ------------------------------------------------------------------- Bausteine
#let eyebrow(body, size: type-scale.footer-label, tracking: tracking.label) = text(
  font: typeface.mono,
  size: size,
  weight: "medium",
  tracking: tracking,
  fill: forest,
  body,
)

#let folding-marks = {
  place(top + left, dy: metrics.folding.mark1, line(length: metrics.folding.mark-length, stroke: metrics.folding.stroke + ink))
  place(top + left, dy: metrics.folding.mark2, line(length: metrics.folding.mark-length, stroke: metrics.folding.stroke + ink))
  place(top + left, dy: metrics.folding.hole, line(length: metrics.folding.hole-length, stroke: metrics.folding.stroke + ink))
}

#let rule(y) = place(top + left, dx: margins.left, dy: y,
  line(length: content-width, stroke: 0.5pt + forest))

#let wordmark(sender) = {
  let lines = (text(size: type-scale.name, weight: "semibold", fill: ink, tracking: tracking.name)[#sender.name],)
  if sender.at("craft", default: none) != none {
    lines.push(eyebrow(size: type-scale.craft, tracking: tracking.craft)[#upper(sender.craft)])
  }
  block(height: metrics.header.icon, align(horizon, stack(dir: ttb, spacing: spacing.wordmark, ..lines)))
}

#let first-header(sender) = {
  place(top + left, dx: margins.left, dy: metrics.header.lockup-top,
    image(logo-icon, height: metrics.header.icon))

  place(top + left,
    dx: margins.left + metrics.header.icon + metrics.header.icon-gutter,
    dy: metrics.header.lockup-top,
    wordmark(sender))

  rule(metrics.header.rule-y)
}

#let sender-line(sender) = {
  set text(size: type-scale.sender-line)
  underline(offset: 2pt)[#sender.name, #sender.street, #sender.city]
}

#let address-field(sender, recipient) = place(
  top + left,
  dx: margins.left,
  dy: metrics.address.top,
  block(width: metrics.address.width,
    grid(
      columns: 100%,
      rows: (metrics.address.sender-row, metrics.address.recipient-row),
      align(bottom + left, pad(bottom: metrics.address.sender-pad-bottom, sender-line(sender))),
      pad(top: metrics.address.recipient-top, {
        set text(size: type-scale.recipient)
        recipient
      }),
    )),
)

#let continuation-header(sender) = {
  place(top + left, dx: margins.left, dy: metrics.continuation.icon-top,
    block(width: content-width,
      grid(
        columns: (auto, 1fr, auto),
        column-gutter: metrics.continuation.icon-gutter,
        align: (left + horizon, left + horizon, right + horizon),
        image(logo-icon, height: metrics.continuation.icon),
        text(size: type-scale.continuation-name, weight: "semibold", fill: ink)[#sender.name],
        if sender.at("workshop", default: none) != none {
          text(size: type-scale.continuation-meta, fill: ink)[Werkstatt: #sender.workshop, #sender.workshop-city]
        },
      )))
  rule(metrics.continuation.rule-y)
}

#let footer-block(title, values) = {
  set text(size: type-scale.footer-value)
  set par(leading: 0.45em)
  stack(dir: ttb, spacing: spacing.footer-label, eyebrow(title), values.join(linebreak()))
}

#let footer-content(sender) = context {
  let total = counter(page).final().first()
  let numbered = total > 1
  // Spalten aus dem Sender ableiten: Werkstatt nur mit Werkstattangaben,
  // Seitenzahl nur bei mehrseitigen Dokumenten.
  let blocks = (
    footer-block("ADRESSE", ([#sender.street], [#sender.city])),
    if sender.at("workshop", default: none) != none { footer-block("WERKSTATT", ([#sender.workshop], [#sender.workshop-city])) },
    footer-block("KONTAKT", (link(sender.phone-href)[#sender.phone], link(sender.email-href)[#sender.email])),
  ).filter(child => child != none)
  let aligns = (left + top,) * blocks.len() + if numbered { (right + top,) }
  place(top + left, dx: margins.left, dy: footer-top,
    block(width: content-width,
      grid(
        columns: (1fr,) * blocks.len() + if numbered { (auto,) },
        column-gutter: metrics.footer.column-gutter,
        align: aligns,
        ..blocks,
        ..if numbered { (footer-block("SEITE", (
          text(font: typeface.mono, size: type-scale.page-number, weight: "medium", fill: forest)[#here().page() / #total],
        )),) }
      )))
}

#let page-chrome(sender, recipient) = context {
  folding-marks

  if here().page() == 1 {
    first-header(sender)
    if recipient != none {
      address-field(sender, recipient)
    }
  } else {
    continuation-header(sender)
  }

  footer-content(sender)
  rule(footer-rule-y)
}

// ------------------------------------------------------------------- Briefkopf
#let briefkopf(
  recipient: none,
  date: none,
  subject: none,
  sender: default-sender,
  lang: "de",
  body,
) = {
  set page(
    paper: "a4",
    margin: margins,
    background: page-chrome(sender, recipient),
  )

  set document(author: sender.name)
  if subject != none {
    set document(title: subject)
  }
  // Silbentrennung nach der Sprache des Briefs (Standard Deutsch); ohne
  // gesetzte Sprache würden englische Trennmuster deutsche Wörter falsch
  // trennen, deshalb setzte der Header früher hyphenate: false.
  set text(font: typeface.sans, size: type-scale.body, fill: ink, lang: lang)

  // Mit Anschriftfeld beginnt der Text unter dem DIN-Adressfeld; ohne
  // Anschriftfeld (z. B. für Werkstatt- und Kundendokumente) direkt unter
  // der Kopflinie.
  if recipient != none {
    v(address-bottom - margins.top)
  } else {
    v(metrics.header.rule-y + metrics.body.header-gap - margins.top)
  }

  if date != none {
    v(metrics.body.date-gap)
    // DIN 5008: nullgefülltes Datum; Zeichenketten und Content bleiben,
    // wie sie übergeben wurden.
    align(right, if type(date) == datetime { date.display("[day].[month].[year]") } else { date })
  }

  if subject != none {
    v(metrics.body.subject-gap)
    strong(subject)
  }

  if date != none or subject != none {
    v(metrics.body.text-gap)
  }
  body
}
