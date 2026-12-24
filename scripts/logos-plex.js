const fs = require('fs');
const path = require('path');
const opentype = require('opentype.js');
const sharp = require('sharp');

const OUT = path.join(__dirname, '..', 'generated');
fs.mkdirSync(OUT, { recursive: true });
fs.mkdirSync(OUT, { recursive: true });

function loadFont(pkg, file) {
  const buf = fs.readFileSync(path.join(__dirname, '..', 'fonts', pkg, file));
  return opentype.parse(buf.buffer.slice(buf.byteOffset, buf.byteOffset + buf.byteLength));
}
const F = {
  s400: loadFont('ibm-plex-sans', 'ibm-plex-sans-latin-400-normal.woff'),
  s500: loadFont('ibm-plex-sans', 'ibm-plex-sans-latin-500-normal.woff'),
  s600: loadFont('ibm-plex-sans', 'ibm-plex-sans-latin-600-normal.woff'),
  m400: loadFont('ibm-plex-mono', 'ibm-plex-mono-latin-400-normal.woff'),
  m500: loadFont('ibm-plex-mono', 'ibm-plex-mono-latin-500-normal.woff'),
  m600: loadFont('ibm-plex-mono', 'ibm-plex-mono-latin-600-normal.woff'),
};

const owlD = fs.readFileSync(path.join(__dirname, '..', 'source', 'owl-vector-traced.svg'), 'utf8').match(/<path d="([^"]+)"/)[1];
const OB = { x0: 3.6, y0: 9.9, w: 250.8, h: 367.3 }; // content bbox in trace units

const K = '#000';
const W = '#fff';

function owl(cx, top, height, color = K) {
  const s = height / OB.h;
  const x = cx - (OB.w * s) / 2 - OB.x0 * s;
  const y = top - OB.y0 * s;
  return `<g transform="translate(${x.toFixed(2)} ${y.toFixed(2)}) scale(${s.toFixed(5)})"><path fill="${color}" fill-rule="evenodd" d="${owlD}"/></g>`;
}
const ring = (r, w, color = K) => `<circle cx="300" cy="300" r="${r}" fill="none" stroke="${color}" stroke-width="${w}"/>`;
const disc = (r, color = K) => `<circle cx="300" cy="300" r="${r}" fill="${color}"/>`;
const rule = (x, y, w, h, color = K) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${color}"/>`;

function glyphStream(font, text, size, trackingEm) {
  const scale = size / font.unitsPerEm;
  const glyphs = font.stringToGlyphs(text);
  const items = [];
  let x = 0;
  for (let i = 0; i < glyphs.length; i++) {
    const g = glyphs[i];
    if (i > 0) x += font.getKerningValue(glyphs[i - 1], g) * scale;
    const w = g.advanceWidth * scale;
    items.push({ g, x, w });
    x += w + (i < glyphs.length - 1 ? trackingEm * size : 0);
  }
  return { items, width: x };
}

function textLine(font, text, size, trackingEm, cx, baseline, color = K) {
  const { items, width } = glyphStream(font, text, size, trackingEm);
  const x0 = cx - width / 2;
  const d = items.map(({ g, x }) => g.getPath(x0 + x, baseline, size).toPathData(2)).join(' ');
  return { svg: `<path fill="${color}" d="${d}"/>`, width };
}

function textOnArc(font, text, size, trackingEm, R, placement, color = K, cy = 300) {
  const dir = placement === 'top' ? 1 : -1;
  const { items, width } = glyphStream(font, text, size, trackingEm);
  const total = width / R;
  const a0 = (placement === 'top' ? 0 : Math.PI) - (dir * total) / 2;
  const parts = items.map(({ g, x, w }) => {
    const a = a0 + (dir * (x + w / 2)) / R;
    const px = 300 + R * Math.sin(a);
    const py = cy - R * Math.cos(a);
    let deg = (a * 180) / Math.PI;
    if (placement === 'bottom') deg -= 180;
    return `<path fill="${color}" transform="translate(${px.toFixed(2)} ${py.toFixed(2)}) rotate(${deg.toFixed(3)}) translate(${(-w / 2).toFixed(2)} 0)" d="${g.getPath(0, 0, size).toPathData(2)}"/>`;
  });
  return `<g>${parts.join('')}</g>`;
}

function svgDoc(body, title) {
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 600" width="600" height="600" role="img" aria-label="${title}">
  <title>${title}</title>
${body}
</svg>
`;
}

/* Layout constants: circle r=281, hairline 3. Title-case name = IBM Plex Sans 600.
   Labels = IBM Plex Mono, uppercase, tracked. All spacing on a 4px rhythm. */

const NAME = 'Steffen Uhlig';
const CAPS = 'STEFFEN UHLIG';
const CRAFT = 'HOBBYTISCHLER';

const variants = [];
function add(v) { variants.push(v); }

// 01 — Plex Stack
add({
  id: '01', slug: 'plex-stack', name: 'Plex Stack',
  text() {
    return [
      ring(281, 3),
      owl(300, 79, 300),
      textLine(F.s600, NAME, 52, -0.008, 300, 445).svg,
      rule(234, 481, 132, 2.5),
      textLine(F.m500, CRAFT, 24, 0.16, 300, 523).svg,
    ];
  },
  icon: () => [ring(281, 3), owl(300, 122, 356)],
});

// 02 — Curved Seal
add({
  id: '02', slug: 'curved-seal', name: 'Curved Seal',
  text() {
    return [
      ring(281, 2.5),
      owl(300, 128, 326),
      textOnArc(F.s600, CAPS, 30, 0.12, 244, 'top'),
      textOnArc(F.m500, CRAFT, 16, 0.26, 238, 'bottom'),
    ];
  },
  icon: () => [ring(281, 2.5), ring(272, 1.2), owl(300, 135, 330)],
});

// 03 — Inverse
add({
  id: '03', slug: 'inverse', name: 'Inverse',
  text() {
    return [
      disc(281),
      owl(300, 110, 315, W),
      textLine(F.s600, NAME, 38, -0.004, 300, 480, W).svg,
      rule(264, 507, 72, 2, W),
      textLine(F.m400, CRAFT, 14, 0.30, 300, 536, W).svg,
    ];
  },
  icon: () => [disc(281), owl(300, 120, 360, W)],
});

// 04 — Inverse Seal
add({
  id: '04', slug: 'inverse-seal', name: 'Inverse Seal',
  text() {
    return [
      disc(281),
      owl(300, 124, 336, W),
      textOnArc(F.s600, CAPS, 27, 0.12, 242, 'top', W),
      textOnArc(F.m500, CRAFT, 16, 0.26, 238, 'bottom', W),
    ];
  },
  icon: () => [disc(281), ring(259, 1.5, W), owl(300, 127.5, 345, W)],
});

// 05 — One Line
add({
  id: '05', slug: 'one-line', name: 'One Line',
  text() {
    const a = 'Steffen Uhlig';
    const dash = ' \u2014 ';
    const b = 'Hobbytischler';
    const size = 25;
    const wa = F.s600.getAdvanceWidth(a, size);
    const wd = F.s500.getAdvanceWidth(dash, size);
    const wb = F.s400.getAdvanceWidth(b, size);
    const total = wa + wd + wb;
    const x0 = 300 - total / 2;
    const base = 502;
    const d1 = F.s600.getPath(a, x0, base, size).toPathData(2);
    const d2 = F.s500.getPath(dash, x0 + wa, base, size).toPathData(2);
    const d3 = F.s400.getPath(b, x0 + wa + wd, base, size).toPathData(2);
    return [
      ring(281, 3),
      owl(300, 96, 322),
      `<path fill="${K}" d="${d1}"/>`,
      `<path fill="${K}" d="${d2}"/>`,
      `<path fill="${K}" d="${d3}"/>`,
    ];
  },
  icon: () => [ring(281, 3), owl(300, 120, 344), rule(252, 492, 96, 2)],
});

// 06 — Mono Lockup
add({
  id: '06', slug: 'mono-lockup', name: 'Mono Lockup',
  text() {
    return [
      ring(281, 3),
      owl(300, 92, 300),
      textLine(F.m600, CAPS, 30, 0.13, 300, 452).svg,
      textLine(F.m400, 'hobbytischler', 17, 0.14, 300, 498).svg,
    ];
  },
  icon: () => [ring(281, 3), owl(300, 122, 356)],
});

// 07 — Bench
add({
  id: '07', slug: 'bench', name: 'Bench',
  text() {
    return [
      ring(281, 3),
      rule(150, 428, 300, 3),
      owl(300, 132, 296),
      textLine(F.s600, NAME, 40, -0.004, 300, 478).svg,
      textLine(F.m400, CRAFT, 14, 0.26, 300, 518).svg,
    ];
  },
  icon: () => [ring(281, 3), rule(155, 444, 290, 3), owl(300, 114, 330)],
});

// 08 — Split Caps
add({
  id: '08', slug: 'split-caps', name: 'Split Caps',
  text() {
    return [
      ring(281, 3),
      owl(300, 94, 280),
      textLine(F.s600, 'STEFFEN', 40, 0.06, 300, 432).svg,
      textLine(F.s600, 'UHLIG', 40, 0.06, 300, 482).svg,
      textLine(F.m400, CRAFT, 14, 0.30, 300, 524).svg,
    ];
  },
  icon: () => [ring(281, 2), owl(300, 122, 356)],
});

// 09 — Runner
add({
  id: '09', slug: 'runner', name: 'Runner',
  text() {
    return [
      ring(281, 3.5),
      owl(300, 116, 310),
      textOnArc(F.m600, CAPS, 19, 0.34, 244, 'top'),
      textOnArc(F.m400, CRAFT, 16, 0.38, 236, 'bottom'),
    ];
  },
  icon: () => [ring(281, 4), owl(300, 125, 350)],
});

// 10 — Large Owl
add({
  id: '10', slug: 'large-owl', name: 'Large Owl (name only)',
  text() {
    return [
      ring(281, 3),
      owl(300, 98, 354),
      textOnArc(F.s600, NAME, 36, 0.02, 246, 'bottom'),
    ];
  },
  icon: () => [ring(281, 2.5), owl(300, 116, 368)],
});

const written = [];
for (const v of variants) {
  for (const mode of ['text', 'icon']) {
    const body = '  <g>' + v[mode]().join('\n    ') + '</g>';
    const title = `Owl logo ${v.id} ${v.name} (${mode})`;
    const file = path.join(OUT, `${v.id}-${v.slug}-${mode}.svg`);
    fs.writeFileSync(file, svgDoc(body, title));
    written.push(file);
  }
}
console.log('wrote', written.length, 'files');

async function makeSheet(mode, file) {
  const tileW = 320, tileH = 360, cols = 5, rows = 2;
  const Wpx = cols * tileW, Hpx = rows * tileH;
  const composites = [];
  for (let i = 0; i < variants.length; i++) {
    const v = variants[i];
    const f = path.join(OUT, `${v.id}-${v.slug}-${mode}.svg`);
    const png = await sharp(f, { density: 200 }).resize(300, 300, { fit: 'contain' })
      .flatten({ background: '#ffffff' }).png().toBuffer();
    const c = i % cols, r = (i / cols) | 0;
    composites.push({ input: png, left: c * tileW + 10, top: r * tileH + 10 });
  }
  const base = await sharp({ create: { width: Wpx, height: Hpx, channels: 3, background: '#f3f3f3' } })
    .composite(composites).png().toBuffer();
  const labels = variants.map((v, i) => {
    const c = i % cols, r = (i / cols) | 0;
    return textLine(F.m400, `${v.id}  ${v.name}`, 14, 0.05, c * tileW + tileW / 2, r * tileH + 344, '#3a3a3a').svg;
  });
  const overlay = `<svg xmlns="http://www.w3.org/2000/svg" width="${Wpx}" height="${Hpx}">${labels.join('')}</svg>`;
  await sharp(base).composite([{ input: Buffer.from(overlay), left: 0, top: 0 }]).png().toFile(file);
  console.log('sheet', file);
}
(async () => {
  await makeSheet('text', path.join(OUT, 'sheet-text.png'));
  await makeSheet('icon', path.join(OUT, 'sheet-icon.png'));
})();
