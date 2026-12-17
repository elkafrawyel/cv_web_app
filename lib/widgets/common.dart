import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../l10n/site_strings.dart';
import '../models/project.dart';
import '../theme/app_theme.dart';

/// Centers page content at the shared maximum width.
class Wrapped extends StatelessWidget {
  final Widget child;

  const Wrapped({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: context.isSmall ? 16 : 24),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1160),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

class Heading extends StatelessWidget {
  final String text;
  final double size;

  const Heading(this.text, {super.key, this.size = 39});

  @override
  Widget build(BuildContext context) => Semantics(header: true, child: Text(text, style: display(size, context.colors.ink)));
}

/// Tracks hover for pointer feedback.
class HoverBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered) builder;

  const HoverBuilder({super.key, required this.builder});

  @override
  State<HoverBuilder> createState() => _HoverBuilderState();
}

class _HoverBuilderState extends State<HoverBuilder> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: widget.builder(context, _hovered),
  );
}

/// Bordered surface. Focusable and clickable when [onTap] is set.
class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? hoverBorder;
  final VoidCallback? onTap;

  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.radius = 20,
    this.hoverBorder,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return HoverBuilder(
      builder: (context, hovered) => Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: hovered ? hoverBorder ?? colors.line : colors.line),
        ),
        child: InkWell(
          onTap: onTap,
          hoverColor: Colors.transparent,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A project's home-screen icon: its initials on its brand color.
class AppIcon extends StatelessWidget {
  final Project project;
  final double size;

  const AppIcon(this.project, {super.key, this.size = 60});

  @override
  Widget build(BuildContext context) => MonogramIcon(text: project.initials, color: project.color, size: size);
}

class MonogramIcon extends StatelessWidget {
  final String text;
  final Color color;
  final double size;

  const MonogramIcon({super.key, required this.text, required this.color, this.size = 60});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.27),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [mix(color, size > 80 ? 0.82 : 0.95, Colors.white), color],
          stops: const [0, 0.6],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: size * 0.24,
            spreadRadius: -size * 0.1,
            offset: Offset(0, size * 0.14),
          ),
        ],
      ),
      child: Text(text, style: display(size * 0.33, onBrand(color), weight: size > 80 ? FontWeight.w800 : FontWeight.w700)),
    ),
  );
}

/// Small rounded label.
class Pill extends StatelessWidget {
  final String text;
  final Color? color;
  final Color? background;
  final Color? border;
  final double size;
  final double radius;
  final FontWeight weight;
  final EdgeInsets padding;

  const Pill(
    this.text, {
    super.key,
    this.color,
    this.background,
    this.border,
    this.size = 12.5,
    this.radius = 999,
    this.weight = FontWeight.w500,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(radius),
      border: border == null ? null : Border.all(color: border!),
    ),
    child: Text(text, style: sans(size, color ?? context.colors.ink, weight: weight, height: 1.4)),
  );
}

/// A choice that can be on or off: filters and form answers.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final bool showDot;
  final VoidCallback? onTap;

  const ChoicePill({super.key, required this.label, required this.selected, this.showDot = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: HoverBuilder(
        builder: (context, hovered) => Material(
          color: selected ? colors.button : (showDot ? colors.surface : Colors.transparent),
          clipBehavior: Clip.antiAlias,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected
                  ? colors.button
                  : hovered
                  ? colors.slate
                  : colors.line,
              width: 1.5,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected && showDot)
                    const Padding(
                      padding: EdgeInsetsDirectional.only(end: 8),
                      child: Icon(Icons.circle, size: 7, color: Color(0xFF4ADE80)),
                    ),
                  Text(
                    label,
                    style: sans(
                      14.7,
                      selected
                          ? colors.onButton
                          : showDot || hovered
                          ? colors.ink
                          : colors.slate,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Marks apps that are out on an app store.
class LiveBadge extends StatelessWidget {
  final double size;

  const LiveBadge({super.key, this.size = 12.5});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: context.strings.liveOnStores,
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: size * 0.7, vertical: size * 0.2),
        decoration: BoxDecoration(
          color: colors.liveBackground,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.live.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size * 0.5,
              height: size * 0.5,
              decoration: BoxDecoration(color: colors.live, shape: BoxShape.circle),
            ),
            SizedBox(width: size * 0.4),
            Text(context.strings.live, style: sans(size, colors.live, weight: FontWeight.w700, height: 1.4)),
          ],
        ),
      ),
    );
  }
}

/// Green "available" dot with a soft ring.
class StatusDot extends StatelessWidget {
  final double size;

  const StatusDot({super.key, this.size = 9});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    margin: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: context.colors.live,
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: context.colors.live.withValues(alpha: 0.18), spreadRadius: 4)],
    ),
  );
}

class Avatar extends StatelessWidget {
  final double size;

  const Avatar({super.key, this.size = 54});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size > 80 ? 4 : 2),
    decoration: BoxDecoration(
      color: context.colors.surface,
      shape: BoxShape.circle,
      border: Border.all(color: context.colors.line),
    ),
    child: ClipOval(
      child: Image.asset('assets/images/portrait.jpg', fit: BoxFit.cover, filterQuality: FilterQuality.medium, excludeFromSemantics: true),
    ),
  );
}

/// Lays children out in rows whose cells all share the same height.
class EqualHeightGrid extends StatelessWidget {
  final int columns;
  final double gap;
  final double? rowGap;
  final List<Widget> children;

  const EqualHeightGrid({super.key, required this.columns, this.gap = 24, this.rowGap, required this.children});

  /// As many columns of at least [minWidth] as fit in [width].
  static int fit(double width, {required double minWidth, double gap = 20}) => math.max(1, ((width + gap) / (minWidth + gap)).floor());

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var start = 0; start < children.length; start += columns) ...[
        if (start > 0) SizedBox(height: rowGap ?? gap),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = start; i < start + columns; i++) ...[
                if (i > start) SizedBox(width: gap),
                Expanded(child: i < children.length ? children[i] : const SizedBox.shrink()),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}
