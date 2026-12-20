// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../l10n/l10n.dart';
import '../../services/play_on_tv/play_on_tv.dart';
import '../../utils/desktop_platform.dart';
import '../../widgets/settings_scaffold.dart';

/// Vesper Remote on the web, on the TV (owner, 2026-12-15): Settings >
/// Backup & devices > Vesper Remote and the pill's More > Vesper Remote. A
/// QR code opens the remote's page on a phone on the same Wi-Fi, served by
/// this TV, no app needed (WebRemotePage). Each opening makes a new key, a
/// phone keeps the one it scanned; Play on TV's Forget allowed phones
/// forgets them. Play on TV's switch is the remote's too (off on a computer
/// until turned on here or in Settings; Windows then asks about its firewall).
class WebRemoteQrScreen extends StatefulWidget {
  const WebRemoteQrScreen({super.key, this.link, this.computer});

  /// Tests: the link instead of Play on TV's.
  final Future<String?> Function()? link;

  /// Tests: the computer's texts (default: [isDesktop]).
  final bool? computer;

  /// Where VesperTV takes a remote: an Android TV box, an Apple TV or a
  /// computer (PlayOnTv.remoteHere).
  static bool get available => PlayOnTv.remoteHere;

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const WebRemoteQrScreen()));

  @override
  State<WebRemoteQrScreen> createState() => _WebRemoteQrScreenState();
}

class _WebRemoteQrScreenState extends State<WebRemoteQrScreen> {
  String? _link;
  bool _looking = true;
  int _tries = 0;
  Timer? _again;

  bool get _on => widget.link != null || PlayOnTv.instance.enabled;

  bool get _computer => widget.computer ?? isDesktop;
  bool get _windows => _computer && Platform.isWindows;

  /// Windows asks the first time something listens.
  Widget get _firewall => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          tr('Windows may ask the first time: allow VesperTV on private networks.'),
          style: const TextStyle(color: Colors.white70),
        ),
      );

  @override
  void initState() {
    super.initState();
    if (_on) unawaited(_load());
  }

  @override
  void dispose() {
    _again?.cancel();
    super.dispose();
  }

  /// The receiver may still be starting (just turned on, back from the
  /// background): a few looks, half a second apart.
  Future<void> _load() async {
    final link =
        await (widget.link ?? PlayOnTv.instance.newWebRemoteLink).call();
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

  @override
  Widget build(BuildContext context) {
    final link = _link;
    return SettingsScaffold(
      title: 'Vesper Remote',
      body: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          if (!_on) ...[
            Text(_computer
                ? tr(
                    'Vesper Remote uses the Play on TV switch, which is off on this computer.')
                : tr(
                    'Vesper Remote uses the Play on TV switch, which is off on this TV.')),
            if (_windows) _firewall,
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                autofocus: true,
                onPressed: _turnOn,
                icon: const Icon(Icons.cast),
                label: Text(tr('Turn on Play on TV')),
              ),
            ),
          ] else if (_looking)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (link == null)
            Text(_computer
                ? tr(
                    'Connect this computer to your home network to use Vesper Remote.')
                : tr('Connect this TV to Wi-Fi to use Vesper Remote.'))
          else ...[
            Text(_computer
                ? tr(
                    "Scan with your phone's camera: it becomes this computer's remote, no app needed.")
                : tr(
                    "Scan with your phone's camera: it becomes this TV's remote, no app needed.")),
            const SizedBox(height: 16),
            Wrap(
              spacing: 24,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(8),
                  child: QrImageView(
                      key: const ValueKey('web-remote-qr'),
                      data: link,
                      size: 190),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_computer
                          ? tr(
                              'Your phone and this computer on the same home network. Add the page to the phone\'s Home screen to keep it.')
                          : tr(
                              'Your phone and this TV on the same Wi-Fi. Add the page to the phone\'s Home screen to keep it.')),
                      const SizedBox(height: 10),
                      // The address without its key: the key is only in the
                      // code.
                      Text(link.split('#').first,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              tr('Each code is new: every phone keeps its own. Play on TV > Forget allowed phones removes them.'),
              style: const TextStyle(color: Colors.white70),
            ),
            if (_windows) _firewall,
          ],
        ],
      ),
    );
  }
}
