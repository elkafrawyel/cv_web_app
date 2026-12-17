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
import 'site_router.dart';
import 'theme/app_theme.dart';
import 'widgets/about_section.dart';
import 'widgets/contact_section.dart';
import 'widgets/experience_section.dart';
import 'widgets/header_section.dart';
import 'widgets/help_section.dart';
import 'widgets/lead_form.dart';
import 'widgets/page_meta.dart';
import 'widgets/projects_section.dart';
import 'widgets/site_scaffold.dart';
import 'widgets/welcome_popup.dart';

/// The public portfolio.
class SiteApp extends StatefulWidget {
  final SharedPreferences prefs;
  final ProjectStore Function() createStore;
  final LeadSender sendLead;

  /// Counts visits and project views. Null in tests.
  final VisitTracker? tracker;

  const SiteApp({super.key, required this.prefs, required this.createStore, required this.sendLead, this.tracker});

  @override
  State<SiteApp> createState() => _SiteAppState();
}

class _SiteAppState extends State<SiteApp> {
  final SiteNavigator _sections = SiteNavigator();
  late final SiteRouter _router = SiteRouter(_sections, home: const HomePage());

  @override
  void dispose() {
    _router.dispose();
    _sections.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(widget.prefs)),
        ChangeNotifierProvider(create: (_) => LanguageProvider(widget.prefs)),
        ChangeNotifierProvider(create: (_) => widget.createStore()),
        ChangeNotifierProvider.value(value: _sections),
        Provider<LeadSender>.value(value: widget.sendLead),
        if (widget.tracker case final tracker?)
          Provider<NavigatorObserver>(
            create: (context) => ProjectViewObserver(
              tracker,
              nameOf: (id) => (context.read<ProjectStore>().find(id) ?? bundledProjects.where((p) => p.id == id).firstOrNull)?.name,
            ),
          ),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, theme, language, _) => MaterialApp.router(
          title: language.strings.pageTitle,
          locale: language.locale,
          supportedLocales: [for (final language in SiteLanguage.values) language.locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.mode,
          themeAnimationDuration: AppTheme.switchDuration,
          themeAnimationCurve: Curves.easeInOut,
          // Each page and section has its own address, and back and forward go through them
          routerDelegate: _router,
          routeInformationParser: const SiteRouteParser(),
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
  final ScrollController _scroll = ScrollController();
  late final Timer _welcome;

  @override
  void initState() {
    super.initState();
    _navigator.addListener(_scrollToTarget);
    // Opened at a section's own address. Again once the projects arrive, as they push the sections below down.
    if (_navigator.target != null) {
      _scrollToTarget();
      final store = context.read<ProjectStore>();
      if (store.projects == null) {
        void onLoaded() {
          if (store.projects == null) return;
          store.removeListener(onLoaded);
          if (mounted) _scrollToTarget();
        }

        store.addListener(onLoaded);
      }
    }
    // Lets the page show first. Skipped for visitors who opened a project link or already went somewhere.
    _welcome = Timer(const Duration(milliseconds: 700), () {
      if (_navigator.target == null && ModalRoute.of(context)!.isCurrent) WelcomePopup.show(context);
    });
  }

  @override
  void dispose() {
    _welcome.cancel();
    _navigator.removeListener(_scrollToTarget);
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToTarget() {
    // Next frame: this page has no layout yet when the visitor comes from a project page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final duration = context.reduceMotion ? Duration.zero : const Duration(milliseconds: 700);
      const curve = Curves.easeInOutCubic;
      if (_navigator.target == null) {
        if (_scroll.hasClients) _scroll.animateTo(0, duration: duration, curve: curve);
        return;
      }
      final target = _keys[_navigator.target]?.currentContext;
      if (target == null || !target.mounted) return;
      Scrollable.ensureVisible(target, duration: duration, curve: curve);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  Widget build(BuildContext context) => PageMeta(
    title: context.strings.pageTitle,
    path: '/',
    child: SiteScaffold(
      controller: _scroll,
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
