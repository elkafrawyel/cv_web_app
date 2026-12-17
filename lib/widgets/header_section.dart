import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../l10n/site_strings.dart';
import '../data/project_store.dart';
import '../models/project.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'project_page.dart';
import 'reveal.dart';
import 'site_scaffold.dart';
import 'welcome_popup.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isSmall = context.isSmall;

    // Keeps the orbit rings and floating notes from spilling out of the section
    return ClipRect(
      child: Padding(
        padding: EdgeInsets.only(top: isSmall ? 40 : 72, bottom: isSmall ? 96 : 112),
        child: Wrapped(
          child: context.isWide
              ? const Row(
                  children: [
                    Expanded(flex: 11, child: _HeroCopy()),
                    SizedBox(width: 64),
                    Expanded(
                      flex: 9,
                      child: Align(alignment: Alignment.centerRight, child: _Stage()),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _HeroCopy(),
                    SizedBox(height: isSmall ? 44 : 56),
                    const Center(child: _Stage()),
                  ],
                ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSmall = context.isSmall;
    final titleSize = (context.screenWidth * 0.054).clamp(41.6, 67.2);
    final strings = context.strings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          child: Row(
            children: [
              const Hero(tag: WelcomePopup.portraitTag, child: Avatar(size: 76)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings.name, style: sans(17, colors.ink, weight: FontWeight.w600)),
                    Text(strings.experience, style: sans(15.2, colors.slate)),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isSmall ? 22 : 34),
        Reveal(
          order: 1,
          child: Semantics(
            header: true,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: titleSize * 8),
              child: Text(strings.headline, style: display(titleSize, colors.ink, weight: FontWeight.w800, height: 1.08)),
            ),
          ),
        ),
        SizedBox(height: isSmall ? 16 : 24),
        Reveal(
          order: 2,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Text(strings.intro, style: sans(isSmall ? 17.6 : 20, colors.slate)),
          ),
        ),
        SizedBox(height: isSmall ? 24 : 32),
        Reveal(
          order: 3,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(
                onPressed: () => context.read<SiteNavigator>().open(context, SiteSection.contact),
                child: Text(strings.startProject),
              ),
              OutlinedButton(
                onPressed: () => context.read<SiteNavigator>().open(context, SiteSection.contact, hiring: true),
                child: Text(strings.hireMe),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Reveal(
          order: 4,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StatusDot(),
              const SizedBox(width: 6),
              Flexible(child: Text(strings.openToWork, style: sans(15.2, colors.slate))),
            ],
          ),
        ),
      ],
    );
  }
}

/// The phone with the app icons, circled by orbits and floating notifications.
class _Stage extends StatelessWidget {
  const _Stage();

  @override
  Widget build(BuildContext context) {
    final screen = context.screenWidth;
    final isSmall = context.isSmall;
    final colors = context.colors;
    final strings = context.strings;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // How far the notes stick out on each side, as a share of the phone's width
          final (left, right) = screen > 1180
              ? (0.34, 0.26)
              : screen > 960
              ? (0.14, 0.08)
              : isSmall
              ? (4 / width, 4 / width)
              : (0.06, 0.06);
          final orbit = width * (screen > 960 ? 1.5 : 1.2);

          return AmbientMotion(
            builder: (context, seconds) {
              Widget float(Widget child, {required double amplitude, required double period, double phase = 0}) => AnimatedBuilder(
                animation: seconds,
                child: child,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, -amplitude * (1 - math.cos(2 * math.pi * (seconds.value / period + phase))) / 2),
                  child: child,
                ),
              );

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: OverflowBox(
                      minWidth: 0,
                      minHeight: 0,
                      maxWidth: orbit,
                      maxHeight: orbit,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: Size.square(orbit),
                          painter: _OrbitPainter(seconds, line: colors.line, dot: colors.slate.withValues(alpha: 0.3)),
                        ),
                      ),
                    ),
                  ),
                  float(const RepaintBoundary(child: _Phone()), amplitude: 10, period: 7),
                  Positioned(
                    top: isSmall ? -14 : 40,
                    left: -left * width,
                    child: float(_Note(FontAwesomeIcons.cartShopping, const Color(0xFF2563EB), strings.orderNote), amplitude: 8, period: 6),
                  ),
                  Positioned.fill(
                    left: null,
                    right: -right * width,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: float(
                        _Note(FontAwesomeIcons.bolt, const Color(0xFFFF9500), strings.chargingNote),
                        amplitude: 8,
                        period: 6,
                        phase: 0.3,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: isSmall ? -10 : 36,
                    left: -left * 0.8 * width,
                    child: float(
                      _Note(FontAwesomeIcons.check, const Color(0xFF06B6D4), strings.checkInNote),
                      amplitude: 8,
                      period: 6,
                      phase: 0.6,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  static const _columns = 4;
  static const _slots = 16;

  const _Phone();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSmall = context.isSmall;
    final projects = context.watch<ProjectStore>().projects;
    final iconSize = isSmall ? 52.0 : 60.0;

    final tiles = projects == null
        ? List.generate(_slots, (_) => _tile(context, _placeholder(colors.line, iconSize), ''))
        : _buildTiles(context, projects, iconSize);

    return Container(
      padding: EdgeInsets.all(isSmall ? 10 : 14),
      decoration: BoxDecoration(
        color: colors.frame,
        borderRadius: BorderRadius.circular(isSmall ? 38 : 46),
        boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 80, spreadRadius: -30, offset: const Offset(0, 40))],
      ),
      child: Container(
        padding: isSmall ? const EdgeInsets.fromLTRB(8, 26, 8, 22) : const EdgeInsets.fromLTRB(14, 34, 14, 28),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isSmall ? 30 : 34),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.screenTop, colors.screenBottom],
            stops: const [0, 0.6],
          ),
        ),
        child: Column(
          children: [
            EqualHeightGrid(columns: _columns, gap: 0, rowGap: isSmall ? 18 : 22, children: tiles),
            SizedBox(height: isSmall ? 14 : 18),
            ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LiveDot(border: colors.screenTop, size: 12),
                  const SizedBox(width: 6),
                  Text(context.strings.liveOnStores, style: sans(12, colors.slate, weight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTiles(BuildContext context, List<Project> projects, double iconSize) {
    final colors = context.colors;
    final hasMore = projects.length > _slots;
    final sorted = liveFirst([...projects.where((p) => p.featured), ...projects.where((p) => !p.featured)]);
    final shown = sorted.take(hasMore ? _slots - 1 : _slots).toList();

    return [
      for (final (index, project) in shown.indexed)
        Reveal(
          order: index ~/ 2,
          child: _tile(
            context,
            AppIcon(project, size: iconSize),
            project.name,
            live: project.isLive,
            onTap: () => Navigator.of(context).pushNamed(ProjectPage.routeFor(project)),
          ),
        ),
      if (hasMore)
        Reveal(
          order: _slots ~/ 2,
          child: _tile(
            context,
            Container(
              width: iconSize,
              height: iconSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(iconSize * 0.27),
                border: Border.all(color: colors.line, width: 1.5),
              ),
              child: Text('+${projects.length - shown.length}', style: display(16, colors.ink)),
            ),
            context.strings.moreApps,
            onTap: () => context.read<SiteNavigator>().open(context, SiteSection.work),
          ),
        ),
    ];
  }

  Widget _placeholder(Color color, double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(size * 0.27)),
  );

  Widget _tile(BuildContext context, Widget icon, String label, {VoidCallback? onTap, bool live = false}) => HoverBuilder(
    builder: (context, hovered) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      hoverColor: Colors.transparent,
      child: Column(
        children: [
          AnimatedSlide(
            offset: Offset(0, hovered ? -0.04 : 0),
            duration: const Duration(milliseconds: 150),
            child: live
                ? Stack(
                    clipBehavior: Clip.none,
                    children: [
                      icon,
                      // Like a notification dot: this app is out on the stores
                      PositionedDirectional(
                        top: -4,
                        end: -4,
                        child: Tooltip(
                          message: context.strings.liveOnStores,
                          child: Semantics(
                            label: context.strings.live,
                            child: _LiveDot(border: context.colors.screenTop),
                          ),
                        ),
                      ),
                    ],
                  )
                : icon,
          ),
          const SizedBox(height: 7),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: sans(11.5, context.colors.ink, weight: FontWeight.w500),
            ),
          ),
        ],
      ),
    ),
  );
}

class _LiveDot extends StatelessWidget {
  final Color border;
  final double size;

  const _LiveDot({required this.border, this.size = 16});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: const Color(0xFF22C55E),
      shape: BoxShape.circle,
      border: Border.all(color: border, width: size / 6),
    ),
  );
}

/// Decorative notification from one of the apps.
class _Note extends StatelessWidget {
  final IconData icon;
  final Color color;

  /// Title and detail.
  final (String, String) text;

  const _Note(this.icon, this.color, this.text);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSmall = context.isSmall;
    final iconSize = isSmall ? 30.0 : 36.0;
    final (title, detail) = text;

    return IgnorePointer(
      child: ExcludeSemantics(
        child: Container(
          padding: isSmall ? const EdgeInsetsDirectional.fromSTEB(7, 7, 12, 7) : const EdgeInsetsDirectional.fromSTEB(10, 10, 16, 10),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(isSmall ? 14 : 18),
            border: Border.all(color: colors.line),
            boxShadow: [
              BoxShadow(color: colors.shadow.withValues(alpha: 0.3), blurRadius: 40, spreadRadius: -18, offset: const Offset(0, 18)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: iconSize,
                height: iconSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(iconSize * 0.3)),
                child: FaIcon(icon, size: 15, color: onBrand(color)),
              ),
              SizedBox(width: isSmall ? 9 : 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: sans(14, colors.ink, weight: FontWeight.w700, height: 1.25)),
                  if (!isSmall) Text(detail, style: sans(12, colors.slate, height: 1.25)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  final Animation<double> seconds;
  final Color line;
  final Color dot;

  _OrbitPainter(this.seconds, {required this.line, required this.dot}) : super(repaint: seconds);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final scale = size.width / 600;

    // Dots fading out toward the edge
    final dotPaint = Paint();
    final step = 22 * scale;
    for (var x = step / 2; x < size.width; x += step) {
      for (var y = step / 2; y < size.height; y += step) {
        final distance = (Offset(x, y) - center).distance / (300 * scale);
        final strength = 1 - ((distance - 0.35) / 0.65).clamp(0.0, 1.0);
        if (strength <= 0) continue;
        dotPaint.color = dot.withValues(alpha: dot.a * strength);
        canvas.drawCircle(Offset(x, y), 1.4 * scale, dotPaint);
      }
    }

    _ring(canvas, center, 238 * scale, 2 * math.pi * seconds.value / 38, const Color(0xFF2563EB), 7 * scale);
    _ring(canvas, center, 290 * scale, -2 * math.pi * seconds.value / 60 - math.pi / 2, const Color(0xFFFF9500), 5 * scale);
  }

  void _ring(Canvas canvas, Offset center, double radius, double angle, Color moon, double moonRadius) {
    final paint = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final dashes = (2 * math.pi * radius / 12).round();
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, angle + i * 2 * math.pi / dashes, 0.5 * math.pi / dashes, false, paint);
    }
    canvas.drawCircle(center + Offset.fromDirection(angle, radius), moonRadius, Paint()..color = moon);
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.line != line || old.dot != dot;
}
