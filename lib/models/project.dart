import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../utils/color_utils.dart';
import 'project_description.dart';

/// In the order the filters show them.
const projectCategories = ['Business tools', 'Maps & mobility', 'Shopping', 'Bookings', 'Learning', 'Health', 'TV & media', 'Other'];

const projectPlatforms = ['Android & iOS', 'Android (native)', 'Android TV'];

/// Where a project stands, as shown on the site.
enum ProjectStatus {
  inProgress('inProgress', 'In progress'),
  live('live', 'Live'),
  delivered('delivered', 'Delivered');

  /// Stored in Firestore.
  final String value;
  final String label;

  const ProjectStatus(this.value, this.label);

  static ProjectStatus? parse(Object? value) => values.where((status) => status.value == value).firstOrNull;
}

class Project {
  /// Used in the page address, e.g. /work/birdeye-pos
  final String id;
  final String name;
  final String category;
  final String platform;
  final String summary;

  /// See [ProjectDescription] for the format.
  final String description;

  /// [summary] and [description] for the Arabic site. Empty until written, and the English shows instead.
  final String summaryAr;
  final String descriptionAr;
  final String colorHex;
  final List<String> links;

  /// Image addresses, shown in a gallery on the project page.
  final List<String> screenshots;
  final List<String> techStack;

  /// Older way of saying the status, kept for projects with no [chosenStatus].
  final bool inProgress;

  /// Set from the dashboard. Without it the status follows [inProgress] and the store links.
  final ProjectStatus? chosenStatus;

  /// Shown as a large card and first on the phone.
  final bool featured;

  /// Hidden from the site when false.
  final bool published;
  final int order;

  Project({
    required this.id,
    required this.name,
    required this.category,
    required this.platform,
    required this.summary,
    required this.description,
    this.summaryAr = '',
    this.descriptionAr = '',
    required this.colorHex,
    this.links = const [],
    this.screenshots = const [],
    this.techStack = const [],
    this.inProgress = false,
    this.chosenStatus,
    this.featured = false,
    this.published = true,
    this.order = 0,
  });

  /// Tolerates missing fields, so one incomplete record can't take the whole list down.
  factory Project.fromJson(String id, Map<String, dynamic> json) => Project(
    id: id,
    name: json['name'] as String? ?? 'Untitled',
    category: json['category'] as String? ?? projectCategories.last,
    platform: json['platform'] as String? ?? projectPlatforms.first,
    summary: json['summary'] as String? ?? '',
    description: json['description'] as String? ?? '',
    summaryAr: json['summaryAr'] as String? ?? '',
    descriptionAr: json['descriptionAr'] as String? ?? '',
    colorHex: json['color'] as String? ?? '#2563EB',
    links: List<String>.from(json['links'] as List? ?? const []),
    screenshots: List<String>.from(json['screenshots'] as List? ?? const []),
    techStack: List<String>.from(json['techStack'] as List? ?? const []),
    inProgress: json['inProgress'] as bool? ?? false,
    chosenStatus: ProjectStatus.parse(json['status']),
    featured: json['featured'] as bool? ?? false,
    published: json['published'] as bool? ?? true,
    order: (json['order'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'platform': platform,
    'summary': summary,
    'description': description,
    'summaryAr': summaryAr,
    'descriptionAr': descriptionAr,
    'color': colorHex,
    'links': links,
    'screenshots': screenshots,
    'techStack': techStack,
    'inProgress': inProgress,
    if (chosenStatus != null) 'status': chosenStatus!.value,
    'featured': featured,
    'published': published,
    'order': order,
  };

  Project copyWith({String? description, String? summaryAr, String? descriptionAr, List<String>? screenshots}) => Project(
    id: id,
    name: name,
    category: category,
    platform: platform,
    summary: summary,
    description: description ?? this.description,
    summaryAr: summaryAr ?? this.summaryAr,
    descriptionAr: descriptionAr ?? this.descriptionAr,
    colorHex: colorHex,
    links: links,
    screenshots: screenshots ?? this.screenshots,
    techStack: techStack,
    inProgress: inProgress,
    chosenStatus: chosenStatus,
    featured: featured,
    published: published,
    order: order,
  );

  late final Color color = parseHexColor(colorHex);

  late final ProjectDescription details = ProjectDescription.parse(description);

  late final ProjectDescription _arabicDetails = ProjectDescription.parse(descriptionAr);

  /// The summary in Arabic when there is one.
  String summaryIn({required bool arabic}) => arabic && summaryAr.trim().isNotEmpty ? summaryAr : summary;

  /// The description in Arabic when there is one.
  ProjectDescription detailsIn({required bool arabic}) => arabic && descriptionAr.trim().isNotEmpty ? _arabicDetails : details;

  late final List<ProjectLink> stores = links.map(ProjectLink.new).toList();

  String get builtWith => techStack.contains('Flutter') ? 'Flutter' : (techStack.firstOrNull ?? platform);

  ProjectStatus get stage =>
      chosenStatus ??
      (inProgress
          ? ProjectStatus.inProgress
          : stores.any((store) => store.isStore)
          ? ProjectStatus.live
          : ProjectStatus.delivered);

  /// Released, e.g. on an app store.
  bool get isLive => stage == ProjectStatus.live;

  bool get isInProgress => stage == ProjectStatus.inProgress;

  String get status => stage.label;

  /// Letters for the app icon: "BirdEye POS" is BP, longer or single names use one letter.
  String get initials {
    final words = name.trim().split(RegExp(r'\s+'));
    return (words.length == 2 ? words : words.take(1)).map((word) => word.characters.firstOrNull ?? '').join().toUpperCase();
  }
}

class ProjectLink {
  final String url;

  const ProjectLink(this.url);

  (String, String, IconData) get _target => switch (Uri.tryParse(url)?.host) {
    'play.google.com' => ('Google Play', 'Get it on', FontAwesomeIcons.googlePlay),
    'apps.apple.com' => ('App Store', 'Download on the', FontAwesomeIcons.apple),
    'appgallery.huawei.com' => ('AppGallery', 'Explore it on', FontAwesomeIcons.bagShopping),
    'github.com' => ('GitHub', 'See the code on', FontAwesomeIcons.github),
    _ => ('Website', 'Visit the', FontAwesomeIcons.globe),
  };

  bool get isStore => const {'play.google.com', 'apps.apple.com', 'appgallery.huawei.com'}.contains(Uri.tryParse(url)?.host);

  String get label => _target.$1;

  String get prompt => _target.$2;

  IconData get icon => _target.$3;
}

/// Apps out on a store first, keeping the order within each group.
List<Project> liveFirst(Iterable<Project> projects) => [
  ...projects.where((project) => project.isLive),
  ...projects.where((project) => !project.isLive),
];

/// "BirdEye POS" as "birdeye-pos". Falls back for names without Latin letters or digits.
String slugify(String name) {
  final slug = name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  return slug.isEmpty ? 'project' : slug;
}

/// [base], or the first of "base-2", "base-3"... that isn't in [taken].
String uniqueSlug(String base, Set<String> taken) {
  var slug = base;
  for (var n = 2; taken.contains(slug); n++) {
    slug = '$base-$n';
  }
  return slug;
}
