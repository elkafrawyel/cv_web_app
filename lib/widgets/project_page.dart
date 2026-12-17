import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../config/profile.dart';
import '../data/project_store.dart';
import '../l10n/site_strings.dart';
import '../models/project.dart';
import '../models/project_description.dart';
import '../site_router.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import 'common.dart';
import 'page_meta.dart';
import 'projects_section.dart';
import 'reveal.dart';
import 'screenshot_gallery.dart';
import 'site_scaffold.dart';

/// Everything about one project, at /work/{id}.
class ProjectPage extends StatelessWidget {
  final String projectId;

  const ProjectPage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProjectStore>();
    final project = store.find(projectId);
    final strings = context.strings;

    return PageMeta(
      title: project == null ? strings.name : '${project.name} — ${strings.name}',
      path: '/work/$projectId',
      description: project == null ? null : strings.summary(project),
      child: SiteScaffold(
        progressColor: project?.color,
        children: project != null
            ? _buildContent(context, project, store.projects!)
            : [
                SizedBox(
                  height: 480,
                  child: Center(
                    child: store.projects == null
                        ? const CircularProgressIndicator()
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Heading(strings.appGone, size: 25),
                              const SizedBox(height: 20),
                              FilledButton(
                                onPressed: () => context.read<SiteNavigator>().open(context, SiteSection.work),
                                child: Text(strings.seeAllApps),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context, Project project, List<Project> all) {
    final story = _Story(project);
    final aside = Reveal(order: 1, child: _Aside(project));
    final related = liveFirst(all.where((other) => other.category == project.category && other.id != project.id)).take(4).toList();

    return [
      _Hero(project),
      Transform.translate(
        offset: const Offset(0, -34),
        child: Wrapped(child: Reveal(child: _Facts(project))),
      ),
      if (project.screenshots.isNotEmpty) ...[
        const SizedBox(height: 22),
        Wrapped(child: Reveal(child: ScreenshotGallery(project))),
        const SizedBox(height: 40),
      ],
      const SizedBox(height: 38),
      Wrapped(
        child: context.isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: story),
                  const SizedBox(width: 56),
                  SizedBox(width: 320, child: aside),
                ],
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [story, const SizedBox(height: 56), aside]),
      ),
      const SizedBox(height: 72),
      Wrapped(child: Reveal(child: _CallToAction(project))),
      const SizedBox(height: 40),
      Wrapped(child: _PreviousNext(project, all)),
      if (related.isNotEmpty) ...[
        const SizedBox(height: 64),
        Wrapped(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Heading(context.strings.moreIn(project.category), size: 25), const SizedBox(height: 18), ProjectShelf(related)],
          ),
        ),
      ],
      const SizedBox(height: 24),
    ];
  }
}

class _Hero extends StatelessWidget {
  final Project project;

  const _Hero(this.project);

  @override
  Widget build(BuildContext context) {
    final color = project.color;
    final isWide = context.isWide;

    return ClipRect(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(top: context.isSmall ? 24 : 40, bottom: 72),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0)],
          ),
        ),
        child: Wrapped(
          child: isWide
              ? Row(
                  children: [
                    Expanded(flex: 23, child: _buildCopy(context)),
                    const SizedBox(width: 56),
                    Expanded(flex: 17, child: Center(child: _PhonePreview(project, width: 300))),
                  ],
                )
              : Column(
                  children: [
                    _buildCopy(context),
                    const SizedBox(height: 56),
                    _PhonePreview(project, width: math.min(250, context.screenWidth * 0.64)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildCopy(BuildContext context) {
    final colors = context.colors;
    final titleSize = (context.screenWidth * 0.06).clamp(41.6, 73.6);
    final strings = context.strings;

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            child: TextButton.icon(
              onPressed: () => context.read<SiteNavigator>().open(context, SiteSection.work),
              style: TextButton.styleFrom(
                foregroundColor: colors.slate,
                padding: const EdgeInsetsDirectional.only(end: 10),
                textStyle: sans(16, colors.slate),
              ),
              icon: const Icon(Icons.chevron_left_rounded, size: 20),
              label: Text(strings.allApps),
            ),
          ),
          const SizedBox(height: 22),
          Reveal(
            order: 1,
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppIcon(project, size: 64),
                Text(strings.category(project.category), style: sans(16, colors.slate, weight: FontWeight.w600)),
                if (project.isLive) const LiveBadge(),
                if (project.isInProgress)
                  Pill(strings.inProgress, color: colors.progress, background: colors.progressBackground, weight: FontWeight.w600),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Reveal(
            order: 2,
            child: Semantics(
              header: true,
              child: Text(project.name, style: display(titleSize, colors.ink, weight: FontWeight.w800, height: 1.08)),
            ),
          ),
          const SizedBox(height: 16),
          Reveal(
            order: 3,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Text(strings.summary(project), textDirection: directionOf(strings.summary(project)), style: sans(20, colors.slate)),
            ),
          ),
          const SizedBox(height: 28),
          Reveal(
            order: 4,
            child: project.stores.isNotEmpty
                ? Wrap(spacing: 10, runSpacing: 10, children: [for (final store in project.stores) _StoreButton(store)])
                : project.isInProgress
                ? const SizedBox.shrink()
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.line, width: 1.5),
                    ),
                    child: Text(strings.privateApp, style: sans(16, colors.slate)),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StoreButton extends StatelessWidget {
  final ProjectLink link;

  const _StoreButton(this.link);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return FilledButton(
      onPressed: () => openUrl(context, link.url),
      style: FilledButton.styleFrom(minimumSize: const Size(0, 56), padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 20, 0)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(link.icon, size: 20),
          const SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.strings.storePrompt(link),
                style: sans(11.2, colors.onButton.withValues(alpha: 0.8), weight: FontWeight.w500, height: 1.2),
              ),
              Text(context.strings.storeLabel(link), style: sans(16.3, colors.onButton, weight: FontWeight.w700, height: 1.2)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Wireframe of an app screen in the project's color.
class _PhonePreview extends StatelessWidget {
  final Project project;
  final double width;

  const _PhonePreview(this.project, {required this.width});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = project.color;
    final height = width * 19 / 9;

    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: AmbientMotion(
          builder: (context, seconds) {
            Widget animated(Widget child, Matrix4 Function(double seconds) transform) => AnimatedBuilder(
              animation: seconds,
              child: child,
              builder: (context, child) => Transform(transform: transform(seconds.value), alignment: Alignment.center, child: child),
            );
            double wave(double seconds, double period, [double phase = 0]) => (1 - math.cos(2 * math.pi * (seconds / period + phase))) / 2;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -width * 0.22,
                  right: -width * 0.22,
                  top: -height * 0.06,
                  bottom: -height * 0.06,
                  child: animated(
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.elliptical(width * 0.6, height * 0.5),
                          topRight: Radius.elliptical(width * 0.84, height * 0.5),
                          bottomLeft: Radius.elliptical(width * 0.65, height * 0.62),
                          bottomRight: Radius.elliptical(width * 0.79, height * 0.62),
                        ),
                      ),
                    ),
                    (s) => Matrix4.rotationZ(0.2 * wave(s, 14)),
                  ),
                ),
                animated(_buildPhone(colors), (s) => Matrix4.translationValues(0, -10 * wave(s, 7), 0)),
                Positioned(
                  left: -width * (context.isSmall ? 0.2 : 0.3),
                  top: height * 0.2,
                  child: animated(
                    _note(colors, '${project.techStack.length}', context.strings.technologies(project.techStack.length)),
                    (s) => Matrix4.translationValues(0, -8 * wave(s, 6), 0),
                  ),
                ),
                Positioned(
                  right: -width * (context.isSmall ? 0.2 : 0.26),
                  bottom: height * 0.18,
                  child: animated(
                    _note(colors, project.builtWith, context.strings.platform(project.platform)),
                    (s) => Matrix4.translationValues(0, -8 * wave(s, 6, 0.4), 0),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _note(AppColors colors, String value, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: colors.surface.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: colors.line),
      boxShadow: [BoxShadow(color: colors.shadow.withValues(alpha: 0.3), blurRadius: 34, spreadRadius: -18, offset: const Offset(0, 16))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: display(16.8, colors.ink, height: 1.3)),
        Text(label, style: sans(13, colors.slate, height: 1.4)),
      ],
    ),
  );

  Widget _buildPhone(AppColors colors) {
    final color = project.color;
    final onColor = onBrand(color);

    Widget box(Color fill, {double? width, double? height, double radius = 5}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(radius)),
    );
    final bar = colors.ink.withValues(alpha: 0.12);
    Widget skeleton(double factor) => FractionallySizedBox(widthFactor: factor, child: box(bar, height: 9));

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: colors.frame,
        borderRadius: BorderRadius.circular(44),
        boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 80, spreadRadius: -30, offset: const Offset(0, 40))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: ColoredBox(
          color: colors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                color: color,
                padding: const EdgeInsets.fromLTRB(16, 30, 16, 16),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: onColor.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(9)),
                      child: Text(project.initials, style: display(11.5, onColor)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(project.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: display(14.7, onColor, height: 1.3)),
                    ),
                    Icon(Icons.circle_outlined, size: 15, color: onColor.withValues(alpha: 0.7)),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: mix(color, 0.14, colors.surface), borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    skeleton(0.6),
                    const SizedBox(height: 8),
                    skeleton(0.4),
                    const SizedBox(height: 12),
                    FractionallySizedBox(widthFactor: 0.44, child: box(color, height: 24, radius: 8)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    for (final (index, strength) in const [0.12, 0.3, 0.12].indexed) ...[
                      if (index > 0) const SizedBox(width: 8),
                      Expanded(child: AspectRatio(aspectRatio: 1, child: box(mix(color, strength, colors.paper), radius: 12))),
                    ],
                  ],
                ),
              ),
              for (final factor in const [0.8, 0.6, 0.7])
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      box(mix(color, 0.24, colors.paper), width: 26, height: 26, radius: 13),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Align(alignment: AlignmentDirectional.centerStart, child: skeleton(factor)),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.line)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [for (var i = 0; i < 4; i++) box(i == 1 ? color : bar, width: 18, height: 18, radius: 6)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  final Project project;

  const _Facts(this.project);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = context.strings;
    final stores = project.stores.map(strings.storeLabel).join(strings.and);
    final facts = [
      (strings.platformLabel, strings.platform(project.platform)),
      (strings.builtWith, project.builtWith),
      (strings.categoryLabel, strings.category(project.category)),
      (strings.statusLabel, strings.status(project.stage)),
      (strings.availableOn, stores.isEmpty ? strings.privateRelease : stores),
    ];
    final columns = context.isWide ? facts.length : 2;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.line),
        boxShadow: [BoxShadow(color: colors.shadow.withValues(alpha: 0.3), blurRadius: 50, spreadRadius: -36, offset: const Offset(0, 24))],
      ),
      child: EqualHeightGrid(
        columns: columns,
        gap: 0,
        children: [
          for (final (index, (label, value)) in facts.indexed)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: context.isWide && index > 0 ? BorderSide(color: colors.line) : BorderSide.none,
                  top: index >= columns ? BorderSide(color: colors.line) : BorderSide.none,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: sans(13.1, colors.slate)),
                  const SizedBox(height: 4),
                  Text(value, style: display(16.8, colors.ink, height: 1.4)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Story extends StatelessWidget {
  final Project project;

  const _Story(this.project);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = context.strings;
    final details = strings.details(project);
    // Short descriptions may only list features
    final overview = details.overview.isEmpty ? [strings.summary(project)] : details.overview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Heading(strings.overview, size: 25),
              const SizedBox(height: 16),
              for (final paragraph in overview)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(paragraph, textDirection: directionOf(paragraph), style: sans(17.9, colors.prose, height: 1.6)),
                ),
            ],
          ),
        ),
        if (details.groups.isNotEmpty) ...[
          const SizedBox(height: 36),
          Reveal(child: Heading(details.groups.length > 1 ? strings.whatItDoes : strings.features, size: 25)),
          const SizedBox(height: 16),
          EqualHeightGrid(
            columns: details.groups.length > 1 && !context.isSmall ? 2 : 1,
            gap: 16,
            children: [
              for (final (index, group) in details.groups.indexed)
                Reveal(
                  order: index,
                  child: _FeatureCard(group, color: project.color),
                ),
            ],
          ),
        ],
        if (details.outro.isNotEmpty) ...[
          const SizedBox(height: 36),
          Reveal(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
                decoration: BoxDecoration(
                  color: mix(project.color, 0.08, colors.surface),
                  border: BorderDirectional(start: BorderSide(color: project.color, width: 4)),
                ),
                child: Text(
                  details.outro.join('\n\n'),
                  textDirection: directionOf(details.outro.first),
                  style: sans(17.3, colors.prose, height: 1.6),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final FeatureGroup group;
  final Color color;

  const _FeatureCard(this.group, {required this.color});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.line),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: color, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              group.title,
              textDirection: directionOf(group.title),
              style: display(17.6, colors.ink, weight: FontWeight.w600, height: 1.2),
            ),
            const SizedBox(height: 14),
            for (final item in group.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsetsDirectional.only(top: 3, end: 10),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.18), shape: BoxShape.circle),
                      child: Icon(Icons.check_rounded, size: 12, color: color),
                    ),
                    Expanded(
                      child: Text(item, textDirection: directionOf(item), style: sans(16, colors.prose, height: 1.45)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Aside extends StatelessWidget {
  final Project project;

  const _Aside(this.project);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = context.strings;
    return SurfaceCard(
      padding: const EdgeInsets.all(24),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (project.techStack.isNotEmpty) ...[
            Text(strings.techStack, style: display(16.8, colors.ink)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tech in project.techStack)
                  Pill(
                    tech,
                    size: 13.8,
                    background: mix(project.color, 0.12, colors.surface),
                    border: mix(project.color, 0.3, colors.line),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Divider(height: 1, color: colors.line),
            const SizedBox(height: 18),
          ],
          Text(strings.needSomethingLikeThis, style: sans(16, colors.ink, weight: FontWeight.w600)),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => context.read<SiteNavigator>().open(context, SiteSection.contact, projectName: project.name),
            child: Text(strings.requestQuote),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => openUrl(context, Profile.whatsappUrl(strings.askAbout(project.name))),
            child: Text(strings.askOnWhatsapp),
          ),
        ],
      ),
    );
  }
}

class _CallToAction extends StatelessWidget {
  final Project project;

  const _CallToAction(this.project);

  @override
  Widget build(BuildContext context) {
    final color = project.color;
    final onColor = onBrand(color);
    final strings = context.strings;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.wantAppLike(project.name), style: display(25, onColor, height: 1.2)),
        const SizedBox(height: 6),
        Text(strings.replyWithinDay, style: sans(16, onColor)),
      ],
    );
    final button = FilledButton(
      onPressed: () => context.read<SiteNavigator>().open(context, SiteSection.contact, projectName: project.name),
      style: FilledButton.styleFrom(
        backgroundColor: onColor,
        foregroundColor: onColor == Colors.white ? AppColors.light.ink : Colors.white,
      ),
      child: Text(strings.startProject),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.isSmall ? 28 : 40),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(28)),
      child: context.isSmall
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: 24), button])
          : Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: 24),
                button,
              ],
            ),
    );
  }
}

class _PreviousNext extends StatelessWidget {
  final Project project;
  final List<Project> all;

  const _PreviousNext(this.project, this.all);

  @override
  Widget build(BuildContext context) {
    final index = all.indexWhere((other) => other.id == project.id);
    final previous = index > 0 ? all[index - 1] : null;
    final next = index < all.length - 1 ? all[index + 1] : null;

    return EqualHeightGrid(
      columns: context.isSmall ? 1 : 2,
      gap: 16,
      children: [
        if (previous != null)
          _link(context, previous, context.strings.previousApp, isNext: false)
        else if (!context.isSmall)
          const SizedBox.shrink(),
        if (next != null) _link(context, next, context.strings.nextApp, isNext: true),
      ],
    );
  }

  Widget _link(BuildContext context, Project target, String label, {required bool isNext}) {
    final colors = context.colors;
    final alignEnd = isNext && !context.isSmall;
    final name = Flexible(child: Text(target.name, style: display(19.2, colors.ink, height: 1.3)));
    final icon = AppIcon(target, size: 44);

    return SurfaceCard(
      hoverBorder: target.color,
      onTap: () => SiteRouter.of(context).go(SiteLocation.project(target.id)),
      child: Column(
        crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(isNext ? '$label ›' : '‹ $label', style: sans(13.6, colors.slate)),
          const SizedBox(height: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: alignEnd ? [name, const SizedBox(width: 12), icon] : [icon, const SizedBox(width: 12), name],
          ),
        ],
      ),
    );
  }
}
