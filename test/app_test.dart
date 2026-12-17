import 'dart:io';
import 'package:cv_web_app/data/project_store.dart';
import 'package:cv_web_app/l10n/site_strings.dart';
import 'package:cv_web_app/models/lead.dart';
import 'package:cv_web_app/models/project.dart';
import 'package:cv_web_app/models/project_description.dart';
import 'package:cv_web_app/models/projects_list.dart';
import 'package:cv_web_app/models/work_experience_list.dart';
import 'package:cv_web_app/site_app.dart';
import 'package:cv_web_app/widgets/common.dart';
import 'package:cv_web_app/widgets/header_section.dart';
import 'package:cv_web_app/widgets/lead_form.dart';
import 'package:cv_web_app/widgets/site_scaffold.dart';
import 'package:cv_web_app/widgets/welcome_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpApp(
    WidgetTester tester,
    Size size, {
    bool dark = false,
    bool closeWelcome = true,
    bool arabic = false,
    LeadSender? sendLead,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'isDarkMode': dark, if (arabic) 'language': 'ar'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      SiteApp(
        prefs: prefs,
        createStore: () => ProjectStore(Stream.value(const []), fallback: bundledProjects),
        sendLead: sendLead ?? (_) async {},
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    // The popup's own animation
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    if (!closeWelcome) return;
    await tester.tap(find.text(arabic ? 'أتصفح فقط' : 'Just looking around'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(WelcomePopup), findsNothing);
  }

  // An overflowing layout throws, so building each size is the check
  for (final size in const [Size(360, 740), Size(768, 1024), Size(1024, 768), Size(1440, 900)]) {
    for (final dark in [false, true]) {
      testWidgets('lays out at ${size.width.toInt()}px, dark: $dark', (tester) async {
        await pumpApp(tester, size, dark: dark);
        expect(find.text('Featured work'), findsOneWidget);
      });
    }
  }

  testWidgets('the language switch changes the language and saves it', (tester) async {
    await pumpApp(tester, const Size(1440, 900));
    expect(Directionality.of(tester.element(find.byType(HomePage))), TextDirection.ltr);

    await tester.tap(find.byType(LanguageSwitch));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('أبرز أعمالي'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(HomePage))), TextDirection.rtl);
    expect((await SharedPreferences.getInstance()).getString('language'), 'ar');

    await tester.tap(find.byType(LanguageSwitch));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Featured work'), findsOneWidget);
  });

  test('Arabic counts and time in a role', () {
    const arabic = SiteStrings.arabic;
    expect(arabic.moreAppsCount(1), 'تطبيق آخر');
    expect(arabic.moreAppsCount(5), '5 تطبيقات أخرى');
    expect(arabic.moreAppsCount(24), '24 تطبيقًا آخر');
    final kodepedia = workExperiences.firstWhere((role) => role.company == 'Kodepedia');
    expect(arabic.tenure(kodepedia), '8 أشهر');
    expect(SiteStrings.english.tenure(kodepedia), '8 mos');
    expect(directionOf('BirdEye is a smart cashier.'), TextDirection.ltr);
    expect(directionOf('تطبيق BirdEye'), TextDirection.rtl);
  });

  testWidgets('the welcome popup leads to the form', (tester) async {
    await pumpApp(tester, const Size(390, 844), closeWelcome: false);
    await tester.tap(find.descendant(of: find.byType(WelcomePopup), matching: find.text('Hire me')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(WelcomePopup), findsNothing);
    expect(find.text('Budget'), findsNothing);
    expect(tester.getTopLeft(find.text('Tell me what you need')).dy, inInclusiveRange(0, 844));
  });

  testWidgets('project links open without the welcome popup', (tester) async {
    tester.platformDispatcher.defaultRouteNameTestValue = '/work/${bundledProjects.first.id}';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      SiteApp(
        prefs: await SharedPreferences.getInstance(),
        createStore: () => ProjectStore(Stream.value(const []), fallback: bundledProjects),
        sendLead: (_) async {},
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(WelcomePopup), findsNothing);
  });

  testWidgets('theme toggle switches and saves the mode', (tester) async {
    await pumpApp(tester, const Size(1440, 900));
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byTooltip('Switch to light mode'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getBool('isDarkMode'), isTrue);
  });

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    // Centered, so the nav bar doesn't cover it
    Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // Content on a newly opened page starts animating in only now
    await tester.pump(const Duration(seconds: 2));
  }

  for (final size in const [Size(360, 740), Size(1440, 900)]) {
    testWidgets('filters projects, opens the details page and goes back at ${size.width.toInt()}px', (tester) async {
      await pumpApp(tester, size);
      await tap(tester, find.widgetWithText(ChoicePill, 'TV & media'));
      expect(find.text('Molk'), findsNothing);

      await tap(tester, find.text('KoraGoal').last);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('For fans'), findsOneWidget);

      await tester.tap(find.text('All apps'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Overview'), findsNothing);
    });
  }

  for (final size in const [Size(360, 740), Size(768, 1024), Size(1440, 900)]) {
    testWidgets('lays out in Arabic at ${size.width.toInt()}px', (tester) async {
      await pumpApp(tester, size, arabic: true);
      expect(find.text('أبرز أعمالي'), findsOneWidget);
      expect(Directionality.of(tester.element(find.byType(HomePage))), TextDirection.rtl);

      // A project page, whose own text is in English
      await tap(tester, find.text('KoraGoal').last);
      expect(find.text('نظرة عامة'), findsOneWidget);
      // In Arabic too
      expect(find.text('للمشجعين'), findsOneWidget);
    });
  }

  testWidgets('Arabic form answers are saved in English', (tester) async {
    LeadDraft? sent;
    await pumpApp(tester, const Size(1440, 900), arabic: true, sendLead: (draft) async => sent = draft);
    await tester.enterText(find.byKey(const ValueKey('Your name')), 'سارة');
    await tester.enterText(find.byKey(const ValueKey('Email')), 'sara@example.com');
    await tester.enterText(find.byKey(const ValueKey('Tell me about it')), 'تطبيق حجوزات لعيادتي');
    await tap(tester, find.text('تطبيق جوال'));
    await tap(tester, find.text('أرسل الطلب'));
    expect(sent!.need, 'Mobile app');
    expect(find.text('تم إرسال الطلب'), findsOneWidget);
  });

  group('lead form', () {
    Future<void> fill(WidgetTester tester, String label, String text) => tester.enterText(find.byKey(ValueKey(label)), text);

    Future<void> fillAll(WidgetTester tester) async {
      await fill(tester, 'Your name', ' Sara ');
      await fill(tester, 'Email', 'sara@example.com');
      await fill(tester, 'Tell me about it', 'A booking app for my clinic');
    }

    testWidgets('blocks invalid input', (tester) async {
      var sent = 0;
      await pumpApp(tester, const Size(1440, 900), sendLead: (_) async => sent++);
      await tap(tester, find.text('Send request'));
      expect(find.text('Enter your name'), findsOneWidget);
      expect(sent, 0);
    });

    testWidgets('sends a trimmed request and confirms it', (tester) async {
      LeadDraft? sent;
      await pumpApp(tester, const Size(1440, 900), sendLead: (draft) async => sent = draft);
      await fillAll(tester);
      await tap(tester, find.text('Mobile app'));
      await tap(tester, find.text('Send request'));
      expect(sent!.toJson(), {'name': 'Sara', 'email': 'sara@example.com', 'message': 'A booking app for my clinic', 'need': 'Mobile app'});
      expect(find.text('Request sent'), findsOneWidget);
    });

    testWidgets('keeps the text when sending fails', (tester) async {
      await pumpApp(tester, const Size(1440, 900), sendLead: (_) async => throw Exception('offline'));
      await fillAll(tester);
      await tap(tester, find.text('Send request'));
      expect(find.textContaining('wasn\'t sent'), findsOneWidget);
      expect(find.text('A booking app for my clinic'), findsOneWidget);
    });
  });

  test('bundled project ids are unique and survive saving', () {
    expect({for (final project in bundledProjects) project.id}, hasLength(bundledProjects.length));
    for (final project in bundledProjects) {
      expect(projectCategories, contains(project.category), reason: project.name);
      expect(Project.fromJson(project.id, project.toJson()).toJson(), project.toJson());
    }
  });

  test('the store prefers online projects and falls back on errors', () async {
    final online = bundledProjects.take(2).toList();
    final store = ProjectStore(Stream.value(online), fallback: bundledProjects);
    final broken = ProjectStore(Stream.error('denied'), fallback: bundledProjects);
    await pumpEventQueue();
    expect(store.projects, online);
    expect(broken.projects, bundledProjects);
  });

  test('an online project saved without screenshots shows the built-in ones', () async {
    final birdeye = bundledProjects.firstWhere((p) => p.id == 'birdeye-pos');
    final withNone = Project.fromJson(birdeye.id, {...birdeye.toJson(), 'screenshots': [], 'summary': 'Edited online'});
    final store = ProjectStore(Stream.value([withNone]), fallback: bundledProjects);
    await pumpEventQueue();
    expect(store.projects!.single.screenshots, birdeye.screenshots);
    expect(store.projects!.single.summary, 'Edited online');
  });

  test('the fuller description wins between the online and built-in ones', () async {
    final birdeye = bundledProjects.firstWhere((p) => p.id == 'birdeye-pos');
    final longer = '${birdeye.description}\n\nOne more line written in the dashboard.';
    final store = ProjectStore(
      Stream.value([
        Project.fromJson(birdeye.id, {...birdeye.toJson(), 'description': 'An older, shorter text.'}),
        Project.fromJson('vpm-system', {...bundledProjects[1].toJson(), 'description': longer}),
      ]),
      fallback: bundledProjects,
    );
    await pumpEventQueue();
    expect(store.projects![0].description, birdeye.description);
    expect(store.projects![1].description, longer);
  });

  testWidgets('asking for a quote from a project page starts the message', (tester) async {
    LeadDraft? sent;
    await pumpApp(tester, const Size(1440, 900), sendLead: (draft) async => sent = draft);
    await tap(tester, find.text('KoraGoal').last);
    await tap(tester, find.text('Request a quote'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('I saw "KoraGoal"'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('Your name')), 'Sara');
    await tester.enterText(find.byKey(const ValueKey('Email')), 'sara@example.com');
    await tap(tester, find.text('Send request'));
    expect(sent!.projectName, 'KoraGoal');
  });

  testWidgets('"Hire me" sets the form up for a job offer and "Start a project" sets it back', (tester) async {
    LeadDraft? sent;
    await pumpApp(tester, const Size(1440, 900), sendLead: (draft) async => sent = draft);
    final hero = find.byType(HeaderSection);
    await tap(tester, find.text('Not sure yet'));
    await tap(tester, find.descendant(of: hero, matching: find.text('Hire me')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Budget'), findsNothing);

    await tap(tester, find.descendant(of: hero, matching: find.text('Start a project')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Budget'), findsOneWidget);

    await tap(tester, find.descendant(of: hero, matching: find.text('Hire me')));
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byKey(const ValueKey('Tell me about it')), 'A senior Flutter role');
    await tester.enterText(find.byKey(const ValueKey('Your name')), 'Sara');
    await tester.enterText(find.byKey(const ValueKey('Email')), 'sara@example.com');
    await tap(tester, find.text('Send request'));
    expect(sent!.need, hiringNeed);
    expect(sent!.budget, isNull);
  });

  group('browser history', () {
    /// Plays the browser's part: keeps the entries the site reports, and goes back and forward through them.
    late List<Map<Object?, Object?>> entries;
    late int current;

    void trackHistory(WidgetTester tester) {
      entries = [];
      current = -1;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
        if (call.method != 'routeInformationUpdated') return null;
        final entry = Map<Object?, Object?>.from(call.arguments as Map);
        if (entry['replace'] == true && current >= 0) {
          entries[current] = entry;
        } else {
          entries = [...entries.take(current + 1), entry];
          current++;
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, null));
    }

    String address() => entries[current]['uri'] as String;

    Future<void> goBack(WidgetTester tester) async {
      current--;
      final entry = entries[current];
      final message = const JSONMethodCodec().encodeMethodCall(
        MethodCall('pushRouteInformation', {'location': entry['uri'], 'state': entry['state']}),
      );
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage('flutter/navigation', message, (_) {});
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('sections and projects get their own address, and back returns through them', (tester) async {
      trackHistory(tester);
      await pumpApp(tester, const Size(1440, 900));
      expect(address(), '/');

      await tap(tester, find.widgetWithText(TextButton, 'Experience'));
      expect(address(), '/experience');

      await tap(tester, find.text('KoraGoal').last);
      expect(address(), '/work/koragoal');
      expect(find.text('Overview'), findsOneWidget);

      await goBack(tester);
      expect(address(), '/experience');
      expect(find.text('Overview'), findsNothing);

      await goBack(tester);
      expect(address(), '/');
      expect(tester.getTopLeft(find.byType(HeaderSection)).dy, lessThan(100));
    });

    testWidgets('back closes a popup before leaving the page', (tester) async {
      trackHistory(tester);
      await pumpApp(tester, const Size(1440, 900), closeWelcome: false);
      expect(find.byType(WelcomePopup), findsOneWidget);
      expect(entries, hasLength(2));

      await goBack(tester);
      expect(find.byType(WelcomePopup), findsNothing);
      expect(address(), '/');
    });

    testWidgets('the address of a section opens the page there, without the welcome popup', (tester) async {
      tester.platformDispatcher.defaultRouteNameTestValue = '/contact';
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
      await pumpApp(tester, const Size(1440, 900), closeWelcome: false);
      expect(find.byType(WelcomePopup), findsNothing);
      expect(tester.getTopLeft(find.text('Tell me what you need')).dy, inInclusiveRange(0, 900));
    });
  });

  test('the sitemap lists every built-in project', () {
    final sitemap = File('web/sitemap.xml').readAsStringSync();
    final listed = RegExp(r'/work/([^<]+)</loc>').allMatches(sitemap).map((match) => match[1]).toSet();
    expect(listed, {for (final project in bundledProjects) project.id});
  });

  test('only apps on a store count as live', () {
    Project withLinks(List<String> links, {bool inProgress = false}) => Project(
      id: 'x',
      name: 'X',
      category: 'Other',
      platform: 'Android & iOS',
      summary: '',
      description: '',
      colorHex: '#000000',
      links: links,
      inProgress: inProgress,
    );
    expect(withLinks(['https://apps.apple.com/eg/app/x/id1']).isLive, isTrue);
    expect(withLinks(['https://appgallery.huawei.com/app/C1']).isLive, isTrue);
    expect(withLinks(['https://github.com/x/y', 'https://example.com']).isLive, isFalse);
    expect(withLinks(['https://play.google.com/store/apps/details?id=x'], inProgress: true).isLive, isFalse);
  });

  testWidgets('store apps show a live badge and their screenshots', (tester) async {
    await pumpApp(tester, const Size(1440, 900));
    expect(find.byType(LiveBadge), findsWidgets);
    await tap(tester, find.text('HostN').last);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Screenshots'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('HostN screenshot 1 of')), findsOneWidget);
  });

  test('project description is split into overview, groups and closing note', () {
    final details = ProjectDescription.parse('What it does.\n\nFeatures:\n- Fast checkout\n- Offline\n\nCloses well.');
    expect(details.overview, ['What it does.']);
    expect(details.groups.single.title, 'Features');
    expect(details.groups.single.items, ['Fast checkout', 'Offline']);
    expect(details.outro, ['Closes well.']);
  });

  test('every bundled project has features to show', () {
    for (final project in bundledProjects) {
      expect(project.summary, isNotEmpty, reason: project.name);
      expect(project.details.groups.expand((group) => group.items), isNotEmpty, reason: project.name);
    }
  });

  test('every bundled project is in Arabic, with the same features as in English', () {
    List<int> shape(ProjectDescription details) => [for (final group in details.groups) group.items.length];
    for (final project in bundledProjects) {
      expect(project.summaryAr, isNotEmpty, reason: project.name);
      expect(shape(project.detailsIn(arabic: true)), shape(project.details), reason: project.name);
      expect(project.detailsIn(arabic: true).overview, isNotEmpty, reason: project.name);
    }
  });

  test('an online project shows the built-in Arabic until its own is written', () async {
    final birdeye = bundledProjects.firstWhere((p) => p.id == 'birdeye-pos');
    final vpm = bundledProjects.firstWhere((p) => p.id == 'vpm-system');
    final store = ProjectStore(
      Stream.value([
        Project.fromJson(birdeye.id, {...birdeye.toJson(), 'summaryAr': '', 'descriptionAr': ''}),
        Project.fromJson(vpm.id, {...vpm.toJson(), 'summaryAr': 'ملخص من لوحة التحكم'}),
      ]),
      fallback: bundledProjects,
    );
    await pumpEventQueue();
    expect(store.projects![0].summaryAr, birdeye.summaryAr);
    expect(store.projects![0].descriptionAr, birdeye.descriptionAr);
    expect(store.projects![1].summaryAr, 'ملخص من لوحة التحكم');
    // English when nothing is written in Arabic
    final plain = Project.fromJson('x', {'name': 'X', 'summary': 'English only'});
    expect(plain.summaryIn(arabic: true), 'English only');
  });

  test('icon letters and status come from the project', () {
    Project find(String id) => bundledProjects.firstWhere((project) => project.id == id);
    expect(find('birdeye-pos').initials, 'BP');
    expect(find('souq-el-medical').initials, 'S');
    expect(find('birdeye-pos').status, 'Live');
    expect(find('vpm-system').status, 'Live');
    expect(find('tallam').status, 'Live');
    expect(find('amira-al-nasser').status, 'Delivered');
    // Its store link and screenshots were of another app
    expect(find('koragoal').links, isEmpty);
    expect(find('koragoal').screenshots, isEmpty);
  });

  test('live apps come first and keep their order', () {
    final sorted = liveFirst(bundledProjects);
    final live = sorted.takeWhile((project) => project.isLive).toList();
    expect(live, bundledProjects.where((project) => project.isLive).toList());
    expect(sorted.skip(live.length).any((project) => project.isLive), isFalse);
  });

  test('tenure is computed from the period', () {
    expect(workExperiences.firstWhere((role) => role.company == 'Kodepedia').span, (years: 0, months: 8));
    expect(workExperiences.first.isCurrent, isTrue);
  });
}
