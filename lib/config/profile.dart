/// Personal details and links. The page copy, in English and Arabic, is in l10n/site_strings.dart.
abstract final class Profile {
  static const name = 'Mahmoud ElKafrawy';
  static const role = 'Senior Software Developer';

  static const tools = [
    'Flutter', 'Dart', 'Kotlin', 'Java', 'Android SDK', 'Firebase', 'REST APIs', 'GetX', 'Bloc', 'Provider', 'Hive', //
    'Google Maps', 'Push notifications', 'Payment gateways', 'Platform channels', 'Material Design 3',
    'Clean architecture', 'CI/CD',
  ];

  static const email = 'mahmoud.ashraf.elkafrawy@gmail.com';
  static const phoneDisplay = '+20 101 974 4661';

  static const emailUrl = 'mailto:$email';
  static const phoneUrl = 'tel:+201019744661';

  /// Where the site is published.
  static const siteUrl = 'https://elkafrawy-portfolio.web.app';
  static const githubUrl = 'https://github.com/elkafrawyel';
  static const linkedinUrl = 'https://www.linkedin.com/in/elkafrawel/';
  static const cvUrl = 'https://drive.google.com/file/d/1aNQ_5YnmMTcUKz_X0rt-sWelnTEPtWkN/view?usp=sharing';

  static String whatsappUrl([String? text]) => 'https://wa.me/201019744661${text == null ? '' : '?text=${Uri.encodeComponent(text)}'}';
}
