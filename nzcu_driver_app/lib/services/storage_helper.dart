import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class StorageHelper {
  StorageHelper._();

  static final StorageHelper instance = StorageHelper._();

  static const String _keyAccessToken = 'secure_access_token';
  static const String _keyRefreshToken = 'secure_refresh_token';

  static const String _legacyAccessToken = 'auth_token';
  static const String _legacyRefreshToken = 'refresh_token';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );

  String? _cachedAccessToken;
  String? _cachedRefreshToken;

  Future<void>? _initFuture;

  /// Initialize storage once and load saved tokens.
  Future<void> init() {
    return _initFuture ??= _loadTokens();
  }

  Future<void> _loadTokens() async {
    try {
      _cachedAccessToken = await _secureStorage.read(key: _keyAccessToken);

      _cachedRefreshToken = await _secureStorage.read(key: _keyRefreshToken);

      // Migrate tokens from legacy SharedPreferences.
      if (_cachedAccessToken == null || _cachedAccessToken!.isEmpty) {
        final prefs = await SharedPreferences.getInstance();

        final legacyAccessToken = prefs.getString(_legacyAccessToken);

        final legacyRefreshToken = prefs.getString(_legacyRefreshToken);

        if (legacyAccessToken != null && legacyAccessToken.isNotEmpty) {
          await _secureStorage.write(
            key: _keyAccessToken,
            value: legacyAccessToken,
          );

          _cachedAccessToken = legacyAccessToken;
        }

        if ((_cachedRefreshToken == null || _cachedRefreshToken!.isEmpty) &&
            legacyRefreshToken != null &&
            legacyRefreshToken.isNotEmpty) {
          await _secureStorage.write(
            key: _keyRefreshToken,
            value: legacyRefreshToken,
          );

          _cachedRefreshToken = legacyRefreshToken;
        }

        // Remove legacy sensitive token values after migration.
        if (_cachedAccessToken != null) {
          await prefs.remove(_legacyAccessToken);
        }

        if (_cachedRefreshToken != null) {
          await prefs.remove(_legacyRefreshToken);
        }
      }

      AppLogger.d('[StorageHelper] Storage initialized.');
    } catch (e) {
      AppLogger.d('[StorageHelper] Initialization failed: $e');
      rethrow;
    }
  }

  /// Save access and refresh tokens securely.
  Future<void> saveTokens(
    String accessToken,
    String? refreshToken, {
    bool isProfileCompleted = true,
  }) async {
    try {
      if (accessToken.trim().isEmpty) {
        throw ArgumentError('Access token cannot be empty.');
      }

      await _secureStorage.write(key: _keyAccessToken, value: accessToken);

      _cachedAccessToken = accessToken;

      if (refreshToken != null && refreshToken.trim().isNotEmpty) {
        await _secureStorage.write(key: _keyRefreshToken, value: refreshToken);

        _cachedRefreshToken = refreshToken;
      }

      final prefs = await SharedPreferences.getInstance();

      if (isProfileCompleted) {
        await prefs.setString('auth_token', accessToken);
      } else {
        await prefs.remove('auth_token');
      }

      await prefs.setString('auth_token2', accessToken);

      AppLogger.d('[StorageHelper] Tokens saved successfully.');
    } catch (e) {
      AppLogger.d('[StorageHelper] Token save failed: $e');
      rethrow;
    }
  }

  /// Save user session after successful authentication.
  Future<void> saveUserSession({
    required String token,
    String? refreshToken,
    String? driverId,
    String? driverName,
    bool isProfileCompleted = true,
  }) async {
    await saveTokens(
      token,
      refreshToken,
      isProfileCompleted: isProfileCompleted,
    );

    final prefs = await SharedPreferences.getInstance();

    if (driverId != null && driverId.isNotEmpty) {
      await prefs.setString('driver_userid', driverId);
      await prefs.setString('driver_userid2', driverId);
    }

    if (driverName != null && driverName.isNotEmpty) {
      await prefs.setString('driver_name', driverName);
    }

    AppLogger.d('[StorageHelper] User session saved.');
  }

  /// Get cached access token.
  String? get accessToken => _cachedAccessToken;

  /// Get cached refresh token.
  String? get refreshToken => _cachedRefreshToken;

  /// Read access token.
  Future<String?> getAccessToken() async {
    await init();

    return _cachedAccessToken;
  }

  /// Read refresh token.
  Future<String?> getRefreshToken() async {
    await init();

    return _cachedRefreshToken;
  }

  /// Clear authentication tokens.
  Future<void> clearSession() async {
    try {
      await _secureStorage.delete(key: _keyAccessToken);
      await _secureStorage.delete(key: _keyRefreshToken);

      _cachedAccessToken = null;
      _cachedRefreshToken = null;

      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('auth_token');
      await prefs.remove('auth_token2');
      await prefs.remove('refresh_token');

      AppLogger.d('[StorageHelper] Session cleared.');
    } catch (e) {
      AppLogger.d('[StorageHelper] Session clear failed: $e');
      rethrow;
    }
  }
}
