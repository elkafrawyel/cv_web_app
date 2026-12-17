import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/project_store.dart';
import '../l10n/site_strings.dart';
import '../models/project.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'project_page.dart';
import 'reveal.dart';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<ProjectStore>().projects;
    final width = context.screenWidth;
    final isSmall = context.isSmall;
    final strings = context.strings;
    final columns = width > 960
        ? 3
        : width > 640
        ? 2
        : 1;

    final featured = liveFirst(projects?.where((project) => project.featured) ?? const []);
    final more = liveFirst(projects?.where((project) => !project.featured) ?? const []);
    final categories = {
      ...projectCategories.where((category) => more.any((project) => project.category == category)),
      // Categories typed into the database by hand
      ...more.map((project) => project.category),
    };
    // The chosen category can disappear while the page is open
    final category = categories.contains(_category) ? _category : null;
    final shelf = category == null ? more : more.where((project) => project.category == category).toList();

    return Padding(
      padding: EdgeInsets.only(top: isSmall ? 72 : 96),
      child: Wrapped(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (projects == null) ...[
              Heading(strings.featuredWork),
              const SizedBox(height: 400, child: Center(child: CircularProgressIndicator())),
            ],
            if (featured.isNotEmpty) ...[
              Reveal(child: Heading(strings.featuredWork)),
              const SizedBox(height: 36),
              EqualHeightGrid(
                columns: columns,
                children: [
                  for (final (index, project) in featured.indexed)
                    Reveal(key: ValueKey(project.id), order: index % columns, child: _FeaturedCard(project)),
                ],
              ),
            ],
            if (more.isNotEmpty) ...[
              if (featured.isNotEmpty) SizedBox(height: isSmall ? 64 : 88),
              Heading(featured.isEmpty ? strings.appsIveBuilt : strings.moreAppsCount(more.length)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in [null, ...categories])
                    ChoicePill(
                      label: option == null ? strings.all : strings.category(option),
                      selected: option == category,
                      onTap: () => setState(() => _category = option),
                    ),
                ],
              ),
              const SizedBox(height: 36),
              ProjectShelf(shelf),
            ],
          ],
        ),
      ),
    );
  }
}

/// App-store style list of projects.
class ProjectShelf extends StatelessWidget {
  final List<Project> projects;

  const ProjectShelf(this.projects, {super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = EqualHeightGrid.fit(constraints.maxWidth, minWidth: 260);
      return EqualHeightGrid(
        columns: context.isSmall ? 1 : columns,
        gap: 20,
        rowGap: 6,
        children: [
          for (final (index, project) in projects.indexed)
            Reveal(key: ValueKey(project.id), order: index % columns, child: _ShelfItem(project)),
        ],
      );
    },
  );
}

class _ShelfItem extends StatelessWidget {
  final Project project;

  const _ShelfItem(this.project);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed(ProjectPage.routeFor(project)),
        hoverColor: colors.surface,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              AppIcon(project, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            project.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: sans(16, colors.ink, weight: FontWeight.w600),
                          ),
                        ),
                        if (project.isLive) ...[const SizedBox(width: 8), const LiveBadge(size: 11)],
                      ],
                    ),
                    Text(
                      context.strings.summary(project),
                      textDirection: directionOf(context.strings.summary(project)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: sans(13.8, colors.slate, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Large card in the app's own color.
class _FeaturedCard extends StatelessWidget {
  final Project project;

  const _FeaturedCard(this.project);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = project.color;

    return SurfaceCard(
      padding: EdgeInsets.zero,
      radius: 24,
      hoverBorder: color,
      onTap: () => Navigator.of(context).pushNamed(ProjectPage.routeFor(project)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: HoverBuilder(
              builder: (context, hovered) => DecoratedBox(
                decoration: BoxDecoration(
                  color: mix(color, 0.16, colors.surface),
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.08),
                    radius: 0.9,
                    colors: [mix(color, 0.42, colors.surface), mix(color, 0.16, colors.surface)],
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: AnimatedRotation(
                        turns: hovered ? -3 / 360 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: AnimatedScale(
                          scale: hovered ? 1.06 : 1,
                          duration: const Duration(milliseconds: 250),
                          child: AppIcon(project, size: 104),
                        ),
                      ),
                    ),
                    if (project.isLive) const PositionedDirectional(top: 14, start: 14, child: LiveBadge(size: 13.5)),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 14,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (project.isInProgress)
                            Pill(
                              context.strings.inProgress,
                              size: 11.5,
                              weight: FontWeight.w600,
                              color: const Color(0xFF92400E),
                              background: const Color(0xFFFEF3C7),
                            ),
                          for (final store in project.stores)
                            Pill(
                              context.strings.storeLabel(store),
                              size: 11.5,
                              weight: FontWeight.w600,
                              background: colors.surface,
                              border: colors.line,
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.strings.category(project.category), style: sans(14, colors.slate)),
                const SizedBox(height: 4),
                Text(project.name, style: display(23, colors.ink, height: 1.3)),
                const SizedBox(height: 6),
                Text(
                  context.strings.summary(project),
                  textDirection: directionOf(context.strings.summary(project)),
                  style: sans(16, colors.slate, height: 1.6),
                ),
                const SizedBox(height: 12),
                Text(project.techStack.take(4).join(', '), style: sans(13.6, colors.slate)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
