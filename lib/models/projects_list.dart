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

Everything lives on one cloud platform, from a single shop to many branches, and the app keeps selling when the internet drops, syncing back as soon as it is online again. I build it as a senior Flutter developer at Birdeye.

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
KoraGoal is a football app for fans, built natively for Android in Kotlin and live on Google Play. It brings the latest news, live scores, match updates and highlights together, so fans can follow their teams, leagues and players in one place.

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
    colorHex: '#16A34A',
    links: ['https://play.google.com/store/apps/details?id=com.koraextra.app'],
    screenshots: [
      'https://play-lh.googleusercontent.com/xLEvk3pqQcg2oY0HBlSFgGcpv9onMHtdp4e1x-RE5wb9YsVUYSN1fe6YASD7M9NpX3GY34jsBvXbq_KrHgQe9RY=h900',
      'https://play-lh.googleusercontent.com/cjVORs1Hz98H_O-3jsd5Titr5gQsaXroXu2k6TT9OIddHzZ9tZ5wyYRH80nlQSEelyUy5eR3lEMMe_L-2QobCg=h900',
      'https://play-lh.googleusercontent.com/Da_yUOHfbRoJZfG_SVGsScinidNZWSlwhDH94A3gloLGdnOoVwudnseQHI9XD99qlvSWgo4UCJjAtQXeYhgf1NQ=h900',
      'https://play-lh.googleusercontent.com/A2TfPvVCwMVtR2o4RGLbKpEjIiWOSImlObj_TPq__T_832OdMSlASx--9yRW5ceMOlf0y4B-d49ES9mXEuCL=h900',
      'https://play-lh.googleusercontent.com/sVxRyWbc38DjnXPAkIWqSRWQ5MhQ8DgDamU90SkjphbeTCkjAqT0N19Pjl5uIBX65bZQflwNBXa0aTVrvMvt=h900',
      'https://play-lh.googleusercontent.com/z5NDDwsuEDaOmfBKszleYx2cPr61IEkSF2clK9fAZXEez5zMTlCeHaa1WIef8ZVJ474mIENFZIuZzYfM4yC6zko=h900',
      'https://play-lh.googleusercontent.com/tMb1emvc0bYUFAXHFhpWAnTbIxeZzXm2_PW-F_kp82GUiWLO9S3iJsnTIjwTb5VLwu7wer-7zpavJ1Ik7-z0DOI=h900',
      'https://play-lh.googleusercontent.com/BAX-8FbjdFT4gRDAPfeoHiRDN0ahid11-uZGjrw6c3kyb_UslwKdKeziSCAq5w6nGfw_8IZmNqETXIFM1JKFOA=h900',
    ],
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
    colorHex: '#EF4444',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Video streaming'],
    inProgress: false,
    featured: false,
    order: 28,
  ),
];
