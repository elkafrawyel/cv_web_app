import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/backend.dart';
import '../models/project.dart';
import '../models/projects_list.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'feedback.dart';
import 'project_editor_page.dart';

class ProjectsTab extends StatefulWidget {
  final AsyncSnapshot<List<Project>> projects;

  const ProjectsTab({super.key, required this.projects});

  @override
  State<ProjectsTab> createState() => _ProjectsTabState();
}

class _ProjectsTabState extends State<ProjectsTab> {
  bool _importing = false;

  Future<void> _import() async {
    setState(() => _importing = true);
    await attempt(context, () => context.read<Backend>().importProjects(bundledProjects), failure: 'The projects were not imported');
    if (mounted) setState(() => _importing = false);
  }

  void _reorder(List<Project> projects, int from, int to) {
    final ordered = [...projects];
    ordered.insert(to > from ? to - 1 : to, ordered.removeAt(from));
    // Firestore applies local writes at once, so the list updates without waiting
    attempt(context, () => context.read<Backend>().reorderProjects(ordered), failure: 'The new order was not saved');
  }

  @override
  Widget build(BuildContext context) {
    if (widget.projects.hasError) {
      return const EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load projects',
        message: 'Sign out and in again, or try later.',
      );
    }
    final projects = widget.projects.data;
    if (projects == null) return const Center(child: CircularProgressIndicator());
    if (projects.isEmpty) {
      return EmptyState(
        icon: Icons.grid_view_rounded,
        title: 'No projects online yet',
        message: 'Your site is showing the ${bundledProjects.length} built-in projects. Import them to edit them from here.',
        action: FilledButton(
          onPressed: _importing ? null : _import,
          child: Text(_importing ? 'Importing…' : 'Import ${bundledProjects.length} projects'),
        ),
      );
    }

    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      header: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          'Hold and drag to change the order. The switch shows or hides a project on your site.',
          style: sans(14, context.colors.slate, height: 1.5),
        ),
      ),
      itemCount: projects.length,
      onReorder: (from, to) => _reorder(projects, from, to),
      itemBuilder: (context, index) => _ProjectRow(key: ValueKey(projects[index].id), project: projects[index], all: projects),
    );
  }
}

class _ProjectRow extends StatelessWidget {
  final Project project;
  final List<Project> all;

  const _ProjectRow({super.key, required this.project, required this.all});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SurfaceCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProjectEditorPage(existing: all, project: project),
          ),
        ),
        child: Row(
          children: [
            AppIcon(project, size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sans(16, colors.ink, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [project.status, if (project.featured) 'Featured', if (!project.published) 'Hidden'].join(' · '),
                    style: sans(13.5, colors.slate),
                  ),
                ],
              ),
            ),
            Semantics(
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
          ],
        ),
      ),
    );
  }
}
