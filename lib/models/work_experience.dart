class WorkExperience {
  final String company;
  final String position;

  /// "MM/YYYY – MM/YYYY", "YYYY – YYYY", or ending in "Present".
  final String period;

  /// Location and employment type.
  final List<String> tags;
  final String description;
  final List<String> responsibilities;
  final List<String> technologies;

  /// [description] and [responsibilities] in Arabic, for the Arabic site.
  final ({String description, List<String> responsibilities})? arabic;

  const WorkExperience({
    required this.company,
    required this.position,
    required this.period,
    required this.tags,
    required this.description,
    required this.responsibilities,
    required this.technologies,
    this.arabic,
  });

  bool get isCurrent => period.endsWith('Present');

  List<String> get _bounds => period.split(' – ');

  int? get startYear => _parseDate(_bounds.first)?.year;

  /// Time in the role.
  ({int years, int months})? get span {
    final start = _parseDate(_bounds.first);
    final end = isCurrent ? DateTime.now() : _parseDate(_bounds.last);
    if (start == null || end == null) return null;

    final months = ((end.year - start.year) * 12 + end.month - start.month).clamp(1, 1200);
    return (years: months ~/ 12, months: months % 12);
  }

  static DateTime? _parseDate(String value) {
    final parts = value.split('/').map(int.tryParse).toList();
    return switch (parts) {
      [final int month, final int year] => DateTime(year, month),
      [final int year] => DateTime(year),
      _ => null,
    };
  }
}
