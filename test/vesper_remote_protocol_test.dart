import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/vesper_remote/remote_protocol.dart';

/// Vesper Remote's wire format: the session frames (sequence numbers, the
/// replay window, the two directions), the messages and the latency stats.
void main() {
  final key = List<int>.generate(32, (i) => i * 7 % 256);

  RemoteCipher phone() => RemoteCipher(key,
      sending: RemoteDirection.toTv, receiving: RemoteDirection.toPhone);
  RemoteCipher tv() => RemoteCipher(key,
      sending: RemoteDirection.toPhone, receiving: RemoteDirection.toTv);

  group('frames', () {
    test('a sealed message opens on the other side, numbered from 1', () async {
      final p = phone(), t = tv();
      final a =
          await p.seal(const RemoteKey(22, RemoteKeyAction.down).toJson());
      final b = await p.seal(const RemoteKey(22, RemoteKeyAction.up).toJson());
      expect(a.seq, 1);
      expect(b.seq, 2);
      final first = await t.open(a.frame);
      final second = await t.open(b.frame);
      expect(first!.seq, 1);
      expect(RemoteMessage.fromJson(first.json), isA<RemoteKey>());
      expect((RemoteMessage.fromJson(second!.json)! as RemoteKey).action,
          RemoteKeyAction.up);
    });

    test('the same frame twice is taken once (replay)', () async {
      final p = phone(), t = tv();
      final a = await p.seal(const RemoteAction('home').toJson());
      expect(await t.open(a.frame), isNotNull);
      expect(await t.open(a.frame), isNull);
      expect(await t.open(Uint8List.fromList(a.frame)), isNull);
    });

    test('a frame never opens in its own direction (reflected back)', () async {
      final p = phone();
      final a = await p.seal(const RemoteAction('home').toJson());
      // The phone's own frame sent back to it: other direction's nonce.
      expect(await p.open(a.frame), isNull);
    });

    test('another key, a changed byte or a cut frame never opens', () async {
      final p = phone(), t = tv();
      final other = RemoteCipher(List<int>.filled(32, 1),
          sending: RemoteDirection.toPhone, receiving: RemoteDirection.toTv);
      final a = await p.seal(const RemoteOpen('sports').toJson());
      expect(await other.open(a.frame), isNull);
      final changed = Uint8List.fromList(a.frame)..[12] ^= 0x40;
      expect(await t.open(changed), isNull);
      expect(await t.open(a.frame.sublist(0, 20)), isNull);
      // A changed number: its nonce no longer matches the seal.
      final renumbered = Uint8List.fromList(a.frame)..[7] = 9;
      expect(await t.open(renumbered), isNull);
      // A forged frame didn't use up the real one's number.
      expect(await t.open(a.frame), isNotNull);
    });

    test('out of order inside the window is taken, each number once', () async {
      final p = phone(), t = tv();
      final frames = [
        for (var i = 0; i < 5; i++) (await p.seal(RemotePing(i).toJson())).frame
      ];
      expect(await t.open(frames[4]), isNotNull);
      expect(await t.open(frames[1]), isNotNull);
      expect(await t.open(frames[1]), isNull);
      expect(await t.open(frames[0]), isNotNull);
      expect(await t.open(frames[3]), isNotNull);
      expect(await t.open(frames[2]), isNotNull);
    });

    test('older than the window is refused', () async {
      final p = phone(), t = tv();
      final first = (await p.seal(const RemotePing(0).toJson())).frame;
      ({int seq, Uint8List frame})? last;
      for (var i = 0; i < RemoteReplayWindow.size + 1; i++) {
        last = await p.seal(RemotePing(i).toJson());
      }
      expect(await t.open(last!.frame), isNotNull);
      expect(await t.open(first), isNull);
    });
  });

  group('replay window', () {
    test('takes each number once, up to 64 back', () {
      final w = RemoteReplayWindow();
      for (var i = 1; i <= 200; i++) {
        expect(w.accept(i), isTrue, reason: 'seq $i');
      }
      expect(w.accept(200), isFalse);
      expect(w.accept(150), isFalse);
      expect(w.accept(0), isFalse);
      expect(w.accept(-3), isFalse);
      expect(w.top, 200);
    });

    test('gaps fill in later; the window edge holds', () {
      final w = RemoteReplayWindow();
      expect(w.accept(100), isTrue);
      expect(w.accept(37), isTrue); // 63 back: the oldest in the window
      expect(w.accept(36), isFalse); // 64 back: out
      expect(w.accept(37), isFalse);
      expect(w.accept(99), isTrue);
      expect(w.accept(164), isTrue); // 64 ahead: everything older drops
      expect(w.accept(100), isFalse);
      expect(w.accept(101), isTrue);
      expect(w.check(101), isFalse);
      expect(w.accept(1000), isTrue); // a far jump keeps only itself
      expect(w.accept(999), isTrue);
      expect(w.accept(1000), isFalse);
    });
  });

  group('messages', () {
    test('each message round-trips', () {
      final messages = <RemoteMessage>[
        const RemoteKey(23, RemoteKeyAction.press),
        const RemoteAction('opt:recall'),
        const RemoteOpen('hub'),
        const RemoteText('f1', 'the office', submit: true),
        const RemoteReorder(['TV', 'sports'], ['recordings']),
        const RemotePing(123),
        const RemoteBye(),
        const RemoteAck(7, 900),
        const RemotePong(55, 120),
      ];
      for (final m in messages) {
        final back = RemoteMessage.fromJson(m.toJson());
        expect(back, isNotNull, reason: '$m');
        expect(back!.toJson(), m.toJson());
      }
    });

    test('state round-trips: now on, tabs, field, password never sent', () {
      const state = RemoteState(
        now: RemoteNow(
            kind: 'live',
            title: 'TSN 1',
            subtitle: 'NHL Hockey',
            logo: 'https://example.com/tsn.png',
            startMs: 1000,
            endMs: 2000),
        section: 'TV',
        tabs: [
          RemoteTab('Home', 'Home'),
          RemoteTab('TV', 'TV'),
          RemoteTab('recordings', 'Recordings', inMore: true),
        ],
        field: RemoteField(
            id: 'a1', kind: 'password', label: 'Password', value: 'secret'),
        muted: true,
        profile: 'Main',
      );
      final back =
          (RemoteMessage.fromJson(const RemoteStateMessage(state).toJson())!
                  as RemoteStateMessage)
              .state;
      expect(back.now!.title, 'TSN 1');
      expect(back.now!.subtitle, 'NHL Hockey');
      expect(back.pillTabs.map((t) => t.id), ['Home', 'TV']);
      expect(back.moreTabs.single.id, 'recordings');
      expect(back.field!.secret, isTrue);
      expect(back.field!.value, '');
      expect(const RemoteStateMessage(state).toJson().toString(),
          isNot(contains('secret')));
      expect(back.muted, isTrue);
      expect(back.ready, isTrue);
    });

    test('a logo that isn\'t a web address is dropped', () {
      final now = RemoteNow.fromJson(
          {'k': 'live', 't': 'A', 'l': 'file:///data/data/x'});
      expect(now!.logo, '');
    });

    test('text is cut to the limit; bad messages give null', () {
      final long = 'x' * (kRemoteTextLimit + 50);
      final t = RemoteMessage.fromJson({'y': 't', 'f': 'a', 'v': long})!
          as RemoteText;
      expect(t.value.length, kRemoteTextLimit);
      expect(RemoteMessage.fromJson({'y': 'k', 'c': 'x', 'a': 'd'}), isNull);
      expect(RemoteMessage.fromJson({'y': 'zz'}), isNull);
      expect(RemoteMessage.fromJson({'y': 'r', 'tabs': 'x'}), isNull);
    });

    test('only VesperTV\'s keys: no Home, power or volume', () {
      expect(RemoteKeys.allowed(RemoteKeys.ok), isTrue);
      expect(RemoteKeys.allowed(RemoteKeys.back), isTrue);
      expect(RemoteKeys.allowed(RemoteKeys.digit(5)), isTrue);
      expect(RemoteKeys.allowed(RemoteKeys.channelUp), isTrue);
      expect(RemoteKeys.allowed(3), isFalse); // Android Home
      expect(RemoteKeys.allowed(26), isFalse); // power
      expect(RemoteKeys.allowed(24), isFalse); // volume up
      expect(RemoteKeys.allowed(25), isFalse); // volume down
      expect(RemoteKeys.allowed(164), isFalse); // the TV's mute
    });
  });

  group('latency', () {
    test('press -> TV key = the way out + the TV\'s own time', () {
      // 20 ms round trip, the TV took 2 ms: 9 ms out, then 2 ms.
      expect(RemoteLatency.pressToKey(20000, 2000), 11000);
      expect(RemoteLatency.pressToKey(10000, 0), 5000);
      // A TV time longer than the round trip can't be: capped.
      expect(RemoteLatency.pressToKey(4000, 9000), 4000);
    });

    test('p50 / p90 over the kept presses; pings count as round trips only',
        () {
      final l = RemoteLatency(keep: 10);
      expect(l.p50, isNull);
      expect(l.summary, contains('-'));
      for (var i = 1; i <= 10; i++) {
        l.add(i * 2000, 0); // press -> key = i ms
      }
      expect(l.p50, inInclusiveRange(5000, 6000));
      expect(l.p90, 9000);
      expect(l.last, 10000);
      l.add(50000, 0, press: false);
      expect(l.presses, 10);
      expect(l.rttP90, greaterThanOrEqualTo(18000));
      // Only the last 10 count.
      for (var i = 0; i < 10; i++) {
        l.add(2000, 0);
      }
      expect(l.p90, 1000);
      expect(l.count, 21);
      expect(l.summary, startsWith('press -> TV 1.0 ms (p50 1.0, p90 1.0'));
    });
  });

  test('the session key depends on the challenge and the phone\'s nonce',
      () async {
    final a = await deriveRemoteSessionKey(key, 'c1', 'n1');
    final b = await deriveRemoteSessionKey(key, 'c1', 'n1');
    final c = await deriveRemoteSessionKey(key, 'c2', 'n1');
    final d = await deriveRemoteSessionKey(key, 'c1', 'n2');
    expect(a, b);
    expect(a, isNot(c));
    expect(a, isNot(d));
    expect(a, isNot(key));
    expect(a.length, 32);
  });
}
