import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/project.dart';

/// The projects shown on the site, updated live from the dashboard.
/// Shows [fallback] when the online list is empty, fails, or takes too long to arrive.
class ProjectStore extends ChangeNotifier {
  final List<Project> fallback;
  late final StreamSubscription<List<Project>> _subscription;
  late final Timer _timeout;

  List<Project>? _projects;

  ProjectStore(Stream<List<Project>> source, {required this.fallback, Duration patience = const Duration(seconds: 6)}) {
    _timeout = Timer(patience, _useFallback);
    _subscription = source.listen(
      (projects) => projects.isEmpty ? _set(fallback) : _set(projects),
      onError: (Object error) {
        debugPrint('Could not load projects: $error');
        _useFallback();
      },
    );
  }

  /// Null while loading.
  List<Project>? get projects => _projects;

  Project? find(String id) => _projects?.where((project) => project.id == id).firstOrNull;

  void _useFallback() {
    if (_projects == null) _set(fallback);
  }

  void _set(List<Project> projects) {
    _timeout.cancel();
    _projects = projects;
    notifyListeners();
  }

  @override
  void dispose() {
    _timeout.cancel();
    _subscription.cancel();
    super.dispose();
  }
}
