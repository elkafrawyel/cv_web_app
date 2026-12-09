/// Facts about the browser the site runs in. Empty or no-op outside the web.
library;

export 'browser_stub.dart' if (dart.library.js_interop) 'browser_web.dart';
