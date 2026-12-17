import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import '../../data/remote/api_client.dart';

class SecureTokenStore implements TokenStore {
  SecureTokenStore(this._storage);

  final KeyValueSecretStore _storage;
  static const _accessKey = 'hisabi_access_token';
  static const _refreshKey = 'hisabi_refresh_token';

  @override
  Future<String?> getAccessToken() => _storage.read(_accessKey);

  @override
  Future<String?> getRefreshToken() => _storage.read(_refreshKey);

  @override
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await _storage.write(_accessKey, accessToken);
    await _storage.write(_refreshKey, refreshToken);
  }

  @override
  Future<void> clearTokens() async {
    await _storage.delete(_accessKey);
    await _storage.delete(_refreshKey);
  }
}

abstract class KeyValueSecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterKeyValueSecretStore implements KeyValueSecretStore {
  FlutterKeyValueSecretStore() : _storage = const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class MemoryKeyValueSecretStore implements KeyValueSecretStore {
  final Map<String, String> _map = {};

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> write(String key, String value) async => _map[key] = value;

  @override
  Future<void> delete(String key) async => _map.remove(key);
}

class SecurityService {
  SecurityService(this.store, {LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  final KeyValueSecretStore store;
  final LocalAuthentication _localAuth;

  static const _dbKeyName = 'hisabi_db_hex_key_v1';
  static const _pinRecordName = 'hisabi_pin_verifier_v1';
  static const _biometricFlag = 'hisabi_biometric_enabled';
  static const _lockTimeoutKey = 'hisabi_lock_timeout_sec';
  static const _failedAttemptsKey = 'hisabi_pin_failed_attempts';
  static const _lockUntilKey = 'hisabi_pin_lock_until_ms';

  final Pbkdf2 _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 20000,
    bits: 256,
  );

  Future<String> getOrCreateDatabaseHexKey() async {
    final existing = await store.read(_dbKeyName);
    if (existing != null && existing.length == 64) return existing;
    final rng = Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await store.write(_dbKeyName, hex);
    return hex;
  }

  Future<bool> hasDatabaseKey() async {
    final k = await store.read(_dbKeyName);
    return k != null && k.length == 64;
  }

  Future<bool> isPinEnabled() async {
    return (await store.read(_pinRecordName)) != null;
  }

  Future<bool> isBiometricEnabled() async {
    return (await store.read(_biometricFlag)) == 'true';
  }

  Future<int> getLockTimeoutSeconds() async {
    final raw = await store.read(_lockTimeoutKey);
    return int.tryParse(raw ?? '') ?? 0;
  }

  Future<void> setLockTimeoutSeconds(int seconds) async {
    await store.write(_lockTimeoutKey, seconds.toString());
  }

  Future<bool> isDeviceBiometricSupported() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await store.write(_biometricFlag, enabled ? 'true' : 'false');
  }

  Future<bool> authenticateBiometric(String localizedReason) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: localizedReason,
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> setAppPin(String sixDigitPin) async {
    if (!RegExp(r'^\d{6}$').hasMatch(sixDigitPin)) {
      throw ArgumentError('PIN must be 6 digits.');
    }
    final rng = Random.secure();
    final salt = List<int>.generate(16, (_) => rng.nextInt(256));
    final secretKey = await _pbkdf2.deriveKeyFromPassword(
      password: sixDigitPin,
      nonce: salt,
    );
    final hashBytes = await secretKey.extractBytes();
    final payload = jsonEncode({
      'v': 1,
      'salt': base64Encode(salt),
      'hash': base64Encode(hashBytes),
    });
    await store.write(_pinRecordName, payload);
    await store.delete(_failedAttemptsKey);
    await store.delete(_lockUntilKey);
  }

  Future<void> disableAppPin() async {
    await store.delete(_pinRecordName);
    await store.delete(_biometricFlag);
    await store.delete(_failedAttemptsKey);
    await store.delete(_lockUntilKey);
  }

  Future<({bool ok, int cooldownSeconds})> verifyAppPin(String sixDigitPin, {DateTime? now}) async {
    final current = (now ?? DateTime.now().toUtc()).millisecondsSinceEpoch;
    final lockUntilRaw = await store.read(_lockUntilKey);
    final lockUntil = int.tryParse(lockUntilRaw ?? '') ?? 0;
    if (lockUntil > current) {
      return (ok: false, cooldownSeconds: ((lockUntil - current) / 1000).ceil());
    }

    final raw = await store.read(_pinRecordName);
    if (raw == null) return (ok: true, cooldownSeconds: 0);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final salt = base64Decode(decoded['salt'] as String);
    final expectedHash = base64Decode(decoded['hash'] as String);

    final secretKey = await _pbkdf2.deriveKeyFromPassword(
      password: sixDigitPin,
      nonce: salt,
    );
    final actualHash = await secretKey.extractBytes();

    var diff = expectedHash.length ^ actualHash.length;
    for (var i = 0; i < expectedHash.length && i < actualHash.length; i++) {
      diff |= expectedHash[i] ^ actualHash[i];
    }

    if (diff == 0) {
      await store.delete(_failedAttemptsKey);
      await store.delete(_lockUntilKey);
      return (ok: true, cooldownSeconds: 0);
    }

    final fails = (int.tryParse(await store.read(_failedAttemptsKey) ?? '') ?? 0) + 1;
    await store.write(_failedAttemptsKey, fails.toString());
    var cooldownSec = 0;
    if (fails >= 3) {
      cooldownSec = min(300, 5 * (1 << min(fails - 3, 6)));
      await store.write(_lockUntilKey, (current + cooldownSec * 1000).toString());
    }
    return (ok: false, cooldownSeconds: cooldownSec);
  }

  String maskDiagnosticDigest(String input) => crypto.sha256.convert(utf8.encode(input)).toString().substring(0, 12);
}
