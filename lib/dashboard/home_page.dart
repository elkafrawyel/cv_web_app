import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/backend.dart';
import '../data/browser/browser.dart';
import '../data/visit_tracker.dart';
import '../models/lead.dart';
import '../models/project.dart';
import '../models/visit.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import 'lead_page.dart';
import 'leads_tab.dart';
import 'overview_tab.dart';
import 'project_editor_page.dart';
import 'projects_tab.dart';
import 'settings_tab.dart';

enum _Tab {
  overview('Overview', Icons.insights_outlined, Icons.insights_rounded),
  leads('Leads', Icons.inbox_outlined, Icons.inbox_rounded),
  projects('Projects', Icons.grid_view_outlined, Icons.grid_view_rounded),
  settings('Settings', Icons.settings_outlined, Icons.settings_rounded);

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _Tab(this.label, this.icon, this.selectedIcon);
}

class DashboardHomePage extends StatefulWidget {
  const DashboardHomePage({super.key});

  @override
  State<DashboardHomePage> createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage> {
  late final Backend _backend = context.read<Backend>();
  late final Stream<List<Lead>> _leads = _backend.watchLeads().asBroadcastStream();
  late final Stream<List<Project>> _projects = _backend.watchAllProjects();
  final _subscriptions = <StreamSubscription<Object>>[];
  var _tab = _Tab.overview;

  // For telling what is new since the dashboard opened
  Set<String>? _knownLeads;
  AlertSettings _alerts = const AlertSettings();

  @override
  void initState() {
    super.initState();
    // Your own visits from the browser you manage the site in shouldn't count; Settings can undo this
    final prefs = context.read<SharedPreferences>();
    if (kIsWeb && prefs.getBool(VisitTracker.skipKey) == null) prefs.setBool(VisitTracker.skipKey, true);

    final opened = DateTime.now();
    _subscriptions.addAll([
      _backend.watchAlertSettings().listen((settings) => _alerts = settings, onError: (_) {}),
      _leads.listen(_onLeads, onError: (_) {}),
      for (final kind in VisitKind.values) _backend.watchVisits(kind, opened, limit: 50).listen(_onVisits, onError: (_) {}),
    ]);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  void _onLeads(List<Lead> leads) {
    final known = _knownLeads;
    _knownLeads = {for (final lead in leads) lead.id};
    if (known == null || !_alerts.leads) return;
    for (final lead in leads.where((lead) => !known.contains(lead.id))) {
      final title = 'New request from ${lead.request.name}';
      _alert(
        title,
        lead.request.message,
        tag: 'lead-${lead.id}',
        open: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LeadPage(lead: lead))),
      );
    }
  }

  final _seenVisits = <String>{};

  void _onVisits(List<Visit> visits) {
    for (final visit in visits) {
      if (!_seenVisits.add(visit.id)) continue;
      final wanted = switch (visit.kind) {
        VisitKind.visit => _alerts.visits,
        VisitKind.projectView => _alerts.projectViews,
      };
      if (!wanted) continue;
      final title = '${countryFlag(visit.place.countryCode)} ${visit.kind == VisitKind.visit ? 'New visitor' : 'Project opened'}';
      _alert(
        title,
        describeVisit(visit),
        tag: '${visit.kind == VisitKind.visit ? 'visit' : 'view'}-${visit.id}',
        open: () => setState(() => _tab = _Tab.overview),
      );
    }
  }

  /// A system notification while you're in another tab, otherwise a message at the bottom of the page.
  /// Uses the same tags as the server's pushes, so the two replace each other rather than showing twice.
  void _alert(String title, String body, {required String tag, required VoidCallback open}) {
    if (!mounted) return;
    if (pageHidden && notificationsAllowed) {
      showBrowserNotification(title, body, tag: tag);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $body', maxLines: 2, overflow: TextOverflow.ellipsis),
        action: SnackBarAction(label: 'View', onPressed: open),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return StreamBuilder(
      stream: _leads,
      builder: (context, leads) => StreamBuilder(
        stream: _projects,
        builder: (context, projects) {
          final newLeads = leads.data?.where((lead) => lead.status == LeadStatus.fresh).length ?? 0;
          final loadedProjects = projects.data;

          Widget readable(Widget child) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 820), child: child),
          );

          final body = IndexedStack(
            index: _tab.index,
            children: [
              OverviewTab(leads: leads, projects: projects, onShowLeads: () => setState(() => _tab = _Tab.leads)),
              readable(LeadsTab(leads: leads)),
              readable(ProjectsTab(projects: projects)),
              readable(const SettingsTab()),
            ],
          );

          Widget icon(_Tab tab, {required bool selected}) {
            final icon = Icon(selected ? tab.selectedIcon : tab.icon);
            return tab == _Tab.leads ? Badge(isLabelVisible: newLeads > 0, label: Text('$newLeads'), child: icon) : icon;
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 840;
              return Scaffold(
                appBar: AppBar(
                  title: Text(_tab.label, style: display(22, colors.ink)),
                  centerTitle: false,
                  actions: [
                    IconButton(
                      onPressed: () => context.read<ThemeProvider>().setDark(!context.isDark),
                      tooltip: context.isDark ? 'Switch to light mode' : 'Switch to dark mode',
                      icon: Icon(context.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                    ),
                    IconButton(onPressed: _backend.signOut, tooltip: 'Sign out', icon: const Icon(Icons.logout_rounded)),
                    const SizedBox(width: 4),
                  ],
                ),
                body: wide
                    ? Row(
                        children: [
                          NavigationRail(
                            selectedIndex: _tab.index,
                            onDestinationSelected: (index) => setState(() => _tab = _Tab.values[index]),
                            labelType: NavigationRailLabelType.all,
                            groupAlignment: -0.9,
                            destinations: [
                              for (final tab in _Tab.values)
                                NavigationRailDestination(
                                  icon: icon(tab, selected: false),
                                  selectedIcon: icon(tab, selected: true),
                                  label: Text(tab.label),
                                ),
                            ],
                          ),
                          VerticalDivider(width: 1, color: colors.line),
                          Expanded(child: body),
                        ],
                      )
                    : body,
                floatingActionButton: _tab == _Tab.projects && loadedProjects != null
                    ? FloatingActionButton.extended(
                        onPressed: () => Navigator.of(
                          context,
                        ).push(MaterialPageRoute<void>(builder: (_) => ProjectEditorPage(existing: loadedProjects))),
                        backgroundColor: colors.button,
                        foregroundColor: colors.onButton,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add project'),
                      )
                    : null,
                bottomNavigationBar: wide
                    ? null
                    : NavigationBar(
                        selectedIndex: _tab.index,
                        onDestinationSelected: (index) => setState(() => _tab = _Tab.values[index]),
                        destinations: [
                          for (final tab in _Tab.values)
                            NavigationDestination(
                              icon: icon(tab, selected: false),
                              selectedIcon: icon(tab, selected: true),
                              label: tab.label,
                            ),
                        ],
                      ),
              );
            },
          );
        },
      ),
    );
  }
}
