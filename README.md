# Steffen Uhlig — 01 Plex Stack · brand asset kit

Round owl maker's mark for furniture plaques, branding irons and stickers.
One-colour vector artwork (black/cream on solid backgrounds). Everything needed
to reproduce, edit or reorder this mark is in this folder.

Status: 14 December 2026 · chosen lockup: **01 Plex Stack** (name-only used at 30 mm).

---

## What you must keep

| Asset | Path | Why it matters |
|---|---|---|
| Owl source vector | `source/owl-vector-traced.svg` | The master owl path; every logo is derived from this. |
| Original photo | `source/owl-original-photo.jpg` | Reference / retracing if the owl ever needs to change. |
| Primary logo | `assets/logo/01-plex-stack-text.svg` | 600×600 master, text outlined, one-colour black. |
| Icon-only mark | `assets/logo/01-plex-stack-icon.svg` | Text-free version for favicons, stamps, small uses. |
| Fonts + licence | `fonts/` | IBM Plex Sans + Mono, weights 400/500/600, SIL OFL 1.1. |
| Type/layout generator | `scripts/logos-plex.js` | Rebuilds all 10 directions and both text/icon files. |
| Sticker print generator | `scripts/sticker30.js` | Rebuilds the 30/40 mm print files with 3 mm bleed. |
| Print-ready stickers | `assets/stickers/` | Current vendor-ready SVG + PDF files. |
| Letterhead template | `templates/briefkopf.typ` | DIN A4 letterhead (DIN 5008 Form B) with token-based geometry, continuation header and footer. |

These are the source of truth. The numbered PNG previews and the other
variations are reference material only.

Included but optional:
- `assets/logo/logo-rund-30mm.svg` — an exact-30-mm view of the domed sticker (same art as the print files, cropped to the cut circle). Reference only: it has no bleed page and is not a print file. Order stickers with the files from `assets/stickers/`.
- `assets/logo/01-plex-stack-text-reversed.svg` — white version for dark/photos.
- `assets/logo/01-plex-stack-text-engrave.svg` — heavier ring/rule for small engraving.
- `assets/logo/01-plex-stack-plaque-engraving.svg` — layout for Ø45–50 mm plaques.
- `assets/logo/01-plex-stack-brandstempel.svg` — simplified art for a branding iron (no fine subtitle).
- `assets/stickers/01-plex-stack-sticker-{black,forest}.svg` — square 600×600 colour art for 50 mm stickers.
- Alternates 02–10 of the lockup lived in `assets/variations/` until v1.1.0; they are reference material and live in the git tags if the lockup is ever revisited.

---

## Colour

| Use | Value |
|---|---|
| Primary ink (master logo) | `#000000` on white/transparent |
| Sticker: black background | `#141414` |
| Sticker: cream logo/text | `#F5F3EE` |
| Sticker: forest green background | `#143B32` |
| Sticker: cream logo/text (forest) | `#F2EAD6` |

The mark is always single-colour. For print, RGB values are accepted by
druck.de and converted to CMYK automatically; neutral black prints cleanly.

---

## Typography

- Name: **IBM Plex Sans SemiBold (600)** — "Steffen Uhlig", tight tracking ≈ −0.8 %.
- Craft line (when used): IBM Plex Sans SemiBold or IBM Plex Mono, uppercase, tracked.
- All text in the supplied SVGs is converted to outlines: no font installation
  needed for production, but text is not editable as text. To change wording or
  size, use the scripts and the included WOFF fonts.

---

## Print specifications used

**Domed stickers (druck.de 3D-Aufkleber)**
- Print file = final cut size + 6 mm (3 mm bleed on every side):
  - 30 mm sticker → **36 mm** square page, 30 mm cut circle centred.
  - 40 mm sticker → **46 mm** page.
- Logo ring sits **1.65 mm** inside the cut (95 % logo scale), full colour to the page edge.
- Type size by file (druck.de's 3D-sticker data sheet asks for ≥ 10 pt / 3.6 mm type, ≥ 0.3 mm strokes and a 3 mm safety margin between type and cut edge):
  - `40mm-nameonly` — name ≈ 3.8 mm (≈ 10.8 pt), type ≈ 3.9 mm from the cut. Meets every recommendation; the **default for type-critical use**.
  - `30mm-nameonly` — name ≈ 2.9 mm (≈ 8 pt). Prints, but is outside the type recommendation: measured against the mark, a ≥ 3.6 mm name would either push the type inside the 3 mm edge margin or shrink the owl by ~15 % and leave sub-millimetre gaps. First 30 mm run ordered 2026-12-26 with druck.de's paid proof check; the approved proof is `docs/sticker-proof-30mm.pdf`.
  - `30mm-compact` / `40mm-compact` — two-line layout, the smallest type of all (30 mm: ≈ 7 pt name, ≈ 5 pt subtitle); the 40 mm compact is the milder compromise, its subtitle stays small by design. Choose `nameonly` when the name must read.
- Keep the delivered PDF at its native 36 mm/46 mm page size; do not rescale.
  Order note: "Rundstanzung 30 mm mittig, 3 mm Beschnitt" (40 mm: "Rundstanzung 40 mm mittig, 3 mm Beschnitt").

**Brass plaque**
- Engrave `01-plex-stack-plaque-engraving.svg`; map the 600-unit artboard to the
  plaque diameter. Ø45–50 mm, 1.5–2 mm brass, laser engraved black, self-adhesive.
- Ring margin ≈2.5–3 mm at these sizes (the file already includes the 95 % inset).

**Branding iron**
- Use `01-plex-stack-brandstempel.svg` at Ø50–60 mm (map artboard to stamp face).
- Subtitle intentionally omitted; heat-stamp lines should be ≥0.8 mm.
- Vendor handles mirroring; thick solid areas need enough heat/pressure.

---

## Letterhead (DIN A4)

The letterhead uses the kit's two brand colours as its palette: ink `#141414` for text (the sticker black) and forest `#143B32` for rules, the craft line and the footer eyebrows.

`templates/briefkopf.typ` is the chosen DIN 5008 Form B letterhead (**Werkstatt**): icon seal plus typeset IBM Plex Sans wordmark in the header, a reduced continuation header on pages 2 and later, and a footer on every page with Adresse, Werkstatt, Kontakt and a page number that only appears when the document has more than one page. The sender data, including the workshop address at Hindenburgstr. 20, 71149 Bondorf, lives in `default-sender` and can be overridden per letter. The template sets the text language itself (`lang: "de"` default, overridable per letter), so German hyphenation applies to the body; without a `recipient` the address field is omitted and the content starts directly below the header rule, so the same template also serves as the shared letterhead for workshop and customer documents.

All dimensions are tokens in `metrics`, `type-scale`, `tracking` and `spacing` at the top of the file. Constructive gaps follow a 5 mm grid; the address field uses the DIN 5008 Form B measurements. Key positions:

| Element | Position |
|---|---|
| Content width | 165 mm (margins 25/20 mm) |
| Lockup top | 20 mm |
| Header rule | 45 mm |
| Address field | 50–95 mm (sender zone 17.7 mm, recipient zone 27.3 mm, 85 mm wide) |
| Text start, page 1 | below the address field (95 mm + date gap) |
| Continuation header | icon at 10.5 mm, rule at 20 mm, body from 25 mm |
| Footer rule / content | 272 mm / 276 mm |
| Folding marks | 105/210 mm, hole mark 148.5 mm |

The whole letter sheet (header, address field, continuation header, footer, folding marks) is placed absolutely in the page background (`page-chrome`), so positions do not depend on Typst's header/footer box behaviour. The text flow starts on page 1 below the address field and at the top margin from page 2 on.

The chrome derives from the sender dictionary: with `craft` the header shows the tracked craft line under the name, without it the lockup is seal plus name alone; with `workshop` and `workshop-city` the continuation header carries the workshop line and the footer shows the Werkstatt column, without them those elements are omitted. `privat-sender` in `templates/briefkopf.typ` is the generic variant (name, address, contact only); the sample `templates/briefkopf-privat-beispiel.typ` shows it on a two-page private letter, built via `make briefkopf-privat` (preview `previews/briefkopf-privat.png`).

Use it from a letter:

```typ
#import "templates/briefkopf.typ": briefkopf

#set text(lang: "de")

#show: briefkopf.with(
  recipient: [
    Name\
    Straße\
    PLZ Ort
  ],
  date: datetime(year: 2026, month: 7, day: 23),
  subject: "Betreff",
)

Sehr geehrte Damen und Herren,
...
```

The date can be a `datetime` (rendered as the DIN 5008 zero-padded form) or a string/content, which is used as given.

Build via `make briefkopf` (PDF → `generated/`, preview → `previews/briefkopf-din-a4.png`), or compile by hand from the repository root so the relative logo path stays inside the project:

```bash
typst compile --root . templates/briefkopf-beispiel.typ briefkopf.pdf
```

The sample `templates/briefkopf-beispiel.typ` is a two-page letter so the continuation header and page numbering are visible. The rendered preview is `previews/briefkopf-din-a4.png`.

## Releases and use as a dependency

Releases are git tags `vX.Y.Z` on `main`. Consumers pin a release by version and fetch the tagged tree at build time instead of copying the template; the Hackbrettständer repository does this with `BRAND_VERSION` in its `Makefile` and imports `templates/briefkopf.typ` from the fetched tree. Bump the tag when changing the template or its assets, then bump the pinned version in the consuming repository.

---

## Rebuild / edit

Requirements: Node 22+, internet for `npm install` only; typst and ImageMagick for the letterhead.

```bash
make                     # everything: logo family, stickers, letterhead PDF + preview
npm run build:logo       # → generated/  (10 directions, text+icon, overview sheets)
npm run build:stickers   # → generated/  (30/40 mm sticker SVG + PDF)
```

- The scripts read the owl from `source/owl-vector-traced.svg` and fonts from
  `fonts/`. Layout constants (positions, sizes, colours) are in the scripts.
- Changing the owl: replace `source/owl-vector-traced.svg` (same 260×389 trace
  coordinate space) and rebuild.
- Changing type: adjust the `textLine`/`arc` calls in `scripts/logos-plex.js`
  (name sizes are in 600-unit design space; at 30 mm, 1 unit = 0.05 mm).
- Editing by hand: open any SVG in Illustrator/Inkscape; the ring, owl and text
  are separate elements. Colours are plain fills/strokes.

Tested with: sharp 0.35.6 · opentype.js 2.0.2 · pdfkit 0.21.0 · svg-to-pdfkit 0.1.8.

---

## File map

```
source/          original photo + traced owl vector
fonts/           IBM Plex Sans/Mono WOFF (400/500/600) + OFL licence
assets/logo/     primary lockup, icon, reversed, engrave, plaque, brandstempel
assets/stickers/ colour sticker art + 30/40 mm SVG/PDF print files
docs/            vendor proofs and order documents
previews/        mockups & contact sheets (simulations, not print files)
scripts/         generators for logo family and sticker print files
templates/       DIN A4 letterhead template + example (Typst)
```
