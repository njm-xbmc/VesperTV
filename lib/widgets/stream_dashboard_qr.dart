// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../l10n/l10n.dart';
import '../services/stream_dashboard/stream_dashboard.dart';
import 'tv_dialog_option.dart';

/// The QR to the stream dashboard ([StreamDashboard]): starts it when shown
/// (it keeps running after, until 15 min without a phone or Stop). Nothing
/// on it takes focus: the player's Stream info card stays display only.
class StreamDashboardQr extends StatefulWidget {
  const StreamDashboardQr(
      {super.key, this.size = 120, this.showAddress = false});

  final double size;
  final bool showAddress;

  @override
  State<StreamDashboardQr> createState() => _StreamDashboardQrState();
}

class _StreamDashboardQrState extends State<StreamDashboardQr> {
  final _dash = StreamDashboard.instance;

  @override
  void initState() {
    super.initState();
    _dash.addListener(_changed);
    unawaited(_dash.start().catchError((Object e) {
      debugPrint('StreamDashboard: could not start: $e');
    }));
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _dash.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final url = _dash.qrUrl;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: widget.size,
            height: widget.size,
            child: url == null
                ? const Center(child: CircularProgressIndicator())
                : Container(
                    padding: const EdgeInsets.all(6),
                    color: Colors.white,
                    child: QrImageView(
                        data: url,
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.white),
                  ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: widget.size + 40,
            child: Text(tr('Live charts on your phone (same Wi-Fi)'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ),
          if (widget.showAddress && _dash.address != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_dash.address!,
                  style: const TextStyle(color: Colors.white54, fontSize: 11)),
            ),
        ],
      ),
    );
  }
}

/// Settings > Advanced > Data pool overlay > Stream dashboard on your phone.
Future<void> showStreamDashboardDialog(BuildContext context) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Stream dashboard on your phone')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr(
                  'Scan the code with a phone on the same Wi-Fi: it shows the stream playing on this TV, live: download speed against what the stream needs, the buffer, waits, freezes, reconnects and source switches, over the last 5, 15 or 60 minutes. Nothing leaves your home network, and it stops by itself 15 minutes after the phone closes it.')),
              const SizedBox(height: 14),
              const StreamDashboardQr(size: 180, showAddress: true),
            ],
          ),
        ),
        actions: [
          TvDialogOption(
            onPressed: () {
              unawaited(StreamDashboard.instance.stop());
              Navigator.of(context).pop();
            },
            child: Text(tr('Stop the dashboard')),
          ),
          TvDialogOption(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Close')),
          ),
        ],
      ),
    );
