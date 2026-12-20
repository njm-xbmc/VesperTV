import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import 'device_memory_service.dart';

/// Let's Encrypt's root certificates for the devices that may lack them:
/// Android 7.0 and Windows.
///
/// Android added ISRG Root X1 in 7.1.1 (SDK 25) and ISRG Root X2 in 14. On a 7.0
/// device (the app's minimum, e.g. 2015 Sony Bravia TVs) every HTTPS link whose
/// certificate comes from Let's Encrypt fails the TLS handshake: channel logos,
/// movie / show posters, add-ons. Flutter's HTTP client trusts the device's own
/// root store, so the images stayed blank while other apps (with their own
/// roots) showed them (Discord, 2026-11-26). The Android side of the player gets
/// the same two roots from `res/xml/network_security_config.xml`.
///
/// Windows: the store holds only the roots Windows has fetched so far (it
/// fetches one when a Windows program first needs it), and Dart's TLS reads
/// the store without fetching. A PC without ISRG Root X1 couldn't reach the
/// transfer server, which was fine (a Windows user, 2026-12-14). A PC that has
/// them takes a second copy without complaint.
class ExtraRootCerts {
  ExtraRootCerts._();

  /// ISRG Root X1 (RSA, valid to 2035).
  static const isrgRootX1 = '''-----BEGIN CERTIFICATE-----
MIIFazCCA1OgAwIBAgIRAIIQz7DSQONZRGPgu2OCiwAwDQYJKoZIhvcNAQELBQAwTzELMAkGA1UE
BhMCVVMxKTAnBgNVBAoTIEludGVybmV0IFNlY3VyaXR5IFJlc2VhcmNoIEdyb3VwMRUwEwYDVQQD
EwxJU1JHIFJvb3QgWDEwHhcNMTUwNjA0MTEwNDM4WhcNMzUwNjA0MTEwNDM4WjBPMQswCQYDVQQG
EwJVUzEpMCcGA1UEChMgSW50ZXJuZXQgU2VjdXJpdHkgUmVzZWFyY2ggR3JvdXAxFTATBgNVBAMT
DElTUkcgUm9vdCBYMTCCAiIwDQYJKoZIhvcNAQEBBQADggIPADCCAgoCggIBAK3oJHP0FDfzm54r
Vygch77ct984kIxuPOZXoHj3dcKi/vVqbvYATyjb3miGbESTtrFj/RQSa78f0uoxmyF+0TM8ukj1
3Xnfs7j/EvEhmkvBioZxaUpmZmyPfjxwv60pIgbz5MDmgK7iS4+3mX6UA5/TR5d8mUgjU+g4rk8K
b4Mu0UlXjIB0ttov0DiNewNwIRt18jA8+o+u3dpjq+sWT8KOEUt+zwvo/7V3LvSye0rgTBIlDHCN
Aymg4VMk7BPZ7hm/ELNKjD+Jo2FR3qyHB5T0Y3HsLuJvW5iB4YlcNHlsdu87kGJ55tukmi8mxdAQ
4Q7e2RCOFvu396j3x+UCB5iPNgiV5+I3lg02dZ77DnKxHZu8A/lJBdiB3QW0KtZB6awBdpUKD9jf
1b0SHzUvKBds0pjBqAlkd25HN7rOrFleaJ1/ctaJxQZBKT5ZPt0m9STJEadao0xAH0ahmbWnOlFu
hjuefXKnEgV4We0+UXgVCwOPjdAvBbI+e0ocS3MFEvzG6uBQE3xDk3SzynTnjh8BCNAw1FtxNrQH
usEwMFxIt4I7mKZ9YIqioymCzLq9gwQbooMDQaHWBfEbwrbwqHyGO0aoSCqI3Haadr8faqU9GY/r
OPNk3sgrDQoo//fb4hVC1CLQJ13hef4Y53CIrU7m2Ys6xt0nUW7/vGT1M0NPAgMBAAGjQjBAMA4G
A1UdDwEB/wQEAwIBBjAPBgNVHRMBAf8EBTADAQH/MB0GA1UdDgQWBBR5tFnme7bl5AFzgAiIyBpY
9umbbjANBgkqhkiG9w0BAQsFAAOCAgEAVR9YqbyyqFDQDLHYGmkgJykIrGF1XIpu+ILlaS/V9lZL
ubhzEFnTIZd+50xx+7LSYK05qAvqFyFWhfFQDlnrzuBZ6brJFe+GnY+EgPbk6ZGQ3BebYhtF8GaV
0nxvwuo77x/Py9auJ/GpsMiu/X1+mvoiBOv/2X/qkSsisRcOj/KKNFtY2PwByVS5uCbMiogziUwt
hDyC3+6WVwW6LLv3xLfHTjuCvjHIInNzktHCgKQ5ORAzI4JMPJ+GslWYHb4phowim57iaztXOoJw
TdwJx4nLCgdNbOhdjsnvzqvHu7UrTkXWStAmzOVyyghqpZXjFaH3pO3JLF+l+/+sKAIuvtd7u+Nx
e5AW0wdeRlN8NwdCjNPElpzVmbUq4JUagEiuTDkHzsxHpFKVK7q4+63SM1N95R1NbdWhscdCb+ZA
JzVcoyi3B43njTOQ5yOf+1CceWxG1bQVs5ZufpsMljq4Ui0/1lvh+wjChP4kqKOJ2qxq4RgqsahD
YVvTH9w7jXbyLeiNdd8XM2w9U/t7y0Ff/9yi0GE44Za4rF2LN9d11TPAmRGunUHBcnWEvgJBQl9n
JEiU0Zsnvgc/ubhPgXRR4Xq37Z0j4r7g1SgEEzwxA57demyPxgcYxn/eR44/KJ4EBs+lVDR3veyJ
m+kXQ99b21/+jh5Xos1AnX5iItreGCc=
-----END CERTIFICATE-----''';

  /// ISRG Root X2 (ECDSA, valid to 2040).
  static const isrgRootX2 = '''-----BEGIN CERTIFICATE-----
MIICGzCCAaGgAwIBAgIQQdKd0XLq7qeAwSxs6S+HUjAKBggqhkjOPQQDAzBPMQsw
CQYDVQQGEwJVUzEpMCcGA1UEChMgSW50ZXJuZXQgU2VjdXJpdHkgUmVzZWFyY2gg
R3JvdXAxFTATBgNVBAMTDElTUkcgUm9vdCBYMjAeFw0yMDA5MDQwMDAwMDBaFw00
MDA5MTcxNjAwMDBaME8xCzAJBgNVBAYTAlVTMSkwJwYDVQQKEyBJbnRlcm5ldCBT
ZWN1cml0eSBSZXNlYXJjaCBHcm91cDEVMBMGA1UEAxMMSVNSRyBSb290IFgyMHYw
EAYHKoZIzj0CAQYFK4EEACIDYgAEzZvVn4CDCuwJSvMWSj5cz3es3mcFDR0HttwW
+1qLFNvicWDEukWVEYmO6gbf9yoWHKS5xcUy4APgHoIYOIvXRdgKam7mAHf7AlF9
ItgKbppbd9/w+kHsOdx1ymgHDB/qo0IwQDAOBgNVHQ8BAf8EBAMCAQYwDwYDVR0T
AQH/BAUwAwEB/zAdBgNVHQ4EFgQUfEKWrt5LSDv6kviejM9ti6lyN5UwCgYIKoZI
zj0EAwMDaAAwZQIwe3lORlCEwkSHRhtFcP9Ymd70/aTSVaYgLXTWNLxBo1BfASdW
tL4ndQavEi51mI38AjEAi/V3bNTIZargCyzuFJ0nN6T5U6VR5CmD1/iQMVtCnwr1
/q4AaOeMSQ+2b1tbFfLn
-----END CERTIFICATE-----''';

  /// SHA-256 of each certificate as Let's Encrypt publishes it
  /// (https://letsencrypt.org/certificates/).
  static const fingerprints = {
    'ISRG Root X1':
        '96bcec06264976f37460779acf28c5a7cfe8a3c0aae11a8ffcee05c0bddf08c6',
    'ISRG Root X2':
        '69729b8e15a86efc177a57afb7171dfc64add28c2fca8cf1507e34453ccb1470',
  };

  static const certificates = {
    'ISRG Root X1': isrgRootX1,
    'ISRG Root X2': isrgRootX2,
  };

  /// Android only before 7.1.1, which lacks ISRG Root X1. On newer ones the
  /// roots are already there, and adding one twice may throw
  /// CERT_ALREADY_IN_HASH_TABLE.
  static bool neededOn(int sdk) => sdk > 0 && sdk < 25;

  /// Whether this run added them: each background isolate has its own default
  /// context, so one that downloads takes this along ([installInIsolate]).
  static bool needed = false;

  /// SHA-256 of [pem]'s certificate (DER), to check a copy is the real one.
  static String sha256Of(String pem) {
    final body = pem
        .replaceAll('-----BEGIN CERTIFICATE-----', '')
        .replaceAll('-----END CERTIFICATE-----', '')
        .replaceAll(RegExp(r'\s'), '');
    return sha256.convert(base64.decode(body)).toString();
  }

  /// Adds the roots to [context]; returns the ones it took.
  static List<String> addTo(SecurityContext context) {
    final added = <String>[];
    for (final e in certificates.entries) {
      try {
        context.setTrustedCertificatesBytes(utf8.encode(e.value));
        added.add(e.key);
      } on TlsException catch (err) {
        debugPrint('ExtraRootCerts: ${e.key} not added: $err');
      }
    }
    return added;
  }

  /// At startup, before any HTTPS request (Windows and old Android).
  static Future<void> installIfNeeded() async {
    final String system;
    if (Platform.isWindows) {
      system = 'Windows';
    } else if (Platform.isAndroid) {
      final sdk = await DeviceTypeService.sdkInt();
      if (!neededOn(sdk)) return;
      system = 'Android SDK $sdk';
    } else {
      return;
    }
    needed = true;
    final added = addTo(SecurityContext.defaultContext);
    debugPrint('ExtraRootCerts: $system, now trusting '
        '${added.isEmpty ? 'nothing new' : added.join(' + ')} (Let\'s Encrypt)');
  }

  /// First thing in a background isolate that downloads; [roots] is the main
  /// isolate's [needed].
  static void installInIsolate(bool roots) {
    if (roots) addTo(SecurityContext.defaultContext);
  }
}
