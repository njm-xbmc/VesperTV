import test from 'node:test';
import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import fs from 'node:fs';
import vm from 'node:vm';

// Setup through a phone (owner, 2026-12-14): the page the TV serves at /setup
// (assets/remote/setup.html), built as WebRemotePage.setupPageIn builds it:
// the web remote's crypto and TV link (remote.html between VTV_CORE_START and
// VTV_CORE_END) put in, then the session's setup messages against a fake TV.
const remote = fs.readFileSync(new URL('../assets/remote/remote.html', import.meta.url), 'utf8');
const setup = fs.readFileSync(new URL('../assets/remote/setup.html', import.meta.url), 'utf8');
const core = remote.substring(remote.indexOf('// VTV_CORE_START'), remote.indexOf('// VTV_CORE_END'));

function page(strings = {}, lang = 'en') {
  const html = setup.replace('/*VTV_STRINGS*/{}', JSON.stringify(strings))
    .replace("/*VTV_LANG*/'en'", JSON.stringify(lang))
    .replace('/*VTV_CORE*/', core);
  const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];
  const context = vm.createContext({TextEncoder, TextDecoder, atob, btoa, setTimeout, clearTimeout});
  vm.runInContext(script, context);
  return {context, run: code => vm.runInContext(code, context)};
}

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

/** The TV's side of one web join (as test/web_remote.test.mjs's). */
class FakeTv {
  constructor(key, tvId = 'tv-1') { this.key = key; this.tvId = tvId; this.sockets = []; }
  get WS() {
    const tv = this;
    return class {
      constructor(url) { this.url = url; this.sent = []; tv.sockets.push(this); }
      send(data) { this.sent.push(data); }
      close() { this.closed = true; }
    };
  }
  get ws() { return this.sockets[this.sockets.length - 1]; }
  join() {
    this.challenge = 'chal-setup';
    this.ws.onmessage({data: JSON.stringify({vtv: 'remote', v: 1, id: this.tvId, n: 'Living room', pub: 'x', c: this.challenge})});
    const join = JSON.parse(this.ws.sent.shift());
    const box = Buffer.from(join.b, 'base64url');
    const who = JSON.parse(nodeOpen(this.key, box.subarray(1, 13), box.subarray(13),
      Buffer.from(`vtv-remote/join/web/${this.tvId}/${this.challenge}`)));
    this.session = Buffer.from(crypto.hkdfSync('sha256', this.key,
      Buffer.from(`${this.challenge}|${join.n}`), Buffer.from('vesper-remote-v1/session'), 32));
    this.seq = 0;
    this.ws.onmessage({data: JSON.stringify({j: 'ok'})});
    return {join, who};
  }
  /** The page's frames so far, opened (pings left out). */
  frames() {
    const out = [];
    while (this.ws.sent.length) {
      const frame = Buffer.from(this.ws.sent.shift());
      const seq = Number(frame.readBigUInt64BE(0));
      const m = JSON.parse(nodeOpen(this.session, frameNonce(1, seq), frame.subarray(8), Buffer.from('vtv-remote/1')));
      if (m.y !== 'p') out.push(m);
    }
    return out;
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
  context.timers = {setTimeout: () => 1, clearTimeout() {}, setInterval: () => 2, clearInterval() {}};
  run(`var states = [];
    var link = new Link({cred: {tv: 'tv-1', kid: 'kid-1', key: '${key.toString('base64url')}'},
      url: 'ws://10.0.0.64:47632/vtv-play/remote', name: 'iPhone', WS: tv.WS, now: () => 1000,
      random: n => Uint8Array.from({length: n}, (_, i) => (i * 5 + n) & 255), timers,
      onMessage: m => { if (m.y === 'ss') states.push(m); else if (m.y === 'sa') asker.answer(m); }});
    var asker = new Asker(link);
    link.start();`);
}

test('the page is built with the remote\'s own crypto and link, once', () => {
  const {run} = page();
  assert.equal(run('typeof Link'), 'function');
  assert.equal(run('typeof aeadSeal'), 'function');
  assert.equal(core.includes('class Link'), true);
  assert.equal(setup.includes('class Link'), false, 'no second copy of the link in setup.html');
});

test('the setup key: from the QR, kept under its own name, never the remote\'s', () => {
  const {run, context} = page();
  const store = new Map();
  context.storage = {getItem: k => store.get(k) ?? null, setItem: (k, v) => store.set(k, v)};
  const key = crypto.randomBytes(32).toString('base64url');
  const got = run(`setupCredentials('#tv-1.kid-9.${key}', storage)`);
  assert.equal(got.kid, 'kid-9');
  assert.ok(store.has('vtv-setup-key'));
  assert.ok(!store.has('vtv-remote-key'));
  // Opened again without the '#': the kept one.
  assert.equal(run(`setupCredentials('', storage).kid`), 'kid-9');
  assert.equal(run(`setupCredentials('#bad', storage).kid`), 'kid-9');
});

test('a setup session: the state, a step asked, a wrong password told on the phone', async () => {
  const {run, context} = page();
  const key = crypto.randomBytes(32);
  const tv = new FakeTv(key);
  linkOn(run, context, tv, key);
  const {join, who} = tv.join();
  assert.equal(join.m, 'web');
  assert.equal(join.kid, 'kid-1');
  assert.equal(who.k, 'web');
  assert.equal(run('link.status'), 'connected');
  tv.send({y: 'ss', tv: 'Living room', lang: 'en', cur: 'playlist',
    steps: [{i: 'language', st: 'done'}, {i: 'mode', st: 'done'}, {i: 'playlist'}, {i: 'finish'}]});
  assert.equal(run('states.length'), 1);
  assert.equal(run('stepsOf(states[0]).map(s => s.i).join()'), 'language,mode,playlist,finish');
  tv.frames();
  // The phone sends the playlist's login; the TV refuses it.
  const asked = run(`asker.ask('playlist', {kind: 'xtream', name: 'Home', server: 'http://p.example', user: 'me', pass: 'wrong'})`);
  const [sq] = tv.frames();
  assert.equal(sq.y, 'sq');
  assert.equal(sq.s, 'playlist');
  assert.equal(sq.v.pass, 'wrong', 'the login goes inside the sealed frame only');
  tv.send({y: 'sa', q: sq.q, ok: false, e: 'Wrong username or password.'});
  const answer = await asked;
  assert.equal(answer.ok, false);
  assert.equal(answer.e, 'Wrong username or password.');
  // "The phone is on this step now" is its own kind of ask.
  run(`asker.ask('finish', {}, true)`);
  const [go] = tv.frames();
  assert.equal(go.go, true);
  assert.equal(go.s, 'finish');
});

test('the TV\'s language changed: the page reloads for its words', () => {
  const fr = page({}, 'fr');
  assert.equal(fr.run(`needsReload({lang: 'fr'})`), false);
  assert.equal(fr.run(`needsReload({lang: 'de'})`), true);
  assert.equal(fr.run(`needsReload(null)`), false);
  const words = page({'Language': 'Langue'}, 'fr');
  assert.equal(words.run(`t('Language')`), 'Langue');
  assert.equal(words.run(`stepLabel('sports')`), 'Sports Trak');
});

test('Next tells the TV the step is passed, then goes on (owner, box 1315)', () => {
  const {run, context} = page();
  const list = "['language', 'mode', 'playlist', 'look', 'finish']";
  // Next on a step whose value is already the one picked: still passed.
  assert.equal(run(`JSON.stringify(nextFrom(${list}, 'language', true))`), '{"to":"mode","passed":"language"}');
  assert.equal(run(`JSON.stringify(nextFrom(${list}, 'look', true))`), '{"to":"finish","passed":"look"}');
  // After a step's own button (it applied already) or Skip: nothing more to tell.
  assert.equal(run(`nextFrom(${list}, 'mode', false).passed`), null);
  assert.equal(run(`nextFrom(${list}, 'gone', true).passed`), null);
  assert.match(setup, /case 'next': return next\(true\);/, 'the Next button is the one that passes a step');
  // What the TV gets for it: the step and next: true, sealed like any ask.
  const key = crypto.randomBytes(32);
  const tv = new FakeTv(key);
  linkOn(run, context, tv, key);
  tv.join();
  tv.frames();
  run(`asker.ask('language', {next: true})`);
  const [sq] = tv.frames();
  assert.equal(sq.s, 'language');
  assert.equal(sq.v.next, true);
  assert.equal(sq.go, undefined);
});
