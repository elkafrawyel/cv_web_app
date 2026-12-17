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
      (projects) => projects.isEmpty ? _set(fallback) : _set(projects.map(_withBuiltIn).toList()),
      onError: (Object error) {
        debugPrint('Could not load projects: $error');
        _useFallback();
      },
    );
  }

  /// Null while loading.
  List<Project>? get projects => _projects;

  Project? find(String id) => _projects?.where((project) => project.id == id).firstOrNull;

  /// Fills an online project from the version built into the site: its screenshots when it has none,
  /// its description when that is the fuller one, as records imported earlier hold shorter text,
  /// and its Arabic text until some is written in the dashboard.
  Project _withBuiltIn(Project project) {
    final builtIn = fallback.where((p) => p.id == project.id).firstOrNull;
    if (builtIn == null) return project;
    final needsScreenshots = project.screenshots.isEmpty && builtIn.screenshots.isNotEmpty;
    final needsDescription = builtIn.description.trim().length > project.description.trim().length;
    final needsArabicSummary = project.summaryAr.trim().isEmpty && builtIn.summaryAr.isNotEmpty;
    final needsArabicDescription = project.descriptionAr.trim().isEmpty && builtIn.descriptionAr.isNotEmpty;
    if (!needsScreenshots && !needsDescription && !needsArabicSummary && !needsArabicDescription) return project;
    return project.copyWith(
      screenshots: needsScreenshots ? builtIn.screenshots : null,
      description: needsDescription ? builtIn.description : null,
      summaryAr: needsArabicSummary ? builtIn.summaryAr : null,
      descriptionAr: needsArabicDescription ? builtIn.descriptionAr : null,
    );
  }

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
