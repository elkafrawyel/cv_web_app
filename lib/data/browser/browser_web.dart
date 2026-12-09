import 'dart:js_interop';
import 'package:web/web.dart' as web;

String browserReferrer() {
  final referrer = Uri.tryParse(web.document.referrer);
  final host = referrer?.host ?? '';
  if (host.isEmpty || host == web.window.location.hostname) return '';
  return host.startsWith('www.') ? host.substring(4) : host;
}

String browserDevice() {
  final agent = web.window.navigator.userAgent;
  if (RegExp('iPad|Tablet').hasMatch(agent) || (agent.contains('Android') && !agent.contains('Mobile'))) return 'Tablet';
  if (RegExp('Mobi|iPhone|Android').hasMatch(agent)) return 'Phone';
  return 'Desktop';
}

bool markedThisSession(String key) {
  try {
    final storage = web.window.sessionStorage;
    if (storage.getItem(key) != null) return true;
    storage.setItem(key, '1');
  } catch (_) {
    // Storage can be blocked; count the visit anyway
  }
  return false;
}

bool get pageHidden => web.document.hidden;

bool get notificationsAllowed {
  try {
    return web.Notification.permission == 'granted';
  } catch (_) {
    // No Notification API, e.g. iOS Safari outside a home screen app
    return false;
  }
}

Future<void> showBrowserNotification(String title, String body, {required String tag, String link = '/admin'}) async {
  if (!notificationsAllowed) return;
  final options = web.NotificationOptions(body: body, tag: tag, icon: '/icons/Icon-192.png', data: {'link': link}.jsify());
  try {
    // Phones only show notifications through a service worker; the messaging one also handles the click
    final registration = await web.window.navigator.serviceWorker.getRegistration('/firebase-cloud-messaging-push-scope').toDart;
    if (registration != null) {
      await registration.showNotification(title, options).toDart;
      return;
    }
  } catch (_) {
    // Fall back to a page notification below
  }
  web.Notification(title, options);
}
