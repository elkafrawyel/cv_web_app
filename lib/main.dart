import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard/dashboard_app.dart';
import 'data/backend.dart';
import 'data/project_store.dart';
import 'data/visit_tracker.dart';
import 'models/projects_list.dart';
import 'l10n/site_strings.dart';
import 'providers/language_provider.dart';
import 'site_app.dart';
import 'theme/app_theme.dart';

/// The web build is the public portfolio, with the private dashboard at /admin.
/// The Android and iOS builds are the dashboard only.
bool get _isSite => kIsWeb && !isDashboardPath(Uri.base.path);

bool isDashboardPath(String path) => path == '/admin' || path.startsWith('/admin/');

/// Debug runs against the live project don't count as visits; against the emulators they do, to try it out.
const _countVisits = !kDebugMode || bool.fromEnvironment('USE_EMULATORS');

/// Shows the projects in the code instead of the online ones, to preview edits to them:
/// flutter build web --dart-define=BUNDLED_PROJECTS=true
const _bundledOnly = bool.fromEnvironment('BUNDLED_PROJECTS');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Loaded up front so a saved dark mode doesn't flash light first
  final prefs = await SharedPreferences.getInstance();
  final backend = Backend.connect();
  // The Arabic fonts too, for visitors who'll see the site in Arabic
  useArabicFonts = _isSite && LanguageProvider.initial(prefs) == SiteLanguage.arabic;
  await loadFonts();

  if (kIsWeb) usePathUrlStrategy();
  if (!_isSite) return runApp(DashboardApp(prefs: prefs, backend: backend));

  // Puts the page's text in the browser's page, hidden, so the browser's own find (Ctrl+F) and search engines can read it.
  // Flutter otherwise draws all text on a canvas.
  SemanticsBinding.instance.ensureSemantics();

  final tracker = _countVisits ? VisitTracker(prefs, (kind, data) async => (await backend).recordVisit(kind, data)) : null;
  // Firebase connects in the background: the page must work even if it can't be reached
  runApp(
    SiteApp(
      prefs: prefs,
      createStore: () => _bundledOnly
          ? ProjectStore(Stream.value(const []), fallback: bundledProjects)
          : ProjectStore(Stream.fromFuture(backend).asyncExpand((backend) => backend.watchPublishedProjects()), fallback: bundledProjects),
      sendLead: (draft) async => (await backend).sendLead(draft),
      tracker: tracker,
    ),
  );
  tracker?.recordVisit(Uri.base.path);
}
