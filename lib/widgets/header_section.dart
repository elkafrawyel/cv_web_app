import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../config/profile.dart';
import '../data/project_store.dart';
import '../models/project.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'project_page.dart';
import 'reveal.dart';
import 'site_scaffold.dart';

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Reveal(child: _Welcome()),
        SizedBox(height: isSmall ? 22 : 34),
        Reveal(
          order: 1,
          child: Semantics(
            header: true,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: titleSize * 8),
              child: Text(Profile.headline, style: display(titleSize, colors.ink, weight: FontWeight.w800, height: 1.08)),
            ),
          ),
        ),
        SizedBox(height: isSmall ? 16 : 24),
        Reveal(
          order: 2,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Text(Profile.intro, style: sans(isSmall ? 17.6 : 20, colors.slate)),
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
                child: const Text('Start a project'),
              ),
              OutlinedButton(
                onPressed: () => context.read<SiteNavigator>().open(context, SiteSection.contact, hiring: true),
                child: const Text('Hire me'),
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
              Text('Open to new projects and job offers', style: sans(15.2, colors.slate)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Mahmoud's photo greeting the visitor.
class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSmall = context.isSmall;

    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Avatar(size: isSmall ? 96 : 124),
            const Positioned(right: -4, bottom: 0, child: _WavingHand()),
          ],
        ),
        SizedBox(width: isSmall ? 14 : 20),
        Flexible(
          child: Container(
            padding: isSmall
                ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
                : const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: colors.surface,
              // The sharp corner points at the photo, like a chat bubble
              borderRadius: const BorderRadius.all(Radius.circular(20)).copyWith(bottomLeft: const Radius.circular(4)),
              border: Border.all(color: colors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Profile.greeting, style: display(isSmall ? 19 : 23, colors.ink, height: 1.25)),
                const SizedBox(height: 4),
                Text(Profile.experience, style: sans(isSmall ? 14 : 15.2, colors.slate, height: 1.4)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Waves a few times when the page opens, then rests.
class _WavingHand extends StatelessWidget {
  const _WavingHand();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFFF9500),
        shape: BoxShape.circle,
        border: Border.all(color: context.colors.paper, width: 3),
      ),
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 2800),
        builder: (context, progress, child) => Transform.rotate(
          angle: 0.45 * math.sin(progress * 10 * math.pi) * (1 - progress),
          alignment: Alignment.bottomCenter,
          child: child,
        ),
        child: const FaIcon(FontAwesomeIcons.solidHand, size: 16, color: Color(0xFF14213D)),
      ),
    ),
  );
}

/// The phone with the app icons, circled by orbits and floating notifications.
class _Stage extends StatelessWidget {
  const _Stage();

  @override
  Widget build(BuildContext context) {
    final screen = context.screenWidth;
    final isSmall = context.isSmall;
    final colors = context.colors;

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
                    child: float(
                      const _Note(FontAwesomeIcons.cartShopping, Color(0xFF2563EB), 'Order #1042 paid', 'BirdEye POS, just now'),
                      amplitude: 8,
                      period: 6,
                    ),
                  ),
                  Positioned.fill(
                    left: null,
                    right: -right * width,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: float(
                        const _Note(FontAwesomeIcons.bolt, Color(0xFFFF9500), 'Charging complete', 'MegaPlug, 42 kWh delivered'),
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
                      const _Note(FontAwesomeIcons.check, Color(0xFF06B6D4), 'Check-in recorded', 'Rassd, 08:57 AM'),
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
        child: EqualHeightGrid(columns: _columns, gap: 0, rowGap: isSmall ? 18 : 22, children: tiles),
      ),
    );
  }

  List<Widget> _buildTiles(BuildContext context, List<Project> projects, double iconSize) {
    final colors = context.colors;
    final hasMore = projects.length > _slots;
    final sorted = [...projects.where((p) => p.featured), ...projects.where((p) => !p.featured)];
    final shown = sorted.take(hasMore ? _slots - 1 : _slots).toList();

    return [
      for (final (index, project) in shown.indexed)
        Reveal(
          order: index ~/ 2,
          child: _tile(
            context,
            AppIcon(project, size: iconSize),
            project.name,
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
            'More apps',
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

  Widget _tile(BuildContext context, Widget icon, String label, {VoidCallback? onTap}) => HoverBuilder(
    builder: (context, hovered) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      hoverColor: Colors.transparent,
      child: Column(
        children: [
          AnimatedSlide(offset: Offset(0, hovered ? -0.04 : 0), duration: const Duration(milliseconds: 150), child: icon),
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

/// Decorative notification from one of the apps.
class _Note extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String detail;

  const _Note(this.icon, this.color, this.title, this.detail);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSmall = context.isSmall;
    final iconSize = isSmall ? 30.0 : 36.0;

    return IgnorePointer(
      child: ExcludeSemantics(
        child: Container(
          padding: isSmall ? const EdgeInsets.fromLTRB(7, 7, 12, 7) : const EdgeInsets.fromLTRB(10, 10, 16, 10),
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
