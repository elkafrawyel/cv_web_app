/// Where a visitor is, as far as their IP address tells. Fields are empty when it couldn't be found.
class VisitorPlace {
  /// Two capital letters, e.g. "EG".
  final String countryCode;
  final String country;
  final String city;

  const VisitorPlace({this.countryCode = '', this.country = '', this.city = ''});

  static const unknown = VisitorPlace();

  bool get isKnown => countryCode.length == 2;
}

/// The two things the site records: a visit, once each time the site is opened, and a project page being opened.
enum VisitKind { visit, projectView }

/// One record of a visitor, as the dashboard reads it. The limits match firestore.rules.
class Visit {
  static const pathLimit = 200;
  static const referrerLimit = 300;
  static const textLimit = 80;

  final String id;
  final VisitKind kind;

  /// Random per browser, kept between visits, so returning visitors count once.
  final String visitorId;
  final VisitorPlace place;

  /// Set for project views.
  final String? projectId;
  final String? projectName;
  final String path;

  /// The site the visitor came from, e.g. "linkedin.com". Empty when they typed the address.
  final String referrer;

  /// "Phone", "Tablet" or "Desktop".
  final String device;
  final DateTime createdAt;

  const Visit({
    required this.id,
    required this.kind,
    required this.visitorId,
    required this.place,
    required this.path,
    required this.referrer,
    required this.device,
    required this.createdAt,
    this.projectId,
    this.projectName,
  });

  factory Visit.fromJson(String id, VisitKind kind, Map<String, dynamic> json, DateTime createdAt) => Visit(
    id: id,
    kind: kind,
    visitorId: json['visitorId'] as String? ?? id,
    place: VisitorPlace(
      countryCode: json['countryCode'] as String? ?? '',
      country: json['country'] as String? ?? '',
      city: json['city'] as String? ?? '',
    ),
    projectId: json['projectId'] as String?,
    projectName: json['projectName'] as String?,
    path: json['path'] as String? ?? '/',
    referrer: json['referrer'] as String? ?? '',
    device: json['device'] as String? ?? '',
    createdAt: createdAt,
  );
}

/// What the site sends; the server adds the time.
Map<String, dynamic> visitJson({
  required String visitorId,
  required VisitorPlace place,
  required String path,
  required String referrer,
  required String device,
  String? projectId,
  String? projectName,
}) => {
  'visitorId': _cut(visitorId, 64),
  'countryCode': place.isKnown ? place.countryCode : '',
  'country': _cut(place.country, Visit.textLimit),
  'city': _cut(place.city, Visit.textLimit),
  'path': _cut(path, Visit.pathLimit),
  'referrer': _cut(referrer, Visit.referrerLimit),
  'device': _cut(device, 20),
  if (projectId != null) 'projectId': _cut(projectId, Visit.textLimit),
  if (projectName != null) 'projectName': _cut(projectName, Visit.textLimit),
};

String _cut(String text, int limit) => text.length <= limit ? text : text.substring(0, limit);

/// The flag emoji for a two-letter country code, or a globe when unknown.
String countryFlag(String code) {
  if (code.length != 2) return '🌐';
  final upper = code.toUpperCase();
  const base = 0x1F1E6 - 0x41;
  return String.fromCharCodes([base + upper.codeUnitAt(0), base + upper.codeUnitAt(1)]);
}
