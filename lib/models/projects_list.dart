import 'project.dart';

/// The projects shipped with the app. The site shows them when the online list is empty or
/// unreachable, and the dashboard can import them as a starting point.
final List<Project> bundledProjects = [
  Project(
    id: 'birdeye-pos',
    name: 'BirdEye POS',
    category: 'Business tools',
    platform: 'Android & iOS',
    summary: 'Smart cashier for Saudi businesses: fast checkout, inventory, VAT invoices and many branches, even offline.',
    description: '''
BirdEye is a smart cashier and business management app for Saudi businesses, live on Google Play and the App Store. Retailers, restaurants, cafés, supermarkets, pharmacies and salons use it to run the whole counter: ringing up orders, taking payments, printing receipts and keeping stock in sync, on phones, tablets and dedicated POS devices.

Everything lives on one cloud platform, from a single shop to many branches, and the app keeps selling when the internet drops, syncing back as soon as it is online again. I build it as a senior software developer at Birdeye.

At the counter:
- Fast checkout with product search, barcode and QR scanning
- Card payments through NearPay, plus cash and other payment methods
- VAT-compliant invoices, printed or shared as PDF
- Receipts on ESC/POS thermal printers over Bluetooth, BLE or the built-in printer on Sunmi devices
- A second customer-facing display that shows the order and total as it is built

Running the business:
- Inventory and products that update with every sale
- Customer management and loyalty
- Employees with their own permissions
- Several branches managed from one account
- A business dashboard with sales reports and analytics

Built to keep working:
- Offline mode stores sales on the device and syncs them later
- Real-time messaging with RabbitMQ and data in Cloud Firestore
- Push notifications and analytics through Firebase

Whether a business is opening its first store or adding another branch, BirdEye helps it sell faster and make smarter decisions.''',
    summaryAr: 'كاشير ذكي للأعمال في السعودية: دفع سريع ومخزون وفواتير ضريبية وفروع متعددة، حتى دون إنترنت.',
    descriptionAr: '''
BirdEye تطبيق كاشير ذكي وإدارة أعمال للمنشآت في السعودية، متاح على Google Play وApp Store. تستخدمه متاجر التجزئة والمطاعم والمقاهي والسوبرماركت والصيدليات والصالونات لإدارة نقطة البيع بالكامل: تسجيل الطلبات، واستلام المدفوعات، وطباعة الإيصالات، ومزامنة المخزون، على الجوالات والأجهزة اللوحية وأجهزة نقاط البيع المخصصة.

كل شيء على منصة سحابية واحدة، من متجر واحد إلى فروع كثيرة، ويواصل التطبيق البيع عند انقطاع الإنترنت ثم يزامن البيانات فور عودة الاتصال. أبنيه في Birdeye بمسمى Senior Software Developer.

عند نقطة البيع:
- دفع سريع مع بحث عن المنتجات ومسح الباركود ورموز QR
- الدفع بالبطاقات عبر NearPay، إلى جانب النقد ووسائل الدفع الأخرى
- فواتير متوافقة مع ضريبة القيمة المضافة، مطبوعة أو مشاركة بصيغة PDF
- إيصالات على طابعات حرارية ESC/POS عبر Bluetooth وBLE أو الطابعة المدمجة في أجهزة Sunmi
- شاشة ثانية للعميل تعرض الطلب والإجمالي أثناء إعداده

إدارة النشاط:
- مخزون ومنتجات تتحدث مع كل عملية بيع
- إدارة العملاء وبرامج الولاء
- موظفون بصلاحيات خاصة لكل منهم
- إدارة عدة فروع من حساب واحد
- لوحة تحكم بتقارير المبيعات والتحليلات

مصمم ليستمر في العمل:
- وضع العمل دون إنترنت يحفظ المبيعات على الجهاز ويزامنها لاحقًا
- مراسلة فورية عبر RabbitMQ وبيانات في Cloud Firestore
- إشعارات وتحليلات عبر Firebase

سواء كانت المنشأة تفتح متجرها الأول أو تضيف فرعًا جديدًا، يساعدها BirdEye على البيع أسرع واتخاذ قرارات أذكى.''',
    colorHex: '#2563EB',
    links: [
      'https://play.google.com/store/apps/details?id=birdeyesa.com.pos',
      'https://apps.apple.com/us/app/%D8%A8%D9%8A%D8%B1%D8%AF%D8%A2%D9%8A-birdeye/id6744973674',
    ],
    screenshots: [
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/22/55/32/225532ad-17e5-9ae1-77d6-e3a65d994668/1.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/5c/ac/16/5cac1602-6664-5846-1aa3-8a89d81d3dc4/2.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/97/f8/fe/97f8fec6-f577-75ac-c454-f3c80e11e51a/3.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/d9/8e/c7/d98ec76e-0189-7ccc-a6ed-11f3fd9f79b2/4.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/6b/9e/09/6b9e09b2-444e-5b9c-714b-77090d8dcf87/5.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/25/4a/80/254a8038-9ccf-43b9-146c-306851950930/6.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/7a/00/b5/7a00b587-e6d5-4d24-5b42-829f1168d3d4/7.jpg/600x0w.jpg',
    ],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Hive (offline storage)',
      'Dio',
      'NearPay card payments',
      'ESC/POS thermal printing',
      'Bluetooth & BLE printers',
      'Sunmi POS devices',
      'Barcode & QR scanning',
      'PDF invoices',
      'RabbitMQ (AMQP)',
      'Cloud Firestore',
      'Firebase Messaging',
      'Firebase Analytics',
      'Syncfusion & fl_chart charts',
      'Customer display (second screen)',
      'Google Maps',
      'AppsFlyer',
    ],
    inProgress: false,
    featured: true,
    order: 0,
  ),
  Project(
    id: 'vpm-system',
    name: 'VPM System',
    category: 'Maps & mobility',
    platform: 'Android & iOS',
    summary: 'Parking and driver management for a Saudi operator, live on Google Play and the App Store.',
    description: '''
VPM is a ticket-less parking app for a Saudi parking operator, live on Google Play and the App Store. It replaces paper valet tickets and parking stubs with a phone: drivers register their car once and then book, pay and track everything from the app.

The app covers two kinds of service, valet and off-street parking, and shows every location on a map so drivers can pick the closest one before they set off.

Valet parking:
- Book a valet before you arrive
- Hand over the keys without a paper ticket
- Track the live location of your car while it is parked
- See a photo of where your car was parked

Garages and paid parking:
- Find the nearest garage on the map, based on your location
- Reserve and pay for a parking spot in advance
- Live updates on parking availability and garage services
- Directions to the garage drawn as a route on the map

Your car:
- Register your plate number once and get services tailored to it
- Book an on-demand car wash at a time and place that suits you
- Secure in-app payments
- Notifications for every step of a booking

Behind the scenes:
- Arabic and English, with right-to-left layouts
- QR codes and a built-in QR scanner
- Firebase sign-in and crash reporting to keep the app stable in production

VPM turns parking into a few taps: book, park, pay and pick up, with no paper and no waiting.''',
    summaryAr: 'إدارة المواقف والسائقين لمشغل سعودي، متاح على Google Play وApp Store.',
    descriptionAr: '''
VPM تطبيق مواقف بلا تذاكر لمشغل مواقف سعودي، متاح على Google Play وApp Store. يستبدل تذاكر خدمة صف السيارات الورقية وإيصالات المواقف بالجوال: يسجل السائق سيارته مرة واحدة ثم يحجز ويدفع ويتابع كل شيء من التطبيق.

يغطي التطبيق نوعين من الخدمة، صف السيارات والمواقف الخارجية، ويعرض كل موقع على الخريطة ليختار السائق الأقرب قبل أن ينطلق.

خدمة صف السيارات:
- احجز خدمة صف السيارات قبل وصولك
- سلّم المفاتيح دون تذكرة ورقية
- تابع موقع سيارتك مباشرة أثناء ركنها
- شاهد صورة للمكان الذي رُكنت فيه سيارتك

المواقف المغطاة والمدفوعة:
- اعثر على أقرب موقف على الخريطة حسب موقعك
- احجز مكانًا وادفع ثمنه مسبقًا
- تحديثات مباشرة عن توفر الأماكن وخدمات الموقف
- اتجاهات إلى الموقف مرسومة كمسار على الخريطة

سيارتك:
- سجّل رقم لوحتك مرة واحدة واحصل على خدمات مخصصة لها
- احجز غسيل سيارة عند الطلب في الوقت والمكان المناسبين لك
- مدفوعات آمنة داخل التطبيق
- إشعارات لكل خطوة في الحجز

خلف الكواليس:
- العربية والإنجليزية، مع واجهات من اليمين إلى اليسار
- رموز QR وماسح QR مدمج
- تسجيل الدخول وتقارير الأعطال عبر Firebase للحفاظ على استقرار التطبيق

يحوّل VPM الركن إلى بضع نقرات: احجز، واركن، وادفع، واستلم سيارتك، دون ورق ودون انتظار.''',
    colorHex: '#34C759',
    links: ['https://play.google.com/store/apps/details?id=com.vpmsystems.parking', 'https://apps.apple.com/us/app/vpm-ksa/id6504422858'],
    screenshots: [
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/67/5d/59/675d592a-deb1-8de6-ca35-6ae17c31a7dd/f53769c4-91fa-4002-bef9-f7044c8499e7_1.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/09/6f/99/096f99dd-e3b1-c22e-4d3e-ba4c9ea44194/b154c692-9843-41f9-b017-a0a4343f5d27_2.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/42/51/c8/4251c898-a5fa-c309-3d77-e3c16abee5a8/152a43f3-c35a-4dcb-aa35-28b38e6f9f7d_4.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/0b/01/62/0b01627c-f400-97e2-486b-4815c8a1657a/d66bbc80-86f6-43da-9ee3-b4f5af336e83_3.jpg/600x0w.jpg',
    ],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Firebase Auth',
      'Push notifications (FCM)',
      'Firebase Crashlytics',
      'Firebase Analytics',
      'Google Maps',
      'Route polylines',
      'Geolocation',
      'Geocoding',
      'QR codes',
      'Video player',
      'GetStorage',
      'Localization',
      'In-app WebView',
      'Lottie animations',
      'Syncfusion date picker',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: true,
    order: 1,
  ),
  Project(
    id: 'megaplug',
    name: 'MegaPlug',
    category: 'Maps & mobility',
    platform: 'Android & iOS',
    summary: 'EV charging: find stations on a live map, start a session and pay with Paymob.',
    description: '''
MegaPlug is an electric vehicle charging app, live on Google Play and the App Store. Drivers find a charger on the map, start charging by scanning a QR code, watch the session live and pay from an in-app wallet.

It is built for everyday EV drivers, long-distance travellers and fleet managers alike, with live updates from the chargers so the numbers on screen are always current.

Finding a charger:
- Interactive map of nearby stations, grouped into clusters as you zoom out
- Search and filter by location, availability and connector type
- Station details with pricing, power output and live availability
- Save favourite stations, and view saved ones on the map even offline
- Recommendations based on your car's connector

Charging:
- Start a session instantly by scanning the charger's QR code
- Live progress: charging speed, energy delivered and estimated finish time
- Stop charging at any time with one tap
- Notifications when the status changes or charging is complete
- Detailed charging reports to download as PDF

Payments and wallet:
- A secure wallet that pays for sessions automatically
- Top up with cards and other methods through Paymob
- Saved cards and a full transaction history
- RFID cards for contactless charging, managed from the app

Your account:
- Add several vehicles by brand, model and connector type, and switch between them
- A full history of past sessions and what they cost
- Guest mode to explore stations before signing up
- Several languages, dark mode and push notifications

MegaPlug makes charging an electric car as simple as finding a pin on the map and tapping start.''',
    summaryAr: 'شحن السيارات الكهربائية: اعثر على المحطات على خريطة مباشرة، وابدأ الشحن، وادفع عبر Paymob.',
    descriptionAr: '''
MegaPlug تطبيق لشحن السيارات الكهربائية، متاح على Google Play وApp Store. يجد السائق شاحنًا على الخريطة، ويبدأ الشحن بمسح رمز QR، ويتابع الجلسة مباشرة، ويدفع من محفظة داخل التطبيق.

صُمم لسائقي السيارات الكهربائية يوميًا والمسافرين لمسافات طويلة ومديري الأساطيل على حد سواء، مع تحديثات مباشرة من الشواحن لتبقى الأرقام على الشاشة دقيقة دائمًا.

العثور على شاحن:
- خريطة تفاعلية للمحطات القريبة، تتجمع في مجموعات عند التصغير
- البحث والتصفية حسب الموقع والتوفر ونوع الموصل
- تفاصيل المحطة مع الأسعار وقدرة الشحن والتوفر المباشر
- احفظ محطاتك المفضلة، وشاهدها على الخريطة حتى دون إنترنت
- اقتراحات مبنية على موصل سيارتك

الشحن:
- ابدأ الجلسة فورًا بمسح رمز QR على الشاحن
- تقدم مباشر: سرعة الشحن والطاقة المشحونة والوقت المتوقع للانتهاء
- أوقف الشحن في أي وقت بنقرة واحدة
- إشعارات عند تغير الحالة أو اكتمال الشحن
- تقارير شحن مفصلة قابلة للتنزيل بصيغة PDF

المدفوعات والمحفظة:
- محفظة آمنة تدفع ثمن الجلسات تلقائيًا
- اشحن رصيدك بالبطاقات ووسائل أخرى عبر Paymob
- بطاقات محفوظة وسجل كامل للمعاملات
- بطاقات RFID للشحن دون تلامس، تُدار من التطبيق

حسابك:
- أضف عدة سيارات حسب العلامة والطراز ونوع الموصل، وبدّل بينها
- سجل كامل للجلسات السابقة وتكلفتها
- وضع الضيف لاستكشاف المحطات قبل التسجيل
- عدة لغات ووضع داكن وإشعارات

يجعل MegaPlug شحن السيارة الكهربائية بسيطًا مثل العثور على نقطة على الخريطة والضغط على ابدأ.''',
    colorHex: '#FF9500',
    links: ['https://play.google.com/store/apps/details?id=com.mega.plug', 'https://apps.apple.com/eg/app/mega-plug/id6759159407'],
    screenshots: [
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/f9/6f/ec/f96fecb4-e053-8326-f85d-3cf47a8129ab/adsfadsf.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/93/33/48/933348d7-73d7-1f1b-a75a-6c1e0c46ccc1/easy_way_to_create_account.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/39/ac/45/39ac4539-25a6-cc74-54c0-fc79c307777d/Find_the_nearest_EV_charging_stations_with_ease..png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/97/02/0d/97020db1-7020-c068-dbca-cd033a58e665/Find_the_nearest_EV_charging_stations_with_ease._2_.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/96/16/64/961664d3-7b9b-ee69-0646-126a73f122b6/Select_your_vehicle_for_the_optimal_charging_experience..png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/4e/80/09/4e8009e9-d8d5-0f3b-84bb-2b26450e2986/Find_Charging_Stations_Around_You.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/b4/b1/32/b4b13231-9591-83f2-7f5f-dadc0968e2cb/Track_your_charging_session_in_real_time..png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/91/2e/73/912e73dd-ea62-f0f2-bf47-2a25f1cdbe0b/scan_and_Start_your_charging_session_effortlessly..png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/6b/b8/53/6bb85322-d386-5980-d5b0-c45a10af6981/Your_smart_wallet_for_seamless_charging..png/600x0w.jpg',
    ],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Cloud Firestore',
      'Push notifications (FCM)',
      'Firebase Crashlytics',
      'Local notifications',
      'Google Maps',
      'Map clustering',
      'Custom map markers',
      'Geolocation',
      'Paymob payments',
      'QR scanning',
      'YouTube player',
      'GetStorage',
      'Localization',
      'Lottie animations',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: true,
    order: 2,
  ),
  Project(
    id: 'rassd-eltwajod',
    name: 'Rassd ElTwajod',
    category: 'Business tools',
    platform: 'Android & iOS',
    summary: 'Attendance tracking for organisations: one-tap check-in and automatic reports.',
    description: '''
Rassd ElTwajod (رصد التواجد) is an attendance app for companies and their staff, live on Google Play and the App Store. Employees check in and out from their phones, whether they work at the office or out in the field, and managers get accurate records without paper sheets.

Beyond attendance, it brings the everyday HR requests of a workday into the same app, so staff no longer need separate forms or emails for them.

For employees:
- Check in and check out in a few simple steps
- Works inside the company or out on site
- Request leave and permissions from the app
- See your own attendance history at any time
- Reminders and notifications for your schedule

For managers and HR:
- See who is present in real time
- Manage schedules, shifts and working hours
- Review and answer leave and permission requests
- Track performance alongside attendance
- Automatic reports that replace manual logging

Behind the scenes:
- Arabic interface designed for everyday use
- Push notifications through Firebase
- One Flutter codebase for Android and iOS

With Rassd ElTwajod, attendance becomes a quick tap instead of a daily chore, and the numbers HR relies on are always up to date.''',
    summaryAr: 'تسجيل حضور للمؤسسات: تسجيل بنقرة واحدة وتقارير تلقائية.',
    descriptionAr: '''
رصد التواجد تطبيق حضور وانصراف للشركات وموظفيها، متاح على Google Play وApp Store. يسجل الموظفون حضورهم وانصرافهم من جوالاتهم، سواء كانوا في المكتب أو في الميدان، ويحصل المديرون على سجلات دقيقة دون كشوف ورقية.

إلى جانب الحضور، يجمع التطبيق طلبات الموارد البشرية اليومية في مكان واحد، فلا يحتاج الموظفون إلى نماذج أو رسائل منفصلة.

للموظفين:
- سجّل الحضور والانصراف في خطوات بسيطة
- يعمل داخل الشركة أو في مواقع العمل
- اطلب الإجازات والأذونات من التطبيق
- اطّلع على سجل حضورك في أي وقت
- تذكيرات وإشعارات بجدول عملك

للمديرين والموارد البشرية:
- اعرف من الحاضر لحظة بلحظة
- أدِر الجداول والورديات وساعات العمل
- راجع طلبات الإجازات والأذونات وردّ عليها
- تابع الأداء إلى جانب الحضور
- تقارير تلقائية تغني عن التسجيل اليدوي

خلف الكواليس:
- واجهة عربية مصممة للاستخدام اليومي
- إشعارات عبر Firebase
- كود Flutter واحد لـ Android وiOS

مع رصد التواجد يصبح تسجيل الحضور نقرة سريعة بدل مهمة يومية، وتبقى الأرقام التي تعتمد عليها الموارد البشرية محدثة دائمًا.''',
    colorHex: '#06B6D4',
    links: [
      'https://play.google.com/store/apps/details?id=com.worldofss.MotwagedRassdApp',
      'https://apps.apple.com/us/app/%D8%B1%D8%B5%D8%AF-%D8%A7%D9%84%D8%AA%D9%88%D8%A7%D8%AC%D8%AF/id6456840349',
    ],
    screenshots: [
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/7e/4f/9a/7e4f9ad1-812c-8503-1a05-bf3f3566803d/1.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/c8/cb/20/c8cb20d2-c1f7-3add-3d9a-4901816c4bb0/2.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/ff/43/4d/ff434da3-bcdc-fc44-48e7-6890db6d1b99/3.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/a4/d3/73/a4d37371-233b-1efb-fb64-fc6691ee7029/4.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/d5/76/38/d576384a-f23d-106e-ec9d-600531f014de/5.jpg/600x0w.jpg',
    ],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Dio', 'GetX', 'Push notifications'],
    inProgress: false,
    featured: true,
    order: 3,
  ),
  Project(
    id: 'hostn',
    name: 'HostN',
    category: 'Bookings',
    platform: 'Android & iOS',
    summary: 'Property hosting and booking: listings, availability, earnings and guest chat.',
    description: '''
HostN is a holiday rental app, live on Google Play and the App Store. It helps travellers compare and book unique properties at destinations across Egypt, from beach villas to relaxing getaway units, without the usual back and forth.

Guests browse top-rated places with photos, prices per night and details, save the ones they like and book in a few taps. Hosts get the tools to list their properties and keep their calendar and earnings in order.

For guests:
- Discover unique properties by destination
- Compare places side by side and pick your match
- Photos, amenities, reviews and the price per night
- Save favourites to come back to later
- Book quickly and securely, with instant confirmation
- All your bookings and notifications in one place

For hosts and owners:
- List properties with photos, details and pricing
- Manage bookings, availability and cancellations in real time
- Track earnings and see how each property performs
- Chat directly with guests through the app

Behind the scenes:
- Sign in with Google, Apple or Facebook
- Push notifications for confirmations and updates through Firebase
- Fast, smooth browsing on both Android and iOS from one Flutter codebase

HostN makes finding a place to stay feel easy, and makes hosting it just as simple.''',
    summaryAr: 'استضافة العقارات وحجزها: قوائم وتوفر وأرباح ومحادثة مع الضيوف.',
    descriptionAr: '''
HostN تطبيق لتأجير أماكن العطلات، متاح على Google Play وApp Store. يساعد المسافرين على مقارنة عقارات مميزة وحجزها في وجهات عبر مصر، من فلل الشاطئ إلى وحدات الاستجمام، دون ذهاب وإياب مرهق.

يتصفح الضيوف أفضل الأماكن تقييمًا بالصور وسعر الليلة والتفاصيل، ويحفظون ما يعجبهم ويحجزون ببضع نقرات. ويحصل المضيفون على أدوات لعرض عقاراتهم وتنظيم التقويم والأرباح.

للضيوف:
- اكتشف عقارات مميزة حسب الوجهة
- قارن الأماكن جنبًا إلى جنب واختر الأنسب لك
- صور ومرافق وتقييمات وسعر الليلة
- احفظ المفضلة للعودة إليها لاحقًا
- احجز بسرعة وأمان مع تأكيد فوري
- كل حجوزاتك وإشعاراتك في مكان واحد

للمضيفين والملاك:
- اعرض عقاراتك بالصور والتفاصيل والأسعار
- أدِر الحجوزات والتوفر والإلغاءات لحظة بلحظة
- تابع الأرباح واعرف أداء كل عقار
- تحدّث مع الضيوف مباشرة عبر التطبيق

خلف الكواليس:
- تسجيل الدخول عبر Google أو Apple أو Facebook
- إشعارات للتأكيدات والتحديثات عبر Firebase
- تصفح سريع وسلس على Android وiOS من كود Flutter واحد

يجعل HostN العثور على مكان للإقامة سهلًا، ويجعل استضافته بالسهولة نفسها.''',
    colorHex: '#EF7722',
    links: ['https://play.google.com/store/apps/details?id=com.fabrica.hostin', 'https://apps.apple.com/eg/app/hostn/id1639865798'],
    screenshots: [
      'https://is1-ssl.mzstatic.com/image/thumb/Purple112/v4/5b/41/71/5b417114-04c2-2e4f-9507-361eca6aac27/fb7d90e9-5b39-4e26-97b6-4cf6dda4819a_1.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/Purple122/v4/49/3b/1a/493b1a02-2272-de7e-877c-bca58b416e99/b1f3f2ae-b69b-4224-ac78-9480576558bf_2.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/Purple112/v4/1d/5a/01/1d5a018d-948d-8df9-56a2-b2b99c03b363/00ba56e3-65ac-49fe-a401-06bba845d9b5_3.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/Purple122/v4/45/76/c7/4576c7ad-77c3-6953-4fb8-fad5c4b0e052/a180ff34-a6ba-4f36-a9ec-9f0f2ffe013f_4.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/Purple122/v4/f2/98/1b/f2981bdd-8859-9ae1-2d29-23e7ab557c8f/ee35e1c8-aa7e-4cd6-9fd8-bf777f531de5_5.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/Purple112/v4/13/c1/b0/13c1b0ad-40de-c08f-01b1-cab9613e09f5/16ba3e6d-7073-4cc0-bafb-c30364ec21f5_6.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource122/v4/40/f1/9e/40f19ec1-62ee-400d-b7b9-fe2bab7f1387/a2942930-8441-484e-acdc-a394c04029d8_7_-_1242x2208.png/600x0w.jpg',
    ],
    techStack: [
      'Flutter',
      'Dart',
      'Provider',
      'HTTP (REST)',
      'Firebase Auth',
      'Firebase Realtime Database',
      'Push notifications (FCM)',
      'Firebase Crashlytics',
      'Google Sign-In',
      'Sign in with Apple',
      'Facebook Login',
      'GetStorage',
      'Localization',
    ],
    inProgress: false,
    featured: true,
    order: 4,
  ),
  Project(
    id: 'alqamzi',
    name: 'AlQamzi',
    category: 'Business tools',
    platform: 'Android & iOS',
    summary: 'Mobile CRM for sales teams: leads, pipelines and follow-up reminders.',
    description: '''
AlQamzi is the mobile CRM for AlQamzi Developments, one of Egypt's major real estate developers, live on Google Play and the App Store. The company builds investment and residential projects, and the app gives its sales team everything it needs to follow up with buyers from the field.

Instead of spreadsheets and scattered phone notes, every lead, call and meeting lives in one place, so nothing falls through the cracks between the first enquiry and the signed contract.

For the sales team:
- Manage leads, clients and contacts on the go
- Log calls, meetings and site visits as they happen
- Reminders for follow-ups, tasks and deadlines
- Access client details anytime, anywhere

For managers:
- Follow the sales pipeline and the progress of every deal
- Schedule meetings, calls and follow-ups for the team
- Reports and analytics to see what is working
- One shared view of every customer across the team

Behind the scenes:
- Connected to the company's system through REST APIs
- A mobile-first design built for people who spend their day away from a desk

AlQamzi CRM keeps a property sales team organised, quick to respond and focused on closing deals.''',
    summaryAr: 'نظام CRM على الجوال لفرق المبيعات: العملاء المحتملون ومسار الصفقات وتذكيرات المتابعة.',
    descriptionAr: '''
AlQamzi هو نظام CRM على الجوال لشركة القمزي للتطوير العقاري، إحدى كبرى شركات التطوير العقاري في مصر، ومتاح على Google Play وApp Store. تبني الشركة مشاريع استثمارية وسكنية، ويمنح التطبيق فريق مبيعاتها كل ما يحتاجه لمتابعة المشترين من الميدان.

بدل جداول البيانات وملاحظات الجوال المتفرقة، يجتمع كل عميل محتمل وكل مكالمة وكل اجتماع في مكان واحد، فلا يضيع شيء بين أول استفسار وتوقيع العقد.

لفريق المبيعات:
- أدِر العملاء المحتملين والعملاء وجهات الاتصال أثناء التنقل
- سجّل المكالمات والاجتماعات وزيارات المواقع فور حدوثها
- تذكيرات بالمتابعات والمهام والمواعيد النهائية
- الوصول إلى بيانات العملاء في أي وقت ومن أي مكان

للمديرين:
- تابع مسار المبيعات وتقدم كل صفقة
- جدولة الاجتماعات والمكالمات والمتابعات للفريق
- تقارير وتحليلات لمعرفة ما ينجح
- رؤية موحدة لكل عميل على مستوى الفريق

خلف الكواليس:
- متصل بنظام الشركة عبر واجهات REST
- تصميم يضع الجوال أولًا لأشخاص يقضون يومهم بعيدًا عن المكتب

يبقي AlQamzi CRM فريق مبيعات العقارات منظمًا وسريع الاستجابة ومركزًا على إتمام الصفقات.''',
    colorHex: '#3B82F6',
    links: ['https://play.google.com/store/apps/details?id=com.fabrica.alqamzi', 'https://apps.apple.com/eg/app/alqamzi/id6443466179'],
    screenshots: [
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/05/cf/69/05cf69f3-1412-a197-4924-c9043341b603/eae4c83e-6062-4fa8-9883-342f469cc09c_1__U2013_2.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/14/1e/b9/141eb9ee-58a0-0d33-f36f-5671deddc249/35be9214-d996-4210-9050-b725f881cf0d_3__U2013_2.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/82/06/11/820611fa-207d-7ac1-8de8-ebc5b4447d30/b1ba3cc0-4b8b-4df3-ad1c-4e1b867dbaae_4__U2013_2.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/ac/b2/0e/acb20e7c-400c-21d2-5f8e-9ba5925093b7/54adae89-ae10-4be2-abc8-49a82733b594_2__U2013_2.png/600x0w.jpg',
    ],
    techStack: ['Flutter', 'Dart', 'REST APIs'],
    inProgress: false,
    featured: true,
    order: 5,
  ),
  Project(
    id: 'tallam',
    name: 'Tallam',
    category: 'Learning',
    platform: 'Android & iOS',
    summary: 'Online courses with video lessons, progress tracking and live sessions.',
    description: '''
Tallam (تعلّم) is an online learning platform for students and teachers, live on Google Play and the App Store. Students browse courses by grade or track, subscribe and watch lessons at their own pace, while teachers and administrators run content, subscriptions and results from one dashboard.

It is designed for Arabic-speaking learners of every age, with an interface that is simple enough for young students and complete enough for schools and training centres.

For students:
- Browse courses by grade level or learning track
- Watch video lessons, pause and pick up exactly where you left off
- Flexible subscriptions by grade or semester
- A personal profile to track progress and organise materials
- Instant notifications when new lessons or updates are published
- Direct technical support inside the app

For teachers and administrators:
- A complete dashboard to manage content, students and teachers
- Manage grade levels, pricing and assessments
- Accurate reports on subscriptions and revenue

Behind the scenes:
- A full Arabic, right-to-left interface
- Built with Flutter and Bloc for a fast, predictable app
- Push notifications for new content

Whether a student is aiming for top marks or a teacher wants to reach more learners, Tallam puts the classroom in their pocket.''',
    summaryAr: 'دورات عبر الإنترنت بدروس فيديو ومتابعة للتقدم وحصص مباشرة.',
    descriptionAr: '''
تعلّم منصة تعليم إلكتروني للطلاب والمعلمين، متاحة على Google Play وApp Store. يتصفح الطلاب الدورات حسب الصف أو المسار، ويشتركون ويشاهدون الدروس بالسرعة التي تناسبهم، بينما يدير المعلمون والإداريون المحتوى والاشتراكات والنتائج من لوحة تحكم واحدة.

صُممت للمتعلمين الناطقين بالعربية من جميع الأعمار، بواجهة بسيطة بما يكفي لصغار الطلاب ومتكاملة بما يكفي للمدارس ومراكز التدريب.

للطلاب:
- تصفح الدورات حسب المرحلة الدراسية أو مسار التعلم
- شاهد دروس الفيديو، وأوقفها وأكمل من حيث توقفت تمامًا
- اشتراكات مرنة حسب الصف أو الفصل الدراسي
- ملف شخصي لمتابعة التقدم وتنظيم المواد
- إشعارات فورية عند نشر دروس أو تحديثات جديدة
- دعم فني مباشر داخل التطبيق

للمعلمين والإداريين:
- لوحة تحكم متكاملة لإدارة المحتوى والطلاب والمعلمين
- إدارة المراحل الدراسية والأسعار والتقييمات
- تقارير دقيقة عن الاشتراكات والإيرادات

خلف الكواليس:
- واجهة عربية كاملة من اليمين إلى اليسار
- مبني بـ Flutter وBloc لتطبيق سريع ومتوقع السلوك
- إشعارات بالمحتوى الجديد

سواء كان الطالب يسعى للدرجات النهائية أو المعلم يريد الوصول إلى متعلمين أكثر، تضع تعلّم الفصل الدراسي في جيوبهم.''',
    colorHex: '#007AFF',
    links: [
      'https://play.google.com/store/apps/details?id=com.worldofss.tallam',
      'https://apps.apple.com/eg/app/tallam-%D9%85%D9%86%D8%B5%D8%A9-%D8%AA%D8%B9%D9%84%D9%85/id6747710570',
    ],
    screenshots: [
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/db/41/6f/db416fc3-cb59-9c64-9874-3fc78ad7f1d0/00-login.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/a0/99/69/a0996994-f577-5718-067d-27c3793fa700/03-my-courses.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/12/63/0f/12630fc6-f620-79c4-8af0-2bb4dae12566/04-points.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/5b/09/d2/5b09d2b8-3aa0-a633-908c-2ca0d6303a44/01-home.png/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/c5/b4/fa/c5b4fae0-854f-3c8a-47a9-257065fb53b0/02-courses.png/600x0w.jpg',
    ],
    techStack: [
      'Flutter',
      'Dart',
      'Bloc',
      'Provider',
      'Dio',
      'Firebase Auth',
      'Push notifications (FCM)',
      'Local notifications',
      'Google Sign-In',
      'Sign in with Apple',
      'Video player',
      'PDF viewer',
      'PDF export',
      'Localization',
      'Freshchat support chat',
      'In-app WebView',
      'Lottie animations',
      'Responsive layouts',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: true,
    order: 6,
  ),
  Project(
    id: 'amira-al-nasser',
    name: 'Amira Al Nasser',
    category: 'Shopping',
    platform: 'Android & iOS',
    summary: 'Fashion store for women, men and kids with live order tracking.',
    description: '''
Amira Al Nasser is a fashion shopping app with collections for women, men and kids. Shoppers browse the latest arrivals, check out securely and follow their order until it reaches the door.

The focus is on an elegant, easy shopping experience: clean product pages, smooth navigation and timely updates about offers and deliveries.

Shopping:
- Curated collections for women, men and kids
- Personalised recommendations based on what you browse
- Product videos alongside photos
- Smooth, elegant navigation designed for quick browsing

Checkout and delivery:
- Secure checkout with several payment options
- Real-time order tracking and delivery updates
- Push notifications for offers, sales and new arrivals

Behind the scenes:
- One Flutter app for Android and iOS, built with GetX and Dio
- Delivery addresses picked on Google Maps, with geocoding
- Hive keeps the cart and favourites on the device

Amira Al Nasser brings the boutique experience to the phone, from first look to delivery.''',
    summaryAr: 'متجر أزياء للنساء والرجال والأطفال مع تتبع مباشر للطلبات.',
    descriptionAr: '''
Amira Al Nasser تطبيق تسوق أزياء بمجموعات للنساء والرجال والأطفال. يتصفح المتسوقون أحدث المنتجات، ويدفعون بأمان، ويتابعون طلبهم حتى يصل إلى الباب.

التركيز على تجربة تسوق أنيقة وسهلة: صفحات منتجات واضحة، وتنقل سلس، وتحديثات في وقتها عن العروض والتوصيل.

التسوق:
- مجموعات مختارة للنساء والرجال والأطفال
- اقتراحات مخصصة بناءً على ما تتصفحه
- فيديوهات للمنتجات إلى جانب الصور
- تنقل سلس وأنيق مصمم للتصفح السريع

الدفع والتوصيل:
- دفع آمن بعدة خيارات
- تتبع الطلبات وتحديثات التوصيل لحظة بلحظة
- إشعارات بالعروض والتخفيضات والمنتجات الجديدة

خلف الكواليس:
- تطبيق Flutter واحد لـ Android وiOS، مبني بـ GetX وDio
- اختيار عناوين التوصيل على Google Maps مع تحديد العنوان تلقائيًا
- Hive يحفظ السلة والمفضلة على الجهاز

يقدّم Amira Al Nasser تجربة البوتيك على الجوال، من أول نظرة حتى التوصيل.''',
    colorHex: '#E91E63',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Google Maps',
      'Geolocation',
      'Geocoding',
      'Hive (local storage)',
      'GetStorage',
      'Localization',
      'Lottie animations',
      'Syncfusion date picker',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: false,
    order: 7,
  ),
  Project(
    id: 'bassant-academy',
    name: 'Bassant Academy',
    category: 'Learning',
    platform: 'Android & iOS',
    summary: 'Exam-prep academy app with video lessons, quizzes and live classes.',
    description: '''
Bassant Academy is an exam preparation app for students, with structured courses, video lessons, quizzes and live classes. It gives students a clear path through the material and gives teachers the tools to guide them.

Students can study anytime and anywhere, and see their progress improve lesson by lesson, while teachers keep an eye on how each student is doing.

For students:
- A wide range of structured courses and lessons
- Video lessons, quizzes and interactive exercises
- Track progress and achievements in real time
- Live classes and interactive sessions with teachers
- Flexible learning that fits around school

For teachers and trainers:
- Create and manage courses with ease
- Upload lessons, assignments and practice material
- Follow each student's performance and give feedback

Behind the scenes:
- Smooth in-app video playback
- Push notifications for new lessons and class reminders through Firebase
- One Flutter codebase for Android and iOS

Bassant Academy makes exam preparation personal, engaging and effective, helping every student reach their potential.''',
    summaryAr: 'تطبيق أكاديمية للتحضير للامتحانات بدروس فيديو واختبارات قصيرة وحصص مباشرة.',
    descriptionAr: '''
Bassant Academy تطبيق للتحضير للامتحانات، بدورات منظمة ودروس فيديو واختبارات قصيرة وحصص مباشرة. يمنح الطلاب مسارًا واضحًا خلال المنهج، ويمنح المعلمين الأدوات اللازمة لتوجيههم.

يذاكر الطلاب في أي وقت ومن أي مكان، ويرون تقدمهم يتحسن درسًا بعد درس، بينما يتابع المعلمون مستوى كل طالب.

للطلاب:
- مجموعة واسعة من الدورات والدروس المنظمة
- دروس فيديو واختبارات قصيرة وتمارين تفاعلية
- متابعة التقدم والإنجازات لحظة بلحظة
- حصص مباشرة وجلسات تفاعلية مع المعلمين
- تعلم مرن يتناسب مع مواعيد المدرسة

للمعلمين والمدربين:
- إنشاء الدورات وإدارتها بسهولة
- رفع الدروس والواجبات ومواد التدريب
- متابعة أداء كل طالب وتقديم الملاحظات

خلف الكواليس:
- تشغيل فيديو سلس داخل التطبيق
- إشعارات بالدروس الجديدة وتذكيرات الحصص عبر Firebase
- كود Flutter واحد لـ Android وiOS

تجعل Bassant Academy التحضير للامتحانات شخصيًا وممتعًا وفعالًا، وتساعد كل طالب على بلوغ إمكاناته.''',
    colorHex: '#8B5CF6',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Firebase Auth',
      'Push notifications (FCM)',
      'Firebase Crashlytics',
      'Firebase Analytics',
      'GetStorage',
      'Localization',
      'Lottie animations',
    ],
    inProgress: false,
    featured: false,
    order: 8,
  ),
  Project(
    id: 'theqqa-designers',
    name: 'Theqqa Designers',
    category: 'Shopping',
    platform: 'Android & iOS',
    summary: 'Marketplace for ordering logos, branding and marketing design.',
    description: '''
Theqqa Designers is a marketplace app for ordering design work. Businesses and individuals describe what they need, from a logo to a full brand identity or social media visuals, and get it designed by a team of professional designers.

It turns ordering design into a simple, trackable process instead of long email threads, so clients always know where their project stands.

For businesses and brands:
- Logo and brand identity design
- Marketing material such as flyers, brochures and posters
- Social media visuals made for engagement
- Website and app UI/UX design

For individuals:
- Personalised designs for events and occasions
- Digital artwork and illustrations
- Custom layouts for portfolios and personal branding

Ordering:
- Request a design and follow it through the app
- Notifications as your order moves forward

Theqqa Designers combines creativity with a client-first process, so every idea ends up as a visual that works.''',
    summaryAr: 'منصة لطلب الشعارات والهويات البصرية والتصاميم التسويقية.',
    descriptionAr: '''
Theqqa Designers تطبيق منصة لطلب أعمال التصميم. تصف الشركات والأفراد ما يحتاجونه، من شعار إلى هوية بصرية كاملة أو تصاميم لوسائل التواصل الاجتماعي، ويصممه لهم فريق من المصممين المحترفين.

يحوّل طلب التصميم إلى عملية بسيطة يمكن متابعتها بدل سلاسل الرسائل الطويلة، فيعرف العميل دائمًا أين وصل مشروعه.

للشركات والعلامات التجارية:
- تصميم الشعارات والهويات البصرية
- مواد تسويقية مثل المنشورات والكتيبات والملصقات
- تصاميم لوسائل التواصل الاجتماعي تجذب التفاعل
- تصميم واجهات وتجربة استخدام المواقع والتطبيقات

للأفراد:
- تصاميم مخصصة للمناسبات والفعاليات
- أعمال فنية ورسومات رقمية
- تصاميم مخصصة لملفات الأعمال والعلامة الشخصية

الطلب:
- اطلب تصميمًا وتابعه عبر التطبيق
- إشعارات مع كل تقدم في طلبك

يجمع Theqqa Designers بين الإبداع وعملية تضع العميل أولًا، لتتحول كل فكرة إلى تصميم ناجح.''',
    colorHex: '#EF4444',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Firebase Auth',
      'Push notifications (FCM)',
      'Firebase Dynamic Links',
      'Google Sign-In',
      'Sign in with Apple',
      'Video player',
      'Audio playback',
      'Voice recording',
      'PDF viewer',
      'GetStorage',
      'Localization',
      'In-app WebView',
      'Lottie animations',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: false,
    order: 9,
  ),
  Project(
    id: 'souq-el-medical',
    name: 'Souq El Medical',
    category: 'Health',
    platform: 'Android & iOS',
    summary: 'Medical supplies marketplace for clinics, pharmacies and patients.',
    description: '''
Souq El Medical is a marketplace for medical supplies, published on Huawei AppGallery. It connects clinics, pharmacies and individual patients with a wide catalogue of medical products and equipment, so they can find and order trusted supplies in a few taps.

Clinics use it to restock consumables quickly, while patients use it to buy personal devices and everyday health products without visiting several shops.

For clinics and healthcare providers:
- Order medical tools, equipment and consumables online
- A wide catalogue from trusted suppliers
- Fast delivery and easy re-ordering
- Track purchases and keep supplies under control

For patients and individuals:
- Buy personal medical devices and wellness products
- Pharmacy items and health essentials online
- Compare products and pick the best option
- A safe, convenient shopping experience

Behind the scenes:
- Built with Flutter and Provider, talking to the store's REST backend
- Push notifications for orders and offers through Firebase

Souq El Medical brings quality medical products closer to everyone who needs them.''',
    summaryAr: 'سوق للمستلزمات الطبية للعيادات والصيدليات والمرضى.',
    descriptionAr: '''
Souq El Medical سوق إلكتروني للمستلزمات الطبية، منشور على Huawei AppGallery. يربط العيادات والصيدليات والمرضى بكتالوج واسع من المنتجات والأجهزة الطبية، ليجدوا مستلزمات موثوقة ويطلبوها ببضع نقرات.

تستخدمه العيادات لتجديد المستهلكات بسرعة، ويستخدمه المرضى لشراء الأجهزة الشخصية ومنتجات الصحة اليومية دون التنقل بين عدة متاجر.

للعيادات ومقدمي الرعاية الصحية:
- اطلب الأدوات والأجهزة والمستهلكات الطبية عبر الإنترنت
- كتالوج واسع من موردين موثوقين
- توصيل سريع وإعادة طلب سهلة
- تابع المشتريات وتحكم في المخزون

للمرضى والأفراد:
- اشترِ الأجهزة الطبية الشخصية ومنتجات العناية
- منتجات الصيدلية والاحتياجات الصحية عبر الإنترنت
- قارن المنتجات واختر الأفضل
- تجربة تسوق آمنة ومريحة

خلف الكواليس:
- مبني بـ Flutter وProvider ومتصل بخادم المتجر عبر واجهات REST
- إشعارات بالطلبات والعروض عبر Firebase

يقرّب Souq El Medical المنتجات الطبية عالية الجودة من كل من يحتاجها.''',
    colorHex: '#10B981',
    links: ['https://appgallery.huawei.com/app/C105718623'],
    techStack: [
      'Flutter',
      'Dart',
      'Provider',
      'HTTP (REST)',
      'Push notifications (FCM)',
      'Firebase Crashlytics',
      'Google Sign-In',
      'Facebook Login',
      'Place picker',
      'Localization',
      'In-app WebView',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: true,
    order: 10,
  ),
  Project(
    id: 'jaber-hospital',
    name: 'Jaber Hospital',
    category: 'Health',
    platform: 'Android & iOS',
    summary: 'Patient app for booking doctors, lab results and visit reminders.',
    description: '''
Jaber Hospital is a patient app for a hospital. Patients book doctor appointments, get their lab results and receive reminders, without calling the front desk or waiting in line.

It is designed to make every step of a hospital visit easier, before, during and after the appointment.

For patients:
- Book doctor appointments in a few taps
- View medical records and prescriptions securely
- Receive lab results and reports online
- Reminders for visits, medication and follow-ups

For the hospital:
- Manage appointments and doctors' schedules
- Patient history available when it is needed
- Secure communication with patients
- Smoother day-to-day workflows

Behind the scenes:
- Connected to the hospital's system through a secure API
- Push notifications for appointments and results

Jaber Hospital brings personal, efficient care to the patient's phone.''',
    summaryAr: 'تطبيق للمرضى لحجز الأطباء ونتائج التحاليل وتذكيرات الزيارات.',
    descriptionAr: '''
Jaber Hospital تطبيق مرضى لمستشفى. يحجز المرضى مواعيد الأطباء، ويستلمون نتائج التحاليل، ويتلقون التذكيرات، دون الاتصال بالاستقبال أو الانتظار في الطابور.

صُمم لتسهيل كل خطوة في زيارة المستشفى، قبل الموعد وخلاله وبعده.

للمرضى:
- احجز مواعيد الأطباء ببضع نقرات
- اطّلع على سجلاتك الطبية ووصفاتك بأمان
- استلم نتائج التحاليل والتقارير عبر الإنترنت
- تذكيرات بالزيارات والأدوية والمتابعات

للمستشفى:
- إدارة المواعيد وجداول الأطباء
- تاريخ المريض متاح عند الحاجة
- تواصل آمن مع المرضى
- سير عمل يومي أكثر سلاسة

خلف الكواليس:
- متصل بنظام المستشفى عبر واجهة برمجية آمنة
- إشعارات بالمواعيد والنتائج

يقدّم Jaber Hospital رعاية شخصية وفعالة على جوال المريض.''',
    colorHex: '#DC2626',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'Bloc',
      'Dio',
      'Push notifications (FCM)',
      'Local notifications',
      'Google Maps',
      'Google Places',
      'Geolocation',
      'Geocoding',
      'Open in maps',
      'Video player',
      'SQLite (sqflite)',
      'Localization',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: false,
    order: 11,
  ),
  Project(
    id: 'house-menu',
    name: 'House Menu',
    category: 'Business tools',
    platform: 'Android & iOS',
    summary: 'Digital menus for restaurants and cafés that update instantly.',
    description: '''
House Menu is a digital menu platform for restaurants and cafés. Diners browse the menu on their phones, with photos, descriptions and prices, while the restaurant updates items and offers instantly without reprinting anything.

It gives restaurants a modern, contactless menu and gives diners a better way to choose what to order.

For restaurants and cafés:
- Create a digital menu with images and details
- Update prices, items and offers instantly
- Cut printing costs with a fully digital menu
- A modern touch that improves the customer experience

For diners:
- Browse the menu anytime from your phone
- Photos, descriptions and prices for every dish
- Discover offers and recommendations
- A smooth, contactless ordering experience

Behind the scenes:
- Push notifications for offers and updates
- One Flutter app for Android and iOS

With House Menu, dining becomes simpler and more engaging, whether at home or in the restaurant.''',
    summaryAr: 'قوائم طعام رقمية للمطاعم والمقاهي تتحدث فورًا.',
    descriptionAr: '''
House Menu منصة قوائم طعام رقمية للمطاعم والمقاهي. يتصفح الزبائن القائمة على جوالاتهم بالصور والأوصاف والأسعار، بينما يحدّث المطعم الأصناف والعروض فورًا دون إعادة طباعة أي شيء.

يمنح المطاعم قائمة حديثة دون تلامس، ويمنح الزبائن طريقة أفضل لاختيار طلبهم.

للمطاعم والمقاهي:
- أنشئ قائمة رقمية بالصور والتفاصيل
- حدّث الأسعار والأصناف والعروض فورًا
- وفّر تكاليف الطباعة بقائمة رقمية بالكامل
- لمسة عصرية تحسّن تجربة الزبائن

للزبائن:
- تصفح القائمة في أي وقت من جوالك
- صور وأوصاف وأسعار لكل طبق
- اكتشف العروض والاقتراحات
- تجربة طلب سلسة دون تلامس

خلف الكواليس:
- إشعارات بالعروض والتحديثات
- تطبيق Flutter واحد لـ Android وiOS

مع House Menu يصبح تناول الطعام أبسط وأمتع، في البيت أو في المطعم.''',
    colorHex: '#FF5722',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Push notifications (FCM)',
      'Geolocation',
      'Geocoding',
      'GetStorage',
      'Lottie animations',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: false,
    order: 12,
  ),
  Project(
    id: 'gram-dahab',
    name: 'Gram Dahab',
    category: 'Other',
    platform: 'Android & iOS',
    summary: 'Buy, sell and save in gold at live market prices.',
    description: '''
Gram Dahab is an app for buying, selling and saving in gold at live market prices. It makes gold accessible to everyone, from traders following the market closely to savers who want to put aside a few grams at a time.

Prices update in real time, and users are notified when the market moves, so they can act at the right moment.

For investors and traders:
- Buy and sell gold instantly at live market prices
- Follow gold rates in real time
- Manage your holdings with clear insights
- Safe and secure transactions

For everyday savers:
- Start saving in gold with small amounts, by the gram
- Convert savings into physical gold when needed
- Instant notifications on price changes
- Trade anytime, anywhere from your phone

Behind the scenes:
- Push notifications through Firebase
- One Flutter app for Android and iOS

With Gram Dahab, gold is no longer only a luxury. It is an investment anyone can start.''',
    summaryAr: 'اشترِ الذهب وبِعه وادّخر فيه بأسعار السوق المباشرة.',
    descriptionAr: '''
Gram Dahab تطبيق لشراء الذهب وبيعه والادخار فيه بأسعار السوق المباشرة. يجعل الذهب في متناول الجميع، من المتداولين الذين يتابعون السوق عن قرب إلى المدخرين الذين يريدون جمع بضعة جرامات في كل مرة.

تتحدث الأسعار لحظة بلحظة، ويُنبَّه المستخدمون عند تحرك السوق ليتصرفوا في الوقت المناسب.

للمستثمرين والمتداولين:
- اشترِ الذهب وبِعه فورًا بأسعار السوق المباشرة
- تابع أسعار الذهب لحظة بلحظة
- أدِر ممتلكاتك برؤية واضحة
- معاملات آمنة ومحمية

للمدخرين:
- ابدأ الادخار في الذهب بمبالغ صغيرة، بالجرام
- حوّل مدخراتك إلى ذهب فعلي عند الحاجة
- إشعارات فورية بتغير الأسعار
- تداول في أي وقت ومن أي مكان من جوالك

خلف الكواليس:
- إشعارات عبر Firebase
- تطبيق Flutter واحد لـ Android وiOS

مع Gram Dahab لم يعد الذهب رفاهية فقط، بل استثمار يمكن لأي شخص أن يبدأه.''',
    colorHex: '#F59E0B',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Firebase Auth',
      'Push notifications (FCM)',
      'Firebase Crashlytics',
      'Firebase Analytics',
      'GetStorage',
      'Localization',
      'In-app WebView',
      'Lottie animations',
      'Syncfusion date picker',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: false,
    order: 13,
  ),
  Project(
    id: 'castle',
    name: 'Castle',
    category: 'Business tools',
    platform: 'Android & iOS',
    summary: 'Mobile CRM for a property developer\'s sales and field teams.',
    description: '''
Castle is the mobile CRM for Cred Developments, a major real estate developer in Egypt's New Administrative Capital, live on Google Play and the App Store. Together with Masr El Maqassa, the company built the Castle Landmark residential project in the capital's R7 zone, and the app supports the sales team selling it.

It brings leads, clients, visits and deals into one place on the phone, so sales and field teams can follow up quickly and managers can see the whole pipeline.

For sales and field teams:
- Access customer data anytime, anywhere
- Log visits, calls and interactions as they happen
- Instant notifications for tasks and deadlines
- Mobile-first tools for working on the go

For management:
- Organise leads, clients and accounts
- Follow the sales pipeline and deal progress in real time
- Automated tasks, reminders and follow-ups
- Detailed reports for better decisions

Behind the scenes:
- Push notifications through Firebase
- One Flutter app for Android and iOS, maintained through many releases

Castle CRM saves the sales team time and helps them give every buyer a better experience.''',
    summaryAr: 'نظام CRM على الجوال لفرق المبيعات والميدان لدى مطوّر عقاري.',
    descriptionAr: '''
Castle هو نظام CRM على الجوال لشركة Cred Developments، أحد كبار المطورين العقاريين في العاصمة الإدارية الجديدة بمصر، ومتاح على Google Play وApp Store. بنت الشركة بالشراكة مع مصر المقاصة مشروع Castle Landmark السكني في منطقة R7 بالعاصمة، ويدعم التطبيق فريق المبيعات الذي يسوّقه.

يجمع العملاء المحتملين والعملاء والزيارات والصفقات في مكان واحد على الجوال، فتتابع فرق المبيعات والميدان بسرعة ويرى المديرون مسار المبيعات كاملًا.

لفرق المبيعات والميدان:
- الوصول إلى بيانات العملاء في أي وقت ومن أي مكان
- تسجيل الزيارات والمكالمات والتفاعلات فور حدوثها
- إشعارات فورية بالمهام والمواعيد النهائية
- أدوات مصممة للجوال للعمل أثناء التنقل

للإدارة:
- تنظيم العملاء المحتملين والعملاء والحسابات
- متابعة مسار المبيعات وتقدم الصفقات لحظة بلحظة
- مهام وتذكيرات ومتابعات تلقائية
- تقارير مفصلة لقرارات أفضل

خلف الكواليس:
- إشعارات عبر Firebase
- تطبيق Flutter واحد لـ Android وiOS، تمت صيانته عبر إصدارات كثيرة

يوفر Castle CRM وقت فريق المبيعات ويساعده على تقديم تجربة أفضل لكل مشترٍ.''',
    colorHex: '#06B6D4',
    links: [
      'https://play.google.com/store/apps/details?id=com.castle_developments.erp',
      'https://apps.apple.com/eg/app/cred-developments/id1542969305',
    ],
    screenshots: [
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource112/v4/0f/ab/c2/0fabc29e-979a-4104-b879-a728a9f9368b/ea817fbb-6cd2-408f-8e8b-45bf1c833918_1.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource122/v4/50/a3/9a/50a39af1-c8d5-340c-7a93-5637f996a640/6273b07d-45bd-4b70-90bf-ebfaf4297da4_2.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource112/v4/52/8c/08/528c084f-c99e-5684-4730-bf69bad6cfe8/ee28e35b-03be-430e-bff3-b36e550e9f7c_3.jpg/600x0w.jpg',
      'https://is1-ssl.mzstatic.com/image/thumb/PurpleSource122/v4/19/8d/63/198d63e6-abeb-632f-d476-aa68a9b92be7/eb9097fe-117c-41e9-be5e-b18a70eaf139_4.jpg/600x0w.jpg',
    ],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Push notifications'],
    inProgress: false,
    featured: true,
    order: 14,
  ),
  Project(
    id: 'sokia',
    name: 'Sokia',
    category: 'Other',
    platform: 'Android & iOS',
    summary: 'Donations to mosques and charity projects, with a full giving history.',
    description: '''
Sokia is a charity app for donating to mosques and charitable projects. In a few taps, donors can support mosque construction and maintenance, community services and ongoing causes, and see exactly where their money went.

Transparency is at its heart: every donation is recorded, and charities can share updates so donors stay connected to the projects they support.

For donors:
- Donate instantly and securely through the app
- Support mosque construction, renovation and services
- Choose one-time or recurring donations
- A full history of your donations and contributions

For mosques and charities:
- Receive donations directly and transparently
- Share campaigns, updates and community needs
- Build trust with clear reporting and receipts
- Reach a wider base of supporters

Behind the scenes:
- Secure online payments
- Firebase for data and notifications

With Sokia, giving is simple, transparent and makes sure every donation reaches where it matters most.''',
    summaryAr: 'تبرعات للمساجد والمشاريع الخيرية مع سجل كامل للعطاء.',
    descriptionAr: '''
Sokia تطبيق خيري للتبرع للمساجد والمشاريع الخيرية. ببضع نقرات يدعم المتبرعون بناء المساجد وصيانتها والخدمات المجتمعية والقضايا المستمرة، ويعرفون بالضبط أين ذهبت أموالهم.

الشفافية في قلب التطبيق: كل تبرع مسجّل، ويمكن للجهات الخيرية مشاركة التحديثات ليبقى المتبرعون على صلة بالمشاريع التي يدعمونها.

للمتبرعين:
- تبرع فورًا وبأمان عبر التطبيق
- ادعم بناء المساجد وترميمها وخدماتها
- اختر تبرعًا لمرة واحدة أو تبرعًا متكررًا
- سجل كامل لتبرعاتك ومساهماتك

للمساجد والجهات الخيرية:
- استقبل التبرعات مباشرة وبشفافية
- شارك الحملات والتحديثات واحتياجات المجتمع
- ابنِ الثقة بتقارير وإيصالات واضحة
- صِل إلى قاعدة أوسع من الداعمين

خلف الكواليس:
- مدفوعات آمنة عبر الإنترنت
- Firebase للبيانات والإشعارات

مع Sokia يصبح العطاء بسيطًا وشفافًا، ويصل كل تبرع إلى حيث يُحدث الفرق.''',
    colorHex: '#9333EA',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Firebase Auth',
      'Push notifications (FCM)',
      'Google Sign-In',
      'Sign in with Apple',
      'Facebook Login',
      'Twitter Login',
      'Google Maps',
      'Geolocation',
      'Video player',
      'GetStorage',
      'Localization',
      'Emoji picker',
      'Lottie animations',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: false,
    order: 15,
  ),
  Project(
    id: 'koragoal',
    name: 'KoraGoal',
    category: 'TV & media',
    platform: 'Android (native)',
    summary: 'Football news, live scores and highlights, built natively for Android.',
    description: '''
KoraGoal is a football app for fans, built natively for Android in Kotlin. It brings the latest news, live scores, match updates and highlights together, so fans can follow their teams, leagues and players in one place.

From the Champions League to local leagues and international tournaments, it keeps fans up to date the moment something happens on the pitch.

For fans:
- Live scores and real-time match commentary
- Instant notifications for goals, cards and results
- The latest news, articles and analysis
- Highlights, interviews and exclusive videos
- A personal feed built around your favourite clubs and leagues

Behind the scenes:
- Native Android app written in Kotlin
- Match data and news from sports APIs
- Push notifications for live events
- Supported by in-app ads through Google Mobile Ads

KoraGoal keeps football fans ahead of the game with fast, reliable and engaging coverage.''',
    summaryAr: 'أخبار كرة القدم والنتائج المباشرة والملخصات، مبني بلغة Android الأصلية.',
    descriptionAr: '''
KoraGoal تطبيق كرة قدم للمشجعين، مبني بشكل أصلي لـ Android بلغة Kotlin. يجمع آخر الأخبار والنتائج المباشرة وتحديثات المباريات والملخصات، ليتابع المشجعون فرقهم ودورياتهم ولاعبيهم في مكان واحد.

من دوري أبطال أوروبا إلى الدوريات المحلية والبطولات الدولية، يبقي المشجعين على اطلاع لحظة حدوث أي شيء في الملعب.

للمشجعين:
- نتائج مباشرة وتعليق على المباريات لحظة بلحظة
- إشعارات فورية بالأهداف والبطاقات والنتائج
- آخر الأخبار والمقالات والتحليلات
- ملخصات ومقابلات وفيديوهات حصرية
- محتوى مخصص يدور حول أنديتك ودورياتك المفضلة

خلف الكواليس:
- تطبيق Android أصلي مكتوب بلغة Kotlin
- بيانات المباريات والأخبار من واجهات برمجية رياضية
- إشعارات بالأحداث المباشرة
- مدعوم بإعلانات داخل التطبيق عبر Google Mobile Ads

يبقي KoraGoal مشجعي كرة القدم في المقدمة بتغطية سريعة وموثوقة وممتعة.''',
    colorHex: '#16A34A',
    techStack: [
      'Kotlin',
      'Android SDK',
      'Kotlin Coroutines',
      'Jetpack Navigation',
      'MVVM (ViewModel)',
      'Room',
      'Retrofit',
      'Moshi',
      'OkHttp',
      'Glide',
      'Push notifications (FCM)',
      'Google Mobile Ads',
      'Google Sign-In',
      'Lottie animations',
    ],
    inProgress: false,
    featured: false,
    order: 16,
  ),
  Project(
    id: 'chatapp',
    name: 'ChatApp',
    category: 'Other',
    platform: 'Android & iOS',
    summary: 'Real-time one-to-one and group chat with photos, video and files.',
    description: '''
ChatApp is a real-time messaging app with one-to-one and group chats. Users sign in, start conversations and share photos, videos and files, with messages delivered instantly across Android and iOS.

It covers the features people expect from a modern messenger, built on Firebase so conversations stay in sync on every device.

Messaging:
- Real-time one-to-one and group chats
- Share images, videos and files instantly
- Online status and typing indicators
- Push notifications for new messages

Accounts and data:
- Secure sign-in with Firebase Authentication
- Chat history stored in Cloud Firestore
- Media stored in Firebase Storage

Behind the scenes:
- One Flutter codebase for Android and iOS
- GetX for state management and navigation
- Firebase Cloud Messaging for notifications

ChatApp shows how quickly a complete, real-time messenger can be built with Flutter and Firebase.''',
    summaryAr: 'محادثات فورية فردية وجماعية مع الصور والفيديو والملفات.',
    descriptionAr: '''
ChatApp تطبيق مراسلة فورية بمحادثات فردية وجماعية. يسجل المستخدمون الدخول ويبدؤون المحادثات ويشاركون الصور والفيديوهات والملفات، وتصل الرسائل فورًا على Android وiOS.

يغطي المزايا التي يتوقعها الناس من أي تطبيق مراسلة حديث، ومبني على Firebase لتبقى المحادثات متزامنة على كل جهاز.

المراسلة:
- محادثات فورية فردية وجماعية
- شارك الصور والفيديوهات والملفات فورًا
- حالة الاتصال ومؤشر الكتابة
- إشعارات بالرسائل الجديدة

الحسابات والبيانات:
- تسجيل دخول آمن عبر Firebase Authentication
- سجل المحادثات محفوظ في Cloud Firestore
- الوسائط محفوظة في Firebase Storage

خلف الكواليس:
- كود Flutter واحد لـ Android وiOS
- GetX لإدارة الحالة والتنقل
- Firebase Cloud Messaging للإشعارات

يوضح ChatApp مدى السرعة التي يمكن بها بناء تطبيق مراسلة فورية متكامل بـ Flutter وFirebase.''',
    colorHex: '#3F51B5',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Firebase Auth',
      'Cloud Firestore',
      'Firebase Storage',
      'Push notifications (FCM)',
      'Local notifications',
      'Video player',
      'Audio playback',
      'GetStorage',
      'In-app translation',
      'Emoji picker',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: false,
    order: 17,
  ),
  Project(
    id: 'terastore',
    name: 'TeraStore',
    category: 'Shopping',
    platform: 'Android & iOS',
    summary: 'Complete shopping app: search, cart, wishlist, checkout and tracking.',
    description: '''
TeraStore is a complete online shopping app, from browsing to delivery. Shoppers search and filter products, keep a wishlist, check out securely and track their orders in real time.

It covers the full e-commerce journey in one app, on both Android and iOS.

Browsing:
- Product categories, filters and search
- Rich product pages with photos and details
- A wishlist to save products for later

Cart and checkout:
- A shopping cart that keeps your items
- Several payment methods with secure checkout

After the order:
- Order tracking with real-time status updates
- Push notifications for offers and order updates

Behind the scenes:
- One Flutter codebase for Android and iOS
- Connected to the store's backend through REST APIs
- Firebase for notifications

TeraStore gives a shop everything it needs to sell online with a polished mobile experience.''',
    summaryAr: 'تطبيق تسوق متكامل: بحث وسلة ومفضلة ودفع وتتبع.',
    descriptionAr: '''
TeraStore تطبيق تسوق إلكتروني متكامل، من التصفح حتى التوصيل. يبحث المتسوقون في المنتجات ويصفّونها، ويحتفظون بقائمة مفضلة، ويدفعون بأمان، ويتتبعون طلباتهم لحظة بلحظة.

يغطي رحلة التجارة الإلكترونية كاملة في تطبيق واحد، على Android وiOS.

التصفح:
- فئات المنتجات والتصفية والبحث
- صفحات منتجات غنية بالصور والتفاصيل
- قائمة مفضلة لحفظ المنتجات لوقت لاحق

السلة والدفع:
- سلة تسوق تحتفظ بمنتجاتك
- عدة وسائل دفع مع عملية دفع آمنة

بعد الطلب:
- تتبع الطلب مع تحديثات الحالة لحظة بلحظة
- إشعارات بالعروض وتحديثات الطلبات

خلف الكواليس:
- كود Flutter واحد لـ Android وiOS
- متصل بخادم المتجر عبر واجهات REST
- Firebase للإشعارات

يمنح TeraStore المتجر كل ما يحتاجه للبيع عبر الإنترنت بتجربة جوال مصقولة.''',
    colorHex: '#009688',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Chopper',
      'Firebase Auth',
      'Push notifications (FCM)',
      'Local notifications',
      'Google Sign-In',
      'Facebook Login',
      'GetStorage',
      'Localization',
      'Lottie animations',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: false,
    order: 18,
  ),
  Project(
    id: 'molk',
    name: 'Molk',
    category: 'Shopping',
    platform: 'Android & iOS',
    summary: 'Family shopping app for clothing and everyday essentials.',
    description: '''
Molk is a family shopping app for clothing and everyday essentials. It brings fashion and daily products for men, women and kids together in one place, so the whole family can shop in a single app.

Shoppers find the latest trends, seasonal collections and offers, pay securely and follow their orders until delivery.

Shopping:
- The latest fashion trends and daily essentials
- Clothing, accessories and lifestyle products for all ages
- Exclusive offers, discounts and seasonal collections
- A user-friendly design for smooth browsing

Orders and trust:
- Secure payments and fast delivery
- Track orders and manage returns
- Verified sellers and trusted quality

Behind the scenes:
- Payment gateway integration
- Firebase for data and notifications
- One Flutter app for Android and iOS

With Molk, shopping for the whole family becomes faster, easier and more enjoyable.''',
    summaryAr: 'تطبيق تسوق عائلي للملابس والاحتياجات اليومية.',
    descriptionAr: '''
Molk تطبيق تسوق عائلي للملابس والاحتياجات اليومية. يجمع الأزياء والمنتجات اليومية للرجال والنساء والأطفال في مكان واحد، لتتسوق العائلة كلها من تطبيق واحد.

يجد المتسوقون أحدث الصيحات والمجموعات الموسمية والعروض، ويدفعون بأمان، ويتابعون طلباتهم حتى التوصيل.

التسوق:
- أحدث صيحات الموضة والاحتياجات اليومية
- ملابس وإكسسوارات ومنتجات أسلوب حياة لجميع الأعمار
- عروض حصرية وخصومات ومجموعات موسمية
- تصميم سهل الاستخدام لتصفح سلس

الطلبات والثقة:
- مدفوعات آمنة وتوصيل سريع
- تتبع الطلبات وإدارة المرتجعات
- بائعون موثقون وجودة موثوقة

خلف الكواليس:
- ربط بوابة الدفع
- Firebase للبيانات والإشعارات
- تطبيق Flutter واحد لـ Android وiOS

مع Molk يصبح التسوق للعائلة كلها أسرع وأسهل وأمتع.''',
    colorHex: '#EAB308',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Firebase Auth',
      'Push notifications (FCM)',
      'Firebase Dynamic Links',
      'Google Sign-In',
      'Sign in with Apple',
      'Facebook Login',
      'Twitter Login',
      'Google Maps',
      'Geolocation',
      'Geocoding',
      'Video player',
      'YouTube player',
      'GetStorage',
      'Lottie animations',
      'Camera & gallery',
    ],
    inProgress: false,
    featured: false,
    order: 19,
  ),
  Project(
    id: 'cezma-for-android',
    name: 'Cezma for Android',
    category: 'Shopping',
    platform: 'Android (native)',
    summary: 'Multi-vendor marketplace with vendor dashboards, built natively for Android.',
    description: '''
Cezma for Android is the native Android version of the Cezma multi-vendor marketplace, written in Kotlin. Buyers shop from many sellers in one app, and every vendor gets their own dashboard to run their store.

It was built natively in Kotlin for the best performance on Android devices.

For buyers:
- Products from many sellers in one marketplace
- Customer reviews and ratings for products and vendors
- Secure payments with several gateway options
- Real-time delivery and shipment tracking

For vendors:
- A personal dashboard for products and orders
- Manage listings, stock and incoming orders

Behind the scenes:
- Native Kotlin app on the Android SDK
- MVVM with Jetpack Navigation, Retrofit and Moshi for the API
- Push notifications for offers, discounts and order updates

Cezma for Android brings a full marketplace to Android with native speed.''',
    summaryAr: 'سوق متعدد البائعين بلوحات تحكم للبائعين، مبني بشكل أصلي لـ Android.',
    descriptionAr: '''
Cezma for Android هو نسخة Android الأصلية من سوق Cezma متعدد البائعين، مكتوبة بلغة Kotlin. يتسوق المشترون من بائعين كثيرين في تطبيق واحد، ويحصل كل بائع على لوحة تحكم خاصة لإدارة متجره.

بُني بشكل أصلي بلغة Kotlin لأفضل أداء على أجهزة Android.

للمشترين:
- منتجات من بائعين كثيرين في سوق واحد
- مراجعات وتقييمات العملاء للمنتجات والبائعين
- مدفوعات آمنة بعدة خيارات لبوابات الدفع
- تتبع التوصيل والشحنات لحظة بلحظة

للبائعين:
- لوحة تحكم شخصية للمنتجات والطلبات
- إدارة المنتجات المعروضة والمخزون والطلبات الواردة

خلف الكواليس:
- تطبيق Kotlin أصلي على Android SDK
- MVVM مع Jetpack Navigation وRetrofit وMoshi للواجهات البرمجية
- إشعارات بالعروض والخصومات وتحديثات الطلبات

يقدّم Cezma for Android سوقًا متكاملًا على Android بسرعة التطبيقات الأصلية.''',
    colorHex: '#4CAF50',
    links: [],
    techStack: [
      'Kotlin',
      'Android SDK',
      'Jetpack Navigation',
      'MVVM (ViewModel)',
      'Retrofit',
      'Moshi',
      'OkHttp',
      'Glide',
      'ExoPlayer',
      'Push notifications (FCM)',
      'Lottie animations',
    ],
    inProgress: false,
    featured: false,
    order: 20,
  ),
  Project(
    id: 'rz',
    name: 'RZ',
    category: 'Bookings',
    platform: 'Android (native)',
    summary: 'Book parties, events and hotel stays, built natively for Android.',
    description: '''
RZ is a booking app for parties, events and hotel stays, built natively for Android in Kotlin. Users discover what is on, check availability, book and pay, and get digital tickets straight to their phone.

It brings nights out and stays away into one app, with reviews to help choose.

Events and parties:
- Discover and book parties and events
- Secure digital tickets
- Notifications for upcoming events and special offers

Hotels:
- Hotel reservations with real-time availability
- Reviews and ratings for hotels and events

Booking and payment:
- Several payment options for a smooth checkout

Behind the scenes:
- Native Kotlin app on the Android SDK
- Retrofit for the API and ObjectBox for fast local storage
- Firebase push notifications

RZ makes planning a night out or a stay away quick and simple.''',
    summaryAr: 'احجز الحفلات والفعاليات والإقامة الفندقية، مبني بشكل أصلي لـ Android.',
    descriptionAr: '''
RZ تطبيق لحجز الحفلات والفعاليات والإقامة الفندقية، مبني بشكل أصلي لـ Android بلغة Kotlin. يكتشف المستخدمون ما يجري، ويتحققون من التوفر، ويحجزون ويدفعون، وتصلهم تذاكر رقمية مباشرة على جوالاتهم.

يجمع السهرات والإقامات في تطبيق واحد، مع تقييمات تساعد على الاختيار.

الفعاليات والحفلات:
- اكتشف الحفلات والفعاليات واحجزها
- تذاكر رقمية آمنة
- إشعارات بالفعاليات القادمة والعروض الخاصة

الفنادق:
- حجوزات فندقية مع التوفر لحظة بلحظة
- مراجعات وتقييمات للفنادق والفعاليات

الحجز والدفع:
- عدة خيارات دفع لعملية دفع سلسة

خلف الكواليس:
- تطبيق Kotlin أصلي على Android SDK
- Retrofit للواجهات البرمجية وObjectBox لتخزين محلي سريع
- إشعارات عبر Firebase

يجعل RZ التخطيط لسهرة أو إقامة خارج المنزل سريعًا وبسيطًا.''',
    colorHex: '#9C27B0',
    links: [],
    techStack: [
      'Kotlin',
      'Android SDK',
      'Kotlin Coroutines',
      'MVVM (ViewModel)',
      'ObjectBox',
      'Retrofit',
      'Moshi',
      'OkHttp',
      'Glide',
      'Push notifications (FCM)',
      'Firebase Crashlytics',
      'Lottie animations',
      'ButterKnife',
    ],
    inProgress: false,
    featured: false,
    order: 21,
  ),
  Project(
    id: 'galaxyreceiver',
    name: 'GalaxyReceiver',
    category: 'TV & media',
    platform: 'Android TV',
    summary: 'Android TV streaming app that also receives media cast from phones.',
    description: '''
GalaxyReceiver is an Android TV app for streaming movies, series and live content, which can also receive videos sent from phones. It works together with a companion phone app, GalaxySender, so the TV becomes a hub for both online streaming and the videos people pick on their phones.

Everything is designed for the big screen and the TV remote.

Watching:
- Movies, series and live content on Android TV
- Live streaming with minimal delay
- An interface designed for the TV remote

Casting:
- Send videos from a phone to the TV with the companion app, GalaxySender
- Search YouTube and build playlists on the phone, then play them on the big screen
- The TV picks up what the phone sends instantly, through Firebase Realtime Database

Behind the scenes:
- Native Kotlin apps for Android TV and for phones
- A YouTube player for smooth playback on the TV
- Retrofit for the content API, with Firebase Storage and Remote Config

GalaxyReceiver gives any Android TV a smooth streaming experience and a simple way to share from the phone.''',
    summaryAr: 'تطبيق بث لـ Android TV يستقبل أيضًا الوسائط المرسلة من الجوالات.',
    descriptionAr: '''
GalaxyReceiver تطبيق لـ Android TV لبث الأفلام والمسلسلات والمحتوى المباشر، ويستطيع أيضًا استقبال الفيديوهات المرسلة من الجوالات. يعمل مع تطبيق مرافق على الجوال هو GalaxySender، فيصبح التلفاز مركزًا للبث عبر الإنترنت وللفيديوهات التي يختارها الناس على جوالاتهم.

كل شيء مصمم للشاشة الكبيرة ولجهاز التحكم عن بعد.

المشاهدة:
- أفلام ومسلسلات ومحتوى مباشر على Android TV
- بث مباشر بأقل تأخير
- واجهة مصممة لجهاز التحكم عن بعد

الإرسال إلى التلفاز:
- أرسل الفيديوهات من الجوال إلى التلفاز عبر التطبيق المرافق GalaxySender
- ابحث في YouTube وأنشئ قوائم تشغيل على الجوال، ثم شغّلها على الشاشة الكبيرة
- يستقبل التلفاز ما يرسله الجوال فورًا عبر Firebase Realtime Database

خلف الكواليس:
- تطبيقات Kotlin أصلية لـ Android TV وللجوالات
- مشغّل YouTube لتشغيل سلس على التلفاز
- Retrofit لواجهة المحتوى، مع Firebase Storage وRemote Config

يمنح GalaxyReceiver أي جهاز Android TV تجربة بث سلسة وطريقة بسيطة للمشاركة من الجوال.''',
    colorHex: '#3F51B5',
    links: [],
    techStack: [
      'Kotlin',
      'Android SDK',
      'MVVM (ViewModel)',
      'Retrofit',
      'Moshi',
      'OkHttp',
      'Glide',
      'YouTube player',
      'YouTube extractor',
      'Firebase Realtime Database',
      'Firebase Storage',
      'Firebase Remote Config',
    ],
    inProgress: false,
    featured: false,
    order: 22,
  ),
  Project(
    id: 'bubble',
    name: 'Bubble',
    category: 'Maps & mobility',
    platform: 'Android (native)',
    summary: 'Delivery app with live routes and a driver mode, built natively for Android.',
    description: '''
Bubble is a delivery app with live tracking and a driver mode, built natively for Android in Kotlin. Customers place and pay for orders and watch them on the map, while drivers handle pickups and drop-offs in the same app.

It is built for fast, reliable deliveries, with every order visible in real time from pickup to the door.

For customers:
- Place orders and follow them in real time
- Live delivery routes on Google Maps
- Several payment methods for a flexible checkout
- Notifications for order updates and delivery status

For drivers:
- A driver mode for pickups and drop-offs
- Routes to each stop on the map

Behind the scenes:
- Native Kotlin app on the Android SDK
- MVVM with Jetpack Navigation, Retrofit and Moshi for the API
- Firebase push notifications

Bubble keeps customers, drivers and orders connected from the first tap to delivery.''',
    summaryAr: 'تطبيق توصيل بمسارات مباشرة ووضع للسائقين، مبني بشكل أصلي لـ Android.',
    descriptionAr: '''
Bubble تطبيق توصيل بتتبع مباشر ووضع للسائقين، مبني بشكل أصلي لـ Android بلغة Kotlin. يضع العملاء طلباتهم ويدفعون ثمنها ويتابعونها على الخريطة، بينما يتولى السائقون الاستلام والتسليم في التطبيق نفسه.

مصمم لتوصيل سريع وموثوق، مع رؤية كل طلب لحظة بلحظة من الاستلام حتى الباب.

للعملاء:
- ضع طلباتك وتابعها لحظة بلحظة
- مسارات التوصيل مباشرة على Google Maps
- عدة وسائل دفع لعملية دفع مرنة
- إشعارات بتحديثات الطلب وحالة التوصيل

للسائقين:
- وضع للسائق لعمليات الاستلام والتسليم
- مسارات إلى كل محطة على الخريطة

خلف الكواليس:
- تطبيق Kotlin أصلي على Android SDK
- MVVM مع Jetpack Navigation وRetrofit وMoshi للواجهات البرمجية
- إشعارات عبر Firebase

يبقي Bubble العملاء والسائقين والطلبات على اتصال من أول نقرة حتى التوصيل.''',
    colorHex: '#FF9800',
    links: [],
    techStack: [
      'Kotlin',
      'Android SDK',
      'Jetpack Navigation',
      'MVVM (ViewModel)',
      'Retrofit',
      'Moshi',
      'OkHttp',
      'Glide',
      'Google Maps',
      'Lottie animations',
    ],
    inProgress: false,
    featured: false,
    order: 23,
  ),
  Project(
    id: 'kids-app',
    name: 'Kids App',
    category: 'TV & media',
    platform: 'Android (native)',
    summary: 'Safe, filtered videos for children with parental controls.',
    description: '''
Kids App is a safe video app for children, built natively for Android in Kotlin. It shows curated YouTube videos suitable for kids, with filtering and parental controls so parents can relax while their children watch.

The interface is colourful and playful, designed so young children can find their way around without help.

For children:
- Curated, age-appropriate YouTube videos
- A colourful, playful interface made for small hands
- Smooth video playback

For parents:
- Smart content filtering for age-appropriate media
- Parental controls for safe use

Behind the scenes:
- Native Kotlin app on the Android SDK
- A YouTube player for curated content
- Room keeps favourites on the device, with Retrofit and Firebase for app services

Kids App gives children fun entertainment and gives parents peace of mind.''',
    summaryAr: 'فيديوهات آمنة ومفلترة للأطفال مع رقابة أبوية.',
    descriptionAr: '''
Kids App تطبيق فيديو آمن للأطفال، مبني بشكل أصلي لـ Android بلغة Kotlin. يعرض فيديوهات YouTube مختارة تناسب الأطفال، مع تصفية ورقابة أبوية ليطمئن الآباء أثناء مشاهدة أطفالهم.

الواجهة ملونة ومرحة، مصممة ليتنقل فيها الأطفال الصغار دون مساعدة.

للأطفال:
- فيديوهات YouTube مختارة ومناسبة لأعمارهم
- واجهة ملونة ومرحة مصممة للأيدي الصغيرة
- تشغيل فيديو سلس

للآباء:
- تصفية ذكية للمحتوى المناسب للعمر
- رقابة أبوية لاستخدام آمن

خلف الكواليس:
- تطبيق Kotlin أصلي على Android SDK
- مشغّل YouTube للمحتوى المختار
- Room يحفظ المفضلة على الجهاز، مع Retrofit وFirebase لخدمات التطبيق

يمنح Kids App الأطفال ترفيهًا ممتعًا ويمنح الآباء راحة البال.''',
    colorHex: '#4CAF50',
    links: [],
    techStack: [
      'Kotlin',
      'Android SDK',
      'MVVM (ViewModel)',
      'Room',
      'Retrofit',
      'Moshi',
      'OkHttp',
      'Glide',
      'YouTube player',
      'Push notifications (FCM)',
      'Firebase Crashlytics',
      'Google Mobile Ads',
      'Lottie animations',
    ],
    inProgress: false,
    featured: false,
    order: 24,
  ),
  Project(
    id: 'q8music',
    name: 'Q8Music',
    category: 'TV & media',
    platform: 'Android & iOS',
    summary: 'Music player that streams your library to other devices at home.',
    description: '''
Q8Music is a music player that also streams your music library to other devices at home. It plays the songs on your phone with smart organisation, and its built-in local server lets other devices on the same network listen too, without any cloud storage.

It is made for people who keep their own music collection and want it available everywhere in the house.

Listening:
- An intuitive player for the music on your device
- Playlists, shuffle and repeat
- Browse by album, artist or genre
- High-quality audio playback

The local server:
- Stream your library to other devices on the same Wi-Fi network
- Listen from several devices without uploading anything to the cloud
- Share playlists and tracks with family and friends at home

Behind the scenes:
- One Flutter codebase for Android and iOS
- Audio playback built on the audioplayers package

With Q8Music, your music is organised, always ready and playable on every device at home.''',
    summaryAr: 'مشغّل موسيقى يبث مكتبتك إلى الأجهزة الأخرى في المنزل.',
    descriptionAr: '''
Q8Music مشغّل موسيقى يبث أيضًا مكتبتك الموسيقية إلى الأجهزة الأخرى في المنزل. يشغّل الأغاني الموجودة على جوالك بتنظيم ذكي، ويتيح خادمه المحلي المدمج للأجهزة الأخرى على الشبكة نفسها الاستماع أيضًا، دون أي تخزين سحابي.

مصمم لمن يحتفظون بمجموعتهم الموسيقية الخاصة ويريدونها متاحة في كل أنحاء البيت.

الاستماع:
- مشغّل سهل الاستخدام للموسيقى على جهازك
- قوائم تشغيل وتشغيل عشوائي وتكرار
- تصفح حسب الألبوم أو الفنان أو النوع
- تشغيل صوت عالي الجودة

الخادم المحلي:
- بث مكتبتك إلى الأجهزة الأخرى على شبكة Wi-Fi نفسها
- استمع من عدة أجهزة دون رفع أي شيء إلى السحابة
- شارك قوائم التشغيل والمقاطع مع العائلة والأصدقاء في المنزل

خلف الكواليس:
- كود Flutter واحد لـ Android وiOS
- تشغيل الصوت مبني على حزمة audioplayers

مع Q8Music تبقى موسيقاك منظمة وجاهزة دائمًا وقابلة للتشغيل على كل جهاز في المنزل.''',
    colorHex: '#22C55E',
    links: [],
    techStack: ['Flutter', 'Dart', 'Audio Players'],
    inProgress: false,
    featured: false,
    order: 25,
  ),
  Project(
    id: 'cezma',
    name: 'Cezma',
    category: 'Shopping',
    platform: 'Android & iOS',
    summary: 'Multi-vendor marketplace where shoppers compare sellers and track orders.',
    description: '''
Cezma is a multi-vendor marketplace where shoppers compare sellers and track their orders. It brings fashion, electronics and lifestyle products from many sellers into one app, with tools for both sides of the sale.

Buyers get choice and confidence, and sellers get a platform to reach more customers and grow.

For buyers:
- Products from many sellers in one place
- Compare prices and read reviews before buying
- Secure payments and fast delivery
- Track orders and manage returns

For sellers:
- List products with images, descriptions and prices
- Manage inventory, orders and deliveries from one place
- Reach a wider audience
- Analytics to improve store performance

Behind the scenes:
- One Flutter codebase for Android and iOS
- Payment gateway integration
- Firebase for data and notifications

Cezma makes shopping more varied and convenient, and gives sellers a strong platform to grow their business.''',
    summaryAr: 'سوق متعدد البائعين يقارن فيه المتسوقون بين البائعين ويتتبعون طلباتهم.',
    descriptionAr: '''
Cezma سوق متعدد البائعين يقارن فيه المتسوقون بين البائعين ويتتبعون طلباتهم. يجمع الأزياء والإلكترونيات ومنتجات أسلوب الحياة من بائعين كثيرين في تطبيق واحد، مع أدوات لطرفي عملية البيع.

يحصل المشترون على تنوع وثقة، ويحصل البائعون على منصة للوصول إلى عملاء أكثر والنمو.

للمشترين:
- منتجات من بائعين كثيرين في مكان واحد
- قارن الأسعار واقرأ المراجعات قبل الشراء
- مدفوعات آمنة وتوصيل سريع
- تتبع الطلبات وإدارة المرتجعات

للبائعين:
- اعرض المنتجات بالصور والأوصاف والأسعار
- أدِر المخزون والطلبات والتوصيل من مكان واحد
- صِل إلى جمهور أوسع
- تحليلات لتحسين أداء المتجر

خلف الكواليس:
- كود Flutter واحد لـ Android وiOS
- ربط بوابة الدفع
- Firebase للبيانات والإشعارات

يجعل Cezma التسوق أكثر تنوعًا وراحة، ويمنح البائعين منصة قوية لتنمية أعمالهم.''',
    colorHex: '#2563EB',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Payment integration'],
    inProgress: false,
    featured: false,
    order: 26,
  ),
  Project(
    id: 'color-box',
    name: 'Color Box',
    category: 'TV & media',
    platform: 'Android TV',
    summary: 'Movies, series and live TV for Android TV.',
    description: '''
Color Box is a streaming app for Android TV with movies, series and live channels. It brings video on demand and live TV together in one interface designed for the big screen and the remote.

Viewers browse categories, search, keep a watchlist and get recommendations, all with smooth playback and little buffering.

Watching:
- Movies, TV shows and live channels
- High-quality streaming with minimal buffering
- Both video on demand and live TV

Finding something to watch:
- Browse by category and search easily
- Watchlists for the shows you follow
- Recommendations based on what you watch
- Regular updates with fresh content

Behind the scenes:
- Built with Flutter for Android TV
- Navigation designed around the TV remote

Color Box makes home entertainment simple, perfect for family movie nights or catching live events.''',
    summaryAr: 'أفلام ومسلسلات وقنوات مباشرة على Android TV.',
    descriptionAr: '''
Color Box تطبيق بث لـ Android TV بالأفلام والمسلسلات والقنوات المباشرة. يجمع الفيديو عند الطلب والبث التلفزيوني المباشر في واجهة واحدة مصممة للشاشة الكبيرة وجهاز التحكم عن بعد.

يتصفح المشاهدون الفئات، ويبحثون، ويحتفظون بقائمة مشاهدة، ويحصلون على اقتراحات، مع تشغيل سلس وتقطيع قليل.

المشاهدة:
- أفلام ومسلسلات وقنوات مباشرة
- بث عالي الجودة بأقل تقطيع
- الفيديو عند الطلب والبث المباشر معًا

العثور على ما تشاهده:
- تصفح حسب الفئة وابحث بسهولة
- قوائم مشاهدة للمسلسلات التي تتابعها
- اقتراحات مبنية على ما تشاهده
- تحديثات منتظمة بمحتوى جديد

خلف الكواليس:
- مبني بـ Flutter لـ Android TV
- تنقل مصمم حول جهاز التحكم عن بعد

يجعل Color Box الترفيه المنزلي بسيطًا، مثاليًا لسهرات الأفلام العائلية أو متابعة الأحداث المباشرة.''',
    colorHex: '#9333EA',
    links: [],
    techStack: ['Flutter', 'Dart', 'Video streaming'],
    inProgress: false,
    featured: false,
    order: 27,
  ),
  Project(
    id: 'spider',
    name: 'Spider',
    category: 'TV & media',
    platform: 'Android TV',
    summary: 'Movies, series and live channels for Android TV.',
    description: '''
Spider is an Android TV app with movies, series and live channels. It turns the TV into a complete entertainment hub, with video on demand and live streaming in one place.

The interface is built for the remote, so finding and starting something to watch takes just a few clicks.

Watching:
- Movies, TV shows and live channels in high quality
- Both video on demand and live streaming
- Smooth playback on the big screen

Finding something to watch:
- Browse by category or search for a title
- Watchlists and trending content
- Recommendations based on what you watch
- Regular content updates

Behind the scenes:
- Built with Flutter for Android TV
- Firebase for app services
- An interface designed around the TV remote

Spider puts all your favourite content on the big screen in one place.''',
    summaryAr: 'أفلام ومسلسلات وقنوات مباشرة على Android TV.',
    descriptionAr: '''
Spider تطبيق لـ Android TV بالأفلام والمسلسلات والقنوات المباشرة. يحوّل التلفاز إلى مركز ترفيه متكامل، بالفيديو عند الطلب والبث المباشر في مكان واحد.

الواجهة مصممة لجهاز التحكم عن بعد، فلا يحتاج العثور على شيء لمشاهدته وتشغيله إلا بضع نقرات.

المشاهدة:
- أفلام ومسلسلات وقنوات مباشرة بجودة عالية
- الفيديو عند الطلب والبث المباشر معًا
- تشغيل سلس على الشاشة الكبيرة

العثور على ما تشاهده:
- تصفح حسب الفئة أو ابحث عن عنوان
- قوائم مشاهدة ومحتوى رائج
- اقتراحات مبنية على ما تشاهده
- تحديثات منتظمة للمحتوى

خلف الكواليس:
- مبني بـ Flutter لـ Android TV
- Firebase لخدمات التطبيق
- واجهة مصممة حول جهاز التحكم عن بعد

يضع Spider كل محتواك المفضل على الشاشة الكبيرة في مكان واحد.''',
    colorHex: '#EF4444',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Video streaming'],
    inProgress: false,
    featured: false,
    order: 28,
  ),
];
