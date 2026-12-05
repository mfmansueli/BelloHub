// Draws every frame and makes the video files: node render.mjs <playwright dir> <out dir>
import { createRequire } from 'module'; import fs from 'fs'; import { spawnSync } from 'child_process'; import path from 'path'; import { pathToFileURL } from 'url';
const [, , pw, out, only] = process.argv; const { chromium } = await import(pathToFileURL(path.join(pw, 'index.mjs')).href);
const here = path.dirname(new URL(import.meta.url).pathname); fs.mkdirSync(out, { recursive: true });
const jobs = [
  ['name-square', 1080, 1080, { name: true, same: true }, 60], ['name-story', 1080, 1920, { name: true, same: true, scale: 0.66 }, 60], ['name-wide', 1920, 1080, { name: true, same: true, scale: 0.58 }, 60], ['name-light', 1080, 1080, { name: true, same: true, ground: 'light' }, 60],
  ['name-transparent', 1080, 1080, { name: true, same: true, ground: 'none', scale: 0.8 }, 60], ['name-transparent-dark-letters', 1080, 1080, { name: true, same: true, ground: 'none', scale: 0.8, nameColor: '#1A1A1A', lineColor: '#E84A10' }, 60], ['name-short-square', 1080, 1080, { name: true, same: true, short: true }, 60],
  ['icon-square', 1080, 1080, {}, 60], ['icon-story', 1080, 1920, { scale: 0.62 }, 60], ['icon-light', 1080, 1080, { ground: 'light' }, 60], ['icon-transparent', 1080, 1080, { ground: 'none', scale: 0.8 }, 60], ['icon-short-transparent', 1080, 1080, { short: true, ground: 'none', scale: 0.8 }, 60]
].filter((j) => !only || j[0] === only);
const b = await chromium.launch();
for (const [name, w, h, opt, fps] of jobs) {
  const p = await b.newPage({ viewport: { width: 400, height: 400 } });
  await p.route('http://x/**', (r) => { const f = path.join(here, new URL(r.request().url()).pathname.slice(1) || 'blank'); fs.existsSync(f) && fs.statSync(f).isFile() ? r.fulfill({ path: f }) : r.fulfill({ contentType: 'text/html', body: '<canvas id=c></canvas>' }); });
  await p.goto('http://x/'); await p.addScriptTag({ url: 'http://x/icon-animation.js' });
  const n = await p.evaluate(async ([w, h, opt, fps]) => { const c = document.getElementById('c'); c.width = w; c.height = h; window.art = await BelloIcon.load('/', 1400); window.o = opt; return Math.round(BelloIcon.lengthOf(opt) * fps); }, [w, h, opt, fps]);
  const dir = fs.mkdtempSync(path.join(out, 'f-'));
  for (let i = 0; i < n; i++) { const u = await p.evaluate(([i, fps]) => { const c = document.getElementById('c'); BelloIcon.draw(c.getContext('2d'), c.width, c.height, i / fps, art, o); return c.toDataURL('image/png'); }, [i, fps]); fs.writeFileSync(path.join(dir, String(i).padStart(4, '0') + '.png'), Buffer.from(u.split(',')[1], 'base64')); }
  const ff = (...a) => { const r = spawnSync('ffmpeg', ['-y', '-loglevel', 'error', '-framerate', String(fps), '-i', dir + '/%04d.png', ...a]); if (r.status) console.log(name, String(r.stderr)); };
  if (opt.ground === 'none') { ff('-c:v', 'prores_ks', '-profile:v', '4444', '-pix_fmt', 'yuva444p10le', path.join(out, name + '.mov')); ff('-c:v', 'libvpx-vp9', '-pix_fmt', 'yuva420p', '-b:v', '0', '-crf', '24', path.join(out, name + '.webm')); }
  else ff('-c:v', 'libx264', '-crf', '14', '-preset', 'slow', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', path.join(out, name + '.mp4'));
  if (name === 'name-square' || name === 'icon-square') ff('-vf', 'fps=30,scale=600:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=200[p];[b][p]paletteuse=dither=sierra2_4a', '-loop', '0', path.join(out, name + '.gif'));
  fs.copyFileSync(path.join(dir, String(n - 1).padStart(4, '0') + '.png'), path.join(out, name + '-last.png'));
  fs.rmSync(dir, { recursive: true }); await p.close(); console.log(name, n, 'frames');
}
await b.close();
