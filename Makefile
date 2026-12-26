# Steffen Uhlig · 01 Plex Stack — Brand-Assets bauen
#
#   make            baut alles (Logo-Familie, Sticker, Briefkopf)
#   make logo       Logo-Familie und Übersichten → generated/
#   make stickers   Sticker-Druckdateien (30/40 mm, SVG + PDF) → generated/
#   make briefkopf  Briefkopf-Beispiel als PDF + Vorschau → previews/briefkopf-din-a4.png
#   make clean      entfernt generated/
#
# Voraussetzungen: Node 22+, typst, ImageMagick; Internet nur für npm install.

NPM    ?= npm
TYPST  ?= typst
MAGICK ?= magick

GENERATED := generated
STAMPS    := $(GENERATED)/.stamps

BRIEF_INPUTS  := templates/briefkopf.typ templates/briefkopf-beispiel.typ assets/logo/01-plex-stack-icon.svg
BRIEF_PDF     := $(GENERATED)/briefkopf-beispiel.pdf
BRIEF_PREVIEW := previews/briefkopf-din-a4.png

PRIVAT_INPUTS  := templates/briefkopf.typ templates/briefkopf-privat-beispiel.typ assets/logo/01-plex-stack-icon.svg
PRIVAT_PDF     := $(GENERATED)/briefkopf-privat-beispiel.pdf
PRIVAT_PREVIEW := previews/briefkopf-privat.png

.PHONY: all logo stickers briefkopf briefkopf-privat clean

all: logo stickers briefkopf briefkopf-privat

# ------------------------------------------------------------- Abhängigkeiten
node_modules: package.json
	$(NPM) install
	@touch $@

$(GENERATED):
	@mkdir -p $@

# ------------------------------------------------------ Generatoren (Node.js)
$(STAMPS)/logo: scripts/logos-plex.js source/owl-vector-traced.svg | node_modules $(GENERATED)
	$(NPM) run build:logo
	@mkdir -p $(STAMPS) && touch $@

$(STAMPS)/stickers: scripts/sticker30.js source/owl-vector-traced.svg | node_modules $(GENERATED)
	$(NPM) run build:stickers
	@mkdir -p $(STAMPS) && touch $@

logo: $(STAMPS)/logo
stickers: $(STAMPS)/stickers

# ------------------------------------------------------------- Briefkopf (Typst)
$(BRIEF_PDF): $(BRIEF_INPUTS) | $(GENERATED)
	$(TYPST) compile --root . templates/briefkopf-beispiel.typ $@

# Vorschau: beide Seiten des Beispiels nebeneinander. Das Beispiel hat
# bewusst zwei Seiten, damit Folgeseitenkopf und Seitenzahl sichtbar sind.
$(BRIEF_PREVIEW): $(BRIEF_INPUTS) | $(GENERATED)
	$(TYPST) compile --root . templates/briefkopf-beispiel.typ $(GENERATED)/briefkopf-{p}.png --ppi 150
	$(MAGICK) montage $(GENERATED)/briefkopf-1.png $(GENERATED)/briefkopf-2.png -tile 2x1 -geometry +24+24 -background "#e8e4dc" $(GENERATED)/briefkopf-montage.png
	$(MAGICK) $(GENERATED)/briefkopf-montage.png -resize 1568x $@

briefkopf: $(BRIEF_PDF) $(BRIEF_PREVIEW)

# Generische Variante (privat-sender): Kopf ohne Craft-Zeile, Fußzeile ohne
# Werkstattspalte. Vorschau über alle Seiten des Beispiels.
$(PRIVAT_PDF): $(PRIVAT_INPUTS) | $(GENERATED)
	$(TYPST) compile --root . templates/briefkopf-privat-beispiel.typ $@

$(PRIVAT_PREVIEW): $(PRIVAT_INPUTS) | $(GENERATED)
	$(TYPST) compile --root . templates/briefkopf-privat-beispiel.typ $(GENERATED)/briefkopf-privat-{p}.png --ppi 150
	$(MAGICK) montage $(GENERATED)/briefkopf-privat-?.png -tile 2x1 -geometry +24+24 -background "#e8e4dc" $(GENERATED)/briefkopf-privat-montage.png
	$(MAGICK) $(GENERATED)/briefkopf-privat-montage.png -resize 1568x $@

briefkopf-privat: $(PRIVAT_PDF) $(PRIVAT_PREVIEW)

clean:
	rm -rf $(GENERATED)
