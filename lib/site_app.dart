import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/project_store.dart';
import 'data/visit_tracker.dart';
import 'l10n/site_strings.dart';
import 'models/projects_list.dart';
import 'providers/language_provider.dart';
import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';
import 'widgets/about_section.dart';
import 'widgets/contact_section.dart';
import 'widgets/experience_section.dart';
import 'widgets/header_section.dart';
import 'widgets/help_section.dart';
import 'widgets/lead_form.dart';
import 'widgets/project_page.dart';
import 'widgets/projects_section.dart';
import 'widgets/site_scaffold.dart';
import 'widgets/welcome_popup.dart';

/// The public portfolio.
class SiteApp extends StatelessWidget {
  final SharedPreferences prefs;
  final ProjectStore Function() createStore;
  final LeadSender sendLead;

  /// Counts visits and project views. Null in tests.
  final VisitTracker? tracker;

  const SiteApp({super.key, required this.prefs, required this.createStore, required this.sendLead, this.tracker});

  static Route<void> _buildRoute(RouteSettings settings) => switch (Uri.parse(settings.name ?? '/').pathSegments) {
    ['work', final id] => MaterialPageRoute(
      settings: settings,
      builder: (_) => ProjectPage(projectId: id),
    ),
    _ => MaterialPageRoute(
      settings: const RouteSettings(name: '/'),
      builder: (_) => const HomePage(),
    ),
  };

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
        ChangeNotifierProvider(create: (_) => LanguageProvider(prefs)),
        ChangeNotifierProvider(create: (_) => createStore()),
        ChangeNotifierProvider(create: (_) => SiteNavigator()),
        Provider<LeadSender>.value(value: sendLead),
        if (tracker case final tracker?)
          Provider(
            create: (context) => ProjectViewObserver(
              tracker,
              nameOf: (id) => (context.read<ProjectStore>().find(id) ?? bundledProjects.where((p) => p.id == id).firstOrNull)?.name,
            ),
          ),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, theme, language, _) => MaterialApp(
          title: language.strings.pageTitle,
          locale: language.locale,
          supportedLocales: [for (final language in SiteLanguage.values) language.locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.mode,
          themeAnimationDuration: AppTheme.switchDuration,
          themeAnimationCurve: Curves.easeInOut,
          onGenerateRoute: _buildRoute,
          navigatorObservers: [if (tracker != null) context.read<ProjectViewObserver>()],
          // Keeps the home page underneath when a project link is opened directly, so "back" works
          onGenerateInitialRoutes: (name) => [
            _buildRoute(const RouteSettings(name: '/')),
            if (name.startsWith('/work/')) _buildRoute(RouteSettings(name: name)),
          ],
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<SiteSection, GlobalKey> _keys = {for (final section in SiteSection.values) section: GlobalKey()};
  late final SiteNavigator _navigator = context.read<SiteNavigator>();
  late final Timer _welcome;

  @override
  void initState() {
    super.initState();
    _navigator.addListener(_scrollToTarget);
    // Lets the page show first. Skipped for visitors who opened a project link or already went somewhere.
    _welcome = Timer(const Duration(milliseconds: 700), () {
      if (_navigator.target == null && ModalRoute.of(context)!.isCurrent) WelcomePopup.show(context);
    });
  }

  @override
  void dispose() {
    _welcome.cancel();
    _navigator.removeListener(_scrollToTarget);
    super.dispose();
  }

  void _scrollToTarget() {
    // Next frame: this page has no layout yet when the visitor comes from a project page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[_navigator.target]?.currentContext;
      if (!mounted || target == null || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      );
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  Widget build(BuildContext context) => Title(
    title: context.strings.pageTitle,
    color: context.colors.ink,
    child: SiteScaffold(
      children: [
        const HeaderSection(),
        const HelpSection(),
        ProjectsSection(key: _keys[SiteSection.work]),
        ExperienceSection(key: _keys[SiteSection.experience]),
        AboutSection(key: _keys[SiteSection.about]),
        ContactSection(key: _keys[SiteSection.contact]),
      ],
    ),
  );
}
