// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../l10n/l10n.dart';
import '../../services/app_preferences.dart';
import '../../services/epg_service.dart';
import '../../services/parental_pin.dart';
import '../../services/play_on_tv/play_on_tv.dart';
import '../../services/playlist_manager.dart';
import '../../services/storage_service.dart';
import '../../services/viewer_profile_service.dart';
import '../settings/playlist_editor_screen.dart';
import 'phone_setup.dart';
import 'walkthrough_card.dart';
import 'walkthrough_coach.dart';
import 'walkthrough_step.dart';

/// How the setup through a phone ended on the TV.
class PhoneSetupResult {
  const PhoneSetupResult({required this.finished, required this.step});

  /// The phone pressed Finish.
  final bool finished;

  /// The step the phone was on (the remote takes over there).
  final String step;
}

/// The walkthrough's first page > Set up through my phone: one QR code, the
/// phone's page does the walkthrough, this screen follows it (the steps
/// with their check marks, the one the phone is on lit). "Use the remote
/// instead" goes back to the walkthrough on that step. Nothing typed on the
/// phone (logins, PINs) is ever shown here.
class PhoneSetupScreen extends StatefulWidget {
  const PhoneSetupScreen(
      {super.key, required this.answers, this.fresh = false, this.link});

  final WalkthroughAnswers answers;

  /// A new run of the walkthrough: a new key (an old QR stops working).
  final bool fresh;

  /// Tests: the QR's link instead of Play on TV's.
  final Future<String?> Function()? link;

  /// Where a phone can reach this device (TV boxes, Apple TV, computers).
  static bool get offered => PlayOnTv.setupHere;

  /// From the walkthrough: opens the screen, then Finish ends at the
  /// walkthrough's last page (its Done, and on Apple builds the purchase's
  /// entry point there) and the remote taking over lands on its page.
  static Future<void> open(BuildContext context, WalkthroughHost host) async {
    final fresh = host.answers[_keyMade] != true;
    host.answers[_keyMade] = true;
    final result = await Navigator.of(context).push<PhoneSetupResult>(
        MaterialPageRoute(
            builder: (_) =>
                PhoneSetupScreen(answers: host.answers, fresh: fresh)));
    if (result == null) return;
    debugPrint('PhoneSetup: the TV goes on at '
        '${result.finished ? 'the end' : result.step}');
    host.jumpTo(PhoneSetup.walkthroughPage[
            result.finished ? PhoneSetup.finish : result.step] ??
        'welcome');
  }

  /// This run made its setup key (answers are the run's: a new run makes a
  /// new key).
  static const _keyMade = 'phoneSetupKey';

  @override
  State<PhoneSetupScreen> createState() => _PhoneSetupScreenState();
}

class _PhoneSetupScreenState extends State<PhoneSetupScreen> {
  late final PhoneSetup _setup;
  String? _link;
  bool _looking = true;
  int _tries = 0;
  Timer? _again;

  bool get _on => widget.link != null || PlayOnTv.instance.enabled;

  @override
  void initState() {
    super.initState();
    _setup = PhoneSetup(
      prefs: context.read<AppPreferences>(),
      storage: context.read<StorageService>(),
      playlists: context.read<PlaylistManager>(),
      epg: context.read<EpgService>(),
      viewers: context.read<ViewerProfileService>(),
      pin: context.read<ParentalPin>(),
      answers: widget.answers,
      tvName: () => PlayOnTv.instance.name,
      editorServer: () =>
          PlaylistEditorScreen.newServer(context)..loadShownGroups = false,
      changed: PlayOnTv.instance.setupChanged,
    )..addListener(_changed);
    PlayOnTv.instance.setupHost = _setup;
    // Finish: its answer leaves for the phone first (the server sends it
    // after this), then the page is let go.
    unawaited(_setup.done
        .then((_) => Future<void>.delayed(const Duration(milliseconds: 600)))
        .then((_) {
      if (!mounted) return;
      unawaited(PlayOnTv.instance.endSetup());
      Navigator.of(context)
          .pop(const PhoneSetupResult(finished: true, step: PhoneSetup.finish));
    }));
    if (_on) unawaited(_load());
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _again?.cancel();
    _setup.removeListener(_changed);
    if (PlayOnTv.instance.setupHost == _setup) {
      PlayOnTv.instance.setupHost = null;
    }
    // The key stays (the same QR resumes) until Done or 24 h.
    unawaited(PlayOnTv.instance.closeSetupPages());
    unawaited(_setup.close());
    _setup.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final link = await (widget.link ??
            () => PlayOnTv.instance.newSetupLink(fresh: widget.fresh))
        .call();
    if (!mounted) return;
    if (link == null && ++_tries < 8) {
      _again = Timer(const Duration(milliseconds: 500), _load);
      return;
    }
    setState(() {
      _link = link;
      _looking = false;
    });
  }

  Future<void> _turnOn() async {
    await PlayOnTv.instance.setEnabled(true);
    if (!mounted) return;
    setState(() {
      _looking = true;
      _tries = 0;
    });
    unawaited(_load());
  }

  void _useRemote() => Navigator.of(context)
      .pop(PhoneSetupResult(finished: false, step: _setup.current));

  @override
  Widget build(BuildContext context) {
    // The language picked on the phone redraws this screen too.
    context.select<AppPreferences, String>((p) => p.language);
    final link = _link;
    final String body;
    if (!_on) {
      body = tr(
          'Setup through your phone uses the Play on TV switch, which is off on this device.');
    } else if (_looking) {
      body = '';
    } else if (link == null) {
      body = tr('Connect this TV to Wi-Fi to use Vesper Remote.');
    } else if (_setup.phones > 0) {
      body = _setup.busy == PhoneSetup.playlist
          ? tr('Checking the playlist…')
          : tr('{phone} is setting up this TV. Each step shows here.', {
              'phone':
                  _setup.phoneName.isEmpty ? tr('Your phone') : _setup.phoneName
            });
    } else {
      body = withWalkthroughLanHint(tr(
          "Scan with your phone's camera, on the same Wi-Fi. The whole setup is on the phone, and each step happens here at once."));
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _useRemote();
      },
      child: WalkthroughCard(
        title: tr('Set up through your phone'),
        body: body,
        actions: [
          if (!_on)
            WalkthroughAction(tr('Turn on Play on TV'), _turnOn, primary: true),
          WalkthroughAction(tr('Use the remote instead'), _useRemote,
              primary: _on),
        ],
        child: !_on
            ? null
            : _looking
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()))
                : link == null
                    ? null
                    : _content(link),
      ),
    );
  }

  Widget _content(String link) {
    final accent = Theme.of(context).colorScheme.primary;
    return Wrap(
      spacing: 28,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(8),
          child: QrImageView(
              key: const ValueKey('phone-setup-qr'),
              data: link,
              size: _setup.phones > 0 ? 120 : 180),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final step in _setup.steps)
                _StepLine(
                  key: ValueKey('phone-setup-step-$step'),
                  label: step == PhoneSetup.sports
                      ? PhoneSetup.labels[step]!
                      : tr(PhoneSetup.labels[step]!),
                  status: _setup.statusOf(step),
                  current: step == _setup.current,
                  accent: accent,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({
    super.key,
    required this.label,
    required this.status,
    required this.current,
    required this.accent,
  });

  final String label;
  final String? status;
  final bool current;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final done = status == 'done';
    final skipped = status == 'skip';
    final icon = done
        ? Icons.check_circle
        : skipped
            ? Icons.remove_circle_outline
            : current
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked;
    final color = done
        ? accent
        : current
            ? Colors.white
            : Colors.white54;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: current ? accent.withValues(alpha: 0.18) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color:
                current ? accent.withValues(alpha: 0.7) : Colors.transparent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              skipped ? '$label · ${tr('skipped')}' : label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: color,
                  fontWeight: current ? FontWeight.w700 : FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
