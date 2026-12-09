import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/profile.dart';
import '../data/backend.dart';
import '../data/visit_tracker.dart';
import '../models/lead.dart';
import '../models/project.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import '../widgets/common.dart';
import 'leads_tab.dart';
import 'overview_tab.dart';
import 'projects_tab.dart';
import 'settings_tab.dart';
import 'ui.dart';

enum DashTab {
  overview('Overview', Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
  leads('Leads', Icons.inbox_outlined, Icons.inbox_rounded),
  projects('Projects', Icons.grid_view_outlined, Icons.grid_view_rounded),
  settings('Settings', Icons.tune_outlined, Icons.tune_rounded);

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const DashTab(this.label, this.icon, this.selectedIcon);
}

/// The public site, opened from the dashboard.
String get siteUrl => kIsWeb ? Uri.base.origin : 'https://elkafrawy-portfolio.web.app';

class DashboardHomePage extends StatefulWidget {
  const DashboardHomePage({super.key});

  @override
  State<DashboardHomePage> createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage> {
  late final Backend _backend = context.read<Backend>();
  late final Stream<List<Lead>> _leads = _backend.watchLeads();
  late final Stream<List<Project>> _projects = _backend.watchAllProjects();
  var _tab = DashTab.overview;

  @override
  void initState() {
    super.initState();
    // Your own visits from the browser you manage the site in shouldn't count; Settings can undo this
    final prefs = context.read<SharedPreferences>();
    if (kIsWeb && prefs.getBool(VisitTracker.skipKey) == null) prefs.setBool(VisitTracker.skipKey, true);
  }

  void _open(DashTab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _leads,
      builder: (context, leads) => StreamBuilder(
        stream: _projects,
        builder: (context, projects) {
          // New requests plus follow-ups that are overdue
          final now = DateTime.now();
          final newLeads = leads.data?.where((lead) => lead.status == LeadStatus.fresh || lead.isOverdue(now)).length ?? 0;
          final body = IndexedStack(
            index: _tab.index,
            children: [
              OverviewTab(leads: leads, projects: projects, onOpen: _open),
              LeadsTab(leads: leads),
              ProjectsTab(projects: projects),
              const SettingsTab(),
            ],
          );

          return LayoutBuilder(
            builder: (context, constraints) {
              final size = PageSize.of(constraints.maxWidth);
              if (size == PageSize.phone) {
                return Scaffold(
                  body: SafeArea(bottom: false, child: body),
                  bottomNavigationBar: NavigationBar(
                    selectedIndex: _tab.index,
                    onDestinationSelected: (index) => _open(DashTab.values[index]),
                    destinations: [
                      for (final tab in DashTab.values)
                        NavigationDestination(
                          icon: _TabIcon(tab, selected: false, count: tab == DashTab.leads ? newLeads : 0),
                          selectedIcon: _TabIcon(tab, selected: true, count: tab == DashTab.leads ? newLeads : 0),
                          label: tab.label,
                        ),
                    ],
                  ),
                );
              }
              return Scaffold(
                body: Row(
                  children: [
                    _Sidebar(
                      compact: size == PageSize.tablet,
                      selected: _tab,
                      onSelected: _open,
                      counts: {DashTab.leads: newLeads},
                      email: _backend.email ?? '',
                      onSignOut: _backend.signOut,
                    ),
                    Expanded(child: body),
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

class _TabIcon extends StatelessWidget {
  final DashTab tab;
  final bool selected;
  final int count;

  const _TabIcon(this.tab, {required this.selected, required this.count});

  @override
  Widget build(BuildContext context) {
    final icon = Icon(selected ? tab.selectedIcon : tab.icon);
    return count > 0 ? Badge(label: Text('$count'), backgroundColor: accentOf(context), child: icon) : icon;
  }
}

class _Sidebar extends StatelessWidget {
  final bool compact;
  final DashTab selected;
  final ValueChanged<DashTab> onSelected;
  final Map<DashTab, int> counts;
  final String email;
  final VoidCallback onSignOut;

  const _Sidebar({
    required this.compact,
    required this.selected,
    required this.onSelected,
    required this.counts,
    required this.email,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = context.read<ThemeProvider>();

    return Container(
      width: compact ? 84 : 264,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.line)),
      ),
      child: SafeArea(
        right: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  const Avatar(size: 42),
                  if (!compact) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Profile.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: sans(15, colors.ink, weight: FontWeight.w700, height: 1.3),
                          ),
                          Text('Portfolio dashboard', style: sans(13, colors.slate, height: 1.3)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 32),
              if (!compact)
                Padding(
                  padding: const EdgeInsets.only(left: 12, bottom: 8),
                  child: Text('MENU', style: sans(11.5, colors.slate, weight: FontWeight.w600).copyWith(letterSpacing: 1.2)),
                ),
              for (final tab in DashTab.values)
                _NavItem(
                  icon: selected == tab ? tab.selectedIcon : tab.icon,
                  label: tab.label,
                  selected: selected == tab,
                  compact: compact,
                  count: counts[tab] ?? 0,
                  onTap: () => onSelected(tab),
                ),
              const Spacer(),
              _NavItem(icon: Icons.open_in_new_rounded, label: 'View your site', compact: compact, onTap: () => openUrl(context, siteUrl)),
              _NavItem(
                icon: context.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                label: context.isDark ? 'Light mode' : 'Dark mode',
                compact: compact,
                onTap: () => theme.setDark(!context.isDark),
              ),
              const SizedBox(height: 12),
              Divider(color: colors.line, height: 1),
              const SizedBox(height: 14),
              if (compact)
                IconButton(
                  onPressed: onSignOut,
                  tooltip: 'Sign out',
                  icon: Icon(Icons.logout_rounded, color: colors.slate),
                )
              else
                Row(
                  children: [
                    InitialsAvatar(email.isEmpty ? '?' : email, size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Signed in as', style: sans(12, colors.slate, height: 1.3)),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: sans(13.5, colors.ink, weight: FontWeight.w500, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onSignOut,
                      tooltip: 'Sign out',
                      icon: Icon(Icons.logout_rounded, size: 20, color: colors.slate),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool compact;
  final int count;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.compact,
    required this.onTap,
    this.selected = false,
    this.count = 0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = accentOf(context);
    final iconWidget = Icon(icon, size: 21, color: selected ? accent : colors.slate);

    final item = Material(
      color: selected ? tint(context, accent) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12, vertical: 11),
          child: compact
              ? Center(
                  child: count > 0 ? Badge(label: Text('$count'), backgroundColor: accent, child: iconWidget) : iconWidget,
                )
              : Row(
                  children: [
                    iconWidget,
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        style: sans(
                          14.5,
                          selected ? accent : colors.prose,
                          weight: selected ? FontWeight.w600 : FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ),
                    if (count > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(99)),
                        child: Text(
                          '$count',
                          style: sans(12, context.isDark ? colors.paper : Colors.white, weight: FontWeight.w700, height: 1.4),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        selected: selected,
        button: true,
        child: compact ? Tooltip(message: label, child: item) : item,
      ),
    );
  }
}
