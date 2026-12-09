import 'visit.dart';

class CountryCount {
  final String code;
  final String name;
  final int visits;
  final int visitors;

  const CountryCount(this.code, this.name, this.visits, this.visitors);
}

class ProjectCount {
  final String id;
  final String name;
  final int views;
  final int visitors;

  /// Country codes of the viewers, most views first.
  final List<String> countries;

  const ProjectCount(this.id, this.name, this.views, this.visitors, this.countries);
}

class NamedCount {
  final String name;
  final int count;

  const NamedCount(this.name, this.count);
}

/// Visit records summed up for the dashboard's overview.
class VisitStats {
  final int visits;
  final int visitors;
  final int projectViews;
  final List<CountryCount> countries;
  final List<ProjectCount> projects;
  final List<NamedCount> referrers;
  final List<NamedCount> devices;

  /// Visits per hour for a one-day range, otherwise per day. Oldest first, ending with the current one.
  final List<int> timeline;
  final bool hourly;

  /// Newest first.
  final List<Visit> recent;

  const VisitStats({
    required this.visits,
    required this.visitors,
    required this.projectViews,
    required this.countries,
    required this.projects,
    required this.referrers,
    required this.devices,
    required this.timeline,
    required this.hourly,
    required this.recent,
  });

  /// [nameOf] gives a project's current name, falling back to the one recorded with the view.
  factory VisitStats.from(
    List<Visit> visits,
    List<Visit> views, {
    required int days,
    required DateTime now,
    String? Function(String projectId)? nameOf,
  }) {
    final everyone = {...visits.map((v) => v.visitorId), ...views.map((v) => v.visitorId)};

    // Countries: from visits and project views, so visitors who came by a project link count too
    final byCountry = <String, List<Visit>>{};
    for (final visit in [...visits, ...views]) {
      byCountry.putIfAbsent(visit.place.isKnown ? visit.place.countryCode : '', () => []).add(visit);
    }
    final countries =
        [
          for (final MapEntry(key: code, value: records) in byCountry.entries)
            CountryCount(
              code,
              code.isEmpty ? 'Unknown' : records.map((r) => r.place.country).firstWhere((name) => name.isNotEmpty, orElse: () => code),
              records.where((r) => r.kind == VisitKind.visit).length,
              records.map((r) => r.visitorId).toSet().length,
            ),
        ]..sort(
          (a, b) => b.visitors != a.visitors
              ? b.visitors.compareTo(a.visitors)
              : b.visits != a.visits
              ? b.visits.compareTo(a.visits)
              : a.name.compareTo(b.name),
        );

    final byProject = <String, List<Visit>>{};
    for (final view in views) {
      if (view.projectId case final id?) byProject.putIfAbsent(id, () => []).add(view);
    }
    final projects = [
      for (final MapEntry(key: id, value: records) in byProject.entries)
        ProjectCount(
          id,
          nameOf?.call(id) ?? records.map((r) => r.projectName).nonNulls.firstOrNull ?? id,
          records.length,
          records.map((r) => r.visitorId).toSet().length,
          _ranked(records.where((r) => r.place.isKnown).map((r) => r.place.countryCode)).map((c) => c.name).toList(),
        ),
    ]..sort((a, b) => b.views != a.views ? b.views.compareTo(a.views) : a.name.compareTo(b.name));

    final hourly = days <= 1;
    final buckets = hourly ? 24 : days;
    final timeline = List.filled(buckets, 0);
    final today = DateTime(now.year, now.month, now.day);
    for (final visit in visits) {
      final age = hourly
          ? now.difference(visit.createdAt).inMinutes ~/ 60
          // Calendar days, so a visit last night counts for yesterday
          : today.difference(DateTime(visit.createdAt.year, visit.createdAt.month, visit.createdAt.day)).inHours ~/ 24;
      if (age >= 0 && age < buckets) timeline[buckets - 1 - age]++;
    }

    return VisitStats(
      visits: visits.length,
      visitors: everyone.length,
      projectViews: views.length,
      countries: countries,
      projects: projects,
      referrers: _ranked(visits.map((v) => v.referrer.isEmpty ? 'Direct or unknown' : v.referrer)),
      devices: _ranked(visits.map((v) => v.device.isEmpty ? 'Unknown' : v.device)),
      timeline: timeline,
      hourly: hourly,
      recent: ([...visits, ...views]..sort((a, b) => b.createdAt.compareTo(a.createdAt))).take(30).toList(),
    );
  }

  static List<NamedCount> _ranked(Iterable<String> names) {
    final counts = <String, int>{};
    for (final name in names) {
      counts[name] = (counts[name] ?? 0) + 1;
    }
    return [for (final MapEntry(:key, :value) in counts.entries) NamedCount(key, value)]
      ..sort((a, b) => b.count != a.count ? b.count.compareTo(a.count) : a.name.compareTo(b.name));
  }
}
