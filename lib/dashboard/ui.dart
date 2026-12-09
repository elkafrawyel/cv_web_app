import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/lead.dart';
import '../theme/app_theme.dart';

/// Building blocks shared by the dashboard's screens.

/// The dashboard's highlight color, for charts, selection and links.
Color accentOf(BuildContext context) => context.isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);

/// [color] faded for use as a background behind itself.
Color tint(BuildContext context, Color color) => color.withValues(alpha: context.isDark ? 0.16 : 0.10);

/// Width of the space a page has, for choosing its layout.
enum PageSize {
  phone,
  tablet,
  desktop;

  static PageSize of(double width) => width < 640
      ? phone
      : width < 1100
      ? tablet
      : desktop;
}

/// A screen's scrolling body: a header, then [children], kept to a readable width.
class DashPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;
  final double maxWidth;

  /// Space for a floating button at the bottom.
  final double bottom;

  const DashPage({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    required this.children,
    this.maxWidth = 1240,
    this.bottom = 40,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 640;
        final gutter = narrow ? 16.0 : 32.0;
        final side = math.max(gutter, (constraints.maxWidth - maxWidth) / 2);
        return ListView(
          padding: EdgeInsets.fromLTRB(side, narrow ? 12 : 28, side, bottom),
          children: [
            PageHeader(title: title, subtitle: subtitle, actions: actions),
            SizedBox(height: narrow ? 18 : 26),
            ...children,
          ],
        );
      },
    );
  }
}

class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  const PageHeader({super.key, required this.title, this.subtitle, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final narrow = MediaQuery.sizeOf(context).width < 640;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: display(narrow ? 26 : 32, colors.ink)),
        if (subtitle != null) ...[const SizedBox(height: 6), Text(subtitle!, style: sans(15, colors.slate, height: 1.45))],
      ],
    );
    if (actions.isEmpty) return heading;
    return Wrap(
      spacing: 16,
      runSpacing: 14,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        heading,
        Wrap(spacing: 10, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
      ],
    );
  }
}

/// A bordered card, with an optional title row.
class Panel extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const Panel({super.key, this.title, this.subtitle, this.trailing, required this.child, this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.line),
        boxShadow: [if (!context.isDark) BoxShadow(color: colors.ink.withValues(alpha: 0.04), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title!, style: sans(16, colors.ink, weight: FontWeight.w600, height: 1.3)),
                        if (subtitle != null) ...[const SizedBox(height: 3), Text(subtitle!, style: sans(13.5, colors.slate, height: 1.4))],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[const SizedBox(width: 12), trailing!],
                ],
              ),
              const SizedBox(height: 18),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// An icon on a soft square of its own color.
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const IconTile(this.icon, {super.key, required this.color, this.size = 40});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: tint(context, color), borderRadius: BorderRadius.circular(size * 0.3)),
    child: Icon(icon, size: size * 0.5, color: color),
  );
}

/// A person's initials on a color picked from their name, so the same person always looks the same.
class InitialsAvatar extends StatelessWidget {
  static const _palette = [
    Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFFDB2777), Color(0xFFEA580C), //
    Color(0xFF059669), Color(0xFF0891B2), Color(0xFF4F46E5), Color(0xFFCA8A04),
  ];

  final String name;
  final double size;

  const InitialsAvatar(this.name, {super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
    final letters = words.isEmpty ? '?' : words.take(2).map((word) => word.characters.first).join().toUpperCase();
    final color = _palette[name.codeUnits.fold(0, (a, b) => a + b) % _palette.length];
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: tint(context, color), shape: BoxShape.circle),
        child: Text(letters, style: sans(size * 0.36, color, weight: FontWeight.w700, height: 1)),
      ),
    );
  }
}

/// Colors for each lead status: (text, background).
(Color, Color) statusColors(BuildContext context, LeadStatus status) {
  final colors = context.colors;
  return switch (status) {
    LeadStatus.fresh || LeadStatus.qualified => (accentOf(context), tint(context, accentOf(context))),
    LeadStatus.contacted ||
    LeadStatus.replied ||
    LeadStatus.callBooked ||
    LeadStatus.proposal => (colors.progress, colors.progressBackground),
    LeadStatus.won => (colors.live, colors.liveBackground),
    LeadStatus.lost => (colors.danger, tint(context, colors.danger)),
    LeadStatus.nurture || LeadStatus.closed => (colors.slate, tint(context, colors.slate)),
  };
}

class StatusChip extends StatelessWidget {
  final LeadStatus status;

  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final (color, background) = statusColors(context, status);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 3, 10, 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(status.label, style: sans(12.5, color, weight: FontWeight.w600, height: 1.4)),
        ],
      ),
    );
  }
}

/// A quiet label for answers and properties.
class Tag extends StatelessWidget {
  final String text;
  final IconData? icon;

  const Tag(this.text, {super.key, this.icon});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: colors.paper,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: colors.slate), const SizedBox(width: 5)],
          Flexible(
            child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: sans(12.5, colors.prose, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

/// A row of choices on a shared track, each with an optional count.
class FilterTabs<T> extends StatelessWidget {
  final List<(T, String, int?)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  const FilterTabs({super.key, required this.options, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.isDark ? colors.paper : colors.line.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (value, label, count) in options)
              _FilterTab(label: label, count: count, selected: value == selected, onTap: () => onSelected(value)),
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTab({required this.label, required this.count, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.surface : Colors.transparent,
        elevation: selected && !context.isDark ? 1 : 0,
        shadowColor: colors.ink.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: sans(14, selected ? colors.ink : colors.slate, weight: FontWeight.w600, height: 1.2)),
                if (count != null) ...[
                  const SizedBox(width: 7),
                  Text('$count', style: sans(12.5, selected ? accentOf(context) : colors.slate, weight: FontWeight.w600, height: 1.2)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  const SearchField({super.key, required this.controller, required this.hint, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: sans(15, colors.ink),
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        prefixIcon: Icon(Icons.search_rounded, color: colors.slate, size: 20),
        suffixIcon: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear',
                  icon: Icon(Icons.close_rounded, size: 18, color: colors.slate),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}

/// A message in place of content that is missing.
class EmptyNote extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyNote({super.key, required this.icon, required this.title, required this.message, this.action});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(
        children: [
          IconTile(icon, color: colors.slate, size: 52),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: sans(17, colors.ink, weight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(message, textAlign: TextAlign.center, style: sans(14.5, colors.slate, height: 1.5)),
          ),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}

/// "Just now", "5 min ago", "Yesterday", "3 Dec".
String formatAge(DateTime time, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final age = current.difference(time);
  if (age.inMinutes < 1) return 'Just now';
  if (age.inHours < 1) return '${age.inMinutes} min ago';
  if (age.inDays < 1 && time.day == current.day) return '${age.inHours} h ago';
  if (age.inDays < 2 && current.subtract(const Duration(days: 1)).day == time.day) return 'Yesterday';
  if (age.inDays < 7) return '${age.inDays} days ago';
  return formatDay(time, withYear: time.year != current.year);
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "9 Dec" or "9 Dec 2025".
String formatDay(DateTime time, {bool withYear = false}) => '${time.day} ${_months[time.month - 1]}${withYear ? ' ${time.year}' : ''}';

/// "1,234".
String formatCount(int value) => value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
