import 'package:flutter/widgets.dart';
import '../models/project.dart';
import '../models/project_description.dart';
import '../models/work_experience.dart';

/// The languages the public site is offered in.
enum SiteLanguage {
  english('en', 'English'),
  arabic('ar', 'العربية');

  final String code;

  /// Its own name, as shown on the switcher.
  final String name;

  const SiteLanguage(this.code, this.name);

  Locale get locale => Locale(code);

  static SiteLanguage? parse(String? code) => values.where((language) => language.code == code).firstOrNull;
}

/// The site's text, in English and Arabic side by side. Read it with `context.strings`.
///
/// Project names, descriptions and tech names stay as they are written, in any language.
class SiteStrings {
  final SiteLanguage language;

  const SiteStrings._(this.language);

  static const english = SiteStrings._(SiteLanguage.english);
  static const arabic = SiteStrings._(SiteLanguage.arabic);

  static SiteStrings of(SiteLanguage language) => language == SiteLanguage.arabic ? arabic : english;

  bool get isArabic => language == SiteLanguage.arabic;

  String _t(String en, String ar) => isArabic ? ar : en;

  /// Arabic counted nouns change with the number: 1, 2, 3–10 and 11 or more.
  static String _arabicCount(int n, {required String one, required String two, required String few, required String many}) => switch (n) {
    1 => one,
    2 => two,
    >= 3 && <= 10 => '$n $few',
    _ => '$n $many',
  };

  // Profile

  String get name => _t('Mahmoud ElKafrawy', 'محمود الكفراوي');

  /// In English on the Arabic site too.
  String get role => _t('Senior Flutter Developer', 'Senior Software Developer');
  String get pageTitle => '$name — $role';
  String get experience => _t('$role with 9+ years of experience', '$role بخبرة تزيد على 9 سنوات');
  String get greeting => _t('Hi, I\'m Mahmoud. Welcome!', 'أهلًا، أنا محمود. مرحبًا بك!');
  String get welcome => _t(
    'Got an app in mind, or a seat to fill on your team? You\'re one message away. '
        'Tell me about it and I\'ll reply, usually within a day.',
    'عندك فكرة تطبيق، أو مكان شاغر في فريقك؟ رسالة واحدة تكفي. '
        'أخبرني عنها وسأرد عليك، عادةً خلال يوم.',
  );
  String get headline => _t('Your next app starts with a hello.', 'تطبيقك القادم يبدأ برسالة.');
  String get intro => _t(
    'Bring me an idea and I\'ll build it, or bring me onto your team. Either way you get the developer behind '
        '29 apps for clients in Egypt and the Gulf, from point of sale to EV charging.',
    'أحضر لي فكرتك وسأبنيها، أو ضمّني إلى فريقك. في الحالتين ستعمل مع المطوّر الذي بنى '
        '29 تطبيقًا لعملاء في مصر والخليج، من أنظمة نقاط البيع إلى شحن السيارات الكهربائية.',
  );
  List<String> get about => isArabic
      ? const [
          'أنا مهندس حاسبات من جامعة المنصورة، أبني تطبيقات Android منذ 2016 وتطبيقات Flutter منذ 2020. '
              'أعمل اليوم في Birdeye بمسمى Senior Software Developer، وأبني نظام نقاط البيع الخاص بهم.',
          'خلال مسيرتي عملت مع وكالات وشركات منتجات ومع العملاء مباشرة: قدت فرقًا، ووجّهت مطورين مبتدئين، '
              'وتوليت تطبيقات من أول شاشة حتى نشرها على المتاجر. أهتم بالأجزاء التي لا يراها المستخدم: '
              'العمل دون إنترنت، والبنية النظيفة، وتطبيقات تبقى سريعة مهما كبرت.',
        ]
      : const [
          'I\'m a computer engineer from Mansoura University who has been building Android apps since 2016 and Flutter apps '
              'since 2020. Today I\'m a senior Flutter developer at Birdeye, building their point-of-sale system.',
          'Along the way I\'ve worked with agencies, product companies and directly with clients — leading teams, mentoring '
              'juniors and owning apps from the first screen to the store listing. I care about the parts users never see: '
              'offline support, clean architecture and apps that stay fast as they grow.',
        ];
  String get degree => _t('Bachelor of Engineering, Computer Engineering', 'بكالوريوس الهندسة، قسم هندسة الحاسبات');
  String get university => _t('Mansoura University, 2013 – 2017', 'جامعة المنصورة، 2013 – 2017');
  String get location => _t('Cairo, Egypt', 'القاهرة، مصر');

  // Navigation and footer

  String get work => _t('Work', 'أعمالي');
  String get experienceNav => _t('Experience', 'الخبرات');
  String get aboutNav => _t('About', 'عني');
  String get startProject => _t('Start a project', 'ابدأ مشروعك');
  String get hireMe => _t('Hire me', 'وظّفني');
  String get chatOnWhatsapp => _t('Chat on WhatsApp', 'تحدّث عبر واتساب');
  String get whatsappGreeting =>
      _t('Hi $name, I found your website and have a project in mind.', 'مرحبًا محمود، وجدت موقعك ولديّ فكرة مشروع.');
  String get toLightMode => _t('Switch to light mode', 'التبديل إلى الوضع الفاتح');
  String get toDarkMode => _t('Switch to dark mode', 'التبديل إلى الوضع الداكن');

  /// Tooltip of the switcher, in the language it switches to.
  String get switchLanguage => _t('اقرأ الموقع بالعربية', 'Read the site in English');
  String get email => _t('Email', 'البريد الإلكتروني');
  String get cvPdf => _t('CV (PDF)', 'السيرة الذاتية (PDF)');
  String get close => _t('Close', 'إغلاق');

  // Home page

  String get openToWork => _t('Open to new projects and job offers', 'متاح لمشاريع جديدة وعروض عمل');
  String get liveOnStores => _t('Live on the app stores', 'متاح على متاجر التطبيقات');
  String get live => _t('Live', 'متاح');
  String get moreApps => _t('More apps', 'المزيد');

  /// Decorative notifications around the phone: title and detail.
  (String, String) get orderNote => isArabic ? ('تم دفع الطلب #1042', 'BirdEye POS، الآن') : ('Order #1042 paid', 'BirdEye POS, just now');
  (String, String) get chargingNote =>
      isArabic ? ('اكتمل الشحن', 'MegaPlug، تم شحن 42 كيلوواط ساعة') : ('Charging complete', 'MegaPlug, 42 kWh delivered');
  (String, String) get checkInNote => isArabic ? ('تم تسجيل الحضور', 'Rassd، 08:57 ص') : ('Check-in recorded', 'Rassd, 08:57 AM');

  String get howICanHelp => _t('How I can help', 'كيف يمكنني مساعدتك');

  /// Title and text of each service, in the order the drawings are in.
  List<(String, String)> get services => isArabic
      ? const [
          (
            'بناء تطبيقك من الصفر',
            'كود Flutter واحد لـ Android وiOS، من أول الشاشات حتى النشر على المتاجر. الخرائط والدفع الإلكتروني والعمل دون إنترنت والإشعارات أشياء نفّذتها مرات كثيرة.',
          ),
          (
            'مواقع ومتاجر إلكترونية',
            'موقع سريع لنشاطك التجاري، أو متجر إلكتروني متكامل بكتالوج منتجات وسلة شراء ودفع إلكتروني ولوحة تحكم لإدارة طلباتك.',
          ),
          (
            'إصلاح الأخطاء وإنقاذ التطبيقات',
            'أعطال، أو شاشات بطيئة، أو ميزات لا تعمل، أو رفض من المتجر؟ أصل إلى السبب وأصلحه كما يجب وأبقي تطبيقك يتطور، بـ Flutter أو Android الأصلي.',
          ),
          (
            'الانضمام إلى فريقك',
            'تحتاج Senior Software Developer لفترة؟ قدت فرقًا وراجعت الكود ووجّهت المطورين المبتدئين في وكالات وشركات منتجات.',
          ),
        ]
      : const [
          (
            'Build your app from scratch',
            'One Flutter codebase for Android and iOS, from the first screens to the store listing. Maps, payments, offline mode and push notifications are things I\'ve shipped many times.',
          ),
          (
            'Websites and online stores',
            'A fast website for your business, or a full online store with a product catalog, cart, online payment and an admin panel to manage your orders.',
          ),
          (
            'Fix bugs and rescue apps',
            'Crashes, slow screens, broken features or a store rejection? I track down the cause, fix it properly and keep your app shipping, in Flutter or native Android.',
          ),
          (
            'Join your team',
            'Need a senior Flutter developer for a while? I\'ve led teams, reviewed code and mentored juniors at agencies and product companies.',
          ),
        ];

  // Projects

  String get featuredWork => _t('Featured work', 'أبرز أعمالي');
  String get appsIveBuilt => _t('Apps I\'ve built', 'تطبيقات بنيتها');
  String moreAppsCount(int n) => isArabic
      ? _arabicCount(n, one: 'تطبيق آخر', two: 'تطبيقان آخران', few: 'تطبيقات أخرى', many: 'تطبيقًا آخر')
      : '$n more app${n == 1 ? '' : 's'}';
  String get all => _t('All', 'الكل');
  String get inProgress => _t('In progress', 'قيد التنفيذ');

  String category(String category) => !isArabic
      ? category
      : switch (category) {
          'Business tools' => 'أدوات الأعمال',
          'Maps & mobility' => 'الخرائط والتنقل',
          'Shopping' => 'التسوق',
          'Bookings' => 'الحجوزات',
          'Learning' => 'التعليم',
          'Health' => 'الصحة',
          'TV & media' => 'التلفزيون والإعلام',
          'Other' => 'أخرى',
          // Typed into the database by hand
          _ => category,
        };

  String platform(String platform) => !isArabic
      ? platform
      : switch (platform) {
          'Android & iOS' => 'Android وiOS',
          'Android (native)' => 'Android (أصلي)',
          _ => platform,
        };

  String status(ProjectStatus status) => switch (status) {
    ProjectStatus.inProgress => inProgress,
    ProjectStatus.live => live,
    ProjectStatus.delivered => _t('Delivered', 'تم التسليم'),
  };

  /// A project's summary and description in the language shown, or in English when no Arabic is written yet.
  String summary(Project project) => project.summaryIn(arabic: isArabic);

  ProjectDescription details(Project project) => project.detailsIn(arabic: isArabic);

  String storeLabel(ProjectLink link) => link.isStore || link.label == 'GitHub' ? link.label : _t(link.label, 'الموقع الإلكتروني');

  /// The small line above the store name on its button, like "Get it on".
  String storePrompt(ProjectLink link) => !isArabic
      ? link.prompt
      : switch (link.label) {
          'Google Play' => 'احصل عليه من',
          'App Store' => 'حمّله من',
          'AppGallery' => 'اكتشفه على',
          'GitHub' => 'شاهد الكود على',
          _ => 'زُر',
        };

  // Project page

  String get appGone => _t('This app isn\'t here anymore', 'هذا التطبيق لم يعد موجودًا');
  String get seeAllApps => _t('See all apps', 'شاهد كل التطبيقات');
  String get allApps => _t('All apps', 'كل التطبيقات');
  String get privateApp =>
      _t('Built for a client; not publicly listed. Ask me for a walkthrough.', 'بُني لعميل وغير منشور للعامة. اطلب مني جولة تعريفية.');

  /// Under a count of [n], as in "12 technologies".
  String technologies(int n) => isArabic ? (n >= 3 && n <= 10 ? 'تقنيات' : 'تقنية') : 'technologies';
  String get platformLabel => _t('Platform', 'المنصة');
  String get builtWith => _t('Built with', 'بُني باستخدام');
  String get categoryLabel => _t('Category', 'الفئة');
  String get statusLabel => _t('Status', 'الحالة');
  String get availableOn => _t('Available on', 'متاح على');
  String get and => _t(' and ', ' و');
  String get privateRelease => _t('Private / client release', 'خاص / نسخة للعميل');
  String get overview => _t('Overview', 'نظرة عامة');
  String get whatItDoes => _t('What it does', 'ماذا يقدّم');
  String get features => _t('Features', 'المزايا');
  String get techStack => _t('Tech stack', 'التقنيات المستخدمة');
  String get needSomethingLikeThis => _t('Need something like this?', 'تحتاج شيئًا مشابهًا؟');
  String get requestQuote => _t('Request a quote', 'اطلب عرض سعر');
  String get askOnWhatsapp => _t('Ask on WhatsApp', 'اسأل عبر واتساب');
  String askAbout(String project) =>
      _t('Hi, I saw $project on your site and want something similar.', 'مرحبًا، رأيت $project على موقعك وأريد شيئًا مشابهًا.');
  String wantAppLike(String project) => _t('Want an app like $project?', 'تريد تطبيقًا مثل $project؟');
  String get replyWithinDay => _t('Tell me what you have in mind. I reply within a day.', 'أخبرني بما يدور في ذهنك، وسأرد خلال يوم.');
  String get previousApp => _t('Previous app', 'التطبيق السابق');
  String get nextApp => _t('Next app', 'التطبيق التالي');
  String moreIn(String category) => _t('More in $category', 'المزيد في ${this.category(category)}');

  // Screenshots

  String get screenshots => _t('Screenshots', 'لقطات الشاشة');
  String get previousScreenshots => _t('Previous screenshots', 'اللقطات السابقة');
  String get nextScreenshots => _t('Next screenshots', 'اللقطات التالية');
  String screenshotOf(String project, int number, int count) =>
      _t('$project screenshot $number of $count', 'لقطة شاشة $number من $count لتطبيق $project');
  String screenshotsOf(String project) => _t('$project screenshots', 'لقطات شاشة $project');
  String get previous => _t('Previous', 'السابق');
  String get next => _t('Next', 'التالي');

  // Experience

  String get experienceHeading => _t('Experience', 'الخبرات');
  String get downloadCv => _t('Download CV', 'تحميل السيرة الذاتية');
  String get showLess => _t('Show less', 'عرض أقل');
  String showEarlier(int n) => _t('Show earlier experience ($n)', 'عرض الخبرات السابقة ($n)');
  String get now => _t('Now', 'حاليًا');
  String get whatIDid => _t('What I did', 'ما قمت به');
  String moreCount(int n) => _t('+$n more', '+$n أخرى');

  String company(String company) => !isArabic
      ? company
      : switch (company) {
          'Freelance' => 'عمل حر',
          'Self-taught' => 'تعلّم ذاتي',
          _ => company,
        };

  String position(String position) => !isArabic
      ? position
      : switch (position) {
          'Senior Flutter Developer' => 'Senior Software Developer',
          'Flutter Developer' => 'مطوّر Flutter',
          'Android & Flutter Developer' => 'مطوّر Android وFlutter',
          'Android Developer' => 'مطوّر Android',
          _ => position,
        };

  String tag(String tag) => !isArabic
      ? tag
      : switch (tag) {
          'Full-time' => 'دوام كامل',
          'Remote' => 'عن بُعد',
          'Egypt' => 'مصر',
          'Cairo, Egypt' => 'القاهرة، مصر',
          'Mansoura, Egypt' => 'المنصورة، مصر',
          'Alexandria, Egypt' => 'الإسكندرية، مصر',
          _ => tag,
        };

  String description(WorkExperience experience) => (isArabic ? experience.arabic?.description : null) ?? experience.description;

  List<String> responsibilities(WorkExperience experience) =>
      (isArabic ? experience.arabic?.responsibilities : null) ?? experience.responsibilities;

  String period(WorkExperience experience) => isArabic ? experience.period.replaceAll('Present', 'حتى الآن') : experience.period;

  /// Time in a role, e.g. "1 yr 3 mos".
  String? tenure(WorkExperience experience) {
    final span = experience.span;
    if (span == null) return null;
    final (:years, :months) = span;
    if (!isArabic) {
      return [if (years > 0) '$years yr${years > 1 ? 's' : ''}', if (months > 0) '$months mo${months > 1 ? 's' : ''}'].join(' ');
    }
    return [
      if (years > 0) _arabicCount(years, one: 'سنة', two: 'سنتان', few: 'سنوات', many: 'سنة'),
      if (months > 0) _arabicCount(months, one: 'شهر', two: 'شهران', few: 'أشهر', many: 'شهرًا'),
    ].join(' و');
  }

  // About

  String get aboutMe => _t('About me', 'نبذة عني');
  String get downloadMyCv => _t('Download my CV', 'حمّل سيرتي الذاتية');
  String get toolsIUse => _t('Tools I use', 'الأدوات التي أستخدمها');
  String get education => _t('Education', 'التعليم');

  // Contact

  String get tellMeWhatYouNeed => _t('Tell me what you need', 'أخبرني بما تحتاجه');
  String get contactIntro => _t(
    'An app to build or a role to fill. Even a rough idea is enough to start.',
    'تطبيق تريد بناءه أو وظيفة تريد شغلها. حتى الفكرة المبدئية تكفي للبدء.',
  );
  String get usuallyReplies => _t('Usually replies within a day', 'يرد عادةً خلال يوم');
  String get whatsapp => _t('WhatsApp', 'واتساب');
  String get fastestWay => _t('Fastest way to reach me', 'أسرع طريقة للتواصل معي');
  String get phone => _t('Phone', 'الهاتف');
  String get seeMyProfile => _t('See my profile', 'شاهد ملفي الشخصي');

  // Lead form

  String get whatDoYouNeed => _t('What do you need?', 'ماذا تحتاج؟');
  String get budget => _t('Budget', 'الميزانية');
  String get timeline => _t('Timeline', 'المدة');
  String get tellMeAboutIt => _t('Tell me about it', 'أخبرني عنه');
  String get hiringHint => _t(
    'For example: a senior Flutter role, remote, starting next month.',
    'مثلًا: وظيفة Senior Software Developer، عن بُعد، تبدأ الشهر القادم.',
  );
  String get projectHint => _t(
    'For example: a booking app for my clinic, with reminders and online payment.',
    'مثلًا: تطبيق حجوزات لعيادتي، مع تذكيرات ودفع إلكتروني.',
  );
  String get addMoreDetail => _t('Add a little more detail', 'أضف تفاصيل أكثر قليلًا');
  String get yourName => _t('Your name', 'اسمك');
  String get enterName => _t('Enter your name', 'اكتب اسمك');
  String get enterEmail => _t('Enter an email like name@example.com', 'اكتب بريدًا إلكترونيًا مثل name@example.com');
  String get whatsappOrPhone => _t('WhatsApp or phone', 'واتساب أو الهاتف');
  String get companyLabel => _t('Company', 'الشركة');
  String get optional => _t('optional', '(اختياري)');
  String get sending => _t('Sending…', 'جارٍ الإرسال…');
  String get sendRequest => _t('Send request', 'أرسل الطلب');
  String get freeNote => _t('Free, no commitment. Your details stay with me.', 'مجانًا ودون أي التزام. بياناتك تبقى معي فقط.');
  String get requestSent => _t('Request sent', 'تم إرسال الطلب');
  String thanks(String email) =>
      _t('Thank you. I\'ll reply to $email, usually within a day.', 'شكرًا لك. سأرد على $email، عادةً خلال يوم.');
  String get sendAnother => _t('Send another request', 'أرسل طلبًا آخر');
  String get notSent =>
      _t('Your request wasn\'t sent. Try again, or send it on WhatsApp.', 'لم يُرسَل طلبك. حاول مرة أخرى، أو أرسله عبر واتساب.');
  String get sendOnWhatsapp => _t('Send on WhatsApp', 'أرسل عبر واتساب');

  /// Starts the message for visitors who asked for an app like one in the portfolio.
  String opening(String project) =>
      _t('I saw "$project" in your work and want something similar. ', 'رأيت "$project" ضمن أعمالك وأريد شيئًا مشابهًا. ');

  /// A form answer as shown. The English one is what gets saved.
  String leadOption(String option) => !isArabic
      ? option
      : switch (option) {
          'Mobile app' => 'تطبيق جوال',
          'Website' => 'موقع إلكتروني',
          'Backend or API' => 'خادم أو API',
          'Admin dashboard' => 'لوحة تحكم',
          'Fix bugs in my app' => 'إصلاح أخطاء في تطبيقي',
          'Hire you for my team' => 'توظيفك في فريقي',
          'Other' => 'أخرى',
          r'Under $500' => r'أقل من $500',
          'Not sure yet' => 'لست متأكدًا بعد',
          'ASAP' => 'في أقرب وقت',
          'Within a month' => 'خلال شهر',
          '1–3 months' => 'من شهر إلى 3 أشهر',
          'Just exploring' => 'أستكشف فقط',
          _ => option,
        };

  // Welcome popup

  String get closeWelcome => _t('Close the welcome message', 'إغلاق رسالة الترحيب');
  String get justLooking => _t('Just looking around', 'أتصفح فقط');
  String get welcomeLabel => _t('Welcome', 'ترحيب');
}

extension SiteStringsContext on BuildContext {
  /// The site's text in the language shown.
  SiteStrings get strings =>
      Localizations.localeOf(this).languageCode == SiteLanguage.arabic.code ? SiteStrings.arabic : SiteStrings.english;
}

/// Right to left for text that starts in Arabic script, left to right otherwise. For text written in either
/// language, like project descriptions, so an English sentence on the Arabic page keeps its full stop at the end.
TextDirection directionOf(String text) {
  for (final rune in text.runes) {
    if (rune >= 0x0590 && rune <= 0x08FF || rune >= 0xFB1D && rune <= 0xFEFC) return TextDirection.rtl;
    if (rune >= 0x41 && rune <= 0x5A || rune >= 0x61 && rune <= 0x7A || rune >= 0xC0 && rune <= 0x024F) return TextDirection.ltr;
  }
  return TextDirection.ltr;
}
