import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/backend.dart';
import '../data/visit_tracker.dart';
import '../models/visit.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import 'feedback.dart';
import 'home_page.dart' show siteUrl;
import 'ui.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  late final Backend _backend = context.read<Backend>();
  bool _cleaning = false;

  Future<void> _cleanUp() async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete old visit records?',
      message: 'Visits and project views older than 90 days are deleted. Leads and projects are not touched.',
    );
    if (!confirmed || !mounted) return;
    setState(() => _cleaning = true);
    var deleted = 0;
    final ok = await attempt(context, () async {
      final before = DateTime.now().subtract(const Duration(days: 90));
      for (final kind in VisitKind.values) {
        // In batches, the most one write can hold
        for (var gone = 400; gone == 400;) {
          gone = await _backend.deleteVisitsBefore(kind, before);
          deleted += gone;
        }
      }
    }, failure: 'Old records were not deleted');
    if (!mounted) return;
    setState(() => _cleaning = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deleted $deleted old ${deleted == 1 ? 'record' : 'records'}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final prefs = context.read<SharedPreferences>();
    final theme = context.watch<ThemeProvider>();

    return DashPage(
      title: 'Settings',
      subtitle: 'How the dashboard looks and how visits are counted',
      maxWidth: 820,
      children: [
        _Section(
          icon: Icons.palette_outlined,
          title: 'Appearance',
          children: [
            _Line(
              title: 'Theme',
              subtitle: 'System follows your device\'s setting',
              trailing: FilterTabs<ThemeMode>(
                options: const [(ThemeMode.system, 'System', null), (ThemeMode.light, 'Light', null), (ThemeMode.dark, 'Dark', null)],
                selected: theme.mode,
                onSelected: (mode) => mode == ThemeMode.system ? theme.followSystem() : theme.setDark(mode == ThemeMode.dark),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _Section(
          icon: Icons.query_stats_rounded,
          title: 'Visits',
          children: [
            if (kIsWeb) ...[
              _Line(
                title: 'Leave out my own visits',
                subtitle: 'Visits to your site from this browser are not counted',
                trailing: Switch(
                  value: prefs.getBool(VisitTracker.skipKey) ?? false,
                  onChanged: (on) => setState(() => prefs.setBool(VisitTracker.skipKey, on)),
                ),
              ),
              Divider(color: colors.line, height: 32),
            ],
            _Line(
              title: 'Delete old records',
              subtitle: 'Removes visits and project views older than 90 days',
              trailing: OutlinedButton(
                onPressed: _cleaning ? null : _cleanUp,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: colors.line, width: 1.5),
                  minimumSize: const Size(0, 42),
                ),
                child: Text(_cleaning ? 'Deleting…' : 'Delete'),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: colors.paper, borderRadius: BorderRadius.circular(12)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lock_outline_rounded, size: 18, color: colors.slate),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'A visitor\'s country and city come from their IP address. The address itself is never stored.',
                      style: sans(13.5, colors.prose, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _Section(
          icon: Icons.person_outline_rounded,
          title: 'Account',
          children: [
            Row(
              children: [
                InitialsAvatar(_backend.email ?? '?', size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Signed in as', style: sans(13, colors.slate, height: 1.3)),
                      Text(
                        _backend.email ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: sans(15, colors.ink, weight: FontWeight.w600, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: () => openUrl(context, siteUrl),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colors.line, width: 1.5),
                    minimumSize: const Size(0, 42),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text('View your site'),
                ),
                OutlinedButton.icon(
                  onPressed: _backend.signOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.danger,
                    side: BorderSide(color: colors.danger.withValues(alpha: 0.4), width: 1.5),
                    minimumSize: const Size(0, 42),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Sign out'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _Section({required this.icon, required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconTile(icon, color: accentOf(context), size: 36),
            const SizedBox(width: 12),
            Text(title, style: sans(17, context.colors.ink, weight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 20),
        ...children,
      ],
    ),
  );
}

/// A setting: what it is on the left, its control on the right, or below on narrow screens.
class _Line extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget trailing;

  const _Line({required this.title, required this.subtitle, required this.trailing});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: sans(15, colors.ink, weight: FontWeight.w500, height: 1.4)),
        const SizedBox(height: 2),
        Text(subtitle, style: sans(13.5, colors.slate, height: 1.45)),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < 520 && trailing is! Switch
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: 12), trailing])
          : Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: 16),
                trailing,
              ],
            ),
    );
  }
}
