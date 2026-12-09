import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/backend.dart';
import '../data/browser/browser.dart';

class PushException implements Exception {
  final String message;

  const PushException(this.message);

  @override
  String toString() => message;
}

/// Push notifications on this device: the token is stored in Firestore, and the
/// Cloud Function in functions/ sends to every stored token.
class PushService extends ChangeNotifier {
  /// Optional: the key pair from Firebase console > Project settings > Cloud Messaging > Web Push certificates.
  /// Without it, Firebase's shared default key is used, which works as well.
  static const _vapidKey = String.fromEnvironment('VAPID_KEY');
  static const _tokenKey = 'pushToken';

  final Backend _backend;
  final SharedPreferences _prefs;
  StreamSubscription<String>? _refresh;

  PushService(this._backend, this._prefs) {
    if (enabled) unawaited(_renew());
  }

  /// iOS needs an APNs key uploaded to Firebase first, so it is left out.
  static bool get supported => kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  bool get enabled => _prefs.getString(_tokenKey) != null;

  /// Messages that arrive while the dashboard is in front; the device shows the rest itself.
  Stream<RemoteMessage> get foregroundMessages => FirebaseMessaging.onMessage;

  Future<void> enable() async {
    if (!supported) throw const PushException('Push notifications work in the browser and on Android.');
    final messaging = FirebaseMessaging.instance;
    final permission = await messaging.requestPermission();
    if (permission.authorizationStatus == AuthorizationStatus.denied) {
      throw const PushException(
        'Notifications are blocked for this site. Allow them from the lock icon next to the address, then try again.',
      );
    }
    final String? token;
    try {
      token = await messaging.getToken(vapidKey: _vapidKey.isEmpty ? null : _vapidKey);
    } catch (error) {
      debugPrint('Could not get a push token: $error');
      throw const PushException(
        'This browser could not sign up for push notifications. Try Chrome, Edge or Firefox, or on iPhone add the site to the home screen first.',
      );
    }
    if (token == null) throw const PushException('No push token was given. Try again.');
    await _save(token);
    notifyListeners();
  }

  Future<void> disable() async {
    final token = _prefs.getString(_tokenKey);
    await _prefs.remove(_tokenKey);
    _refresh?.cancel();
    _refresh = null;
    notifyListeners();
    if (token == null) return;
    await _backend.removePushDevice(token);
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (error) {
      debugPrint('Could not delete the push token: $error');
    }
  }

  /// Tokens change from time to time; keeps the stored one current.
  Future<void> _renew() async {
    try {
      final token = await FirebaseMessaging.instance.getToken(vapidKey: _vapidKey.isEmpty ? null : _vapidKey);
      if (token != null && enabled) await _save(token);
    } catch (error) {
      debugPrint('Could not renew the push token: $error');
    }
  }

  Future<void> _save(String token) async {
    final previous = _prefs.getString(_tokenKey);
    if (previous != null && previous != token) await _backend.removePushDevice(previous).catchError((_) {});
    await _backend.savePushDevice(token, label: _deviceLabel);
    await _prefs.setString(_tokenKey, token);
    _refresh ??= FirebaseMessaging.instance.onTokenRefresh.listen((token) => _save(token).catchError((_) {}));
  }

  static String get _deviceLabel => kIsWeb ? 'Browser on ${browserDevice().toLowerCase()}' : 'Android app';

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }
}
