import test from 'node:test';
import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import fs from 'node:fs';
import vm from 'node:vm';

// Vesper Remote on the web (owner, 2026-12-15): the page the TV serves
// (assets/remote/remote.html). An http page on the Wi-Fi has no WebCrypto,
// so the page brings its own SHA-256 / HKDF / ChaCha20-Poly1305: checked here
// against node's own, then the app's protocol end to end against a fake TV.
// The shared vectors are the same ones test/vesper_remote_web_test.dart
// checks in Dart.
const html = fs.readFileSync(new URL('../assets/remote/remote.html', import.meta.url), 'utf8');
const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];

function page(strings) {
  const context = vm.createContext({TextEncoder, TextDecoder, atob, btoa});
  const source = strings ? script.replace('/*VTV_STRINGS*/{}', JSON.stringify(strings)) : script;
  vm.runInContext(source, context);
  vm.runInContext(`
    const hexIn = h => Uint8Array.from(h.match(/../g) || [], x => parseInt(x, 16));
    const hexOut = b => Array.from(b, x => x.toString(16).padStart(2, '0')).join('');`, context);
  return {context, run: code => vm.runInContext(code, context)};
}

const hex = b => Buffer.from(b).toString('hex');

function nodeSeal(key, nonce, plain, aad) {
  const c = crypto.createCipheriv('chacha20-poly1305', key, nonce, {authTagLength: 16});
  c.setAAD(aad, {plaintextLength: plain.length});
  return Buffer.concat([c.update(plain), c.final(), c.getAuthTag()]);
}

function nodeOpen(key, nonce, box, aad) {
  const d = crypto.createDecipheriv('chacha20-poly1305', key, nonce, {authTagLength: 16});
  d.setAAD(aad, {plaintextLength: box.length - 16});
  d.setAuthTag(box.subarray(box.length - 16));
  return Buffer.concat([d.update(box.subarray(0, box.length - 16)), d.final()]);
}

function frameNonce(dir, seq) {
  const n = Buffer.alloc(12);
  n[0] = dir;
  n.writeBigUInt64BE(BigInt(seq), 4);
  return n;
}

test('SHA-256, HMAC and HKDF give node\'s bytes', () => {
  const {run} = page();
  for (const len of [0, 1, 3, 55, 56, 63, 64, 65, 119, 120, 128, 300, 1000]) {
    const data = crypto.randomBytes(len);
    assert.equal(run(`hexOut(sha256(hexIn('${hex(data)}')))`),
      crypto.createHash('sha256').update(data).digest('hex'), `sha256 of ${len}`);
    const key = crypto.randomBytes(len % 90);
    assert.equal(run(`hexOut(hmacSha256(hexIn('${hex(key)}'), hexIn('${hex(data)}')))`),
      crypto.createHmac('sha256', key).update(data).digest('hex'), `hmac ${len}`);
  }
  const ikm = crypto.randomBytes(32), salt = crypto.randomBytes(40), info = Buffer.from('vesper-remote-v1/session');
  assert.equal(run(`hexOut(hkdf(hexIn('${hex(ikm)}'), hexIn('${hex(salt)}'), hexIn('${hex(info)}'), 32))`),
    Buffer.from(crypto.hkdfSync('sha256', ikm, salt, info, 32)).toString('hex'));
  assert.equal(run(`hexOut(hkdf(hexIn('${hex(ikm)}'), hexIn('${hex(salt)}'), hexIn('${hex(info)}'), 70))`),
    Buffer.from(crypto.hkdfSync('sha256', ikm, salt, info, 70)).toString('hex'));
});

test('ChaCha20-Poly1305 seals as node does and opens only what is intact', () => {
  const {run} = page();
  for (const len of [0, 1, 15, 16, 17, 63, 64, 65, 128, 200, 1500]) {
    const key = crypto.randomBytes(32), nonce = crypto.randomBytes(12);
    const plain = crypto.randomBytes(len), aad = crypto.randomBytes(len % 37);
    const mine = run(`hexOut(aeadSeal(hexIn('${hex(key)}'), hexIn('${hex(nonce)}'), hexIn('${hex(plain)}'), hexIn('${hex(aad)}')))`);
    assert.equal(mine, hex(nodeSeal(key, nonce, plain, aad)), `seal ${len}`);
    assert.equal(run(`hexOut(aeadOpen(hexIn('${hex(key)}'), hexIn('${hex(nonce)}'), hexIn('${mine}'), hexIn('${hex(aad)}')))`), hex(plain));
    const bad = Buffer.from(mine, 'hex');
    bad[bad.length - 1] ^= 1;
    assert.equal(run(`aeadOpen(hexIn('${hex(key)}'), hexIn('${hex(nonce)}'), hexIn('${hex(bad)}'), hexIn('${hex(aad)}'))`), null);
  }
});

test('the vectors Dart checks too: session key, frames both ways, the join box', () => {
  const {run} = page();
  run(`const base = Uint8Array.from({length: 32}, (_, i) => i);`);
  const session = '9ef57cf04b55ed64696a1543ddf997bb6aac69ee602c727158c35dbbcb9bcb2f';
  assert.equal(run(`hexOut(sessionKey(base, 'chal-123', 'nonce-abcdefghijklmnop'))`), session);
  assert.equal(run(`hexOut(new Cipher(hexIn('${session}')).seal({y: 'p', t: 1}).frame)`),
    '0000000000000001408cd4ea9e0689e8a535a565fab148a8387eba56acccd5522efc8629a1c016');
  assert.equal(run(`JSON.stringify(new Cipher(hexIn('${session}')).open(hexIn(
    '0000000000000001cce5710aa0f6ba4ebe55e317e3ad750c180c9abc40e2e33ee31366cbe055789d6037dbb28e6921f5f1')).json)`),
  '{"y":"ack","q":1,"d":250}');
  assert.equal(run(`sealJoin(base, {n: 'iPhone', k: 'web', t: 1}, 'vtv-remote/join/web/tv-id-1/chal-123',
    Uint8Array.from({length: 12}, (_, i) => 100 + i))`),
  'AmRlZmdoaWprbG1ub08z1eiihx8Ck7F7GtCl-vhS_LBD-jLJgeRL1IjLTxUnvN5pBBhZ8fynsdTCZcU');
});

test('a frame seen before, or another direction\'s, never opens twice', () => {
  const {run} = page();
  const key = crypto.randomBytes(32);
  const json = Buffer.from('{"y":"s"}');
  const frame = seq => Buffer.concat([Buffer.from(frameNonce(0, seq).subarray(4)),
    nodeSeal(key, frameNonce(2, seq), json, Buffer.from('vtv-remote/1'))]);
  run(`var c = new Cipher(hexIn('${hex(key)}'));`);
  assert.equal(run(`c.open(hexIn('${hex(frame(5))}')).seq`), 5);
  assert.equal(run(`c.open(hexIn('${hex(frame(5))}'))`), null);
  assert.equal(run(`c.open(hexIn('${hex(frame(3))}')).seq`), 3);
  assert.equal(run(`c.open(hexIn('${hex(frame(200))}')).seq`), 200);
  assert.equal(run(`c.open(hexIn('${hex(frame(100))}'))`), null); // older than the window
  // A frame sealed for the TV (the page's own) doesn't open here.
  const mine = Buffer.concat([Buffer.from(frameNonce(0, 201).subarray(4)),
    nodeSeal(key, frameNonce(1, 201), json, Buffer.from('vtv-remote/1'))]);
  assert.equal(run(`c.open(hexIn('${hex(mine)}'))`), null);
});

test('the key from the QR code, kept for next time; a bad one is never kept', () => {
  const {run} = page();
  const key = crypto.randomBytes(32).toString('base64url');
  run(`var store = {}; var storage = {getItem: k => store[k] ?? null, setItem: (k, v) => { store[k] = v; }};`);
  assert.equal(run(`JSON.stringify(credentials('#tvid.kid1.${key}', storage))`),
    JSON.stringify({tv: 'tvid', kid: 'kid1', key}));
  // Opened again without the '#' (typed, or a Home screen copy that lost it).
  assert.equal(run(`credentials('', storage).kid`), 'kid1');
  assert.equal(run(`credentials('#tvid.kid1.short', storage).kid`), 'kid1');
  run(`store = {};`);
  assert.equal(run(`credentials('', storage)`), null);
  assert.equal(run(`parseKey('#a.b')`), null);
  assert.equal(run(`parseKey('#a<.b.${key}')`), null);
});

/** The TV end of one socket: node's crypto, the app's protocol. */
class FakeTv {
  constructor(webKey, {tvId = 'tv-1', answer = 'ok'} = {}) {
    this.webKey = webKey;
    this.tvId = tvId;
    this.answer = answer;
    this.sockets = [];
  }
  get WS() {
    const tv = this;
    return class {
      constructor(url) { this.url = url; this.sent = []; tv.sockets.push(this); }
      send(data) { this.sent.push(data); }
      close() { this.closed = true; }
    };
  }
  get ws() { return this.sockets[this.sockets.length - 1]; }
  hello(challenge = 'chal-xyz') {
    this.challenge = challenge;
    this.ws.onmessage({data: JSON.stringify({vtv: 'remote', v: 1, id: this.tvId, n: 'Living room', pub: 'x', c: challenge})});
  }
  /** Opens the page's join like the TV's openRemoteWebJson. */
  takeJoin() {
    const join = JSON.parse(this.ws.sent.shift());
    const box = Buffer.from(join.b, 'base64url');
    assert.equal(box[0], 2);
    const who = JSON.parse(nodeOpen(this.webKey, box.subarray(1, 13), box.subarray(13),
      Buffer.from(`vtv-remote/join/web/${this.tvId}/${this.challenge}`)));
    this.session = Buffer.from(crypto.hkdfSync('sha256', this.webKey,
      Buffer.from(`${this.challenge}|${join.n}`), Buffer.from('vesper-remote-v1/session'), 32));
    this.seq = 0;
    return {join, who};
  }
  say(result) { this.ws.onmessage({data: JSON.stringify({j: result})}); }
  /** The page's next frame, opened. */
  next() {
    const frame = Buffer.from(this.ws.sent.shift());
    const seq = Number(frame.readBigUInt64BE(0));
    return JSON.parse(nodeOpen(this.session, frameNonce(1, seq), frame.subarray(8), Buffer.from('vtv-remote/1')));
  }
  send(json) {
    const seq = ++this.seq;
    const head = Buffer.alloc(8);
    head.writeBigUInt64BE(BigInt(seq));
    const frame = Buffer.concat([head, nodeSeal(this.session, frameNonce(2, seq), Buffer.from(JSON.stringify(json)),
      Buffer.from('vtv-remote/1'))]);
    this.ws.onmessage({data: frame.buffer.slice(frame.byteOffset, frame.byteOffset + frame.length)});
  }
}

function linkOn(run, context, tv, key) {
  context.tv = tv;
  context.timers = {setTimeout: (fn, ms) => { context.queued.push({fn, ms}); return 1; }, clearTimeout() {},
    setInterval: () => 2, clearInterval() {}};
  context.queued = [];
  run(`var clockNow = 1000000; var changes = 0;
    var link = new Link({cred: {tv: 'tv-1', kid: 'kid-1', key: '${key.toString('base64url')}'},
      url: 'ws://10.0.0.64:47632/vtv-play/remote', name: 'iPhone', WS: tv.WS, now: () => clockNow,
      random: n => Uint8Array.from({length: n}, (_, i) => (i * 7 + n) & 255), timers, onChange: () => changes++});
    link.start();`);
}

test('a web join: the QR key, no question; then keys, state, acks, latency', () => {
  const {run, context} = page();
  const key = crypto.randomBytes(32);
  const tv = new FakeTv(key);
  linkOn(run, context, tv, key);
  assert.equal(tv.ws.url, 'ws://10.0.0.64:47632/vtv-play/remote');
  assert.equal(run('link.status'), 'connecting');
  tv.hello();
  const {join, who} = tv.takeJoin();
  assert.equal(join.m, 'web');
  assert.equal(join.kid, 'kid-1');
  assert.ok(join.n.length >= 16 && join.n.length <= 64, 'the TV takes 16-64');
  assert.equal(who.n, 'iPhone');
  assert.equal(who.k, 'web');
  tv.say('ok');
  assert.equal(run('link.status'), 'connected');
  assert.equal(tv.next().y, 'p'); // the first ping, at once
  // A held OK: down, then up; both acked.
  run(`link.key(KEYS.ok, 'd')`);
  run(`clockNow += 5000; link.key(KEYS.ok, 'u')`);
  assert.deepEqual(tv.next(), {y: 'k', c: 23, a: 'd'});
  assert.deepEqual(tv.next(), {y: 'k', c: 23, a: 'u'});
  run(`clockNow += 7000;`);
  tv.send({y: 'ack', q: 2, d: 3000});
  assert.equal(run('link.latency.press.length'), 1);
  // rtt 12000 us, the TV 3000: press -> key = 4500 + 3000.
  assert.equal(run('link.latency.press[0]'), 7500);
  assert.match(run('link.latency.line()'), /^Press to TV 7\.5 ms/);
  run(`link.action('full_screen'); link.openTab('TV'); link.text('f1', 'news', true)`);
  assert.deepEqual(tv.next(), {y: 'a', i: 'full_screen'});
  assert.deepEqual(tv.next(), {y: 'o', i: 'TV'});
  assert.deepEqual(tv.next(), {y: 't', f: 'f1', v: 'news', s: true});
  tv.send({y: 's', now: {k: 'live', t: 'TSN 1'}, tabs: [{i: 'TV', l: 'TV'}], sec: 'TV'});
  assert.equal(run('link.state.now.t'), 'TSN 1');
  // A frame replayed by someone on the Wi-Fi: dropped.
  const sent = tv.seq;
  tv.seq = sent - 1;
  tv.send({y: 's', now: {k: 'live', t: 'Replayed'}});
  assert.equal(run('link.state.now.t'), 'TSN 1');
  // Leaving: a bye, then the socket.
  run('link.stop()');
  assert.deepEqual(tv.next(), {y: 'x'});
  assert.equal(tv.ws.closed, true);
});

test('one socket at a time: a second start does nothing, a retry closes the old one', () => {
  const {run, context} = page();
  const key = crypto.randomBytes(32);
  const tv = new FakeTv(key);
  linkOn(run, context, tv, key);
  run('link.start()');
  assert.equal(tv.sockets.length, 1);
  run('link.open()');
  assert.equal(tv.sockets.length, 2);
  assert.equal(tv.sockets[0].closed, true);
  // The old socket closing later changes nothing.
  tv.sockets[0].onclose();
  assert.equal(context.queued.length, 0);
});

test('another TV at that address: stops, says so; a refused key: scan again', () => {
  const key = crypto.randomBytes(32);
  {
    const {run, context} = page();
    const tv = new FakeTv(key, {tvId: 'someone-else'});
    linkOn(run, context, tv, key);
    tv.hello();
    assert.equal(run('link.status'), 'othertv');
    assert.equal(tv.ws.sent.length, 0, 'never sends its join to another TV');
    assert.match(run('coverText(link.status)'), /another TV/);
  }
  {
    const {run, context} = page();
    const tv = new FakeTv(key);
    linkOn(run, context, tv, key);
    tv.hello();
    tv.takeJoin();
    tv.say('refused');
    tv.ws.onclose();
    assert.equal(run('link.status'), 'refused');
    assert.equal(context.queued.length, 0, 'no retry: only a new scan helps');
    assert.match(run('coverText(link.status)'), /no longer knows this phone/);
  }
});

test('the TV out of reach three times: says to check it or scan again, keeps trying', () => {
  const {run, context} = page();
  const key = crypto.randomBytes(32);
  const tv = new FakeTv(key);
  linkOn(run, context, tv, key);
  for (let i = 0; i < 3; i++) {
    tv.ws.onclose();
    const again = context.queued.shift();
    assert.ok(again, 'tries again');
    if (i < 2) assert.equal(run('link.status'), 'lost');
    again.fn();
  }
  assert.equal(run('link.status'), 'unreachable');
  assert.match(run('coverText(link.status)'), /Can't reach the TV/);
  // The TV is back: connected, the message goes.
  tv.hello();
  tv.takeJoin();
  tv.say('ok');
  assert.equal(run('link.status'), 'connected');
  assert.equal(run('coverText(link.status)'), null);
});

test('the tiles: the pill\'s tabs, then Settings, always', () => {
  const {run} = page();
  const ids = state => JSON.parse(run(`JSON.stringify(tilesFor(${JSON.stringify(state)}).map(x => x.id))`));
  assert.deepEqual(ids({tabs: [{i: 'Home', l: 'Home'}, {i: 'TV', l: 'TV'}, {i: 'recordings', l: 'Recordings', m: true}]}),
    ['Home', 'TV', 'settings']);
  assert.deepEqual(ids({tabs: []}), ['settings']);
  assert.deepEqual(ids({}), ['settings']);
});

test('the now-on card: full screen only for what the player shows; titles are text, not HTML', () => {
  const {run} = page();
  assert.equal(run(`canFullScreen({k: 'live', t: 'x'})`), true);
  assert.equal(run(`canFullScreen({k: 'catchup', t: 'x'})`), true);
  assert.equal(run(`canFullScreen({k: 'movie', t: 'x'})`), true);
  assert.equal(run(`canFullScreen({k: 'music', t: 'x'})`), false);
  assert.equal(run(`canFullScreen(null)`), false);
  const card = run(`nowHtml({k: 'live', t: '<img src=x onerror=alert(1)>', u: 'News & "more"', l: 'javascript:alert(1)'}, {at: 0})`);
  assert.ok(!card.includes('<img src=x'), 'a channel name never becomes HTML');
  assert.ok(card.includes('&lt;img src=x onerror=alert(1)&gt;'));
  assert.ok(card.includes('News &amp; &quot;more&quot;'));
  assert.ok(!card.includes('javascript:'), 'only http(s) logos');
  assert.ok(card.includes('class="full"'));
  assert.ok(!run(`nowHtml({k: 'music', t: 'Song'}, {at: 0})`).includes('class="full"'));
  assert.match(run(`nowHtml(null, {tvName: 'Living room'})`), /Nothing is playing on the TV/);
});

test('the pad\'s zones are the app\'s', () => {
  const {run} = page();
  assert.equal(run('zoneAt(100, 100, 200)'), 'ok');
  assert.equal(run('zoneAt(100, 15, 200)'), 'up');
  assert.equal(run('zoneAt(100, 185, 200)'), 'down');
  assert.equal(run('zoneAt(15, 100, 200)'), 'left');
  assert.equal(run('zoneAt(185, 100, 200)'), 'right');
  assert.equal(run('zoneAt(2, 2, 200)'), null);
});

test('the TV\'s language: its words, placeholders filled; English otherwise', () => {
  const fr = page({'Pick a profile on {tv} first': 'Choisissez d\'abord un profil sur {tv}', 'Settings': 'Réglages'});
  assert.equal(fr.run(`statusText('notready', 'Salon')`), 'Choisissez d\'abord un profil sur Salon');
  assert.equal(fr.run(`tilesFor({tabs: []})[0].label`), 'Réglages');
  const en = page();
  assert.equal(en.run(`statusText('notready', 'Salon')`), 'Pick a profile on Salon first');
  assert.equal(en.run(`statusText('connected', 'Salon')`), null);
});

test('the page names the phone by its kind only', () => {
  const {run} = page();
  assert.equal(run(`deviceName('Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X)')`), 'iPhone');
  assert.equal(run(`deviceName('Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X)')`), 'iPad');
  assert.equal(run(`deviceName('Mozilla/5.0 (Linux; Android 14; Pixel 8) Mobile Safari')`), 'Android phone');
  assert.equal(run(`deviceName('Mozilla/5.0 (Windows NT 10.0)')`), 'Browser');
});

// Owner, 2026-12-16: the touch pad (instead of the D-pad), the app's
// TouchPadGestures in the page.
test('touch pad: swipe = an arrow, swipe + still = that arrow held, tap = OK, long press = OK held', () => {
  const {run} = page();
  const out = run(`
    const sent = [], at = {};
    let now = 0;
    const g = touchPadGestures((zone, down) => { sent.push(zone + (down ? 'v' : '^')); at[zone + (down ? 'v' : '^')] = now; });
    g.down(100, 100, 0); now = 40; g.move(140, 100, 40); g.tick(90); now = 120; g.up();
    const quick = sent.splice(0);
    g.down(100, 100, 0); now = 20; g.move(130, 101, 20);
    for (now = 50; now <= 900; now += 30) { g.move(130 + now % 3, 102, now); g.tick(now); }
    const whileHeld = sent.slice(); g.up();
    const hold = [whileHeld, sent.splice(0), at['right^'] - at['rightv']];
    g.down(100, 100, 0); g.move(104, 103, 30); g.tick(60); g.up();
    const tap = sent.splice(0);
    g.down(100, 100, 0); g.tick(300); const before = sent.length; g.tick(450); const okHeld = sent.slice(); g.up();
    const okHold = [before, okHeld, sent.splice(0)];
    g.down(100, 100, 0); g.move(140, 100, 20); for (let ms = 50; ms <= 250; ms += 30) g.tick(ms);
    const during = sent.length; g.up();
    const slow = [during, sent.splice(0)];
    g.down(100, 100, 0); g.move(130, 100, 10); g.move(175, 100, 20); g.move(220, 100, 30); g.up();
    const three = sent.splice(0);
    JSON.stringify({quick, hold, tap, okHold, slow, three});
  `);
  const r = JSON.parse(out);
  assert.deepEqual(r.quick, ['rightv', 'right^']);
  assert.deepEqual(r.hold[0], ['rightv']);
  assert.deepEqual(r.hold[1], ['rightv', 'right^']);
  assert.ok(r.hold[2] >= 550, String(r.hold[2]));
  assert.deepEqual(r.tap, ['okv', 'ok^']);
  assert.deepEqual(r.okHold, [0, ['okv'], ['okv', 'ok^']]);
  assert.deepEqual(r.slow, [0, ['rightv', 'right^']]);
  assert.deepEqual(r.three, ['rightv', 'right^', 'rightv', 'right^', 'rightv', 'right^']);
});
