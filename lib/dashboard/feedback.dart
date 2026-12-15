import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Runs [action] and tells the user if it fails. Returns whether it succeeded.
Future<bool> attempt(BuildContext context, Future<void> Function() action, {required String failure}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    // Firestore holds writes while offline, so don't wait for the server forever
    await action().timeout(const Duration(seconds: 15));
    return true;
  } catch (error) {
    debugPrint('$failure: $error');
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$failure. Check your connection and try again.')));
    return false;
  }
}

Future<bool> confirmDelete(BuildContext context, {required String title, required String message}) =>
    confirm(context, title: title, message: message, action: 'Delete', destructive: true);

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: destructive ? TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error) : null,
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(icon, size: 44, color: colors.slate),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: sans(19, colors.ink, weight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: sans(15, colors.slate, height: 1.5)),
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}
