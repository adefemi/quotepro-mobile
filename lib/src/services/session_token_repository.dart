import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

abstract class SessionTokenRepository {
  String? get token;

  Future<void> hydrate();

  Future<void> setToken(String? value);
}

const _hiveSessionKey = 'session_token';
const _secureKey = 'qp_session_token';

class HiveOnlySessionTokenRepository implements SessionTokenRepository {
  HiveOnlySessionTokenRepository(this._box);

  final Box<dynamic> _box;

  @override
  String? get token => _box.get(_hiveSessionKey) as String?;

  @override
  Future<void> hydrate() async {}

  @override
  Future<void> setToken(String? value) async {
    if (value == null || value.isEmpty) {
      await _box.delete(_hiveSessionKey);
    } else {
      await _box.put(_hiveSessionKey, value);
    }
  }
}

class SecureSessionTokenRepository implements SessionTokenRepository {
  SecureSessionTokenRepository(this._box, {FlutterSecureStorage? secure})
    : _secure = secure ?? const FlutterSecureStorage();

  final Box<dynamic> _box;
  final FlutterSecureStorage _secure;
  String? _cache;

  @override
  String? get token => _cache;

  @override
  Future<void> hydrate() async {
    final fromSecure = await _secure.read(key: _secureKey);
    if (fromSecure != null && fromSecure.isNotEmpty) {
      _cache = fromSecure;
      if (_box.containsKey(_hiveSessionKey)) {
        await _box.delete(_hiveSessionKey);
      }
      return;
    }

    final legacy = _box.get(_hiveSessionKey);
    if (legacy is String && legacy.isNotEmpty) {
      _cache = legacy;
      await _secure.write(key: _secureKey, value: legacy);
      await _box.delete(_hiveSessionKey);
    }
  }

  @override
  Future<void> setToken(String? value) async {
    if (value == null || value.isEmpty) {
      _cache = null;
      await _secure.delete(key: _secureKey);
      await _box.delete(_hiveSessionKey);
      return;
    }
    _cache = value;
    await _secure.write(key: _secureKey, value: value);
    await _box.delete(_hiveSessionKey);
  }
}
