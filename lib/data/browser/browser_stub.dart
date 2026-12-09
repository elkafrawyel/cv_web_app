/// The site the visitor came from, as a host name.
String browserReferrer() => '';

/// "Phone", "Tablet" or "Desktop".
String browserDevice() => '';

/// Whether [key] was already marked in this browser tab, marking it if not. Survives reloads, not new tabs.
bool markedThisSession(String key) => false;

/// Whether the visitor is looking at another tab or window.
bool get pageHidden => false;

/// Whether notifications can be shown and the visitor allowed them.
bool get notificationsAllowed => false;

/// Shows a system notification. One with the same [tag] replaces it, so pushes from the server
/// and from an open dashboard don't show twice.
Future<void> showBrowserNotification(String title, String body, {required String tag, String link = '/admin'}) async {}
