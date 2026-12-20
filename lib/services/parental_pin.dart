import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'storage_service.dart';

/// Hashes/verifies the single PIN that gates leaving a restricted viewer
/// profile (and opening Settings from one) — see `ViewerProfile.isRestricted`'s
/// doc comment for the feature this protects.
///
/// A 4-digit PIN has only 10,000 possible values — hashing it doesn't change
/// that; what it buys is keeping the PIN out of plain sight in prefs or an
/// adb backup. The actual protection against guessing is the rate limiting
/// here (escalating lockouts), not the hash's own strength.
class ParentalPin {
  /// [viewerId]: that profile's own PIN (a Kids profile's, profile-first
  /// sync step 8). Without it: the household's PIN, or, while a Kids
  /// profile with its own PIN is in use, that one (leaving it, Settings
  /// from it: a TV of another home doesn't know this home's PIN).
  ParentalPin(this._storage, {this.viewerId});

  final StorageService _storage;
  final String? viewerId;

  /// The profile whose own PIN this checks; null = the household's.
  String? get _profile {
    final id = viewerId;
    if (id != null) return id;
    final active = _storage.getActiveViewerId();
    final kid = _storage
        .getViewerProfiles()
        .where((p) => p.id == active && p.isRestricted)
        .isNotEmpty;
    return kid && _storage.getProfilePin(active) != null ? active : null;
  }

  Map<String, dynamic>? get _record {
    final profile = _profile;
    return profile == null
        ? _storage.getParentalPin()
        : _storage.getProfilePin(profile);
  }

  /// [viewerId] has a PIN of its own.
  bool get hasOwnPin =>
      viewerId != null && _storage.getProfilePin(viewerId!) != null;

  static const _currentVersion = 1;
  static const _hashIterations = 8000;
  static const _maxFailuresBeforeLockout = 5;
  static const _lockoutStages = [
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 5),
  ];

  bool get isSet => _record != null;

  Future<void> setPin(String pin) async {
    final salt = _randomSalt();
    final hash = _hash(pin, salt);
    final record = {
      'v': _currentVersion,
      'salt': salt,
      'hash': hash,
    };
    final id = viewerId;
    if (id != null) {
      await _storage.setProfilePin(id, record);
    } else {
      await _storage.setParentalPin(record);
    }
    // A newly-set PIN clears any lockout from a previous one — the old
    // PIN's failures shouldn't lock someone out of a PIN they just changed.
    await _storage.setPinFailCount(0);
    await _storage.setPinLockedUntil(null);
  }

  Future<void> clearPin() => viewerId != null
      ? _storage.setProfilePin(viewerId!, null)
      : _storage.clearParentalPin();

  /// Null when nothing's locked; otherwise how much longer to wait.
  Duration? get lockedForRemaining {
    final until = _storage.getPinLockedUntil();
    if (until == null) return null;
    final remaining = until.difference(DateTime.now());
    return remaining.isNegative ? null : remaining;
  }

  /// Verifies [pin] against the stored record, tracking failures/lockouts.
  /// Returns true only on a correct PIN while not currently locked out.
  Future<bool> verify(String pin) async {
    if (lockedForRemaining != null) return false;
    final household = _storage.getParentalPin();
    final own = _profile == null ? null : _record;
    // A Kids profile's own PIN, or this home's (a profile shared here from
    // another home must not lock this home out of its own TV).
    final record = own ?? household;
    if (own != null && household != null) {
      if (lockedForRemaining != null) return false;
      for (final r in [own, household]) {
        if (_hash(pin, r['salt'] as String) == r['hash']) {
          await _storage.setPinFailCount(0);
          await _storage.setPinLockedUntil(null);
          return true;
        }
      }
      return _failed();
    }
    // No PIN ever set — nothing to gate against, so treat as unlocked
    // rather than permanently refusing (shouldn't actually be reachable:
    // a restricted profile can't exist without a PIN having been set first).
    if (record == null) return true;
    final salt = record['salt'] as String;
    final expected = record['hash'] as String;
    final matches = _hash(pin, salt) == expected;
    if (matches) {
      await _storage.setPinFailCount(0);
      await _storage.setPinLockedUntil(null);
      return true;
    }
    return _failed();
  }

  Future<bool> _failed() async {
    final fails = _storage.getPinFailCount() + 1;
    await _storage.setPinFailCount(fails);
    if (fails >= _maxFailuresBeforeLockout) {
      final stage =
          ((fails - _maxFailuresBeforeLockout) % _lockoutStages.length);
      await _storage
          .setPinLockedUntil(DateTime.now().add(_lockoutStages[stage]));
    }
    return false;
  }

  String _randomSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  String _hash(String pin, String salt) {
    List<int> digest = utf8.encode('$salt:$pin');
    for (var i = 0; i < _hashIterations; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64Encode(digest);
  }
}
