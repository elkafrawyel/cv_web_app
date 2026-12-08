import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';

/// Pinged whenever the visible part of the page may have changed (scroll or layout).
class ViewportSignal extends ChangeNotifier {
  void ping() => notifyListeners();
}

/// Fades and slides [child] up the first time it enters the viewport.
class Reveal extends StatefulWidget {
  final Widget child;

  /// Position among items that appear together; later ones start later.
  final int order;

  const Reveal({super.key, required this.child, this.order = 0});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 700);

  late final Duration _delay = const Duration(milliseconds: 90) * widget.order;
  late final AnimationController _controller = AnimationController(vsync: this, duration: _duration + _delay);
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(_delay.inMilliseconds / (_duration + _delay).inMilliseconds, 1, curve: const Cubic(0.2, 0.8, 0.2, 1)),
  );
  late final ViewportSignal _signal = context.read<ViewportSignal>();

  @override
  void initState() {
    super.initState();
    _signal.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    if (box.localToGlobal(Offset.zero).dy > MediaQuery.sizeOf(context).height - 40) return;

    _signal.removeListener(_check);
    context.reduceMotion ? _controller.value = 1 : _controller.forward();
  }

  @override
  void dispose() {
    _signal.removeListener(_check);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _progress,
    // Screen readers should reach the content before it has animated in
    alwaysIncludeSemantics: true,
    child: AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) => Transform.translate(offset: Offset(0, 26 * (1 - _progress.value)), child: child),
    ),
  );
}

/// Drives endless decorative motion, pausing while off screen. The value is in seconds.
class AmbientMotion extends StatefulWidget {
  final Widget Function(BuildContext context, Animation<double> seconds) builder;

  const AmbientMotion({super.key, required this.builder});

  @override
  State<AmbientMotion> createState() => _AmbientMotionState();
}

class _AmbientMotionState extends State<AmbientMotion> with SingleTickerProviderStateMixin {
  // A whole number of every loop used on the page (6, 7, 14, 15, 19, 20, 21, 24, 28, 38 and 60 s), so restarting doesn't jump
  static const _period = 15960;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    upperBound: _period.toDouble(),
    duration: const Duration(seconds: _period),
  );
  late final ViewportSignal _signal = context.read<ViewportSignal>();

  @override
  void initState() {
    super.initState();
    _signal.addListener(_update);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  void _update() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final visible = top < MediaQuery.sizeOf(context).height && top + box.size.height > 0;
    final shouldRun = visible && !context.reduceMotion;
    if (shouldRun == _controller.isAnimating) return;
    shouldRun ? _controller.repeat() : _controller.stop();
  }

  @override
  void dispose() {
    _signal.removeListener(_update);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}
