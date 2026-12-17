import 'package:flutter/material.dart';
import '../config/profile.dart';
import '../l10n/site_strings.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import 'common.dart';
import 'reveal.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = context.strings;

    final story = Reveal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Heading(strings.aboutMe),
          const SizedBox(height: 24),
          for (final paragraph in strings.about)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(paragraph, style: sans(16, colors.prose, height: 1.65)),
            ),
          const SizedBox(height: 4),
          OutlinedButton(onPressed: () => openUrl(context, Profile.cvUrl), child: Text(strings.downloadMyCv)),
        ],
      ),
    );

    final side = Reveal(
      order: 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.toolsIUse, style: display(16, colors.ink, weight: FontWeight.w600)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final tool in Profile.tools)
                Pill(
                  tool,
                  size: 14,
                  weight: FontWeight.w400,
                  background: colors.surface,
                  border: colors.line,
                  radius: 8,
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                ),
            ],
          ),
          const SizedBox(height: 30),
          Text(strings.education, style: display(16, colors.ink, weight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text(strings.degree, style: sans(16, colors.ink, weight: FontWeight.w700, height: 1.6)),
          Text(strings.university, style: sans(16, colors.slate, height: 1.6)),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.only(top: context.isSmall ? 72 : 96),
      child: Wrapped(
        child: context.isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 13, child: story),
                  const SizedBox(width: 72),
                  Expanded(flex: 10, child: side),
                ],
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [story, const SizedBox(height: 48), side]),
      ),
    );
  }
}
