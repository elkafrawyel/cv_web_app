import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/backend.dart';
import '../models/project.dart';
import '../models/projects_list.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'feedback.dart';
import 'project_editor_page.dart';
import 'ui.dart';

enum _Show { all, onSite, hidden, featured }

class ProjectsTab extends StatefulWidget {
  final AsyncSnapshot<List<Project>> projects;

  const ProjectsTab({super.key, required this.projects});

  @override
  State<ProjectsTab> createState() => _ProjectsTabState();
}

class _ProjectsTabState extends State<ProjectsTab> {
  final _search = TextEditingController();
  var _show = _Show.all;
  String _query = '';
  bool _importing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    setState(() => _importing = true);
    await attempt(context, () => context.read<Backend>().importProjects(bundledProjects), failure: 'The projects were not imported');
    if (mounted) setState(() => _importing = false);
  }

  /// Built-in projects that already have a record online, so their details can be copied onto it.
  static List<Project> _withDetails(List<Project> online) {
    final ids = {for (final project in online) project.id};
    return bundledProjects.where((project) => ids.contains(project.id)).toList();
  }

  Future<void> _updateDetails(List<Project> online) async {
    final updates = _withDetails(online);
    final go = await confirm(
      context,
      title: 'Update ${updates.length} projects?',
      message:
          'This replaces the summary, description, store links, screenshots and tech stack of each project with the '
          'version built into the site. Changes you made to those fields here will be lost. '
          'Names, order, status, visibility and featured projects stay as they are.',
      action: 'Update',
    );
    if (!go || !mounted) return;
    setState(() => _importing = true);
    final messenger = ScaffoldMessenger.of(context);
    final done = await attempt(
      context,
      () => context.read<Backend>().updateProjectDetails(updates),
      failure: 'The details were not updated',
    );
    if (done) messenger.showSnackBar(SnackBar(content: Text('Updated the details of ${updates.length} projects')));
    if (mounted) setState(() => _importing = false);
  }

  void _reorder(List<Project> projects, int from, int to) {
    final ordered = [...projects];
    ordered.insert(to > from ? to - 1 : to, ordered.removeAt(from));
    // Firestore applies local writes at once, so the list updates without waiting
    attempt(context, () => context.read<Backend>().reorderProjects(ordered), failure: 'The new order was not saved');
  }

  void _edit(List<Project> all, [Project? project]) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ProjectEditorPage(existing: all, project: project),
    ),
  );

  bool _matches(Project project) {
    final shown = switch (_show) {
      _Show.all => true,
      _Show.onSite => project.published,
      _Show.hidden => !project.published,
      _Show.featured => project.featured,
    };
    if (!shown) return false;
    if (_query.isEmpty) return true;
    return [project.name, project.summary, project.category, ...project.techStack].any((text) => text.toLowerCase().contains(_query));
  }

  @override
  Widget build(BuildContext context) {
    final projects = widget.projects.data;
    final onSite = projects?.where((p) => p.published).length ?? 0;

    return DashPage(
      title: 'Projects',
      subtitle: projects == null || projects.isEmpty
          ? 'The work shown on your site'
          : '$onSite on your site, ${projects.length - onSite} hidden',
      actions: [
        if (projects != null && _withDetails(projects).isNotEmpty)
          OutlinedButton.icon(
            onPressed: _importing ? null : () => _updateDetails(projects),
            icon: const Icon(Icons.sync_rounded, size: 20),
            label: Text(_importing ? 'Updating…' : 'Update details'),
          ),
        if (projects != null && projects.isNotEmpty)
          FilledButton.icon(
            onPressed: () => _edit(projects),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text('Add project'),
          ),
      ],
      children: [
        if (widget.projects.hasError)
          const Panel(
            child: EmptyNote(icon: Icons.cloud_off_rounded, title: 'Could not load projects', message: 'Check your connection and reload.'),
          )
        else if (projects == null)
          const Padding(
            padding: EdgeInsets.all(80),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (projects.isEmpty)
          Panel(
            child: EmptyNote(
              icon: Icons.cloud_upload_outlined,
              title: 'No projects online yet',
              message: 'Your site is showing the ${bundledProjects.length} projects built into it. Import them to edit them here.',
              action: FilledButton(
                onPressed: _importing ? null : _import,
                child: Text(_importing ? 'Importing…' : 'Import ${bundledProjects.length} projects'),
              ),
            ),
          )
        else
          ..._list(context, projects),
      ],
    );
  }

  List<Widget> _list(BuildContext context, List<Project> projects) {
    final visible = projects.where(_matches).toList();
    final reorderable = _show == _Show.all && _query.isEmpty;
    return [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 320,
            child: SearchField(
              controller: _search,
              hint: 'Search projects',
              onChanged: (query) => setState(() => _query = query.trim().toLowerCase()),
            ),
          ),
          FilterTabs<_Show>(
            options: [
              (_Show.all, 'All', projects.length),
              (_Show.onSite, 'On site', projects.where((p) => p.published).length),
              (_Show.hidden, 'Hidden', projects.where((p) => !p.published).length),
              (_Show.featured, 'Featured', projects.where((p) => p.featured).length),
            ],
            selected: _show,
            onSelected: (show) => setState(() => _show = show),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Panel(
        padding: const EdgeInsets.all(1),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: visible.isEmpty
              ? const EmptyNote(icon: Icons.search_off_rounded, title: 'No matching projects', message: 'Try another search or filter.')
              : ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: visible.length,
                  onReorder: (from, to) => _reorder(projects, from, to),
                  proxyDecorator: (child, _, _) => Material(color: Colors.transparent, elevation: 6, child: child),
                  itemBuilder: (context, index) => _ProjectRow(
                    key: ValueKey(visible[index].id),
                    project: visible[index],
                    index: index,
                    last: index == visible.length - 1,
                    reorderable: reorderable,
                    onTap: () => _edit(projects, visible[index]),
                  ),
                ),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        reorderable ? 'Drag the handle to change the order on your site.' : 'Clear the search and filter to change the order.',
        style: sans(13, context.colors.slate),
      ),
    ];
  }
}

class _ProjectRow extends StatelessWidget {
  final Project project;
  final int index;
  final bool last;
  final bool reorderable;
  final VoidCallback onTap;

  const _ProjectRow({
    super.key,
    required this.project,
    required this.index,
    required this.last,
    required this.reorderable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final wide = MediaQuery.sizeOf(context).width >= 900;

    return Material(
      color: colors.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: colors.line)),
          ),
          child: Row(
            children: [
              if (reorderable)
                ReorderableDragStartListener(
                  index: index,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(Icons.drag_indicator_rounded, color: colors.slate, size: 20),
                    ),
                  ),
                )
              else
                const SizedBox(width: 32),
              const SizedBox(width: 6),
              Opacity(opacity: project.published ? 1 : 0.45, child: AppIcon(project, size: 44)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            project.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: sans(15.5, colors.ink, weight: FontWeight.w600, height: 1.3),
                          ),
                        ),
                        if (project.featured) ...[
                          const SizedBox(width: 6),
                          Tooltip(
                            message: 'Featured',
                            child: Icon(Icons.star_rounded, size: 17, color: colors.progress),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(project.summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: sans(13.5, colors.slate, height: 1.4)),
                    if (!wide) ...[const SizedBox(height: 6), ProjectStatusMenu(project)],
                  ],
                ),
              ),
              if (wide) ...[
                const SizedBox(width: 16),
                SizedBox(
                  width: 150,
                  child: Align(alignment: Alignment.centerLeft, child: Tag(project.category)),
                ),
                SizedBox(
                  width: 130,
                  child: Align(alignment: Alignment.centerLeft, child: ProjectStatusMenu(project)),
                ),
              ],
              const SizedBox(width: 8),
              Tooltip(
                message: project.published ? 'Shown on your site' : 'Hidden from your site',
                child: Semantics(
                  label: 'Show ${project.name} on the site',
                  child: Switch(
                    value: project.published,
                    onChanged: (published) => attempt(
                      context,
                      () => context.read<Backend>().setPublished(project.id, published),
                      failure: 'The change was not saved',
                    ),
                  ),
                ),
              ),
              if (wide) Icon(Icons.chevron_right_rounded, color: colors.slate),
            ],
          ),
        ),
      ),
    );
  }
}

(Color, Color) projectStatusColors(BuildContext context, ProjectStatus status) {
  final colors = context.colors;
  return switch (status) {
    ProjectStatus.inProgress => (colors.progress, colors.progressBackground),
    ProjectStatus.live => (colors.live, colors.liveBackground),
    ProjectStatus.delivered => (accentOf(context), tint(context, accentOf(context))),
  };
}

/// A status chip that opens a menu to move the project between stages.
class ProjectStatusMenu extends StatelessWidget {
  final Project project;

  const ProjectStatusMenu(this.project, {super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final current = project.stage;
    final (color, background) = projectStatusColors(context, current);
    return PopupMenuButton<ProjectStatus>(
      tooltip: 'Change status',
      position: PopupMenuPosition.under,
      initialValue: current,
      onSelected: (status) {
        if (status == current) return;
        attempt(context, () => context.read<Backend>().setProjectStatus(project.id, status), failure: 'The status was not saved');
      },
      itemBuilder: (context) => [
        for (final status in ProjectStatus.values)
          PopupMenuItem(
            value: status,
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: projectStatusColors(context, status).$1, shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(status.label, style: sans(14, colors.ink))),
                if (status == current) Icon(Icons.check_rounded, size: 18, color: colors.ink),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 3, 4, 3),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(99)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(current.label, style: sans(12.5, color, weight: FontWeight.w600, height: 1.4)),
            Icon(Icons.arrow_drop_down_rounded, size: 18, color: color),
          ],
        ),
      ),
    );
  }
}
