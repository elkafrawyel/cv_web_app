import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/backend.dart';
import '../models/lead.dart';
import '../models/project.dart';
import '../models/projects_list.dart';
import '../models/visit.dart';
import '../models/visit_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'feedback.dart';
import 'leads_tab.dart' show formatAge;

const _ranges = [(1, 'Today'), (7, '7 days'), (30, '30 days'), (90, '90 days')];

/// Who visited the site, from where, and which projects they opened.
class OverviewTab extends StatefulWidget {
  final AsyncSnapshot<List<Lead>> leads;
  final AsyncSnapshot<List<Project>> projects;

  /// Opens the leads tab.
  final VoidCallback onShowLeads;

  /// Where the records come from; Firestore unless given, as in tests.
  final Stream<List<Visit>> Function(VisitKind kind, DateTime since)? watchVisits;

  const OverviewTab({super.key, required this.leads, required this.projects, required this.onShowLeads, this.watchVisits});

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
  late final Stream<List<Visit>> Function(VisitKind, DateTime) _watchVisits = widget.watchVisits ?? context.read<Backend>().watchVisits;
  int _days = 7;
  late DateTime _since;
  late Stream<List<Visit>> _visits;
  late Stream<List<Visit>> _views;

  @override
  void initState() {
    super.initState();
    _watch();
  }

  void _watch() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _since = _days == 1 ? now.subtract(const Duration(hours: 24)) : today.subtract(Duration(days: _days - 1));
    _visits = _watchVisits(VisitKind.visit, _since);
    _views = _watchVisits(VisitKind.projectView, _since);
  }

  String? _nameOf(String id) {
    final online = widget.projects.data ?? const <Project>[];
    return (online.where((p) => p.id == id).firstOrNull ?? bundledProjects.where((p) => p.id == id).firstOrNull)?.name;
  }

  Project? _projectOf(String id) =>
      (widget.projects.data ?? const <Project>[]).where((p) => p.id == id).firstOrNull ??
      bundledProjects.where((p) => p.id == id).firstOrNull;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _visits,
      builder: (context, visits) => StreamBuilder(
        stream: _views,
        builder: (context, views) {
          final error = visits.error ?? views.error;
          if (error != null) {
            debugPrint('Could not load visits: $error');
            return const EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Could not load visits',
              message: 'If you just updated the site, publish the new Firestore rules:\nfirebase deploy --only firestore:rules',
            );
          }
          if (visits.data == null || views.data == null) return const Center(child: CircularProgressIndicator());
          final stats = VisitStats.from(visits.data!, views.data!, days: _days, now: DateTime.now(), nameOf: _nameOf);
          final newLeads = widget.leads.data?.where((lead) => !lead.createdAt.isBefore(_since)).length;
          return _build(context, stats, newLeads);
        },
      ),
    );
  }

  Widget _build(BuildContext context, VisitStats stats, int? newLeads) {
    final rangeLabel = _ranges.firstWhere((range) => range.$1 == _days).$2.toLowerCase();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final side = math.max(16.0, (constraints.maxWidth - 1200) / 2);
        Widget pair(Widget a, Widget b) => wide
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: a),
                    const SizedBox(width: 16),
                    Expanded(child: b),
                  ],
                ),
              )
            : Column(children: [a, const SizedBox(height: 16), b]);

        return ListView(
          padding: EdgeInsets.fromLTRB(side, 4, side, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<int>(
                  segments: [for (final (days, label) in _ranges) ButtonSegment(value: days, label: Text(label))],
                  selected: {_days},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) => setState(() {
                    _days = selection.first;
                    _watch();
                  }),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _StatGrid(
              columns: wide ? 4 : 2,
              stats: [
                _Stat('Visitors', '${stats.visitors}', Icons.people_alt_outlined, 'People, $rangeLabel'),
                _Stat('Visits', '${stats.visits}', Icons.open_in_browser_rounded, 'Times the site was opened'),
                _Stat('Project views', '${stats.projectViews}', Icons.touch_app_outlined, 'Project pages opened'),
                _Stat(
                  'New leads',
                  newLeads == null ? '…' : '$newLeads',
                  Icons.inbox_outlined,
                  'Requests sent, $rangeLabel',
                  onTap: widget.onShowLeads,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Panel(
              title: stats.hourly ? 'Visits in the last 24 hours' : 'Visits per day',
              child: _Timeline(values: stats.timeline, hourly: stats.hourly),
            ),
            const SizedBox(height: 16),
            if (stats.visitors == 0 && stats.recent.isEmpty)
              const _Panel(
                title: 'No visits yet',
                child: Text(
                  'Visits and project views appear here as people open your site. Visits from this browser are not counted while you are signed in here (see Settings).',
                ),
              )
            else ...[
              pair(
                _Panel(
                  title: 'Countries',
                  child: _Ranking(
                    rows: [
                      for (final country in stats.countries)
                        _RankRow(
                          leading: Text(countryFlag(country.code), style: const TextStyle(fontSize: 22)),
                          label: country.name,
                          value: country.visitors,
                          caption: '${country.visitors} ${country.visitors == 1 ? 'visitor' : 'visitors'}',
                        ),
                    ],
                    empty: 'No countries yet',
                  ),
                ),
                _Panel(
                  title: 'Projects visited',
                  child: _Ranking(
                    rows: [
                      for (final project in stats.projects)
                        _RankRow(
                          leading: switch (_projectOf(project.id)) {
                            final found? => AppIcon(found, size: 30),
                            null => const Icon(Icons.apps_rounded, size: 26),
                          },
                          label: project.name,
                          value: project.views,
                          caption: '${project.views} ${project.views == 1 ? 'view' : 'views'}',
                          trailing: project.countries.take(4).map(countryFlag).join(' '),
                        ),
                    ],
                    empty: 'No project pages opened yet',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              pair(
                _Panel(title: 'Latest activity', child: _Activity(stats.recent)),
                Column(
                  children: [
                    _Panel(
                      title: 'Where visitors came from',
                      child: _Ranking(
                        rows: [for (final source in stats.referrers) _RankRow(label: source.name, value: source.count)],
                        empty: 'No visits yet',
                        limit: 6,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Panel(
                      title: 'Devices',
                      child: _Ranking(
                        rows: [for (final device in stats.devices) _RankRow(label: device.name, value: device.count)],
                        empty: 'No visits yet',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Stat {
  final String label;
  final String value;
  final IconData icon;
  final String caption;
  final VoidCallback? onTap;

  const _Stat(this.label, this.value, this.icon, this.caption, {this.onTap});
}

class _StatGrid extends StatelessWidget {
  final List<_Stat> stats;
  final int columns;

  const _StatGrid({required this.stats, required this.columns});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rows = [for (var i = 0; i < stats.length; i += columns) stats.sublist(i, math.min(i + columns, stats.length))];
    return Column(
      children: [
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, stat) in row.indexed) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: SurfaceCard(
                      padding: const EdgeInsets.all(16),
                      onTap: stat.onTap,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(stat.icon, size: 18, color: colors.slate),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  stat.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: sans(14, colors.slate, weight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(stat.value, style: display(30, colors.ink)),
                          const SizedBox(height: 4),
                          Text(stat.caption, style: sans(12.5, colors.slate, height: 1.3)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  final String title;
  final Widget child;

  const _Panel({required this.title, required this.child});

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: sans(16, context.colors.ink, weight: FontWeight.w600)),
        const SizedBox(height: 14),
        DefaultTextStyle.merge(style: sans(14.5, context.colors.prose, height: 1.5), child: child),
      ],
    ),
  );
}

class _Timeline extends StatelessWidget {
  final List<int> values;
  final bool hourly;

  const _Timeline({required this.values, required this.hourly});

  String _label(int index) {
    final back = values.length - 1 - index;
    if (hourly) return back == 0 ? 'Now' : '${back}h ago';
    if (back == 0) return 'Today';
    if (back == 1) return 'Yesterday';
    final day = DateTime.now().subtract(Duration(days: back));
    return '${day.day}/${day.month}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final highest = values.fold(0, math.max);
    final total = values.fold(0, (a, b) => a + b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 140,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (index, value) in values.indexed)
                Expanded(
                  child: Tooltip(
                    message: '${_label(index)}: $value ${value == 1 ? 'visit' : 'visits'}',
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: values.length > 40 ? 0.5 : 2),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: highest == 0 ? 0.02 : math.max(0.02, value / highest),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: value == 0 ? colors.line : Theme.of(context).colorScheme.primary,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(_label(0), style: sans(12, colors.slate)),
            const Spacer(),
            Text(total == 0 ? 'No visits' : 'Busiest: $highest', style: sans(12, colors.slate)),
            const Spacer(),
            Text(_label(values.length - 1), style: sans(12, colors.slate)),
          ],
        ),
      ],
    );
  }
}

class _RankRow {
  final Widget? leading;
  final String label;
  final int value;
  final String? caption;
  final String? trailing;

  const _RankRow({this.leading, required this.label, required this.value, this.caption, this.trailing});
}

/// Rows with a bar showing each one's share of the largest.
class _Ranking extends StatefulWidget {
  final List<_RankRow> rows;
  final String empty;
  final int limit;

  const _Ranking({required this.rows, required this.empty, this.limit = 8});

  @override
  State<_Ranking> createState() => _RankingState();
}

class _RankingState extends State<_Ranking> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rows = widget.rows;
    if (rows.isEmpty) return Text(widget.empty, style: sans(14.5, colors.slate));
    final highest = rows.map((row) => row.value).fold(1, math.max);
    final shown = _all ? rows : rows.take(widget.limit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                if (row.leading != null) ...[SizedBox(width: 32, child: Center(child: row.leading)), const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              row.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: sans(14.5, colors.ink, weight: FontWeight.w500),
                            ),
                          ),
                          if (row.trailing case final trailing? when trailing.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(trailing, style: const TextStyle(fontSize: 14)),
                          ],
                          const SizedBox(width: 10),
                          Text(row.caption ?? '${row.value}', style: sans(13.5, colors.slate)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: row.value / highest,
                          minHeight: 6,
                          backgroundColor: colors.line.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (rows.length > widget.limit)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(onPressed: () => setState(() => _all = !_all), child: Text(_all ? 'Show fewer' : 'Show all ${rows.length}')),
          ),
      ],
    );
  }
}

class _Activity extends StatelessWidget {
  final List<Visit> recent;

  const _Activity(this.recent);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (recent.isEmpty) return Text('Nothing yet', style: sans(14.5, colors.slate));
    return Column(
      children: [
        for (final visit in recent.take(12))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 32, child: Text(countryFlag(visit.place.countryCode), style: const TextStyle(fontSize: 22))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(describeVisit(visit), style: sans(14.5, colors.ink, height: 1.4)),
                      const SizedBox(height: 2),
                      Text(
                        [formatAge(visit.createdAt), if (visit.device.isNotEmpty) visit.device].join(' · '),
                        style: sans(12.5, colors.slate),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// "Someone in Cairo, Egypt opened KoraGoal".
String describeVisit(Visit visit) {
  final place = [visit.place.city, visit.place.country].where((part) => part.isNotEmpty).join(', ');
  final who = place.isEmpty ? 'Someone' : 'Someone in $place';
  return switch (visit.kind) {
    VisitKind.projectView => '$who opened ${visit.projectName ?? visit.projectId ?? 'a project'}',
    VisitKind.visit => visit.referrer.isEmpty ? '$who visited your site' : '$who came from ${visit.referrer}',
  };
}
