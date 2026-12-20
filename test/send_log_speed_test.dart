import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/services/app_log.dart';

/// Owner, 2026-12-19: Send log "takes long to send" since the Storage
/// section came (it walks every folder and counts the catalog's rows). The
/// log never waits more than [AppLog.storageWait] for it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => AppLog.debugStorageSection = null);

  test('a slow Storage section: the log comes without it, in time', () async {
    AppLog.debugStorageSection = () async {
      await Future<void>.delayed(const Duration(seconds: 30));
      return '== Storage\nnever\n';
    };
    final watch = Stopwatch()..start();
    final text = await AppLog.collect();
    expect(watch.elapsed, lessThan(const Duration(seconds: 8)));
    expect(text, contains('not measured in 4 s'));
    expect(text, isNot(contains('never')));
    expect(AppLog.lastCollectTimings, startsWith('built in '));
  });

  test('a quick one is kept', () async {
    AppLog.debugStorageSection = () async => '== Storage\nfree 1 MB\n';
    final text = await AppLog.collect();
    expect(text, contains('free 1 MB'));
  });
}
