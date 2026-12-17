import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/profile.dart';
import '../l10n/site_strings.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';
import '../site_router.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import 'common.dart';
import 'moving_background.dart';
import 'reveal.dart';

/// Places on the home page that links can point to.
enum SiteSection { work, experience, about, contact }

/// Takes visitors to a section of the home page, from any page.
class SiteNavigator extends ChangeNotifier {
  /// Where the home page scrolls to; null for the top.
  SiteSection? target;

  /// Counts the times the visitor asked to open a section, so the form acts on each request
  /// once, and not again when the browser's back and forward pass by the same section.
  int requests = 0;

  /// Set when the visitor asks for something like an existing project.
  String? projectName;

  /// Whether the visitor came to the form to offer a job.
  bool hiring = false;

  /// Opens [section] as a new page in the browser's history.
  void open(BuildContext context, SiteSection section, {String? projectName, bool hiring = false}) {
    requests++;
    this.hiring = hiring;
    if (projectName != null) this.projectName = projectName;
    SiteRouter.of(context).go(SiteLocation.home(section));
  }

  /// Scrolls the home page to [section], or to the top, without touching history.
  void scrollTo(SiteSection? section) {
    target = section;
    notifyListeners();
  }
}

/// Navigation bar, scrolling body, footer and WhatsApp button shared by every page.
class SiteScaffold extends StatefulWidget {
  static const navHeight = 68.0;

  final ScrollController? controller;

  /// Shows how far down the page the visitor is, in this color.
  final Color? progressColor;
  final List<Widget> children;

  const SiteScaffold({super.key, this.controller, this.progressColor, required this.children});

  @override
  State<SiteScaffold> createState() => _SiteScaffoldState();
}

class _SiteScaffoldState extends State<SiteScaffold> {
  final ViewportSignal _signal = ViewportSignal();
  final ValueNotifier<double> _progress = ValueNotifier(0);
  // Keeps the page's state when text selection is switched on or off around it
  final GlobalKey _contentKey = GlobalKey();

  @override
  void dispose() {
    _signal.dispose();
    _progress.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollMetrics metrics, int depth) {
    if (depth == 0 && metrics.axis == Axis.vertical) {
      _progress.value = metrics.maxScrollExtent <= 0 ? 0 : (metrics.pixels / metrics.maxScrollExtent).clamp(0, 1);
      _signal.ping();
    }
    return false;
  }

  /// Lets visitors select and copy text with the mouse, like on any website. Only on the page in front:
  /// pages underneath aren't laid out, and selection would try to measure their text.
  Widget _selectable(BuildContext context, Widget content) {
    final keyed = KeyedSubtree(key: _contentKey, child: content);
    return ModalRoute.isCurrentOf(context) ?? true ? SelectionArea(child: keyed) : keyed;
  }

  @override
  Widget build(BuildContext context) {
    final progressColor = widget.progressColor;
    final strings = context.strings;

    return ListenableProvider.value(
      value: _signal,
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () => openUrl(context, Profile.whatsappUrl(strings.whatsappGreeting)),
          tooltip: strings.chatOnWhatsapp,
          heroTag: null,
          backgroundColor: AppTheme.whatsapp,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: const CircleBorder(),
          child: const FaIcon(FontAwesomeIcons.whatsapp, size: 26),
        ),
        // Expanded, or the stack would only be as tall as the nav bar
        body: SizedBox.expand(
          child: Stack(
            children: [
              // Stays put while the page scrolls over it
              const Positioned.fill(child: MovingBackground()),
              Positioned.fill(
                top: SiteScaffold.navHeight + MediaQuery.paddingOf(context).top,
                // The metrics listener also catches content growing or shrinking without any scrolling
                child: NotificationListener<ScrollMetricsNotification>(
                  onNotification: (notification) => _onScroll(notification.metrics, notification.depth),
                  child: NotificationListener<ScrollUpdateNotification>(
                    onNotification: (notification) => _onScroll(notification.metrics, notification.depth),
                    child: SingleChildScrollView(
                      controller: widget.controller,
                      child: _selectable(context, Column(children: [...widget.children, const _Footer()])),
                    ),
                  ),
                ),
              ),
              const _NavBar(),
              if (progressColor != null)
                Align(
                  alignment: AlignmentDirectional.topStart,
                  child: ValueListenableBuilder(
                    valueListenable: _progress,
                    builder: (context, progress, _) => FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(height: 3, color: progressColor),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSmall = context.isSmall;
    final navigator = context.read<SiteNavigator>();
    final strings = context.strings;

    Widget link(String label, SiteSection section) => TextButton(
      onPressed: () => navigator.open(context, section),
      style: ButtonStyle(
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 13)),
        foregroundColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.hovered) ? colors.ink : colors.slate),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        textStyle: WidgetStatePropertyAll(sans(16, colors.slate, weight: FontWeight.w500)),
      ),
      child: Text(label),
    );

    return Container(
      // See-through, so the moving background shows behind it
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.line.withValues(alpha: 0.6))),
      ),
      child: SafeArea(
        bottom: false,
        child: Wrapped(
          child: SizedBox(
            height: SiteScaffold.navHeight - 1,
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: InkWell(
                      onTap: () => SiteRouter.of(context).go(const SiteLocation.home()),
                      borderRadius: BorderRadius.circular(6),
                      child: Text(
                        strings.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: display(isSmall ? 16 : 18.4, colors.ink, height: 1.6),
                      ),
                    ),
                  ),
                ),
                if (!isSmall) ...[
                  link(strings.work, SiteSection.work),
                  link(strings.experienceNav, SiteSection.experience),
                  link(strings.aboutNav, SiteSection.about),
                  const SizedBox(width: 13),
                ],
                const LanguageSwitch(),
                const SizedBox(width: 8),
                const _ThemeToggle(),
                if (context.screenWidth > 360) ...[
                  SizedBox(width: isSmall ? 10 : 26),
                  FilledButton(
                    onPressed: () => navigator.open(context, SiteSection.contact),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: EdgeInsets.symmetric(horizontal: isSmall ? 12 : 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      textStyle: sans(isSmall ? 13.6 : 14.7, colors.onButton, weight: FontWeight.w600),
                    ),
                    child: Text(strings.startProject),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return IconButton(
      onPressed: () => context.read<ThemeProvider>().setDark(!isDark),
      tooltip: isDark ? context.strings.toLightMode : context.strings.toDarkMode,
      style: IconButton.styleFrom(
        fixedSize: const Size(40, 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: context.colors.line, width: 1.5),
        ),
      ),
      // The sun and moon turn as they swap
      icon: AnimatedSwitcher(
        duration: context.reduceMotion ? Duration.zero : AppTheme.switchDuration,
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween(begin: -0.25, end: 0.0).animate(animation),
          child: ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          ),
        ),
        child: Icon(
          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          key: ValueKey(isDark),
          size: 20,
          color: context.colors.ink,
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = sans(14.7, colors.slate);
    final strings = context.strings;

    Widget link(String label, String url) => InkWell(
      onTap: () => openUrl(context, url),
      child: Text(label, style: style),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 30, bottom: 40),
      child: Wrapped(
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 24,
          runSpacing: 12,
          children: [
            Text('© ${DateTime.now().year} ${strings.name}${strings.isArabic ? '،' : ','} ${strings.location}', style: style),
            Wrap(
              spacing: 20,
              runSpacing: 8,
              children: [
                link(strings.email, Profile.emailUrl),
                link('GitHub', Profile.githubUrl),
                link('LinkedIn', Profile.linkedinUrl),
                link(strings.cvPdf, Profile.cvUrl),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Switches the site between English and Arabic. Shows the language it switches to, in that language.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = context.strings;
    final other = strings.isArabic ? SiteLanguage.english : SiteLanguage.arabic;

    return Tooltip(
      message: strings.switchLanguage,
      child: OutlinedButton(
        onPressed: () => context.read<LanguageProvider>().select(other),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(40, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          side: BorderSide(color: colors.line, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          // Short on phones, where the nav bar is tight
          context.isSmall ? (other == SiteLanguage.arabic ? 'ع' : 'EN') : other.name,
          semanticsLabel: other.name,
          // Each name in its own script's font, whatever language the page is in
          style: other == SiteLanguage.arabic
              ? GoogleFonts.ibmPlexSansArabic(fontSize: 14.7, color: colors.ink, fontWeight: FontWeight.w600, height: 1.3)
              : sans(14.7, colors.ink, weight: FontWeight.w600),
        ),
      ),
    );
  }
}
