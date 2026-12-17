import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/profile.dart';
import '../data/browser/browser.dart';
import '../theme/app_theme.dart';

/// Gives the page in front its own tab title, address and description, as a page of a website has,
/// for the browser's tabs and history and for search engines.
class PageMeta extends StatelessWidget {
  final String title;

  /// The page's path, such as /work/molk. Sections of the home page all count as the home page.
  final String path;

  /// Null for the site's own description.
  final String? description;
  final Widget child;

  const PageMeta({super.key, required this.title, required this.path, this.description, required this.child});

  @override
  Widget build(BuildContext context) {
    // Rebuilt when the page comes to the front again, as when going back to it. After the frame,
    // so the app's own default title doesn't win.
    if (ModalRoute.isCurrentOf(context) ?? true) {
      final color = context.colors.ink.toARGB32();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted || !(ModalRoute.isCurrentOf(context) ?? true)) return;
        SystemChrome.setApplicationSwitcherDescription(ApplicationSwitcherDescription(label: title, primaryColor: color));
        setPageMeta(canonicalUrl: '${Profile.siteUrl}$path', description: description);
      });
    }
    return child;
  }
}
