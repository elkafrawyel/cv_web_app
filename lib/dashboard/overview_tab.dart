import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../config/profile.dart';
import '../data/backend.dart';
import '../models/lead.dart';
import '../models/project.dart';
import '../models/projects_list.dart';
import '../models/visit.dart';
import '../models/visit_stats.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'home_page.dart' show DashTab;
import 'lead_follow_up.dart';
import 'lead_page.dart';
import 'leads_tab.dart' show LeadView;
import 'ui.dart';

const _ranges = [(1, 'Today'), (7, '7 days'), (30, '30 days'), (90, '90 days')];

/// Who visited the site, from where, and which projects they opened.
class OverviewTab extends StatefulWidget {
  final AsyncSnapshot<List<Lead>> leads;
  final AsyncSnapshot<List<Project>> projects;

  /// Switches to another tab.
  final ValueChanged<DashTab> onOpen;

  /// Where the records come from; Firestore unless given, as in tests.
  final Stream<List<Visit>> Function(VisitKind kind, DateTime since)? watchVisits;

  const OverviewTab({super.key, required this.leads, required this.projects, required this.onOpen, this.watchVisits});

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
  late final Stream<List<Visit>> Function(VisitKind, DateTime) _watchVisits = widget.watchVisits ?? context.read<Backend>().watchVisits;
  int _days = 7;
  late DateTime _since;
  late DateTime _previousSince;
  late Stream<List<Visit>> _visits;
  late Stream<List<Visit>> _views;

  @override
  void initState() {
    super.initState();
    _watch();
  }

  /// Loads twice the range, so the period before can be compared.
  void _watch() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _since = _days == 1 ? now.subtract(const Duration(hours: 24)) : today.subtract(Duration(days: _days - 1));
    _previousSince = _days == 1 ? _since.subtract(const Duration(hours: 24)) : _since.subtract(Duration(days: _days));
    _visits = _watchVisits(VisitKind.visit, _previousSince);
    _views = _watchVisits(VisitKind.projectView, _previousSince);
  }

  Project? _projectOf(String id) =>
      (widget.projects.data ?? const <Project>[]).where((p) => p.id == id).firstOrNull ??
      bundledProjects.where((p) => p.id == id).firstOrNull;

  String get _greeting {
    final hour = DateTime.now().hour;
    final first = Profile.name.split(' ').first;
    return hour < 12
        ? 'Good morning, $first'
        : hour < 18
        ? 'Good afternoon, $first'
        : 'Good evening, $first';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _visits,
      builder: (context, visits) => StreamBuilder(
        stream: _views,
        builder: (context, views) {
          final error = visits.error ?? views.error;
          final loading = visits.data == null || views.data == null;
          return DashPage(
            title: _greeting,
            subtitle: 'Here is how your site is doing. ${formatDay(DateTime.now(), withYear: true)}',
            actions: [
              FilterTabs<int>(
                options: [for (final (days, label) in _ranges) (days, label, null)],
                selected: _days,
                onSelected: (days) => setState(() {
                  _days = days;
                  _watch();
                }),
              ),
            ],
            children: [
              if (error != null)
                const Panel(
                  child: EmptyNote(
                    icon: Icons.cloud_off_rounded,
                    title: 'Could not load visits',
                    message: 'Check your connection and reload the page.',
                  ),
                )
              else if (loading)
                const Padding(
                  padding: EdgeInsets.all(80),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                _content(context, visits.data!, views.data!),
            ],
          );
        },
      ),
    );
  }

  Widget _content(BuildContext context, List<Visit> allVisits, List<Visit> allViews) {
    bool current(Visit visit) => !visit.createdAt.isBefore(_since);
    final stats = VisitStats.from(
      allVisits.where(current).toList(),
      allViews.where(current).toList(),
      days: _days,
      now: DateTime.now(),
      nameOf: (id) => _projectOf(id)?.name,
    );
    final before = VisitStats.from(
      allVisits.where((v) => !current(v)).toList(),
      allViews.where((v) => !current(v)).toList(),
      days: _days,
      now: _since,
    );
    final leads = widget.leads.data ?? const <Lead>[];
    final newLeads = leads.where((lead) => !lead.createdAt.isBefore(_since)).length;
    final leadsBefore = leads.where((lead) => !lead.createdAt.isBefore(_previousSince) && lead.createdAt.isBefore(_since)).length;
    final now = DateTime.now();
    final dueLeads = LeadView.byUrgency(leads.where((lead) => lead.isOverdue(now) || lead.isDueToday(now)).toList());
    final overdueCount = dueLeads.where((lead) => lead.isOverdue(now)).length;
    final period = _days == 1 ? 'the day before' : 'previous $_days days';

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        final columns = wide ? 4 : 2;
        Widget pair(Widget main, Widget side) => wide
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 3, child: main),
                    const SizedBox(width: 20),
                    Expanded(flex: 2, child: side),
                  ],
                ),
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [main, const SizedBox(height: 16), side]);

        final tiles = [
          _StatTile('Visitors', stats.visitors, before.visitors, Icons.people_alt_rounded, const Color(0xFF2563EB), period),
          _StatTile('Site visits', stats.visits, before.visits, Icons.language_rounded, const Color(0xFF7C3AED), period),
          _StatTile('Project views', stats.projectViews, before.projectViews, Icons.ads_click_rounded, const Color(0xFFEA580C), period),
          _StatTile(
            'New leads',
            newLeads,
            leadsBefore,
            Icons.mark_email_unread_rounded,
            const Color(0xFF059669),
            period,
            onTap: () => widget.onOpen(DashTab.leads),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i += columns) ...[
              if (i > 0) SizedBox(height: wide ? 20 : 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, tile) in tiles.sublist(i, math.min(i + columns, tiles.length)).indexed) ...[
                      if (index > 0) SizedBox(width: wide ? 20 : 12),
                      Expanded(child: tile),
                    ],
                  ],
                ),
              ),
            ],
            if (dueLeads.isNotEmpty) ...[
              SizedBox(height: wide ? 20 : 16),
              Panel(
                title: 'Follow-ups due',
                subtitle: [
                  if (overdueCount > 0) '$overdueCount overdue',
                  if (dueLeads.length > overdueCount) '${dueLeads.length - overdueCount} today',
                ].join(' · '),
                trailing: TextButton(onPressed: () => widget.onOpen(DashTab.leads), child: const Text('Open leads')),
                child: _LatestLeads(dueLeads.take(5).toList(), showNextStep: true),
              ),
            ],
            SizedBox(height: wide ? 20 : 16),
            pair(
              Panel(
                title: 'Traffic',
                subtitle: stats.hourly ? 'Site visits per hour, last 24 hours' : 'Site visits per day',
                child: _Chart(values: stats.timeline, hourly: stats.hourly),
              ),
              Panel(
                title: 'Top countries',
                subtitle: 'Where your visitors are',
                child: stats.countries.isEmpty
                    ? const _Nothing('No visitors in this period')
                    : _Ranked(
                        rows: [
                          for (final country in stats.countries)
                            _Row(
                              leading: Text(countryFlag(country.code), style: const TextStyle(fontSize: 22)),
                              label: country.name,
                              value: country.visitors,
                              detail: '${_share(country.visitors, stats.visitors)}%',
                            ),
                        ],
                        limit: 6,
                      ),
              ),
            ),
            SizedBox(height: wide ? 20 : 16),
            pair(
              Panel(
                title: 'Projects visited',
                subtitle: 'Project pages opened, and from where',
                child: stats.projects.isEmpty
                    ? const _Nothing('No project pages opened in this period')
                    : _Ranked(
                        rows: [
                          for (final project in stats.projects)
                            _Row(
                              leading: switch (_projectOf(project.id)) {
                                final found? => AppIcon(found, size: 34),
                                null => IconTile(Icons.apps_rounded, color: context.colors.slate, size: 34),
                              },
                              label: project.name,
                              value: project.views,
                              detail: '${project.views} ${project.views == 1 ? 'view' : 'views'}',
                              extra: project.countries.take(5).map(countryFlag).join(' '),
                            ),
                        ],
                        limit: 6,
                      ),
              ),
              Panel(
                title: 'Latest leads',
                subtitle: 'Requests sent from your site',
                trailing: TextButton(onPressed: () => widget.onOpen(DashTab.leads), child: const Text('View all')),
                child: _LatestLeads(leads.take(4).toList()),
              ),
            ),
            SizedBox(height: wide ? 20 : 16),
            pair(
              Panel(
                title: 'Live activity',
                subtitle: 'The latest visits and project views',
                child: _Activity(stats.recent.take(10).toList()),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Panel(title: 'Devices', child: _Devices(stats.devices)),
                  SizedBox(height: wide ? 20 : 16),
                  Flexible(
                    flex: wide ? 1 : 0,
                    fit: FlexFit.tight,
                    child: Panel(
                      title: 'Traffic sources',
                      child: stats.referrers.isEmpty
                          ? const _Nothing('No visits in this period')
                          : _Ranked(
                              rows: [
                                for (final source in stats.referrers)
                                  _Row(
                                    leading: IconTile(_sourceIcon(source.name), color: context.colors.prose, size: 32),
                                    label: source.name,
                                    value: source.count,
                                    detail: formatCount(source.count),
                                  ),
                              ],
                              limit: 5,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static int _share(int part, int whole) => whole == 0 ? 0 : (part * 100 / whole).round();

  static IconData _sourceIcon(String host) => switch (host) {
    final h when h.contains('linkedin') => FontAwesomeIcons.linkedinIn,
    final h when h.contains('google') => FontAwesomeIcons.google,
    final h when h.contains('github') => FontAwesomeIcons.github,
    final h when h.contains('facebook') || h.startsWith('fb.') => FontAwesomeIcons.facebookF,
    final h when h.contains('whatsapp') => FontAwesomeIcons.whatsapp,
    final h when h == 't.co' || h.contains('twitter') || h == 'x.com' => FontAwesomeIcons.xTwitter,
    final h when h.contains('instagram') => FontAwesomeIcons.instagram,
    'Direct or unknown' => Icons.near_me_rounded,
    _ => Icons.public_rounded,
  };
}

class _StatTile extends StatelessWidget {
  final String label;
  final int value;
  final int previous;
  final IconData icon;
  final Color color;
  final String period;
  final VoidCallback? onTap;

  const _StatTile(this.label, this.value, this.previous, this.icon, this.color, this.period, {this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final change = previous == 0 ? null : ((value - previous) * 100 / previous).round();
    final up = value >= previous;
    final trendColor = value == previous ? colors.slate : (up ? colors.live : colors.danger);
    final content = Panel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon, color: color, size: 38),
              const Spacer(),
              if (onTap != null) Icon(Icons.arrow_outward_rounded, size: 18, color: colors.slate),
            ],
          ),
          const SizedBox(height: 16),
          Text(label, style: sans(14, colors.slate, weight: FontWeight.w500, height: 1.3)),
          const SizedBox(height: 4),
          Text(formatCount(value), style: display(32, colors.ink)),
          const SizedBox(height: 10),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: tint(context, trendColor), borderRadius: BorderRadius.circular(6)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      value == previous ? Icons.remove_rounded : (up ? Icons.trending_up_rounded : Icons.trending_down_rounded),
                      size: 14,
                      color: trendColor,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      change == null ? (value == 0 ? '0%' : 'New') : '${change.abs()}%',
                      style: sans(12, trendColor, weight: FontWeight.w700, height: 1.3),
                    ),
                  ],
                ),
              ),
              Text('vs $period', style: sans(12.5, colors.slate, height: 1.3)),
            ],
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return Semantics(
      button: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(onTap: onTap, child: content),
      ),
    );
  }
}

/// Bars with a scale, the newest on the right.
class _Chart extends StatelessWidget {
  final List<int> values;
  final bool hourly;

  const _Chart({required this.values, required this.hourly});

  String _label(int index) {
    final back = values.length - 1 - index;
    if (hourly) return back == 0 ? 'This hour' : '${back}h ago';
    if (back == 0) return 'Today';
    if (back == 1) return 'Yesterday';
    return formatDay(DateTime.now().subtract(Duration(days: back)));
  }

  /// An even number at or above [value], for the top of the scale.
  static int _ceiling(int value) {
    if (value <= 4) return 4;
    final magnitude = math.pow(10, (math.log(value) / math.ln10).floor()).toInt();
    for (final step in [1, 2, 4, 5, 10]) {
      final top = magnitude * step;
      if (top >= value && top.isEven) return top;
    }
    return magnitude * 10;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = accentOf(context);
    final total = values.fold(0, (a, b) => a + b);
    final top = _ceiling(values.fold(0, math.max));
    final dense = values.length > 31;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(formatCount(total), style: display(26, colors.ink)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text('visits in this period', style: sans(13.5, colors.slate)),
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 190,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 34,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final mark in [top, top ~/ 2, 0]) Text(formatCount(mark), style: sans(11.5, colors.slate, height: 1)),
                  ],
                ),
              ),
              Expanded(
                child: CustomPaint(
                  painter: _GridPainter(colors.line),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final (index, value) in values.indexed)
                          Expanded(
                            child: Tooltip(
                              message: '${_label(index)}: $value ${value == 1 ? 'visit' : 'visits'}',
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: dense ? 1 : (values.length > 14 ? 2.5 : 6)),
                                child: FractionallySizedBox(
                                  heightFactor: value == 0 ? 0.015 : math.max(0.03, value / top),
                                  alignment: Alignment.bottomCenter,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(dense ? 2 : 6)),
                                      color: value == 0 ? colors.line : null,
                                      gradient: value == 0
                                          ? null
                                          : LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: index == values.length - 1
                                                  ? [accent, accent.withValues(alpha: 0.8)]
                                                  : [accent.withValues(alpha: 0.7), accent.withValues(alpha: 0.4)],
                                            ),
                                    ),
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: 34),
          child: Row(
            children: [
              Text(_label(0), style: sans(12, colors.slate)),
              const Spacer(),
              if (values.length > 2) ...[Text(_label(values.length ~/ 2), style: sans(12, colors.slate)), const Spacer()],
              Text(_label(values.length - 1), style: sans(12, colors.slate)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dashed lines at the top, middle and bottom of the scale.
class _GridPainter extends CustomPainter {
  final Color color;

  _GridPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (final fraction in [0.0, 0.5, 1.0]) {
      final y = 6 + (size.height - 6) * fraction;
      for (var x = 0.0; x < size.width; x += 7) {
        canvas.drawLine(Offset(x, y), Offset(math.min(x + 3, size.width), y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => oldDelegate.color != color;
}

class _Row {
  final Widget leading;
  final String label;
  final int value;
  final String detail;
  final String? extra;

  const _Row({required this.leading, required this.label, required this.value, required this.detail, this.extra});
}

/// Rows with a bar showing each one's share of the largest.
class _Ranked extends StatefulWidget {
  final List<_Row> rows;
  final int limit;

  const _Ranked({required this.rows, this.limit = 6});

  @override
  State<_Ranked> createState() => _RankedState();
}

class _RankedState extends State<_Ranked> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rows = widget.rows;
    final highest = rows.map((row) => row.value).fold(1, math.max);
    final accent = accentOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in (_all ? rows : rows.take(widget.limit)).indexed)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 14),
            child: Row(
              children: [
                SizedBox(width: 36, child: Center(child: row.leading)),
                const SizedBox(width: 12),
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
                              style: sans(14.5, colors.ink, weight: FontWeight.w500, height: 1.3),
                            ),
                          ),
                          if (row.extra case final extra? when extra.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(extra, style: const TextStyle(fontSize: 13)),
                          ],
                          const SizedBox(width: 10),
                          Text(row.detail, style: sans(13.5, colors.slate, weight: FontWeight.w500, height: 1.3)),
                        ],
                      ),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: row.value / highest,
                          minHeight: 5,
                          color: accent,
                          backgroundColor: tint(context, accent),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (rows.length > widget.limit)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _all = !_all),
                child: Text(_all ? 'Show fewer' : 'Show all ${rows.length}'),
              ),
            ),
          ),
      ],
    );
  }
}

class _Nothing extends StatelessWidget {
  final String text;

  const _Nothing(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Text(text, textAlign: TextAlign.center, style: sans(14.5, context.colors.slate)),
  );
}

class _LatestLeads extends StatelessWidget {
  final List<Lead> leads;

  /// Shows what to do next in place of the message.
  final bool showNextStep;

  const _LatestLeads(this.leads, {this.showNextStep = false});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (leads.isEmpty) return const _Nothing('Requests from your site will show here');
    return Column(
      children: [
        for (final (index, lead) in leads.indexed) ...[
          if (index > 0) Divider(color: colors.line, height: 1),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LeadPage(lead: lead))),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: Row(
                children: [
                  InitialsAvatar(lead.request.name, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lead.request.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: sans(14.5, colors.ink, weight: FontWeight.w600, height: 1.3),
                        ),
                        switch (showNextStep ? nextStepSummary(context, lead) : null) {
                          (final text, final color, _) => Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: sans(13.5, color, weight: FontWeight.w600, height: 1.4),
                          ),
                          null => Text(
                            lead.request.message,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: sans(13.5, colors.slate, height: 1.4),
                          ),
                        },
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusChip(lead.status),
                      const SizedBox(height: 4),
                      Text(formatAge(lead.createdAt), style: sans(12, colors.slate, height: 1.3)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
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
    if (recent.isEmpty) return const _Nothing('No visits in this period');
    return Column(
      children: [
        for (final (index, visit) in recent.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // A line joining the entries, like a timeline
                SizedBox(
                  width: 36,
                  child: Column(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.paper,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.line),
                        ),
                        child: Text(countryFlag(visit.place.countryCode), style: const TextStyle(fontSize: 17)),
                      ),
                      if (index < recent.length - 1) Expanded(child: Container(width: 1.5, color: colors.line)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 1, bottom: index < recent.length - 1 ? 18 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(describeVisit(visit), style: sans(14.5, colors.ink, height: 1.4)),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(formatAge(visit.createdAt), style: sans(12.5, colors.slate)),
                            if (visit.device.isNotEmpty) Tag(visit.device, icon: _deviceIcon(visit.device)),
                            if (visit.kind == VisitKind.projectView) const Tag('Project page', icon: Icons.ads_click_rounded),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

IconData _deviceIcon(String device) => switch (device) {
  'Phone' => Icons.smartphone_rounded,
  'Tablet' => Icons.tablet_mac_rounded,
  'Desktop' => Icons.computer_rounded,
  _ => Icons.devices_other_rounded,
};

/// One bar split by device, with a legend.
class _Devices extends StatelessWidget {
  final List<NamedCount> devices;

  const _Devices(this.devices);

  static const _colors = [Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFFEA580C), Color(0xFF64748B)];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final total = devices.fold(0, (sum, device) => sum + device.count);
    if (total == 0) return const _Nothing('No visits in this period');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 12,
            child: Row(
              children: [
                for (final (index, device) in devices.indexed)
                  Expanded(
                    flex: device.count,
                    child: Container(
                      margin: EdgeInsets.only(right: index < devices.length - 1 ? 2 : 0),
                      color: _colors[index % _colors.length],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final (index, device) in devices.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: index < devices.length - 1 ? 8 : 0),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: _colors[index % _colors.length], borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(width: 10),
                Icon(_deviceIcon(device.name), size: 16, color: colors.slate),
                const SizedBox(width: 6),
                Expanded(child: Text(device.name, style: sans(14, colors.ink, height: 1.3))),
                Text('${(device.count * 100 / total).round()}%', style: sans(14, colors.ink, weight: FontWeight.w600, height: 1.3)),
                SizedBox(
                  width: 48,
                  child: Text(formatCount(device.count), textAlign: TextAlign.right, style: sans(13, colors.slate, height: 1.3)),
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
