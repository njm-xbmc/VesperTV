import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/channel_name_events.dart';
import 'package:nox_iptv/utils/time_format.dart';

/// Owner's log, 2026-12-16: NHL 02 / NHL 04 answered 404 at 18:33 for their
/// 20:30 / 21:00 ET games (the provider sends nothing before the event).
void main() {
  setUp(() => TimeFormat.use24h = false);
  tearDown(() => TimeFormat.use24h = true);

  const slot = 'NHL 02: New York Islanders vs. Colorado Avalanche '
      '(Avalanche Broadcast) @ 16 Dec 08:30 PM ET';
  // 18:33 ET = 23:33 UTC.
  final before = DateTime.utc(2026, 12, 16, 23, 33);
  final start = DateTime.utc(2026, 12, 17, 1, 30);
  String at(DateTime t) => TimeFormat.hm.format(t.toLocal());

  test('a 404 before the event: when it starts, in the viewer\'s time', () {
    final said = eventNotStartedMessage(slot,
        'Source error [HTTP 404 Not Found] [ERROR_CODE_IO_BAD_HTTP_STATUS]',
        now: before);
    expect(said, isNotNull);
    expect(said, contains(at(start)));
  });

  test('410 and an empty answer too; mpv\'s "HTTP 404" line too', () {
    expect(eventNotStartedMessage(slot, '[HTTP 410 Gone]', now: before),
        isNotNull);
    expect(
        eventNotStartedMessage(slot, '[SOURCE_REPLY:empty HTTP 200]',
            now: before),
        isNotNull);
    expect(eventNotStartedMessage(slot, 'HTTP 404', now: before), isNotNull);
  });

  test('tomorrow: says so', () {
    final said = eventNotStartedMessage(slot, '[HTTP 404 Not Found]',
        now: start.subtract(const Duration(hours: 30)));
    expect(said, contains('tomorrow'));
  });

  test('not for an event that started, another error, or a plain channel', () {
    expect(
        eventNotStartedMessage(slot, '[HTTP 404 Not Found]',
            now: start.add(const Duration(minutes: 5))),
        isNull);
    expect(eventNotStartedMessage(slot, '[HTTP 403 Forbidden]', now: before),
        isNull);
    expect(eventNotStartedMessage(slot, '[HTTP 503]', now: before), isNull);
    expect(
        eventNotStartedMessage('US: ESPN HD', '[HTTP 404 Not Found]',
            now: before),
        isNull);
  });
}
