import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'reveal.dart';

class HelpSection extends StatelessWidget {
  const HelpSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final width = context.screenWidth;
    final services = [
      (
        _build,
        'Build your app from scratch',
        'One Flutter codebase for Android and iOS, from the first screens to the store listing. Maps, payments, offline mode and push notifications are things I\'ve shipped many times.',
      ),
      (
        _store,
        'Websites and online stores',
        'A fast website for your business, or a full online store with a product catalog, cart, online payment and an admin panel to manage your orders.',
      ),
      (
        _fix,
        'Fix bugs and rescue apps',
        'Crashes, slow screens, broken features or a store rejection? I track down the cause, fix it properly and keep your app shipping, in Flutter or native Android.',
      ),
      (
        _team,
        'Join your team',
        'Need a senior Flutter developer for a while? I\'ve led teams, reviewed code and mentored juniors at agencies and product companies.',
      ),
    ];

    return Padding(
      padding: EdgeInsets.only(top: context.isSmall ? 72 : 96),
      child: Wrapped(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Reveal(child: Heading('How I can help')),
            const SizedBox(height: 36),
            EqualHeightGrid(
              columns: width > 1100
                  ? 4
                  : width > 640
                  ? 2
                  : 1,
              gap: 36,
              children: [
                for (final (index, (drawing, title, text)) in services.indexed)
                  Reveal(
                    order: index,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.string(
                          drawing(colors),
                          width: context.isSmall ? 128 : 160,
                          height: context.isSmall ? 96 : 120,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(height: 18),
                        Text(title, style: display(20, colors.ink, weight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        Text(text, style: sans(16, colors.slate, height: 1.6)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _hex(Color color) => '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  static String _svg(String body) => '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 120">$body</svg>';

  static String _outline(Color color, [double width = 2.5]) =>
      'fill="none" stroke="${_hex(color)}" stroke-width="$width" stroke-linecap="round" stroke-linejoin="round"';

  static String _build(AppColors c) => _svg('''
<rect x="52" y="6" width="56" height="108" rx="12" ${_outline(c.ink)}/>
<rect x="72" y="12" width="16" height="4" rx="2" ${_outline(c.ink)}/>
<rect x="60" y="24" width="40" height="18" rx="4" fill="#2563EB"/>
<rect x="60" y="47" width="18" height="18" rx="4" fill="#34C759"/>
<rect x="82" y="47" width="18" height="18" rx="4" fill="#FF9500"/>
<rect x="60" y="70" width="40" height="8" rx="4" fill="${_hex(c.line)}"/>
<rect x="60" y="83" width="28" height="8" rx="4" fill="${_hex(c.line)}"/>
<path d="M128 24v14M121 31h14" ${_outline(const Color(0xFFFF9500), 3)}/>
<path d="M30 74v10M25 79h10" ${_outline(const Color(0xFF8B5CF6), 3)}/>
<circle cx="132" cy="88" r="4" fill="#06B6D4"/>''');

  // A shop page in a browser window, with a cart about to be checked out
  static String _store(AppColors c) => _svg('''
<rect x="8" y="10" width="120" height="92" rx="10" fill="${_hex(c.surface)}" stroke="${_hex(c.ink)}" stroke-width="2.5"/>
<path d="M8 28h120" ${_outline(c.ink)}/>
<circle cx="19" cy="19" r="2.5" fill="#EF4444"/><circle cx="28" cy="19" r="2.5" fill="#FF9500"/><circle cx="37" cy="19" r="2.5" fill="#34C759"/>
<rect x="48" y="15" width="70" height="8" rx="4" fill="${_hex(c.line)}"/>
<rect x="18" y="36" width="30" height="26" rx="5" fill="#2563EB"/>
<rect x="53" y="36" width="30" height="26" rx="5" fill="#FF9500"/>
<rect x="88" y="36" width="30" height="26" rx="5" fill="#8B5CF6"/>
<rect x="18" y="67" width="22" height="5" rx="2.5" fill="${_hex(c.line)}"/>
<rect x="53" y="67" width="22" height="5" rx="2.5" fill="${_hex(c.line)}"/>
<rect x="88" y="67" width="22" height="5" rx="2.5" fill="${_hex(c.line)}"/>
<rect x="18" y="78" width="16" height="9" rx="4.5" fill="#34C759"/>
<rect x="53" y="78" width="16" height="9" rx="4.5" fill="#34C759"/>
<rect x="88" y="78" width="16" height="9" rx="4.5" fill="#34C759"/>
<circle cx="134" cy="88" r="20" fill="${_hex(c.button)}"/>
<path d="M122 80h4l4 13h11l3-9h-16" ${_outline(c.onButton)}/>
<circle cx="131" cy="98" r="1.8" fill="${_hex(c.onButton)}"/><circle cx="140" cy="98" r="1.8" fill="${_hex(c.onButton)}"/>
<path d="M144 60v10M139 65h10" ${_outline(const Color(0xFF06B6D4), 3)}/>''');

  static String _fix(AppColors c) => _svg('''
<rect x="40" y="6" width="56" height="108" rx="12" ${_outline(c.ink)}/>
<rect x="60" y="12" width="16" height="4" rx="2" ${_outline(c.ink)}/>
<rect x="48" y="30" width="40" height="6" rx="3" fill="${_hex(c.line)}"/>
<rect x="48" y="42" width="28" height="6" rx="3" fill="#EF4444"/>
<rect x="48" y="54" width="34" height="6" rx="3" fill="${_hex(c.line)}"/>
<path d="M118 46a22 22 0 1 1-20 13M96 50l2 9 9-3" ${_outline(const Color(0xFF2563EB))}/>
<ellipse cx="128" cy="96" rx="7" ry="9" fill="#EF4444"/>
<path d="M121 90l-5-3M121 96h-6M121 102l-5 3M135 90l5-3M135 96h6M135 102l5 3M125 87l-2-4M131 87l2-4" ${_outline(const Color(0xFFEF4444), 2)}/>
<path d="M105 92l18-18a9 9 0 0 1 12-11l-6 6 1 5 5 1 6-6a9 9 0 0 1-11 12l-18 18a4 4 0 0 1-7-7Z" fill="${_hex(c.ink)}"/>''');

  static String _team(AppColors c) => _svg('''
<path d="M80 60 34 28M80 60 126 28M80 60 80 104" ${_outline(c.slate)}/>
<circle cx="34" cy="28" r="14" fill="#34C759"/><circle cx="126" cy="28" r="14" fill="#FF9500"/><circle cx="80" cy="104" r="12" fill="#8B5CF6"/>
<circle cx="80" cy="60" r="20" fill="${_hex(c.button)}"/>
<path d="M73 54l-6 6 6 6M87 54l6 6-6 6M82 51l-4 18" ${_outline(c.onButton)}/>''');
}
