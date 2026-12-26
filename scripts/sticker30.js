const fs = require('fs');
const path = require('path');
const opentype = require('opentype.js');
const PDFDocument = require('pdfkit');
const SVGtoPDF = require('svg-to-pdfkit');

const OUT = path.join(__dirname, '..', 'generated');
fs.mkdirSync(OUT, { recursive: true });

function loadFont(pkg, file) {
  const f = fs.readFileSync(path.join(__dirname, '..', 'fonts', pkg, file));
  return opentype.parse(f.buffer.slice(f.byteOffset, f.byteOffset + f.byteLength));
}
const s600 = loadFont('ibm-plex-sans', 'ibm-plex-sans-latin-600-normal.woff');
const owlD = fs.readFileSync(path.join(__dirname, '..', 'source', 'owl-vector-traced.svg'), 'utf8').match(/<path d="([^"]+)"/)[1];
const OB = { x0: 3.6, y0: 9.9, w: 250.8, h: 367.3 };

function owl(cx, top, height, color) {
  const s = height / OB.h;
  const x = cx - (OB.w * s) / 2 - OB.x0 * s;
  const y = top - OB.y0 * s;
  return `<g transform="translate(${x.toFixed(2)} ${y.toFixed(2)}) scale(${s.toFixed(5)})"><path fill="${color}" fill-rule="evenodd" d="${owlD}"/></g>`;
}
function ring(r, w, color) {
  return `<circle cx="300" cy="300" r="${r}" fill="none" stroke="${color}" stroke-width="${w}"/>`;
}
function rule(x, y, w, h, color) {
  return `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${color}"/>`;
}
function textLine(font, text, size, trackingEm, cx, baseline, color) {
  const scale = size / font.unitsPerEm;
  const glyphs = font.stringToGlyphs(text);
  const items = [];
  let x = 0;
  for (let i = 0; i < glyphs.length; i++) {
    const g = glyphs[i];
    if (i > 0) x += font.getKerningValue(glyphs[i - 1], g) * scale;
    const w = g.advanceWidth * scale;
    items.push({ g, x });
    x += w + (i < glyphs.length - 1 ? trackingEm * size : 0);
  }
  const x0 = cx - x / 2;
  const d = items.map(({ g, x }) => g.getPath(x0 + x, baseline, size).toPathData(2)).join(' ');
  return { svg: `<path fill="${color}" d="${d}"/>`, width: x };
}

// Layouts in the 600-unit logo space. „nameonly“ ist die gewählte
// 30-mm-Variante; auf 40 mm erreicht derselbe Entwurf die von druck.de
// geforderte Mindestschriftgröße (≥ 3,6 mm ≙ 10 pt), auf 30 mm nicht
// (≈ 2,9 mm) — dort gilt der Vermerk im README (Proof-Check, 40 mm bevorzugen).
const LOGOS = {
  nameonly(color) {
    return [
      ring(281, 7, color),
      owl(300, 104, 300, color),
      textLine(s600, 'Steffen Uhlig', 60, -0.008, 300, 480, color).svg,
    ];
  },
  compact(color) {
    return [
      ring(281, 6, color),
      owl(300, 81, 296, color),
      textLine(s600, 'Steffen Uhlig', 52, -0.008, 300, 435, color).svg,
      rule(225, 467, 150, 5, color),
      textLine(s600, 'HOBBYTISCHLER', 38, 0.02, 300, 517, color).svg,
    ];
  },
};

const COLORS = {
  black: { bg: '#141414', fg: '#f5f3ee' },
  forest: { bg: '#143b32', fg: '#f2ead6' },
};

// cutMm: die-cut diameter; bleed 2 mm each side; 20 units per mm
function stickerSvg(logoKind, colorKey, cutMm, logoScale) {
  const { bg, fg } = COLORS[colorKey];
  const size = (cutMm + 6) * 20;
  const c = size / 2;
  const t = c - 300 * logoScale;
  const layers = LOGOS[logoKind](fg).join('\n    ');
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${cutMm + 6}mm" height="${cutMm + 6}mm" viewBox="0 0 ${size} ${size}">
  <title>01 Plex Stack — ${cutMm} mm domed sticker, ${logoKind}, ${colorKey}</title>
  <rect x="0" y="0" width="${size}" height="${size}" fill="${bg}"/>
  <g transform="translate(${t} ${t}) scale(${logoScale})">
    ${layers}
  </g>
</svg>
`;
}

function svgToPdf(svg, pdfPath) {
  return new Promise((resolve, reject) => {
    try {
      const m = svg.match(/width="([\d.]+)mm" height="([\d.]+)mm"/);
      const mm = Number(m[1]);
      const pt = (mm / 25.4) * 72;
      const doc = new PDFDocument({ size: [pt, pt], margin: 0, info: { Title: '01 Plex Stack sticker' } });
      const stream = fs.createWriteStream(pdfPath);
      doc.pipe(stream);
      SVGtoPDF(doc, svg, 0, 0, { width: pt, height: pt, assumePt: false });
      doc.end();
      stream.on('finish', resolve);
      stream.on('error', reject);
    } catch (e) { reject(e); }
  });
}

(async () => {
  const jobs = [
    { logoKind: 'nameonly', cutMm: 30, scale: 0.95, file: '30mm-nameonly' },
    { logoKind: 'nameonly', cutMm: 40, scale: 0.95, file: '40mm-nameonly' },
    { logoKind: 'compact', cutMm: 30, scale: 0.95, file: '30mm-compact' },
    { logoKind: 'compact', cutMm: 40, scale: 0.95, file: '40mm-compact' },
  ];
  for (const j of jobs) {
    for (const colorKey of ['black', 'forest']) {
      const svg = stickerSvg(j.logoKind, colorKey, j.cutMm, j.scale);
      const base = path.join(OUT, `01-plex-stack-${j.file}-${colorKey}`);
      fs.writeFileSync(base + '.svg', svg);
      await svgToPdf(svg, base + '.pdf');
      console.log('wrote', path.basename(base) + '.{svg,pdf}');
    }
  }
})();
