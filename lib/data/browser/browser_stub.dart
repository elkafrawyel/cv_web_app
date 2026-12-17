/// The site the visitor came from, as a host name.
String browserReferrer() => '';

/// "Phone", "Tablet" or "Desktop".
String browserDevice() => '';

/// Whether [key] was already marked in this browser tab, marking it if not. Survives reloads, not new tabs.
bool markedThisSession(String key) => false;

/// Tells the browser, screen readers and translators which language the page is in.
void setDocumentLanguage(String code) {}
