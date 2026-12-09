import 'package:cv_web_app/dashboard/lead_editor_page.dart';
import 'package:cv_web_app/dashboard/leads_tab.dart';
import 'package:cv_web_app/dashboard/login_page.dart';
import 'package:cv_web_app/dashboard/overview_tab.dart';
import 'package:cv_web_app/dashboard/projects_tab.dart';
import 'package:cv_web_app/data/visit_tracker.dart';
import 'package:cv_web_app/models/lead.dart';
import 'package:cv_web_app/models/project.dart';
import 'package:cv_web_app/models/projects_list.dart';
import 'package:cv_web_app/models/visit.dart';
import 'package:cv_web_app/models/visit_stats.dart';
import 'package:cv_web_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 9, 15);

Visit _visit(
  String id, {
  String visitor = 'a',
  String code = 'EG',
  String country = 'Egypt',
  String city = 'Cairo',
  String? project,
  Duration ago = Duration.zero,
  String referrer = '',
  String device = 'Phone',
}) => Visit(
  id: id,
  kind: project == null ? VisitKind.visit : VisitKind.projectView,
  visitorId: visitor,
  place: VisitorPlace(countryCode: code, country: country, city: city),
  projectId: project,
  projectName: project == null ? null : 'Recorded $project',
  path: project == null ? '/' : '/work/$project',
  referrer: referrer,
  device: device,
  createdAt: _now.subtract(ago),
);

void main() {
  test('country flags', () {
    expect(countryFlag('EG'), '🇪🇬');
    expect(countryFlag('sa'), '🇸🇦');
    expect(countryFlag(''), '🌐');
  });

  test('visit records are cut to the limits in firestore.rules', () {
    final json = visitJson(
      visitorId: 'v',
      place: const VisitorPlace(countryCode: 'XYZ', country: 'Somewhere'),
      path: '/${'a' * 300}',
      referrer: 'r' * 400,
      device: 'Desktop',
    );
    expect(json['countryCode'], '');
    expect((json['path'] as String).length, Visit.pathLimit);
    expect((json['referrer'] as String).length, Visit.referrerLimit);
    expect(json.containsKey('projectId'), isFalse);
  });

  group('stats', () {
    final visits = [
      _visit('1', visitor: 'a', referrer: 'linkedin.com'),
      _visit('2', visitor: 'b', ago: const Duration(days: 1)),
      _visit('3', visitor: 'c', code: 'SA', country: 'Saudi Arabia', city: 'Riyadh', ago: const Duration(days: 2)),
      _visit('4', visitor: 'd', code: '', country: '', city: '', device: 'Desktop'),
    ];
    final views = [
      _visit('5', visitor: 'a', project: 'koragoal'),
      _visit('6', visitor: 'c', code: 'SA', country: 'Saudi Arabia', project: 'koragoal'),
      _visit('7', visitor: 'c', code: 'SA', country: 'Saudi Arabia', project: 'hostn'),
      // Came straight to a project page from a shared link
      _visit('8', visitor: 'e', code: 'AE', country: 'United Arab Emirates', project: 'hostn'),
      _visit('9', visitor: 'e', code: 'AE', country: 'United Arab Emirates', project: 'hostn'),
    ];

    test('count visitors, countries and projects', () {
      final stats = VisitStats.from(visits, views, days: 7, now: _now, nameOf: (id) => id == 'hostn' ? 'HostN' : null);
      expect(stats.visits, 4);
      expect(stats.visitors, 5);
      expect(stats.projectViews, 5);
      expect([for (final c in stats.countries) (c.code, c.visitors)], [('EG', 2), ('SA', 1), ('', 1), ('AE', 1)]);
      expect(stats.countries.firstWhere((c) => c.code == '').name, 'Unknown');
      expect(stats.projects.first.name, 'HostN');
      expect(stats.projects.first.views, 3);
      expect(stats.projects.first.visitors, 2);
      expect(stats.projects.first.countries, ['AE', 'SA']);
      expect(stats.projects.last.name, 'Recorded koragoal');
      expect(stats.referrers.first.name, 'Direct or unknown');
      expect(stats.devices.map((d) => d.name), ['Phone', 'Desktop']);
      expect(stats.recent.length, 9);
    });

    test('per-day and per-hour timelines end with now', () {
      final daily = VisitStats.from(visits, const [], days: 7, now: _now);
      expect(daily.hourly, isFalse);
      expect(daily.timeline, [0, 0, 0, 0, 1, 1, 2]);
      final hourly = VisitStats.from(visits, const [], days: 1, now: _now);
      expect(hourly.timeline.length, 24);
      expect(hourly.timeline.last, 2);
    });
  });

  group('tracker', () {
    Future<(VisitTracker, List<(VisitKind, Map<String, dynamic>)>)> make({bool skip = false}) async {
      SharedPreferences.setMockInitialValues({if (skip) VisitTracker.skipKey: true});
      final prefs = await SharedPreferences.getInstance();
      final sent = <(VisitKind, Map<String, dynamic>)>[];
      final tracker = VisitTracker(
        prefs,
        (kind, data) async => sent.add((kind, data)),
        locate: () async => const VisitorPlace(countryCode: 'EG', country: 'Egypt', city: 'Cairo'),
      );
      return (tracker, sent);
    }

    test('records the place, keeps one visitor id and counts each project once', () async {
      final (tracker, sent) = await make();
      await tracker.recordVisit('/');
      await tracker.recordProjectView('hostn', projectName: 'HostN');
      await tracker.recordProjectView('hostn', projectName: 'HostN');
      expect(sent.map((s) => s.$1), [VisitKind.visit, VisitKind.projectView]);
      expect(sent.first.$2['countryCode'], 'EG');
      expect(sent.last.$2['projectName'], 'HostN');
      expect(sent.first.$2['visitorId'], sent.last.$2['visitorId']);
    });

    test('records nothing when turned off in this browser', () async {
      final (tracker, sent) = await make(skip: true);
      await tracker.recordVisit('/');
      await tracker.recordProjectView('hostn');
      expect(sent, isEmpty);
    });

    test('a failed lookup still records the visit', () async {
      SharedPreferences.setMockInitialValues({});
      final sent = <Map<String, dynamic>>[];
      final tracker = VisitTracker(
        await SharedPreferences.getInstance(),
        (_, data) async => sent.add(data),
        locate: () async => throw Exception('blocked'),
      );
      await tracker.recordVisit('/');
      expect(sent.single['countryCode'], '');
    });
  });

  for (final size in const [Size(360, 740), Size(1440, 900)]) {
    for (final empty in [false, true]) {
      testWidgets('overview lays out at ${size.width.toInt()}px${empty ? ' with no visits' : ''}', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final records = [
          for (var i = 0; i < 30; i++)
            _visit(
              '$i',
              visitor: 'v${i % 9}',
              code: ['EG', 'SA', 'AE', 'US', 'DE'][i % 5],
              country: 'A country with a rather long name $i',
              project: i.isEven ? bundledProjects[i % 6].id : null,
              ago: Duration(hours: i * 5),
              referrer: i % 3 == 0 ? 'linkedin.com' : '',
            ),
        ];
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: OverviewTab(
                leads: const AsyncSnapshot<List<Lead>>.withData(ConnectionState.active, []),
                projects: AsyncSnapshot<List<Project>>.withData(ConnectionState.active, bundledProjects),
                onOpen: (_) {},
                watchVisits: (kind, _) => Stream.value(empty ? const [] : records.where((r) => r.kind == kind).toList()),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(find.text('Visitors'), findsOneWidget);
        expect(find.text('Top countries'), findsOneWidget);
        if (empty) expect(find.text('No visitors in this period'), findsOneWidget);
        if (!empty) {
          await tester.scrollUntilVisible(
            find.text('Devices'),
            300,
            scrollable: find.byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down).first,
          );
          await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
          await tester.pump();
          await tester.tap(find.text('30 days'));
          await tester.pump();
          await tester.pump();
          expect(find.text('Site visits per day'), findsOneWidget);
        }
      });
    }
  }

  final leads = [
    for (var i = 0; i < 6; i++)
      Lead(
        id: 'l$i',
        status: LeadStatus.values[i % 3],
        createdAt: _now.subtract(Duration(hours: i * 20)),
        request: LeadDraft(
          name: ['Sara Ahmed', 'Omar', 'A person with a very long name indeed', 'Lina', 'Karim', 'Noor'][i],
          email: 'person$i@example.com',
          message: 'I need an app for my business. ' * (i + 1),
          need: i.isEven ? 'Mobile app' : null,
          budget: i == 0 ? r'$1,500 – $5,000' : null,
          phone: i == 0 ? '+20 100 000 0000' : null,
          projectName: i == 1 ? 'HostN' : null,
        ),
      ),
  ];

  Future<void> pumpScreen(WidgetTester tester, Size size, Widget screen) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: screen),
      ),
    );
    await tester.pump();
  }

  for (final size in const [Size(360, 740), Size(800, 1000), Size(1440, 900)]) {
    final width = size.width.toInt();

    testWidgets('leads list and details lay out at ${width}px', (tester) async {
      await pumpScreen(tester, size, LeadsTab(leads: AsyncSnapshot.withData(ConnectionState.active, leads)));
      expect(find.text('Leads'), findsOneWidget);
      expect(find.text('Add lead'), findsOneWidget);
      // Side by side on wide screens, the first lead open
      expect(find.text('Reply by email'), width >= 1440 ? findsOneWidget : findsNothing);
      await tester.enterText(find.byType(TextField).first, 'omar');
      await tester.pump();
      expect(find.text('Sara Ahmed'), findsNothing);
      expect(find.text('Omar'), findsWidgets);
    });

    testWidgets('projects list lays out at ${width}px', (tester) async {
      await pumpScreen(tester, size, ProjectsTab(projects: AsyncSnapshot.withData(ConnectionState.active, bundledProjects)));
      expect(find.text('Add project'), findsOneWidget);
      await tester.tap(find.text('Hidden'));
      await tester.pump();
      expect(find.text('No matching projects'), findsOneWidget);
    });

    testWidgets('sign-in page lays out at ${width}px', (tester) async {
      await pumpScreen(tester, size, const LoginPage());
      expect(find.text('Welcome back'), findsOneWidget);
    });
  }

  for (final size in const [Size(360, 740), Size(1440, 900)]) {
    testWidgets('the new lead form checks its fields at ${size.width.toInt()}px', (tester) async {
      await pumpScreen(tester, size, const LeadEditorPage());
      Future<void> save() async {
        await tester.tap(find.text('Add lead'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      await save();
      expect(find.text('Enter their name'), findsOneWidget);
      expect(find.text('Enter an email or a phone number'), findsOneWidget);
      expect(find.text('Write down what they need'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('Email')), 'not an email');
      await save();
      expect(find.text('Not a valid email'), findsOneWidget);

      // A phone number is enough
      await tester.enterText(find.byKey(const ValueKey('Email')), '');
      await tester.enterText(find.byKey(const ValueKey('Name')), 'Hany');
      await tester.enterText(find.byKey(const ValueKey('Phone or WhatsApp')), '+20 100 000 0000');
      await tester.enterText(find.byKey(const ValueKey('What they asked for')), 'A delivery app');
      await save();
      expect(find.text('Enter their name'), findsNothing);
      expect(find.text('Enter an email or a phone number'), findsNothing);
      // Past the checks it tries to save, which fails here as there's no Firebase
      expect(find.textContaining('The lead was not saved'), findsOneWidget);
    });
  }

  test('a lead added in the dashboard keeps where it came from', () {
    const draft = LeadDraft(name: 'Hany', email: '', message: 'A delivery app', phone: '+20 100', source: 'WhatsApp');
    expect(draft.toJson()['source'], 'WhatsApp');
    final lead = Lead.fromJson('x', {...draft.toJson(), 'status': 'contacted'}, _now);
    expect(lead.request.source, 'WhatsApp');
    expect(lead.status, LeadStatus.contacted);
  });
}
