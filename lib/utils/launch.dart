import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url], telling the user when nothing can handle it.
Future<void> openUrl(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse(url));
  } catch (error) {
    debugPrint('Could not open $url: $error');
  }
  if (!opened) messenger?.showSnackBar(const SnackBar(content: Text('Could not open the link')));
}
