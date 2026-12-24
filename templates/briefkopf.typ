// Steffen Uhlig · 01 Plex Stack — DIN A4 Briefkopf (DIN 5008 Form B)
//
// Variante „Werkstatt“: Icon-Siegel + gesetzte Wortmarke im Kopf,
// reduzierter Folgeseitenkopf, Fußzeile mit Adresse / Werkstatt / Kontakt
// und Seitenzahl (nur bei Dokumenten mit mehr als einer Seite).
//
// Alle Positionen leiten sich aus den Tokens unten ab. Die wichtigsten
// Formeln:
//
//   Inhaltbreite        = Seitenbreite − Rand links − Rand rechts
//   Kopf-Trennlinie     = Kopfzone − Abstand zur Adresszone
//   Lockup-Oberkante    = Kopf-Trennlinie − Lockup-Regelabstand − Icon-Höhe
//   Wortmarke-x         = Rand links + Icon-Höhe + Icon-Abstand
//   Folgeseite-Regel-y  = Rand oben − Abstand Regel → Textkörper
//   Folgeseite-Kopf-y   = Regel-y − Regelabstand − Icon-Höhe
//   Fußzeile-Regel-y    = Seitenhöhe − Rand unten + Abstand Textkörper → Fußzeile
//   Fußzeile-Inhalt-y   = Fußzeile-Regel-y + Abstand Regel → Fußzeileninhalt

// ---------------------------------------------------------------- Typografie
#let typeface = (
  sans: "IBM Plex Sans",
  mono: "IBM Plex Mono",
)

#let type-scale = (
  body: 11pt,
  name: 22pt,
  craft: 6.6pt,
  sender-line: 7pt,
  recipient: 10pt,
  continuation-name: 8.5pt,
  continuation-craft: 5.6pt,
  continuation-meta: 7.2pt,
  footer-value: 7.2pt,
  footer-label: 5.6pt,
  page-number: 8pt,
)

#let tracking = (
  label: 0.12em,
  wordmark: 0.18em,
  continuation: 0.16em,
)

// ------------------------------------------------------------- Abstandslogik
// spacing = Abstände zwischen Typo-Zeilenboxen (nicht optische Ink-Abstände).
#let spacing = (
  // Name (22 pt) → HOBBYTISCHLER: 45 % der Namensgröße = 9.9 pt.
  wordmark: 0.45 * type-scale.name,
  // Label (5.6 pt) → Wert (7.2 pt) in Fußzeile: 33 % der Wertgröße = 2.38 pt.
  footer-label: 0.33 * type-scale.footer-value,
)

// ------------------------------------------------------------------ Geometrie
// 5-mm-Modul für alle konstruktiven Abstände (Ränder, Kopf, Fußzeile).
#let unit = 5mm

#let metrics = (
  page: (
    width: 210mm,
    height: 297mm,
    margin: (
      left: 5 * unit,
      right: 4 * unit,
      top: 4 * unit,
      bottom: 6 * unit,
    ),
  ),
  header: (
    zone: 9 * unit,
    rule-clearance: 1.5mm,
    icon: 4 * unit,
    icon-gutter: 1 * unit,
    lockup-rule-gap: 1 * unit,
  ),
  address: (
    sender-row: 17.7mm,
    recipient-row: 27.3mm,
    recipient-top: 1.5mm,
    sender-pad-bottom: 0.65em,
  ),
  body: (
    start-gap: 12pt,
    meta-gap: 0.65em,
    subject-right-inset: 10%,
  ),
  continuation: (
    icon: 7mm,
    rule-gap: 1mm,
    body-gap: 2mm,
    column-gutter: 3mm,
  ),
  footer: (
    body-gap: 1 * unit,
    rule-gap: 2 * unit,
    column-gutter: 1 * unit,
  ),
  folding: (
    inset: 5mm,
    mark1: 105mm,
    mark2: 210mm,
    hole: 148.5mm,
    mark-length: 2.5mm,
    hole-length: 4mm,
    stroke: 0.25pt,
  ),
  stroke: (
    rule: 0.5pt,
  ),
)

#let page-width = metrics.page.width
#let page-height = metrics.page.height
#let margins = metrics.page.margin

#let content-width = page-width - margins.left - margins.right
#let content-bottom = page-height - margins.bottom

// Erste Seite
#let header-rule-y = metrics.header.zone - metrics.header.rule-clearance
#let lockup-bottom = header-rule-y - metrics.header.lockup-rule-gap
#let lockup-top = lockup-bottom - metrics.header.icon
#let lockup-text-x = margins.left + metrics.header.icon + metrics.header.icon-gutter

// Folgeseiten
#let continuation-rule-y = margins.top - metrics.continuation.body-gap
#let continuation-top = continuation-rule-y - metrics.continuation.rule-gap - metrics.continuation.icon

// Fußzeile
#let footer-rule-y = content-bottom + metrics.footer.body-gap
#let footer-top = footer-rule-y + metrics.footer.rule-gap

// -------------------------------------------------------------------- Farben
#let ink = rgb("#141414")
#let forest = rgb("#143B32")

// --------------------------------------------------------------------- Daten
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
  place(top + left, dx: metrics.folding.inset, dy: metrics.folding.mark1, line(length: metrics.folding.mark-length, stroke: metrics.folding.stroke + ink))
  place(top + left, dx: metrics.folding.inset, dy: metrics.folding.mark2, line(length: metrics.folding.mark-length, stroke: metrics.folding.stroke + ink))
  place(top + left, dx: metrics.folding.inset, dy: metrics.folding.hole, line(length: metrics.folding.hole-length, stroke: metrics.folding.stroke + ink))
}

#let rule(y) = place(
  top + left,
  dx: margins.left,
  dy: y,
  block(width: content-width, height: metrics.stroke.rule, fill: forest, inset: 0pt),
)

#let first-header(sender) = {
  block(width: page-width, height: metrics.header.zone, {
    place(top + left, dx: margins.left, dy: lockup-top, image(logo-icon, height: metrics.header.icon))

    place(top + left, dx: lockup-text-x, dy: lockup-top, block(height: metrics.header.icon, align(horizon, {
      stack(dir: ttb, spacing: spacing.wordmark,
        text(size: type-scale.name, weight: "semibold", fill: ink)[#sender.name],
        eyebrow(size: type-scale.craft, tracking: tracking.wordmark)[#upper(sender.craft)],
      )
    })))

    rule(header-rule-y)
  })
}

#let footer-block(title, values) = {
  set text(size: type-scale.footer-value)
  set par(leading: 0.45em)
  stack(dir: ttb, spacing: spacing.footer-label, eyebrow(title), values.join(linebreak()))
}

#let page-decoration(sender) = context {
  let p = here().page()
  let total = counter(page).final().first()

  folding-marks

  if p > 1 {
    place(top + left, dx: margins.left, dy: continuation-top, block(width: content-width, {
      grid(
        columns: (auto, 1fr, auto),
        column-gutter: metrics.continuation.column-gutter,
        align: (left + horizon, left + horizon, right + horizon),
        image(logo-icon, height: metrics.continuation.icon),
        {
          set text(size: type-scale.continuation-name)
          strong(sender.name) + "  " + eyebrow(size: type-scale.continuation-craft, tracking: tracking.continuation)[#upper(sender.craft)]
        },
        {
          set text(size: type-scale.continuation-meta)
          [Werkstatt: #sender.workshop · #sender.workshop-city]
        },
      )
    }))
    rule(continuation-rule-y)
  }

  place(top + left, dx: margins.left, dy: footer-top, block(width: content-width, {
    grid(
      columns: (1fr, 1fr, 1fr, auto),
      column-gutter: metrics.footer.column-gutter,
      align: (left + top, left + top, left + top, right + top),
      footer-block("ADRESSE", ([#sender.street], [#sender.city])),
      footer-block("WERKSTATT", ([#sender.workshop], [#sender.workshop-city])),
      footer-block("KONTAKT", (link(sender.phone-href)[#sender.phone], link(sender.email-href)[#sender.email])),
      if total > 1 {
        align(right, stack(dir: ttb, spacing: spacing.footer-label,
          eyebrow("SEITE"),
          text(font: typeface.mono, size: type-scale.page-number, weight: "medium", fill: forest)[#p / #total],
        ))
      } else { none },
    )
  }))

  rule(footer-rule-y)
}

#let sender-line(sender) = {
  set text(size: type-scale.sender-line)
  underline(offset: 2pt)[#sender.name, #sender.street, #sender.city]
}

#let address-field(sender, recipient) = {
  grid(
    columns: 100%,
    rows: (metrics.address.sender-row, metrics.address.recipient-row),
    align(bottom + left, pad(bottom: metrics.address.sender-pad-bottom, sender-line(sender))),
    pad(top: metrics.address.recipient-top, {
      set text(size: type-scale.recipient)
      recipient
    }),
  )
}

// ------------------------------------------------------------------- Briefkopf
#let briefkopf(
  recipient: none,
  date: none,
  subject: none,
  sender: default-sender,
  body,
) = {
  set page(
    paper: "a4",
    margin: margins,
    background: page-decoration(sender),
  )

  set document(title: subject, author: sender.name)
  set text(font: typeface.sans, size: type-scale.body, fill: ink, hyphenate: false)

  // Kopf- und Adresszone liegen in DIN-5008-Form-B oberhalb des Textflusses.
  pad(top: -margins.top, left: -margins.left, right: -margins.right, {
    first-header(sender)
    pad(left: margins.left, right: margins.right, address-field(sender, recipient))
  })

  v(metrics.body.start-gap)

  if date != none {
    align(right, date)
    v(metrics.body.meta-gap)
  }

  if subject != none {
    pad(right: metrics.body.subject-right-inset, strong(subject))
    v(metrics.body.meta-gap)
  }

  set par(justify: false)
  body
}
