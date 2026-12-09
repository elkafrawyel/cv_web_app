import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/visit.dart';
import 'browser/browser.dart';

typedef VisitSender = Future<void> Function(VisitKind kind, Map<String, dynamic> data);

/// Records visits to the site and the project pages opened, for the dashboard's overview.
/// Stores no IP address: only the country and city it points to.
class VisitTracker {
  /// Set in this browser by signing in to the dashboard, so your own visits aren't counted.
  static const skipKey = 'skipVisitCount';
  static const _visitorKey = 'visitorId';

  final SharedPreferences _prefs;
  final VisitSender _send;
  final Future<VisitorPlace> Function() _locate;
  final _seenProjects = <String>{};
  late final Future<VisitorPlace> _place = _findPlace();

  VisitTracker(this._prefs, this._send, {Future<VisitorPlace> Function()? locate}) : _locate = locate ?? lookUpPlace;

  Future<VisitorPlace> _findPlace() async {
    try {
      return await _locate().timeout(const Duration(seconds: 6));
    } catch (error) {
      debugPrint('Could not find the visitor\'s country: $error');
      return VisitorPlace.unknown;
    }
  }

  bool get counting => _prefs.getBool(skipKey) != true;

  String get _visitorId {
    final saved = _prefs.getString(_visitorKey);
    if (saved != null) return saved;
    final random = Random.secure();
    final id = List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    _prefs.setString(_visitorKey, id);
    return id;
  }

  /// Once per browser tab, so reloading doesn't count again.
  Future<void> recordVisit(String path) async {
    if (!counting || markedThisSession('visit-counted')) return;
    await _record(VisitKind.visit, path: path);
  }

  Future<void> recordProjectView(String projectId, {String? projectName}) async {
    if (!counting || !_seenProjects.add(projectId) || markedThisSession('viewed-$projectId')) return;
    await _record(VisitKind.projectView, path: '/work/$projectId', projectId: projectId, projectName: projectName);
  }

  Future<void> _record(VisitKind kind, {required String path, String? projectId, String? projectName}) async {
    try {
      final data = visitJson(
        visitorId: _visitorId,
        place: await _place,
        path: path,
        referrer: browserReferrer(),
        device: browserDevice(),
        projectId: projectId,
        projectName: projectName,
      );
      await _send(kind, data);
    } catch (error) {
      // Counting visits must never get in the visitor's way
      debugPrint('Could not record a ${kind.name}: $error');
    }
  }

  /// Asks free lookup services that need no key, trying the next if one fails.
  static Future<VisitorPlace> lookUpPlace() async {
    final services = <(String, VisitorPlace Function(Map<String, dynamic>))>[
      (
        'https://get.geojs.io/v1/ip/geo.json',
        (json) => VisitorPlace(
          countryCode: '${json['country_code'] ?? ''}'.toUpperCase(),
          country: '${json['country'] ?? ''}',
          city: '${json['city'] ?? ''}',
        ),
      ),
      (
        'https://ipapi.co/json/',
        (json) => VisitorPlace(
          countryCode: '${json['country_code'] ?? ''}'.toUpperCase(),
          country: '${json['country_name'] ?? ''}',
          city: '${json['city'] ?? ''}',
        ),
      ),
    ];
    for (final (url, parse) in services) {
      try {
        final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 3));
        if (response.statusCode != 200) continue;
        final place = parse(jsonDecode(response.body) as Map<String, dynamic>);
        if (place.isKnown) return place;
      } catch (error) {
        debugPrint('$url failed: $error');
      }
    }
    return VisitorPlace.unknown;
  }
}

/// Records a project view each time a project page opens, including from a shared link.
class ProjectViewObserver extends NavigatorObserver {
  final VisitTracker tracker;
  final String? Function(String projectId) nameOf;

  ProjectViewObserver(this.tracker, {required this.nameOf});

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final segments = Uri.parse(route.settings.name ?? '/').pathSegments;
    if (segments case ['work', final id]) {
      unawaited(tracker.recordProjectView(id, projectName: nameOf(id)));
    }
  }
}
