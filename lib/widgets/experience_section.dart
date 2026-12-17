import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/profile.dart';
import '../l10n/site_strings.dart';
import '../models/work_experience.dart';
import '../models/work_experience_list.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import 'common.dart';
import 'reveal.dart';
import 'site_scaffold.dart';

class ExperienceSection extends StatefulWidget {
  const ExperienceSection({super.key});

  @override
  State<ExperienceSection> createState() => _ExperienceSectionState();
}

class _ExperienceSectionState extends State<ExperienceSection> {
  static const _initialCount = 5;
  bool _showAll = false;

  void _toggle() {
    setState(() => _showAll = !_showAll);
    if (!_showAll) context.read<SiteNavigator>().open(context, SiteSection.experience);
  }

  @override
  Widget build(BuildContext context) {
    final compact = context.screenWidth <= 760;
    final visible = _showAll ? workExperiences : workExperiences.take(_initialCount).toList();
    final earlier = workExperiences.length - _initialCount;
    final strings = context.strings;

    return Padding(
      padding: EdgeInsets.only(top: context.isSmall ? 72 : 96),
      child: Wrapped(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Reveal(
              child: Row(
                children: [
                  Expanded(child: Heading(strings.experienceHeading)),
                  OutlinedButton(
                    onPressed: () => openUrl(context, Profile.cvUrl),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      textStyle: sans(14.7, context.colors.ink, weight: FontWeight.w600),
                    ),
                    child: Text(strings.downloadCv),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),
            Stack(
              children: [
                PositionedDirectional(
                  start: compact ? 7 : _Entry.railWidth + 18 + 15,
                  top: 24,
                  bottom: 10,
                  width: 2,
                  child: const _ProgressLine(),
                ),
                Column(
                  children: [
                    for (final (index, experience) in visible.indexed)
                      Reveal(
                        key: ObjectKey(experience),
                        child: _Entry(
                          experience,
                          compact: compact,
                          // Each year is labelled once, at its latest role
                          showYear: index == 0 || visible[index - 1].startYear != experience.startYear,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            if (earlier > 0)
              Padding(
                padding: EdgeInsetsDirectional.only(start: compact ? 32 : _Entry.railWidth + 68, top: 6),
                child: Align(
                  alignment: compact ? AlignmentDirectional.centerStart : Alignment.center,
                  child: OutlinedButton(onPressed: _toggle, child: Text(_showAll ? strings.showLess : strings.showEarlier(earlier))),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Timeline that fills in as the visitor scrolls past it.
class _ProgressLine extends StatefulWidget {
  const _ProgressLine();

  @override
  State<_ProgressLine> createState() => _ProgressLineState();
}

class _ProgressLineState extends State<_ProgressLine> {
  late final ViewportSignal _signal = context.read<ViewportSignal>();
  final ValueNotifier<double> _progress = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _signal.addListener(_update);
  }

  void _update() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize || box.size.height == 0) return;
    final top = box.localToGlobal(Offset.zero).dy;
    _progress.value = ((MediaQuery.sizeOf(context).height * 0.75 - top) / box.size.height).clamp(0, 1);
  }

  @override
  void dispose() {
    _signal.removeListener(_update);
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.line,
      child: ValueListenableBuilder(
        valueListenable: _progress,
        builder: (context, progress, _) => FractionallySizedBox(
          alignment: Alignment.topCenter,
          heightFactor: progress,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.ink, mix(colors.ink, 0.6, const Color(0xFF2563EB))],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  static const railWidth = 188.0;
  static const _now = Color(0xFF22C55E);

  final WorkExperience experience;
  final bool compact;
  final bool showYear;

  const _Entry(this.experience, {required this.compact, required this.showYear});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = context.strings;
    final tenure = strings.tenure(experience);

    final node = Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: experience.isCurrent ? _now : colors.paper,
        shape: BoxShape.circle,
        border: Border.all(color: experience.isCurrent ? _now : colors.ink, width: 3),
        boxShadow: [if (experience.isCurrent) BoxShadow(color: _now.withValues(alpha: 0.2), spreadRadius: 5)],
      ),
    );
    final year = Text('${experience.startYear}', style: display(compact ? 19 : 25.6, colors.ink, weight: FontWeight.w800, height: 1));
    final period = Text(strings.period(experience), style: sans(14, colors.slate));
    final duration = tenure == null
        ? const SizedBox.shrink()
        : Pill(
            tenure,
            color: colors.slate,
            background: colors.surface,
            border: colors.line,
            weight: FontWeight.w600,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 1),
          );

    if (compact) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 4), child: node),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showYear) ...[year, const SizedBox(height: 8)],
                  Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [period, duration]),
                  const SizedBox(height: 10),
                  _ExperienceCard(experience),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: railWidth,
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (showYear) ...[year, const SizedBox(height: 8)],
                  period,
                  const SizedBox(height: 6),
                  duration,
                ],
              ),
            ),
          ),
          const SizedBox(width: 18),
          SizedBox(
            width: 32,
            child: Padding(
              padding: const EdgeInsets.only(top: 22),
              child: Center(heightFactor: 1, child: node),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(child: _ExperienceCard(experience)),
        ],
      ),
    );
  }
}

class _ExperienceCard extends StatefulWidget {
  final WorkExperience experience;

  const _ExperienceCard(this.experience);

  @override
  State<_ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<_ExperienceCard> {
  static const _visibleTech = 8;

  bool _expanded = false;
  bool _allTech = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final experience = widget.experience;
    final isCurrent = experience.isCurrent;
    final tech = experience.technologies;
    final showAllTech = _expanded || _allTech || tech.length <= _visibleTech;
    final chipBackground = mix(colors.ink, 0.06, colors.surface);
    final strings = context.strings;
    final company = strings.company(experience.company);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isCurrent ? mix(_Entry._now, 0.45, colors.line) : colors.line),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [isCurrent ? mix(_Entry._now, 0.07, colors.surface) : colors.surface, colors.surface],
          stops: const [0, 0.55],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.button, borderRadius: BorderRadius.circular(13)),
                child: ExcludeSemantics(
                  child: Text(company.characters.first, style: display(16, colors.onButton, weight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings.position(experience.position), style: display(18, colors.ink, weight: FontWeight.w600, height: 1.2)),
                    const SizedBox(height: 2),
                    Text(company, style: sans(16, colors.slate, weight: FontWeight.w600)),
                  ],
                ),
              ),
              if (isCurrent) Pill(strings.now, color: colors.live, background: colors.liveBackground, weight: FontWeight.w700),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final tag in experience.tags) Pill(strings.tag(tag), color: colors.slate, background: colors.paper, border: colors.line),
            ],
          ),
          const SizedBox(height: 12),
          Text(strings.description(experience), style: sans(16, colors.prose, height: 1.6)),
          const SizedBox(height: 6),
          Semantics(
            expanded: _expanded,
            child: InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(strings.whatIDid, style: sans(14.4, colors.ink, weight: FontWeight.w600)),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(Icons.keyboard_arrow_down_rounded, size: 19, color: colors.ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            alignment: AlignmentDirectional.topStart,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_expanded)
                  for (final item in strings.responsibilities(experience))
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 6, top: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('•  ', style: sans(16, colors.prose)),
                          Expanded(child: Text(item, style: sans(16, colors.prose))),
                        ],
                      ),
                    ),
                const SizedBox(height: 10, width: double.infinity),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final name in showAllTech ? tech : tech.take(_visibleTech)) Pill(name, background: chipBackground, radius: 7),
                    if (!showAllTech)
                      InkWell(
                        onTap: () => setState(() => _allTech = true),
                        borderRadius: BorderRadius.circular(7),
                        child: Pill(
                          strings.moreCount(tech.length - _visibleTech),
                          border: mix(colors.ink, 0.35, colors.line),
                          radius: 7,
                          weight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
