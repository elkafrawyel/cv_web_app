import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../config/profile.dart';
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
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: true,
        barrierLabel: 'Close the welcome message',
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
              Profile.greeting,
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
            child: Text(Profile.welcome, textAlign: TextAlign.center, style: sans(isSmall ? 16.8 : 19, colors.prose)),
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
                child: const Text('Start a project'),
              ),
              OutlinedButton(onPressed: () => navigator.open(context, SiteSection.contact, hiring: true), child: const Text('Hire me')),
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
            child: const Text('Just looking around'),
          ),
        ),
      ],
    );

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'Welcome',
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
                        Positioned(
                          top: 12,
                          right: 12,
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            tooltip: 'Close',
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
        Positioned(right: size * 0.01, bottom: size * 0.01, child: const _WavingHand()),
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

/// Waves a few times, then rests.
class _WavingHand extends StatelessWidget {
  const _WavingHand();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 50,
      height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFFF9500),
        shape: BoxShape.circle,
        border: Border.all(color: context.colors.surface, width: 3),
      ),
      child: TweenAnimationBuilder(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 4000),
        builder: (context, progress, child) => Transform.rotate(
          angle: 0.45 * math.sin(progress * 10 * math.pi) * (1 - progress),
          alignment: Alignment.bottomCenter,
          child: child,
        ),
        child: const FaIcon(FontAwesomeIcons.solidHand, size: 22, color: Color(0xFF14213D)),
      ),
    ),
  );
}
