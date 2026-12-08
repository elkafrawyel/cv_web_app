import 'project.dart';

/// The projects shipped with the app. The site shows them when the online list is empty or
/// unreachable, and the dashboard can import them as a starting point.
final List<Project> bundledProjects = [
  Project(
    id: 'birdeye-pos',
    name: 'BirdEye POS',
    category: 'Business tools',
    platform: 'Android & iOS',
    summary: 'Point of sale for shops and restaurants: fast checkout, live inventory, keeps selling offline.',
    description: '''
BirdEye POS is a comprehensive point-of-sale solution designed to streamline retail and hospitality operations. It empowers businesses to manage sales, inventory, and customer relationships efficiently.

For Businesses:
- Fast and secure checkout process
- Real-time inventory tracking and management
- Detailed sales reports and analytics
- Employee management and performance tracking

Key Features:
- Support for multiple payment methods
- Offline mode for uninterrupted service
- Customer loyalty program integration
- User-friendly interface for quick training

With BirdEye POS, running your business becomes smoother, smarter, and more profitable.''',
    colorHex: '#2563EB',
    links: [],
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
    inProgress: true,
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
The VPM System is a complete solution for managing parking spaces, vehicles, and drivers with ease and efficiency. Whether you are an admin managing multiple parking spots or a driver looking for a seamless experience, the VPM System has you covered.

For Admins / Management:
- Real-time monitoring of available parking spaces
- Manage vehicle entries, exits, and reservations
- Track driver activity and vehicle history
- Generate detailed reports for better decision-making

For Drivers:
- Easily register and manage your vehicle details
- Get instant parking confirmations and availability updates
- Navigate directly to your assigned spot
- Receive notifications for entry, exit, or time limits

With a user-friendly interface and real-time updates, the VPM System improves parking operations, reduces waiting times, and ensures a smooth experience for both admins and drivers.''',
    colorHex: '#34C759',
    links: ['https://play.google.com/store/apps/details?id=com.vpmsystems.parking', 'https://apps.apple.com/us/app/vpm-ksa/id6504422858'],
    techStack: [
      'Flutter',
      'Dart',
      'GetX',
      'Dio',
      'Firebase Auth',
      'Firebase Crashlytics',
      'Push notifications (FCM)',
      'Google Maps',
      'Route polylines',
      'Geolocator & Geocoding',
      'QR codes',
      'QR Code Scanner',
      'Video player',
      'Arabic & English (localization)',
      'Lottie animations',
      'In-app WebView',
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
MegaPlug is your complete solution for managing electric vehicle (EV) charging stations. Designed for both operators and drivers, it ensures a smooth, reliable, and intelligent charging experience.

Key features:
- Real-time monitoring of charging stations and connectors
- Manage charging points, availability, and pricing
- Track usage, revenue, and performance with detailed reports
- Control access and support multiple payment methods
- Locate the nearest available charging station instantly
- Start, stop, and monitor charging sessions from the app
- Check real-time charging progress and history
- Get notifications when charging is complete or slots are free

With MegaPlug, EV charging is fast, transparent, and hassle-free.

Whether you’re running a charging network or powering up your car, MegaPlug makes every connection simple.''',
    colorHex: '#FF9500',
    links: [],
    techStack: [
      'Flutter',
      'Dart',
      'Firebase',
      'Cloud Firestore',
      'Realtime tracking',
      'Live charging sessions',
      'Dio',
      'GetX',
      'Google Maps',
      'Map clustering',
      'Custom markers',
      'Paymob Payment',
      'Geolocator',
      'QR Code Scanner',
      'Push notifications',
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
Rassd ElTwajod is a digital platform designed to simplify attendance management for organizations, institutions, and teams. With real-time tracking and automated reports, it ensures accuracy, transparency, and efficiency in monitoring presence.

For Organizations / Management:
- Track employee or student attendance instantly
- Manage schedules, shifts, and working hours with ease
- Generate detailed reports and insights
- Reduce errors and save time with automated logging

For Employees / Students:
- Quick and simple check-in / check-out process
- View personal attendance history anytime
- Receive notifications and reminders
- Stay connected with management for transparency

With Rassd ElTwajod, attendance is no longer a hassle — it’s a smart, reliable, and paperless solution that enhances productivity and trust.''',
    colorHex: '#06B6D4',
    links: [
      'https://play.google.com/store/apps/details?id=com.worldofss.MotwagedRassdApp',
      'https://apps.apple.com/us/app/%D8%B1%D8%B5%D8%AF-%D8%A7%D9%84%D8%AA%D9%88%D8%A7%D8%AC%D8%AF/id6456840349',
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
HostN is a powerful platform designed to simplify property hosting, bookings, and guest management. Whether you’re renting out a single unit or managing multiple properties, HostN gives you the tools to stay organized and maximize your earnings.

For Hosts & Property Owners:
- List properties with photos, details, and pricing
- Manage bookings, availability, and cancellations in real time
- Track earnings and generate performance reports
- Communicate directly with guests through the app

For Guests:
- Discover and book stays quickly and securely
- Browse property details, amenities, and reviews
- Receive instant booking confirmations
- Enjoy smooth check-in and stay experiences

With HostN, hosting and booking become seamless, transparent, and stress-free — bringing comfort to guests and efficiency to hosts.''',
    colorHex: '#EF7722',
    links: ['https://play.google.com/store/apps/details?id=com.fabrica.hostin', 'https://apps.apple.com/eg/app/hostn/id1639865798'],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Dio', 'GetX', 'Push notifications', 'Video player'],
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
AlQamzi CRM App is a powerful tool designed to help businesses manage customers, sales, and operations all in one place. With an easy-to-use interface and real-time data, it empowers teams to build stronger relationships and drive growth.

For Businesses & Teams:
- Manage leads, clients, and contacts efficiently
- Track sales pipelines and monitor progress
- Schedule meetings, calls, and follow-ups
- Generate detailed reports and analytics for better decisions

For Sales & Field Teams:
- Access client data anytime, anywhere
- Log interactions and update records instantly
- Get reminders for tasks, deadlines, and follow-ups
- Work smarter with mobile-first CRM features

With AlQamzi CRM, managing customer relationships becomes faster, smarter, and more effective — giving businesses the edge they need to succeed.''',
    colorHex: '#3B82F6',
    links: ['https://play.google.com/store/apps/details?id=com.fabrica.alqamzi', 'https://apps.apple.com/eg/app/alqamzi/id6443466179'],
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
Tallam is an innovative learning platform that brings quality education right to your fingertips. With a wide range of online courses, students can learn anytime, anywhere, and at their own pace.

For Students:
- Explore a variety of courses across different subjects
- Learn through videos, interactive lessons, and assignments
- Track progress and receive instant feedback
- Connect with teachers and peers through discussions and live sessions

For Educators:
- Create and publish online courses easily
- Share resources, quizzes, and interactive content
- Monitor student engagement and performance in real time
- Build a connected online classroom experience

With Tallam, education goes beyond the walls of a classroom — giving students the power to learn, grow, and achieve through online courses.''',
    colorHex: '#007AFF',
    links: [],
    techStack: ['Flutter', 'Dart', 'Dio', 'Bloc', 'Video player', 'Geolocator', 'Push notifications'],
    inProgress: false,
    featured: false,
    order: 6,
  ),
  Project(
    id: 'amira-al-nasser',
    name: 'Amira Al Nasser',
    category: 'Shopping',
    platform: 'Android & iOS',
    summary: 'Fashion store for women, men and kids with live order tracking.',
    description: '''
Key features:
- Explore curated collections for women, men, and kids
- Seamless shopping with personalized recommendations
- Secure checkout with multiple payment options
- Real-time order tracking & delivery updates
- Elegant, user-friendly design with smooth navigation
- Push notifications for offers, sales, and new arrivals''',
    colorHex: '#E91E63',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Dio', 'GetX', 'Push notifications', 'Video player', 'Payment integration'],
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
Bassant Academy is a modern educational platform built to empower students with high-quality learning experiences. Whether you’re preparing for exams, enhancing your skills, or exploring new subjects, Bassant Academy provides the tools and guidance you need to excel.

For Students:
- Access a wide range of structured courses and lessons
- Learn through videos, quizzes, and interactive exercises
- Track your progress and achievements in real time
- Study anytime, anywhere with flexible learning options

For Teachers / Trainers:
- Create and manage courses with ease
- Upload lessons, assignments, and practice materials
- Monitor student performance and provide feedback
- Engage learners with live classes and interactive sessions

With Bassant Academy, education becomes personalized, engaging, and effective, helping every student reach their full potential.''',
    colorHex: '#8B5CF6',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Dio', 'GetX', 'Push notifications', 'Video player'],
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
Theqqa Designers is a platform dedicated to delivering innovative, high-quality design services for individuals, businesses, and organizations. From branding to digital media, Theqqa Designers transform ideas into impactful visuals.

For Businesses / Brands:
- Professional logo & brand identity design
- Marketing materials (flyers, brochures, posters)
- Social media visuals tailored for engagement
- Website & app UI/UX design for a modern presence

For Individuals:
- Personalized designs for events & occasions
- Creative digital artwork & illustrations
- Custom layouts for portfolios or personal branding

With a team of skilled designers and a client-first approach, Theqqa Designers combine creativity with functionality to deliver results that inspire.''',
    colorHex: '#EF4444',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'GetX', 'Dio', 'Push notifications'],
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
Souq El Medical is a smart platform that connects healthcare providers, pharmacies, and individuals to a wide range of medical products and equipment. Whether you’re a doctor, clinic, or patient, Souq El Medical makes it easy to find trusted medical supplies with just a few taps.

For Healthcare Providers & Clinics:
- Order medical tools, equipment, and consumables online
- Access a wide catalog of trusted suppliers
- Save time with fast delivery and easy re-ordering
- Track purchases and manage supply needs seamlessly

For Patients & Individuals:
- Buy personal medical devices and wellness products
- Access pharmacy items and health essentials online
- Compare products and choose the best options
- Enjoy a safe, convenient shopping experience

With Souq El Medical, healthcare shopping becomes faster, easier, and more reliable — bringing quality medical products closer to everyone.''',
    colorHex: '#10B981',
    links: ['https://appgallery.huawei.com/app/C105718623'],
    techStack: ['Flutter', 'Dart', 'Provider', 'Firebase', 'HTTP (REST)', 'Push notifications'],
    inProgress: false,
    featured: false,
    order: 10,
  ),
  Project(
    id: 'jaber-hospital',
    name: 'Jaber Hospital',
    category: 'Health',
    platform: 'Android & iOS',
    summary: 'Patient app for booking doctors, lab results and visit reminders.',
    description: '''
Jaber Hospital is a modern healthcare platform designed to connect patients with quality medical services, expert doctors, and advanced treatments. With a focus on accessibility and innovation, Jaber Hospital ensures a smooth and trusted healthcare journey for every patient.

For Patients:
- Book doctor appointments instantly
- Access medical records and prescriptions securely
- Receive lab results and reports online
- Get reminders for visits, medications, and follow-ups

For Healthcare Providers:
- Manage appointments and patient schedules efficiently
- Access patient history and records in real time
- Communicate securely with patients
- Streamline hospital workflows for better care

With state-of-the-art facilities and a digital-first approach, Jaber Hospital delivers personalized, efficient, and reliable healthcare services.''',
    colorHex: '#DC2626',
    links: [],
    techStack: ['Flutter', 'Dart', 'Dio', 'GetX', 'Push notifications'],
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
House Menu is a smart platform that brings restaurants, cafés, and customers together through an interactive digital menu system. It makes ordering faster, easier, and more enjoyable for both businesses and diners.

For Restaurants & Cafés:
- Create and manage a digital menu with images & details
- Update prices, items, and offers instantly
- Reduce printing costs with a fully digital solution
- Improve customer experience with a modern touch

For Customers:
- Browse menus anytime from your phone
- View detailed descriptions, photos, and prices
- Discover offers and special recommendations
- Enjoy a seamless and contactless ordering experience

With House Menu, dining becomes smarter, simpler, and more engaging — whether at home or in-house.''',
    colorHex: '#FF5722',
    links: [],
    techStack: ['Flutter', 'Dart', 'Dio', 'GetX', 'Push notifications'],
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
Gram Dahab is a secure and modern platform that allows users to buy, sell, and trade gold with ease. Whether you’re an investor, a trader, or someone looking to save in gold, Gram Dahab makes the process transparent, reliable, and accessible.

For Investors & Traders:
- Buy and sell gold instantly at live market prices
- Track gold rates in real time
- Manage your portfolio with detailed insights
- Enjoy safe and secure transactions

For Everyday Users:
- Save in gold, starting with small amounts (grams)
- Convert savings into physical gold when needed
- Get instant notifications on price changes
- Trade anytime, anywhere from your device

With Gram Dahab, gold is no longer just a luxury — it’s an investment for everyone.''',
    colorHex: '#F59E0B',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Push notifications'],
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
Castle CRM App is a complete solution for managing customers, sales, and operations in one unified platform. Designed with simplicity and efficiency in mind, it helps businesses build stronger client relationships and streamline workflows.

For Businesses & Management:
- Organize leads, clients, and accounts with ease
- Monitor sales pipelines and deal progress in real time
- Automate tasks, reminders, and follow-ups
- Generate detailed reports for smarter decision-making

For Sales & Field Teams:
- Access customer data anytime, anywhere
- Log visits, calls, and interactions instantly
- Get instant notifications for tasks and deadlines
- Work seamlessly on the go with mobile-first tools

With Castle CRM, you’ll save time, improve productivity, and deliver better customer experiences.''',
    colorHex: '#06B6D4',
    links: [
      'https://play.google.com/store/apps/details?id=com.castle_developments.erp',
      'https://apps.apple.com/eg/app/cred-developments/id1542969305',
    ],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Push notifications'],
    inProgress: false,
    featured: false,
    order: 14,
  ),
  Project(
    id: 'sokia',
    name: 'Sokia',
    category: 'Other',
    platform: 'Android & iOS',
    summary: 'Donations to mosques and charity projects, with a full giving history.',
    description: '''
Sokia is a dedicated charity app that makes it simple and secure to donate to mosques and charitable causes. With just a few taps, you can contribute to the maintenance of mosques, community services, and ongoing projects that matter most.

For Donors:
- Donate instantly and securely through the app
- Support mosque construction, renovation, and services
- Track your donations and contribution history
- Choose recurring or one-time donations with flexibility

For Mosques & Charities:
- Receive donations directly and transparently
- Share updates, campaigns, and community needs
- Build trust with real-time reporting and receipts
- Connect with a wider base of generous supporters

With Sokia, giving is no longer complicated — it’s accessible, transparent, and impactful, ensuring your donation reaches where it matters most.''',
    colorHex: '#9333EA',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Payment integration'],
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
KoraGoal is the ultimate sports content app for football fans, bringing you the latest news, live scores, match updates, and exclusive content right at your fingertips. Stay connected to your favorite teams, leagues, and players anytime, anywhere.

For Fans:
- Follow live scores and real-time match commentary
- Get instant notifications for goals, cards, and results
- Read the latest sports news, articles, and analyses
- Watch highlights, interviews, and exclusive videos
- Customize your feed with your favorite clubs and leagues

Whether it’s the Champions League, local leagues, or international tournaments, KoraGoal keeps you ahead of the game with fast, reliable, and engaging content.''',
    colorHex: '#16A34A',
    links: [],
    techStack: ['Android', 'Kotlin', 'MobileAds', 'API Integration', 'Push notifications'],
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
Key features:
- Real-time chat application for seamless communication
- User authentication with Firebase Auth
- One-to-one and group chat support
- Share images, videos, and files instantly
- Push notifications for new messages
- Online & typing indicators for better interaction
- Chat history stored securely in Firestore
- Built with Flutter & Firebase for cross-platform performance''',
    colorHex: '#3F51B5',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase Auth', 'Cloud Firestore', 'Firebase Storage', 'Push notifications (FCM)', 'GetX'],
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
Key features:
- Full-featured e-commerce app for seamless online shopping
- Product browsing with categories, filters, and search
- Shopping cart & wishlist management
- Multiple payment methods with secure checkout
- Order tracking with real-time status updates
- Push notifications for offers & order updates
- Built with Flutter for cross-platform performance on iOS & Android''',
    colorHex: '#009688',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Dio', 'GetX', 'REST APIs', 'Push notifications', 'Payment integration'],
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
Molk is your one-stop e-commerce app designed to make shopping effortless for the whole family. From fashion to essentials, Molk brings together a wide range of products for men, women, and kids — all in one convenient place.

For Shoppers:
- Explore the latest fashion trends and daily essentials
- Shop clothing, accessories, and lifestyle products for all ages
- Enjoy exclusive offers, discounts, and seasonal collections
- Track orders, manage returns, and shop with confidence
- Why Molk?
- User-friendly design for smooth browsing
- Secure payments and fast delivery
- Verified sellers and trusted quality
- A complete shopping experience for every family member

With Molk, shopping becomes faster, smarter, and more enjoyable — anytime, anywhere.''',
    colorHex: '#EAB308',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Payment integration'],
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
Key features:
- Multi-vendor e-commerce platform connecting buyers and sellers
- Individual vendor dashboards for product & order management
- Secure payments with multiple gateway options
- Real-time delivery and shipment tracking
- Customer reviews and ratings for products & vendors
- Push notifications for offers, discounts, and order updates
- Optimized native performance with Kotlin for Android''',
    colorHex: '#4CAF50',
    links: [],
    techStack: ['Kotlin', 'Android SDK', 'Firebase', 'Retrofit', 'Room', 'Push notifications', 'Payment integration'],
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
Key features:
- Discover and book parties, events, and hotel stays
- Hotel reservation system with real-time availability
- Event booking with secure digital tickets
- Multiple payment options for seamless checkout
- Push notifications for upcoming events & special offers
- User reviews and ratings for hotels & events
- Built natively in Kotlin for high performance on Android''',
    colorHex: '#9C27B0',
    links: [],
    techStack: ['Kotlin', 'Android SDK', 'Firebase', 'Retrofit', 'Room', 'Push notifications', 'Google Maps', 'Payment integration'],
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
Key features:
- Android TV app for streaming movies, series, and live content
- Cast media directly from mobile devices to TV (Chromecast-like experience)
- Supports multiple video formats with smooth playback
- Live content streaming with minimal latency
- Easy-to-use interface optimized for Android TV remote
- Built natively in Kotlin for optimized TV performance''',
    colorHex: '#3F51B5',
    links: [],
    techStack: ['Kotlin', 'Android TV SDK', 'ExoPlayer', 'DLNA/UPnP', 'Firebase', 'Retrofit'],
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
Key features:
- Smart delivery system designed for fast and reliable logistics
- Order management with real-time tracking
- Integrated Google Maps for live delivery routes
- Multiple payment methods for flexible checkout
- Push notifications for order updates & delivery status
- Driver app support for pickups & drop-offs
- Native Android app built with Kotlin for high performance''',
    colorHex: '#FF9800',
    links: [],
    techStack: ['Kotlin', 'Android SDK', 'Firebase', 'Retrofit', 'Room', 'Google Maps', 'Push notifications', 'Payment integration'],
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
Key features:
- Safe and fun entertainment app for children
- Curated YouTube videos suitable for kids
- Smart content filtering for age-appropriate media
- Colorful and playful UI for child-friendly navigation
- Parental controls for safe usage
- Native Android app built with Kotlin for smooth performance''',
    colorHex: '#4CAF50',
    links: [],
    techStack: ['Kotlin', 'Android SDK', 'YouTube API', 'Firebase', 'Retrofit', 'Video streaming'],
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
Q8Music is a versatile music player that not only lets you listen to your favorite songs but also stream music locally via its built-in server. Enjoy high-quality playback, smart organization, and seamless sharing across devices.

For Music Lovers:
- Play music from your device with an intuitive, easy-to-use player
- Create playlists, shuffle, and repeat your favorite tracks
- Browse by albums, artists, or genres
- Enjoy high-quality audio playback

Local Server Feature:
- Stream your music library to other devices on the same network
- Access your songs from multiple devices without cloud storage
- Share playlists and tracks with family or friends easily

With Q8Music, your music is always accessible, organized, and ready to play, whether locally or across devices.''',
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
Cezma is a dynamic multi-vendor e-commerce platform that connects buyers and sellers seamlessly. From fashion and electronics to lifestyle products, Cezma makes online shopping and selling easy, secure, and efficient.

For Buyers:
- Browse a wide range of products from multiple sellers
- Compare prices, read reviews, and make informed choices
- Enjoy secure payments and fast delivery
- Track orders and manage returns easily

For Sellers / Vendors:
- List products quickly with images, descriptions, and pricing
- Manage inventory, orders, and deliveries from one platform
- Reach a wider audience and increase sales
- Access analytics to optimize your store performance

With Cezma, shopping becomes more diverse, convenient, and reliable, while sellers get a powerful platform to grow their business.''',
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
Color Box brings all your favorite video-on-demand (VOD) and live TV content directly to your Android TV. Enjoy movies, series, and live channels with a smooth, intuitive interface designed for the big screen.

For Viewers:
- Access a wide range of movies, TV shows, and live channels
- Stream content in high-quality with minimal buffering
- Browse categories, search easily, and create watchlists
- Enjoy a seamless, TV-optimized interface for home viewing

Features:
- Support for both VOD and live streaming
- User-friendly navigation designed for Android TV
- Personalized recommendations based on your viewing habits
- Regular updates with fresh content

With Color Box, entertainment is simple, convenient, and always on your screen — perfect for family movie nights or catching live events.''',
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
Spider is a versatile Android TV app that brings a wide range of video-on-demand (VOD) and live streaming content directly to your big screen. Enjoy movies, series, and live channels with smooth playback and an intuitive interface.

For Viewers:
- Stream movies, TV shows, and live channels in high quality
- Browse content by categories or search your favorite titles
- Create watchlists and follow trending content
- TV-optimized interface for seamless navigation

Features:
- Support for VOD and live streaming
- Personalized recommendations based on your viewing habits
- Regular content updates to keep your library fresh
- Easy-to-use Android TV interface for the best home entertainment

With Spider, your Android TV becomes a complete entertainment hub — all your favorite content in one place.''',
    colorHex: '#EF4444',
    links: [],
    techStack: ['Flutter', 'Dart', 'Firebase', 'Video streaming'],
    inProgress: false,
    featured: false,
    order: 28,
  ),
];
