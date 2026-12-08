import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/backend.dart';
import '../models/lead.dart';
import '../models/project.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import 'leads_tab.dart';
import 'project_editor_page.dart';
import 'projects_tab.dart';

class DashboardHomePage extends StatefulWidget {
  const DashboardHomePage({super.key});

  @override
  State<DashboardHomePage> createState() => _DashboardHomePageState();
}

class _DashboardHomePageState extends State<DashboardHomePage> {
  late final Backend _backend = context.read<Backend>();
  late final Stream<List<Lead>> _leads = _backend.watchLeads();
  late final Stream<List<Project>> _projects = _backend.watchAllProjects();
  int _tab = 0;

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

          return Scaffold(
            appBar: AppBar(
              title: Text(_tab == 0 ? 'Leads' : 'Projects', style: display(22, colors.ink)),
              centerTitle: false,
              actions: [
                IconButton(
                  onPressed: () => context.read<ThemeProvider>().setDark(!context.isDark),
                  tooltip: context.isDark ? 'Switch to light mode' : 'Switch to dark mode',
                  icon: Icon(context.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                ),
                IconButton(onPressed: _backend.signOut, tooltip: 'Sign out', icon: const Icon(Icons.logout_rounded)),
              ],
            ),
            body: IndexedStack(
              index: _tab,
              children: [
                LeadsTab(leads: leads),
                ProjectsTab(projects: projects),
              ],
            ),
            floatingActionButton: _tab == 1 && loadedProjects != null
                ? FloatingActionButton.extended(
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ProjectEditorPage(existing: loadedProjects))),
                    backgroundColor: context.colors.button,
                    foregroundColor: context.colors.onButton,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add project'),
                  )
                : null,
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (index) => setState(() => _tab = index),
              destinations: [
                NavigationDestination(
                  icon: Badge(isLabelVisible: newLeads > 0, label: Text('$newLeads'), child: const Icon(Icons.inbox_outlined)),
                  label: 'Leads',
                ),
                const NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Projects'),
              ],
            ),
          );
        },
      ),
    );
  }
}
