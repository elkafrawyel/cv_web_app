import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/browser/browser.dart';
import 'widgets/project_page.dart';
import 'widgets/site_scaffold.dart';

/// A place on the site with its own address: a section of the home page, or a project.
@immutable
class SiteLocation {
  /// Where the home page is scrolled to; null for the top.
  final SiteSection? section;
  final String? projectId;

  const SiteLocation.home([this.section]) : projectId = null;
  const SiteLocation.project(String this.projectId) : section = null;

  factory SiteLocation.parse(Uri uri) => switch (uri.pathSegments.where((segment) => segment.isNotEmpty).toList()) {
    ['work', final id] => SiteLocation.project(id),
    [final name] => SiteLocation.home(SiteSection.values.asNameMap()[name]),
    _ => const SiteLocation.home(),
  };

  bool get isHome => projectId == null;

  String get path => switch (this) {
    SiteLocation(:final projectId?) => '/work/$projectId',
    SiteLocation(:final section?) => '/${section.name}',
    _ => '/',
  };

  @override
  bool operator ==(Object other) => other is SiteLocation && other.section == section && other.projectId == projectId;

  @override
  int get hashCode => Object.hash(section, projectId);

  @override
  String toString() => path;
}

/// One entry in the browser history.
@immutable
class SiteEntry {
  final SiteLocation location;

  /// The address as the browser has it, so query strings such as utm tags are kept.
  final Uri uri;

  /// Position in this visit's history, to know what "back" leads to.
  final int index;

  /// Whether a popup was open, so "back" closes it before leaving the page.
  final bool popup;

  SiteEntry(this.location, {Uri? uri, this.index = 0, this.popup = false}) : uri = uri ?? Uri(path: location.path);

  SiteEntry copyWith({int? index, bool? popup}) => SiteEntry(location, uri: uri, index: index ?? this.index, popup: popup ?? this.popup);
}

class SiteRouteParser extends RouteInformationParser<SiteEntry> {
  const SiteRouteParser();

  @override
  Future<SiteEntry> parseRouteInformation(RouteInformation routeInformation) {
    final state = routeInformation.state;
    return SynchronousFuture(
      SiteEntry(
        SiteLocation.parse(routeInformation.uri),
        uri: routeInformation.uri,
        index: state is Map ? state['index'] as int? ?? 0 : 0,
        popup: state is Map && state['popup'] == true,
      ),
    );
  }

  @override
  RouteInformation restoreRouteInformation(SiteEntry configuration) =>
      RouteInformation(uri: configuration.uri, state: {'index': configuration.index, if (configuration.popup) 'popup': true});
}

/// Keeps the pages in step with the browser's address bar and history, so back and forward,
/// including the swipe gestures on phones, work as on any website.
class SiteRouter extends RouterDelegate<SiteEntry> with ChangeNotifier, PopNavigatorRouterDelegateMixin<SiteEntry> {
  /// Scrolls the home page.
  final SiteNavigator sections;

  /// The home page, always at the bottom so "back" from a project leads to it.
  final Widget home;

  /// Told each time the visitor lands somewhere new.
  final ValueChanged<SiteLocation>? onLocationChanged;

  SiteRouter(this.sections, {required this.home, this.onLocationChanged});

  static SiteRouter of(BuildContext context) => Router.of(context).routerDelegate as SiteRouter;

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey();

  SiteEntry _current = SiteEntry(const SiteLocation.home());

  /// Entries this visit has been through, by index.
  final Map<int, SiteEntry> _history = {};
  final Set<Route<void>> _popups = {};

  /// Popups closed by moving through history, whose entry is already gone.
  final Set<Route<void>> _closedByHistory = {};

  SiteLocation get location => _current.location;

  @override
  SiteEntry get currentConfiguration => _current;

  /// Called on the first load and on the browser's back and forward.
  @override
  Future<void> setNewRoutePath(SiteEntry configuration) {
    final previous = location;
    _closePopups();
    _show(configuration);
    // Only within the home page: coming back from a project keeps the spot the visitor left
    if (configuration.location != previous && previous.isHome && configuration.location.isHome) {
      sections.scrollTo(configuration.location.section);
    }
    return SynchronousFuture(null);
  }

  /// Opens [to] as a new history entry, like following a link.
  void go(SiteLocation to) {
    // A popup's entry gives way to where it leads, so "back" doesn't reopen it
    final fromPopup = _current.popup;
    _closePopups();
    if (to != location || fromPopup) {
      _record(SiteEntry(to, index: fromPopup ? _current.index : _current.index + 1), replace: fromPopup);
    }
    if (to.isHome) sections.scrollTo(to.section);
  }

  /// Opens [route] over the page with a history entry of its own, so "back" closes it.
  Future<T?> showPopup<T>(Route<T> route) {
    if (!_current.popup) _record(_current.copyWith(index: _current.index + 1, popup: true), replace: false);
    _popups.add(route);
    final result = navigatorKey.currentState!.push(route);
    result.whenComplete(() {
      _popups.remove(route);
      // Closed on the page: its history entry goes too
      if (!_closedByHistory.remove(route) && _popups.isEmpty && _current.popup) _back();
    });
    return result;
  }

  void _closePopups() {
    final navigator = navigatorKey.currentState;
    if (_popups.isEmpty || navigator == null) return;
    _closedByHistory.addAll(_popups);
    navigator.popUntil((route) => route.settings is Page);
  }

  void _show(SiteEntry entry) {
    final moved = entry.location != location;
    _current = entry;
    _history[entry.index] = entry;
    if (moved) onLocationChanged?.call(entry.location);
    notifyListeners();
  }

  void _record(SiteEntry entry, {required bool replace}) {
    // Forward entries are gone once the visitor goes somewhere new
    _history.removeWhere((index, _) => index > entry.index);
    final context = navigatorKey.currentContext;
    if (context == null) return _show(entry);
    // Navigate creates an entry even when the address stays the same, as for a popup
    replace ? Router.neglect(context, () => _show(entry)) : Router.navigate(context, () => _show(entry));
  }

  void _back() {
    if (kIsWeb) return browserBack();
    // No browser history outside the web (in tests): steps back in this visit's own
    final previous = _history[_current.index - 1];
    if (previous != null) setNewRoutePath(previous);
  }

  /// The project page was closed from inside the app, as with the iPhone's edge swipe.
  void _onPageRemoved(Page<Object?> page) {
    if (location.isHome || page.key != _projectKey(location.projectId!)) return;
    final previous = _history[_current.index - 1];
    if (previous != null && previous.location.isHome && !previous.popup) return _back();
    _record(SiteEntry(const SiteLocation.home(), index: _current.index + 1), replace: false);
  }

  static ValueKey<String> _projectKey(String id) => ValueKey('/work/$id');

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    // Counts project views, when visits are counted
    observers: [?Provider.of<NavigatorObserver?>(context, listen: false)],
    onDidRemovePage: _onPageRemoved,
    pages: [
      MaterialPage(key: const ValueKey('/'), name: '/', child: home),
      if (location.projectId case final id?)
        MaterialPage(
          key: _projectKey(id),
          name: '/work/$id',
          child: ProjectPage(projectId: id),
        ),
    ],
  );
}
