import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../l10n/site_strings.dart';
import '../site_router.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'moving_background.dart';
import 'reveal.dart';
import 'site_scaffold.dart';

/// Greets the visitor. The photo flies in from the page and back when the popup closes.
class WelcomePopup extends StatelessWidget {
  /// Shared with the photo on the home page.
  static const portraitTag = 'portrait';

  final Animation<double> entrance;

  const WelcomePopup._(this.entrance);

  static Future<void> show(BuildContext context) {
    final still = context.reduceMotion;
    // A page route rather than a dialog: photos only fly between page routes
    return SiteRouter.of(context).showPopup(
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: true,
        barrierLabel: context.strings.closeWelcome,
        barrierColor: const Color(0xB30A1020),
        transitionDuration: still ? Duration.zero : const Duration(milliseconds: 1000),
        reverseTransitionDuration: still ? Duration.zero : const Duration(milliseconds: 450),
        pageBuilder: (context, animation, _) => WelcomePopup._(animation),
      ),
    );
  }

  /// Fades and slides [child] up after the ones before it.
  Widget _step(int order, Widget child) {
    final start = 0.3 + order * 0.1;
    final progress = entrance.drive(CurveTween(curve: Interval(start, start + 0.3, curve: Curves.easeOutCubic)));
    return FadeTransition(
      opacity: progress,
      alwaysIncludeSemantics: true,
      child: AnimatedBuilder(
        animation: progress,
        child: child,
        builder: (context, child) => Transform.translate(offset: Offset(0, 30 * (1 - progress.value)), child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSmall = context.isSmall;
    final navigator = context.read<SiteNavigator>();
    final strings = context.strings;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Portrait(
          size: MediaQuery.sizeOf(context).height < 560
              ? 100
              : isSmall
              ? 136
              : 184,
        ),
        SizedBox(height: isSmall ? 24 : 30),
        _step(
          0,
          Semantics(
            header: true,
            child: Text(
              strings.greeting,
              textAlign: TextAlign.center,
              style: display(isSmall ? 34 : 50, colors.ink, weight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _step(
          1,
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Text(strings.welcome, textAlign: TextAlign.center, style: sans(isSmall ? 16.8 : 19, colors.prose)),
          ),
        ),
        SizedBox(height: isSmall ? 24 : 30),
        _step(
          2,
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              // Opening a section also closes the popup
              FilledButton(
                autofocus: true,
                onPressed: () => navigator.open(context, SiteSection.contact),
                child: Text(strings.startProject),
              ),
              OutlinedButton(onPressed: () => navigator.open(context, SiteSection.contact, hiring: true), child: Text(strings.hireMe)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _step(
          3,
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              foregroundColor: colors.prose,
              minimumSize: const Size(0, 44),
              textStyle: sans(16, colors.prose, weight: FontWeight.w500),
            ),
            child: Text(strings.justLooking),
          ),
        ),
      ],
    );

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: strings.welcomeLabel,
      child: ChangeNotifierProvider(
        // For the moving parts, which pause when they leave the screen
        create: (_) => ViewportSignal(),
        child: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Center(
            child: FadeTransition(
              opacity: entrance.drive(CurveTween(curve: const Interval(0, 0.25))),
              child: ScaleTransition(
                scale: entrance.drive(
                  Tween(begin: 0.7, end: 1.0).chain(CurveTween(curve: const Interval(0, 0.6, curve: Curves.easeOutBack))),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Material(
                    color: colors.surface,
                    clipBehavior: Clip.antiAlias,
                    elevation: 24,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isSmall ? 28 : 36)),
                    child: Stack(
                      children: [
                        Positioned.fill(child: MovingBackground(fadeTo: colors.surface)),
                        SingleChildScrollView(
                          padding: isSmall ? const EdgeInsets.fromLTRB(20, 48, 20, 20) : const EdgeInsets.fromLTRB(48, 56, 48, 28),
                          child: SizedBox(width: double.infinity, child: content),
                        ),
                        // Arabic speakers who landed on the English site, and the other way round, can switch right away
                        const PositionedDirectional(top: 16, start: 16, child: LanguageSwitch()),
                        PositionedDirectional(
                          top: 12,
                          end: 12,
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            tooltip: strings.close,
                            color: colors.ink,
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The photo with rings spreading out of it, a burst of confetti and a waving hand.
class _Portrait extends StatelessWidget {
  final double size;

  const _Portrait({required this.size});

  @override
  Widget build(BuildContext context) {
    final still = context.reduceMotion;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: AmbientMotion(builder: (context, seconds) => CustomPaint(painter: _RingsPainter(seconds))),
        ),
        if (!still)
          Positioned.fill(
            child: TweenAnimationBuilder(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 2600),
              // Waits for the photo to land
              curve: const Interval(0.28, 1, curve: Curves.easeOutCubic),
              builder: (context, progress, _) => CustomPaint(painter: _ConfettiPainter(progress)),
            ),
          ),
        Hero(
          tag: WelcomePopup.portraitTag,
          child: Avatar(size: size),
        ),
        PositionedDirectional(
          end: -size * 0.04,
          bottom: -size * 0.02,
          child: _WavingHand(size: size * 0.36),
        ),
      ],
    );
  }
}

class _RingsPainter extends CustomPainter {
  static const _count = 3;
  static const _period = 6;

  final Animation<double> seconds;

  _RingsPainter(this.seconds) : super(repaint: seconds);

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _count; i++) {
      final progress = (seconds.value / _period + i / _count) % 1;
      canvas.drawCircle(
        size.center(Offset.zero),
        size.width / 2 * (1 + 0.55 * progress),
        Paint()
          ..color = const Color(0xFF2563EB).withValues(alpha: 0.35 * (1 - progress))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => false;
}

class _ConfettiPainter extends CustomPainter {
  static const _colors = [Color(0xFF2563EB), Color(0xFFFF9500), Color(0xFF06B6D4), Color(0xFF8B5CF6), Color(0xFFE91E63), Color(0xFF22C55E)];
  static const _count = 42;

  final double progress;

  const _ConfettiPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    // Same seed every frame, so each piece keeps its own path
    final random = math.Random(7);
    for (var i = 0; i < _count; i++) {
      final angle = 2 * math.pi * (i + random.nextDouble()) / _count;
      final distance = size.width * (0.4 + (0.4 + 1.2 * random.nextDouble()) * progress);
      final position = size.center(Offset.fromDirection(angle, distance)) + Offset(0, size.height * 0.6 * progress * progress);
      final length = 6 + 6 * random.nextDouble();
      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(angle + 8 * progress * (random.nextDouble() - 0.5));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: length, height: 6), const Radius.circular(2)),
        Paint()..color = _colors[i % _colors.length].withValues(alpha: math.min(1, 2 * (1 - progress))),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}

/// A waving hand that waves again every few seconds. Google's Noto emoji, Apache License 2.0.
class _WavingHand extends StatefulWidget {
  final double size;

  const _WavingHand({required this.size});

  @override
  State<_WavingHand> createState() => _WavingHandState();
}

class _WavingHandState extends State<_WavingHand> with SingleTickerProviderStateMixin {
  // Waves for the first 40% of each loop, then rests
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 4500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.reduceMotion ? _loop.stop() : _loop.repeat();
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: widget.size,
      height: widget.size,
      padding: EdgeInsets.all(widget.size * 0.17),
      decoration: BoxDecoration(
        color: context.colors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: context.colors.line),
        boxShadow: [BoxShadow(color: context.colors.shadow.withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: AnimatedBuilder(
        animation: _loop,
        builder: (context, child) {
          final wave = (_loop.value / 0.4).clamp(0.0, 1.0);
          // Swings from the wrist, a little less each time
          return Transform.rotate(
            angle: 0.42 * math.sin(wave * 6 * math.pi) * (1 - wave),
            alignment: const Alignment(0.6, 0.8),
            child: child,
          );
        },
        child: SvgPicture.asset('assets/images/wave.svg', excludeFromSemantics: true),
      ),
    ),
  );
}
