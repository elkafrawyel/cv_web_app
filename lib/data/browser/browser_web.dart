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

void setDocumentLanguage(String code) => web.document.documentElement?.setAttribute('lang', code);
