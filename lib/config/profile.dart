/// Personal details and page copy. Edit them here only.
abstract final class Profile {
  static const name = 'Mahmoud ElKafrawy';
  static const role = 'Senior Flutter Developer';
  static const experience = '$role with 8+ years of experience';
  static const greeting = 'Hi, I\'m Mahmoud. Welcome!';
  static const welcome =
      'Got an app in mind, or a seat to fill on your team? You\'re one message away. '
      'Tell me about it and I\'ll reply, usually within a day.';
  static const headline = 'Your next app starts with a hello.';
  static const intro =
      'Bring me an idea and I\'ll build it, or bring me onto your team. Either way you get the developer behind '
      '29 apps for clients in Egypt and the Gulf, from point of sale to EV charging.';

  static const about = [
    'I\'m a computer engineer from Mansoura University who has been building Android apps since 2016 and Flutter apps '
        'since 2020. Today I\'m a senior Flutter developer at Birdeye, building their point-of-sale system.',
    'Along the way I\'ve worked with agencies, product companies and directly with clients — leading teams, mentoring '
        'juniors and owning apps from the first screen to the store listing. I care about the parts users never see: '
        'offline support, clean architecture and apps that stay fast as they grow.',
  ];

  static const tools = [
    'Flutter', 'Dart', 'Kotlin', 'Java', 'Android SDK', 'Firebase', 'REST APIs', 'GetX', 'Bloc', 'Provider', 'Hive', //
    'Google Maps', 'Push notifications', 'Payment gateways', 'Platform channels', 'Material Design 3',
    'Clean architecture', 'CI/CD',
  ];

  static const degree = 'Bachelor of Engineering, Computer Engineering';
  static const university = 'Mansoura University, 2013 – 2017';

  static const email = 'mahmoud.ashraf.elkafrawy@gmail.com';
  static const phoneDisplay = '+20 101 974 4661';
  static const location = 'Cairo, Egypt';

  static const emailUrl = 'mailto:$email';
  static const phoneUrl = 'tel:+201019744661';
  static const githubUrl = 'https://github.com/elkafrawyel';
  static const linkedinUrl = 'https://www.linkedin.com/in/elkafrawel/';
  static const cvUrl = 'https://drive.google.com/file/d/1aNQ_5YnmMTcUKz_X0rt-sWelnTEPtWkN/view?usp=sharing';

  static String whatsappUrl([String? text]) => 'https://wa.me/201019744661${text == null ? '' : '?text=${Uri.encodeComponent(text)}'}';
}
