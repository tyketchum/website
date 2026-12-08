// Regenerates docs/og.png (1200x630 share card) and docs/apple-touch-icon.png (180x180).
// Run from the repo root: node scripts/render-images.js
// Needs Node and Playwright with Chromium. Rerun only if your name, title or headshot changes.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..');
const headshot = 'data:image/jpeg;base64,' +
  fs.readFileSync(path.join(root, 'docs/ty-ketchum.jpg')).toString('base64');

const font = `font-family: Inter, -apple-system, 'Segoe UI', Roboto, Arial, sans-serif;`;

const og = `<!doctype html><html><body style="margin:0">
<div style="width:1200px;height:630px;background:#fbfaf7;display:flex;align-items:center;gap:72px;padding:0 96px;box-sizing:border-box;${font}">
  <img src="${headshot}" style="width:300px;height:300px;border-radius:50%;flex:none">
  <div>
    <div style="font-size:76px;font-weight:700;letter-spacing:-0.02em;color:#1d1d1b;line-height:1.05">Ty Ketchum</div>
    <div style="font-size:34px;color:#4d4a45;margin-top:22px;line-height:1.35">Data and AI advisor<br>Fort Worth, Texas</div>
    <div style="font-size:26px;color:#a8420c;margin-top:30px;font-weight:600">tyketchum.com</div>
  </div>
</div></body></html>`;

const icon = `<!doctype html><html><body style="margin:0">
<div style="width:180px;height:180px;background:#a8420c;display:flex;align-items:center;justify-content:center;${font}">
  <span style="color:#fff;font-size:84px;font-weight:700;letter-spacing:-0.03em">TK</span>
</div></body></html>`;

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ deviceScaleFactor: 1 });
  await page.setViewportSize({ width: 1200, height: 630 });
  await page.setContent(og);
  await page.screenshot({ path: path.join(root, 'docs/og.png') });
  await page.setViewportSize({ width: 180, height: 180 });
  await page.setContent(icon);
  await page.screenshot({ path: path.join(root, 'docs/apple-touch-icon.png') });
  await browser.close();
})();
