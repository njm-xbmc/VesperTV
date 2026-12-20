import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/models/epg_program.dart';
import 'package:nox_iptv/models/sports.dart';
import 'package:nox_iptv/services/recording_service.dart';

import 'programme_reminders_test.dart' show programmeChannel;

/// Start early / Keep recording on everything recorded from the guide, not
/// only Sports Trak games (a Reddit user lost the end of a show,
/// 2026-12-14).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const bridge = MethodChannel('vespertv/recorder');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory directory;
  late RecordingService service;
  late DateTime t0;
  late DateTime time;
  final calls = <MethodCall>[];
  var active = <Map<String, Object>>[];

  const m = Duration(minutes: 1);
  DateTime at(int minutes) => t0.add(m * minutes);
  EpgProgram show(int from, int to, {String title = 'Show', String? plot}) =>
      EpgProgram(
          channelId: 'one',
          title: title,
          description: plot,
          start: at(from),
          stop: at(to));
  final other = programmeChannel.copyWith(id: 'p::two');

  List<dynamic> schedule() => jsonDecode(calls
      .lastWhere((c) => c.method == 'schedule')
      .arguments['items'] as String) as List;
  Map<dynamic, dynamic>? ends() =>
      calls.where((c) => c.method == 'ends').lastOrNull?.arguments['ends']
          as Map?;

  Future<void> startRunning(RecordingEntry r) async {
    active = [
      ...active,
      {'id': r.id, 'bytes': 100}
    ];
    await service.refreshStatus();
    expect(r.state, RecState.recording);
  }

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('vesper-margins-');
    final n = DateTime.now();
    t0 = DateTime(n.year, n.month, n.day, n.hour, n.minute);
    time = t0;
    calls.clear();
    active = [];
    messenger.setMockMethodCallHandler(bridge, (call) async {
      calls.add(call);
      return switch (call.method) {
        'active' => active,
        'storage' => [
            {
              'path': directory.path,
              'free': 10 << 30,
              'total': 20 << 30,
              'removable': false
            }
          ],
        'schedule' => true,
        _ => null,
      };
    });
    service = RecordingService.forTesting(directory, now: () => time);
    await service.init();
  });
  tearDown(() async {
    service.dispose();
    messenger.setMockMethodCallHandler(bridge, null);
    await directory.delete(recursive: true);
  });

  test('a guide programme and series airings get both margins', () async {
    final r = await service.recordProgramme(programmeChannel, show(60, 120));
    expect((r.startAt, r.endAt), (at(55), at(150)));
    expect((r.gameStart, r.gameEnd), (at(60), at(120)));
    expect(schedule().single['endAt'], at(150).millisecondsSinceEpoch);

    final s = await service.addSeries(
        programmeChannel,
        show(300, 330, title: 'Daily'),
        [show(300, 330, title: 'Daily'), show(600, 630, title: 'Daily')]);
    expect(s.added, 2);
    final airings = service.items.where((e) => e.seriesId == s.rule.id);
    expect({for (final e in airings) (e.startAt, e.endAt)},
        {(at(295), at(360)), (at(595), at(660))});
  });

  test('back to back on one connection: no conflict, no minute lost', () async {
    for (final channel in [programmeChannel, other]) {
      final a = await service.recordProgramme(programmeChannel, show(60, 120));
      final next = show(120, 180, title: 'Next');
      expect(service.programmeConflict(channel, next, 1), isNull);
      final b = await service.recordProgramme(channel, next);
      // Each keeps its own hour: neither the first's extra minutes nor the
      // second's early start take anything from the other.
      expect((a.startAt, a.endAt), (at(55), at(120)));
      expect((b.startAt, b.endAt), (at(120), at(210)));
      // Order doesn't matter, and the extra minutes come back.
      await service.cancelProgramme(b);
      expect(a.endAt, at(150));
      await service.cancelProgramme(a);
    }
  });

  test('a gap shorter than the margins is shared, the next one first',
      () async {
    final a = await service.recordProgramme(programmeChannel, show(60, 120));
    final b = await service.recordProgramme(other, show(140, 200));
    expect(b.startAt, at(135));
    // A few seconds for the provider to free the connection.
    expect(a.endAt, at(135).subtract(const Duration(seconds: 3)));
    expect(
        service.programmeConflict(programmeChannel, show(121, 139), 1), isNull,
        reason: 'it fits between them without the extra minutes');
    expect(service.programmeConflict(programmeChannel, show(100, 130), 1), a);
  });

  test('two connections: both keep their minutes, a third makes one give way',
      () async {
    final a = await service.recordProgramme(programmeChannel, show(60, 120),
        maxConnections: 2);
    final b =
        await service.recordProgramme(other, show(120, 180), maxConnections: 2);
    expect((a.endAt, b.startAt), (at(150), at(115)));
    final c = await service.recordProgramme(
        programmeChannel.copyWith(id: 'p::three'), show(130, 160),
        maxConnections: 2);
    expect(c.startAt, at(125));
    expect(a.endAt, at(125).subtract(const Duration(seconds: 3)));
    expect(b.gameEnd, at(180));
    // Never more than two at any moment.
    for (var i = 50; i < 220; i++) {
      final n = [a, b, c]
          .where((r) => !r.startAt.isAfter(at(i)) && r.endAt.isAfter(at(i)));
      expect(n.length, lessThan(3), reason: 'minute $i');
    }
  });

  test('the playlist\'s own connections count when known', () async {
    service.connectionsOf = (_) => 99;
    final a = await service.recordProgramme(programmeChannel, show(60, 120));
    await service.recordProgramme(other, show(120, 180));
    expect(a.endAt, at(150));
  });

  test('a new setting reaches what is scheduled and what is running', () async {
    final running =
        await service.recordProgramme(programmeChannel, show(10, 60));
    final later = await service.recordProgramme(other, show(300, 360));
    time = at(20);
    await startRunning(running);
    final started = running.startAt;
    calls.clear();
    await service.updateSettings(
        service.settings.copyWith(minutesBefore: 15, minutesAfter: 5));
    expect((later.startAt, later.endAt), (at(285), at(365)));
    expect(running.startAt, started);
    expect(running.endAt, at(65));
    expect(ends(), {running.id: at(65).millisecondsSinceEpoch});
    expect(schedule().single['startAt'], at(285).millisecondsSinceEpoch);

    await service.updateSettings(
        service.settings.copyWith(minutesBefore: 0, minutesAfter: 0));
    expect((later.startAt, later.endAt), (at(300), at(360)));
    expect(running.endAt, at(60));
    calls.clear();
    await service.updateSettings(service.settings);
    expect(ends(), isNull, reason: 'nothing moved, nothing sent');
  });

  test('recording now: the rest of the programme plus the minutes after',
      () async {
    time = at(30);
    final r = await service.recordChannel(programmeChannel,
        program: 'Show', until: at(60));
    expect((r.startAt, r.endAt), (at(30), at(90)));
    final stopped = await service.recordChannel(other, untilStopped: true);
    expect(stopped.endAt, at(30 + 240));
    expect(r.endAt, at(60), reason: 'one connection: both run until :60');
  });

  test('the next show recorded now ends the first one\'s extra minutes',
      () async {
    final a = await service.recordProgramme(programmeChannel, show(10, 60));
    time = at(20);
    await startRunning(a);
    time = at(70);
    calls.clear();
    final b = await service.recordChannel(programmeChannel,
        program: 'Next', until: at(120));
    expect(b.id, isNot(a.id));
    expect(a.endAt.isAfter(time), isFalse);
    expect(a.endAt.isBefore(a.gameEnd!), isFalse);
    final order = [for (final c in calls) c.method];
    expect(order.indexOf('ends'), lessThan(order.indexOf('schedule')),
        reason: 'the connection is let go before the new one opens');
    // Still on its own time, the running one is the answer.
    time = at(80);
    await startRunning(b);
    expect(await service.recordChannel(programmeChannel), same(b));
  });

  test('a show starting within the early minutes starts now, once', () async {
    final r = await service.recordProgramme(programmeChannel, show(3, 60));
    expect(r.startAt.isAfter(time), isTrue);
    expect(r.startAt.difference(time), lessThan(const Duration(seconds: 10)));
    final start = r.startAt;
    time = start;
    await service.updateSettings(service.settings);
    expect(r.startAt, start);
  });

  test('recordings saved by 1.0.76 get the margins on the next start',
      () async {
    final p = await service.recordProgramme(programmeChannel, show(60, 120));
    final file = File('${directory.path}/recordings.json');
    final data = jsonDecode(await file.readAsString()) as Map;
    final item = Map<String, dynamic>.from((data['items'] as List).single)
      ..remove('gameEnd')
      ..['startAt'] = at(60).millisecondsSinceEpoch
      ..['endAt'] = at(120).millisecondsSinceEpoch;
    final game = {
      ...item,
      'id': 'game',
      'programmeKey': '',
      'gameKey': 'nhl:1',
      'playlistId': 'q',
      'gameStart': at(300).millisecondsSinceEpoch,
      'startAt': at(295).millisecondsSinceEpoch,
      'endAt': at(300 + 160 + 30).millisecondsSinceEpoch,
    };
    await file.writeAsString(jsonEncode({
      ...data,
      'items': [item, game]
    }));
    calls.clear();
    final next = RecordingService.forTesting(directory, now: () => time);
    await next.init();
    final show1 = next.items.firstWhere((r) => r.id == p.id);
    expect((show1.startAt, show1.endAt), (at(55), at(150)));
    final g = next.items.firstWhere((r) => r.id == 'game');
    expect((g.startAt, g.gameEnd, g.endAt), (at(295), at(460), at(490)));
    expect(schedule(), hasLength(2));
    next.dispose();
  });

  test('a series follows a longer airing and keeps its neighbours out of it',
      () async {
    final s = await service.addSeries(programmeChannel,
        show(60, 90, title: 'Daily'), [show(60, 90, title: 'Daily')]);
    final r = service.items.single;
    Future<void> guide(List<EpgProgram> list) => service.refreshSeries(
        channels: {programmeChannel.id: programmeChannel},
        programmes: (_) async => list);
    await guide([
      show(30, 60, title: 'Before'),
      show(60, 100, title: 'Daily'),
      show(100, 160, title: 'After'),
    ]);
    expect(service.items.single, same(r));
    expect((r.gameEnd, r.endAt), (at(100), at(130)));
    // Only its neighbours listed (its own slot not in the guide): the
    // extra minutes over them don't read as "replaced".
    await guide(
        [show(30, 60, title: 'Before'), show(100, 160, title: 'After')]);
    expect(service.items.single, same(r));
    expect(service.scheduledCount(s.rule), 1);
  });

  test('games: the same rules, their own times kept', () async {
    final league = kSportsLeagues.first;
    SportsTeam team(String id) => SportsTeam(
        id: id, name: 'Team $id', shortName: 'T$id', abbreviation: id);
    SportsGame game(String id, int from) => SportsGame(
        id: id,
        league: league,
        start: at(from),
        end: at(from + 120),
        state: GameState.pre,
        statusText: '',
        home: team('${id}H'),
        away: team('${id}A'));
    final a = await service.recordGame(game('1', 60), programmeChannel);
    expect((a.startAt, a.endAt), (at(55), at(210)));
    final b = await service.recordProgramme(other, show(180, 240));
    expect((a.endAt, b.startAt), (at(180), at(180)));
  });
}
