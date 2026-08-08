import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import 'core/config/app_config.dart';
import 'core/logging/app_logger.dart';
import 'core/platform/session_storage.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  String? _userId;
  bool _isAuthenticated = false;
  bool _isAuthenticating = false;

  String? get userId => _userId;
  bool get isAuthenticated => _isAuthenticated;
  bool get isAuthenticating => _isAuthenticating;

  static String get _loginUrl => '${AppConfig.backendUrl}/login';
  static const String _userIdKey = 'spotify_user_id';
  final SessionStorage _storage = SessionStorage();
  final _logger = AppLogger.feature('spotify_auth');

  Future<void> initialize() async {
    await _restoreAuthentication();
  }

  Future<void> _restoreAuthentication() async {
    if (kIsWeb) {
      final userIdFromUrl = _storage.callbackUserId;

      if (userIdFromUrl != null) {
        await _setAuthenticatedUser(userIdFromUrl);
        _cleanUrl();
        return;
      }

      try {
        final storedUserId = _storage.read(_userIdKey);
        if (storedUserId != null && storedUserId.isNotEmpty) {
          await _setAuthenticatedUser(storedUserId);
        }
      } catch (error, stackTrace) {
        _logger.warning('Could not read the stored Spotify session.', error, stackTrace);
      }
    }
  }

  void _cleanUrl() {
    if (kIsWeb) {
      _storage.cleanCallbackUrl();
    }
  }

  Future<void> _setAuthenticatedUser(String userId) async {
    _userId = userId;
    _isAuthenticated = true;

    if (kIsWeb) {
      try {
        _storage.write(_userIdKey, userId);
      } catch (error, stackTrace) {
        _logger.warning('Could not persist the Spotify session.', error, stackTrace);
      }
    }

    notifyListeners();
    _logger.info('Spotify session authenticated.');
  }

  Future<bool> login() async {
    if (_isAuthenticating) {
      return false;
    }

    if (_isAuthenticated) {
      return true; // Already authenticated
    }

    _isAuthenticating = true;
    notifyListeners();

    try {
      if (kIsWeb) {
        _storage.redirect(_loginUrl);
        return true;
      } else {
        final result = await FlutterWebAuth2.authenticate(
          url: _loginUrl,
          callbackUrlScheme: "http",
          options: const FlutterWebAuth2Options(timeout: 30),
        );

        final uri = Uri.parse(result);
        final userId = uri.queryParameters['user_id'];

        if (userId != null) {
          await _setAuthenticatedUser(userId);
          return true;
        } else {
          throw Exception("No user ID received from authentication");
        }
      }
    } on TimeoutException catch (error, stackTrace) {
      _logger.warning('Spotify login timed out.', error, stackTrace);
      throw Exception("Login timed out. Please try again.");
    } catch (error, stackTrace) {
      _logger.warning('Spotify login failed.', error, stackTrace);
      throw Exception('Login failed. Please try again.');
    } finally {
      _isAuthenticating = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _userId = null;
    _isAuthenticated = false;

    if (kIsWeb) {
      try {
        _storage.remove(_userIdKey);
      } catch (error, stackTrace) {
        _logger.warning('Could not clear the Spotify session.', error, stackTrace);
      }
    }

    notifyListeners();
    _logger.info('Spotify session cleared.');
  }

  Future<String?> getAuthenticatedUserId() async {
    if (!_isAuthenticated) {
      final success = await login();
      if (!success) {
        throw Exception("Authentication failed");
      }
    }
    return _userId;
  }
}
