/// The site the visitor came from, as a host name.
String browserReferrer() => '';

/// "Phone", "Tablet" or "Desktop".
String browserDevice() => '';

/// Whether [key] was already marked in this browser tab, marking it if not. Survives reloads, not new tabs.
bool markedThisSession(String key) => false;

/// Tells the browser, screen readers and translators which language the page is in.
void setDocumentLanguage(String code) {}

/// Goes back in the browser's history, as its back button does.
void browserBack() {}

/// Points search engines at the page's own address and describes it, for each page of the app.
void setPageMeta({required String canonicalUrl, String? description}) {}
