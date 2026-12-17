import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../config/profile.dart';
import '../l10n/site_strings.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import 'common.dart';
import 'lead_form.dart';
import 'reveal.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  static const _plane =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 220 90">'
      '<path d="M4 80c40-6 58-34 98-30s52 26 84-8" fill="none" stroke="#8A93A6" stroke-width="2" stroke-dasharray="4 8"/>'
      '<path d="M168 30 214 10l-14 50-14-14-10 12v-18l26-22-34 18Z" fill="#2563EB"/></svg>';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSmall = context.isSmall;
    final strings = context.strings;

    final intro = Stack(
      clipBehavior: Clip.none,
      children: [
        if (!isSmall)
          PositionedDirectional(end: -10, top: -64, child: SvgPicture.string(_plane, width: 220, height: 90, excludeFromSemantics: true)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Heading(strings.tellMeWhatYouNeed),
            const SizedBox(height: 16),
            Text(strings.contactIntro, style: sans(20, colors.slate)),
            const SizedBox(height: 28),
            Row(
              children: [
                const Avatar(),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.name, style: sans(16, colors.ink, weight: FontWeight.w700)),
                      Row(
                        children: [
                          const StatusDot(size: 8),
                          const SizedBox(width: 4),
                          Flexible(child: Text(strings.usuallyReplies, style: sans(14.7, colors.slate))),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            _ContactWay(FontAwesomeIcons.whatsapp, strings.whatsapp, strings.fastestWay, Profile.whatsappUrl(), highlighted: true),
            _ContactWay(FontAwesomeIcons.envelope, strings.email, Profile.email, Profile.emailUrl, latinDetail: true),
            _ContactWay(FontAwesomeIcons.phone, strings.phone, Profile.phoneDisplay, Profile.phoneUrl, latinDetail: true),
            _ContactWay(FontAwesomeIcons.linkedinIn, 'LinkedIn', strings.seeMyProfile, Profile.linkedinUrl),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: isSmall ? 72 : 96),
      padding: const EdgeInsets.symmetric(vertical: 80),
      decoration: BoxDecoration(
        // Lets the page's moving background show through a little
        color: colors.surface.withValues(alpha: 0.75),
        border: Border.symmetric(horizontal: BorderSide(color: colors.line)),
      ),
      child: Wrapped(
        child: context.isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 17, child: Reveal(child: intro)),
                  const SizedBox(width: 64),
                  const Expanded(flex: 23, child: Reveal(order: 1, child: LeadForm())),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Reveal(child: intro),
                  const SizedBox(height: 38),
                  const Reveal(child: LeadForm()),
                ],
              ),
      ),
    );
  }
}

class _ContactWay extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final String url;
  final bool highlighted;

  /// An address or number, which reads left to right on the Arabic page too.
  final bool latinDetail;

  const _ContactWay(this.icon, this.title, this.detail, this.url, {this.highlighted = false, this.latinDetail = false});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = highlighted ? AppTheme.whatsapp : colors.paper;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: HoverBuilder(
        builder: (context, hovered) => Material(
          color: background,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: highlighted ? (hovered ? const Color(0xFF1DAE54) : AppTheme.whatsapp) : (hovered ? colors.ink : colors.line),
              width: 1.5,
            ),
          ),
          child: InkWell(
            onTap: () => openUrl(context, url),
            hoverColor: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    child: Center(child: FaIcon(icon, size: 20, color: highlighted ? AppTheme.onWhatsapp : colors.slate)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: sans(16, highlighted ? AppTheme.onWhatsapp : colors.ink, weight: FontWeight.w700)),
                        Text(
                          detail,
                          textDirection: latinDetail ? TextDirection.ltr : null,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: sans(14, highlighted ? AppTheme.onWhatsapp : colors.slate),
                        ),
                      ],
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
