typedef FeatureGroup = ({String title, List<String> items});

/// Project text split for display. In the source, a line ending in ":" starts a feature group,
/// lines starting with "- " are its items, and anything after the groups is the closing note.
class ProjectDescription {
  final List<String> overview;
  final List<FeatureGroup> groups;
  final List<String> outro;

  const ProjectDescription({required this.overview, required this.groups, required this.outro});

  factory ProjectDescription.parse(String source) {
    final overview = <String>[];
    final groups = <FeatureGroup>[];
    final outro = <String>[];

    for (final line in source.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty)) {
      if (line.startsWith('- ')) {
        if (groups.isEmpty) groups.add((title: 'Key features', items: []));
        groups.last.items.add(line.substring(2).trim());
      } else if (line.endsWith(':')) {
        groups.add((title: line.substring(0, line.length - 1), items: []));
      } else {
        (groups.isEmpty ? overview : outro).add(line);
      }
    }
    return ProjectDescription(overview: overview, groups: groups, outro: outro);
  }
}
