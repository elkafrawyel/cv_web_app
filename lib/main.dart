import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard/dashboard_app.dart';
import 'data/backend.dart';
import 'data/project_store.dart';
import 'models/projects_list.dart';
import 'site_app.dart';
import 'theme/app_theme.dart';

/// The web build is the public portfolio; the Android and iOS builds are the private dashboard.
const _isSite = kIsWeb;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Loaded up front so a saved dark mode doesn't flash light first
  final prefs = await SharedPreferences.getInstance();
  final backend = Backend.connect();
  await loadFonts();

  if (!_isSite) return runApp(DashboardApp(prefs: prefs, backend: backend));

  usePathUrlStrategy();
  // Firebase connects in the background: the page must work even if it can't be reached
  runApp(
    SiteApp(
      prefs: prefs,
      createStore: () =>
          ProjectStore(Stream.fromFuture(backend).asyncExpand((backend) => backend.watchPublishedProjects()), fallback: bundledProjects),
      sendLead: (draft) async => (await backend).sendLead(draft),
    ),
  );
}
