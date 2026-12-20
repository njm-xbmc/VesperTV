// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:nox_iptv/services/cloud_transfer.dart';
import 'package:nox_iptv/services/device_transfer.dart';

/// A Windows user got "Couldn't reach the VesperTV transfer server" with the
/// server fine, and the Send log said nothing about why (2026-12-14).
void main() {
  late List<String> log;
  late DebugPrintCallback previous;
  late String base;

  setUp(() {
    log = [];
    previous = debugPrint;
    debugPrint = (String? m, {int? wrapWidth}) => log.add(m ?? '');
    base = cloudTransferBase;
  });
  tearDown(() {
    debugPrint = previous;
    cloudTransferBase = base;
  });

  Future<HttpServer> serve(int status) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((q) async {
      await q.drain<void>();
      q.response.statusCode = status;
      await q.response.close();
    });
    addTearDown(() => server.close(force: true));
    cloudTransferBase = 'http://127.0.0.1:${server.port}';
    return server;
  }

  Matcher fails(TransferError kind) => throwsA(
      isA<TransferException>().having((e) => e.kind, 'kind', kind));

  const code = '1234567890123456';

  test('a code nothing is under: the status, never the code', () async {
    await serve(404);
    await expectLater(
        downloadCloudTransfer(code), fails(TransferError.notFound));
    expect(log, ['Transfer: download answered HTTP 404']);
  });

  test('a server error on the way down and up', () async {
    await serve(502);
    await expectLater(
        downloadCloudTransfer(code), fails(TransferError.unreachable));
    await expectLater(uploadCloudTransfer({'a': 1}, const Duration(hours: 1)),
        fails(TransferError.unreachable));
    expect(log, [
      'Transfer: download answered HTTP 502',
      'Transfer: upload answered HTTP 502',
    ]);
  });

  test('nothing answering says why', () async {
    final server = await serve(200);
    await server.close(force: true);
    await expectLater(
        downloadCloudTransfer(code), fails(TransferError.unreachable));
    expect(log.single, startsWith('Transfer: 127.0.0.1 not reached ('));
    expect(log.single, isNot(contains(code)));
  });

  test('a certificate the device does not trust is named', () {
    expect(
        describeNetworkFailure(
            const HandshakeException(
                'Handshake error in client',
                OSError(
                    'CERTIFICATE_VERIFY_FAILED:\n  unable to get local issuer '
                    'certificate(handshake.cc:295)',
                    -12268)),
            const Duration(seconds: 60)),
        'secure connection: CERTIFICATE_VERIFY_FAILED: unable to get local '
        'issuer certificate(handshake.cc:295)');
    expect(
        describeNetworkFailure(
            TimeoutException('x'), const Duration(seconds: 60)),
        'no answer in 60 s');
    expect(
        describeNetworkFailure(
            http.ClientException('Connection closed'), Duration.zero),
        'connection: Connection closed');
  });
}
