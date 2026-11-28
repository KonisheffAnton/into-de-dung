// Limited script smoke check with DOM/image stubs; not browser or pixel QA.
const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const path = require('node:path');
const html = fs.readFileSync(path.join(__dirname, 'index.html'), 'utf8');
const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];
let overlays = [];
class Element {
  constructor() { this.children = []; this.nodes = new Map(); this.events = {}; this.dataset = {}; this.value = '45'; this.checked = true; }
  append(el) { this.children.push(el); }
  remove() { this.removed = true; }
  addEventListener(type, fn) { this.events[type] = fn; }
  querySelector(selector) { if (!this.nodes.has(selector)) this.nodes.set(selector, new Element()); return this.nodes.get(selector); }
  querySelectorAll(selector) {
    if (selector === '.card') return this.children;
    if (selector === '.field canvas') return [this.querySelector('field1'), this.querySelector('field2')];
    if (selector === '.field-label') return [];
    return [];
  }
  getContext() {
    if (!this.ctx) this.ctx = {
      globalAlpha: 1, save() {}, restore() { this.globalAlpha = 1; },
      drawImage(img) { if (img.isOverlay) overlays.push(this.globalAlpha); },
      getImageData() { return { data: new Uint8ClampedArray([0, 255, 0, 255]) }; }
    };
    return this.ctx;
  }
}
const images = [];
class FakeImage {
  constructor() { this.complete = false; this.naturalWidth = 1; this.naturalHeight = 1; images.push(this); }
  set src(value) { this.url = value; }
}
const document = new Element(); document.createElement = () => new Element();
const context = vm.createContext({ document, Image: FakeImage, location: { reload() {} }, Uint8ClampedArray });
vm.runInContext(script, context);
assert.equal(document.querySelector('#grid').children.length, 10);
assert.equal(images.length, 6);
for (let i = 0; i < images.length; i++) { images[i].complete = true; images[i].isOverlay = i > 0; images[i].onload?.(); }
assert.match(document.querySelector('#assetCount').textContent, /PixelLab: 0 из 5/);
overlays = [];
document.querySelector('#opacity').value = '75';
document.querySelector('#opacity').events.input();
assert.equal(overlays.length, 10); assert.ok(overlays.every(a => a === 0.75));
assert.equal(document.querySelector('#opacityLabel').textContent, '75%');
overlays = [];
document.querySelector('#effect').checked = false;
document.querySelector('#effect').events.change();
assert.equal(overlays.length, 0);
console.log('PASS: 10 cards, PL placeholders, image callbacks, opacity slider, clean-field toggle (stub DOM only).');
