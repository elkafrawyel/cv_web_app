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

/// Goes back in the browser's history, as its back button does.
void browserBack() => web.window.history.back();

/// The description written in index.html, shown again on pages without their own.
final String? _siteDescription = web.document.head?.querySelector('meta[name="description"]')?.getAttribute('content');

/// Points search engines at the page's own address and describes it, for each page of the app.
void setPageMeta({required String canonicalUrl, String? description}) {
  final head = web.document.head;
  if (head == null) return;
  web.Element tag(String selector, String name, Map<String, String> attributes) {
    final existing = head.querySelector(selector);
    if (existing != null) return existing;
    final created = web.document.createElement(name);
    attributes.forEach((name, value) => created.setAttribute(name, value));
    head.append(created);
    return created;
  }

  final text = description ?? _siteDescription ?? '';
  tag('link[rel="canonical"]', 'link', {'rel': 'canonical'}).setAttribute('href', canonicalUrl);
  tag('meta[property="og:url"]', 'meta', {'property': 'og:url'}).setAttribute('content', canonicalUrl);
  tag('meta[name="description"]', 'meta', {'name': 'description'}).setAttribute('content', text);
  tag('meta[property="og:description"]', 'meta', {'property': 'og:description'}).setAttribute('content', text);
}
