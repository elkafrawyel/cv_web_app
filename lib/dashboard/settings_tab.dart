import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/backend.dart';
import '../data/visit_tracker.dart';
import '../models/visit.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'feedback.dart';
import 'push.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  late final Backend _backend = context.read<Backend>();
  late final Stream<AlertSettings> _settings = _backend.watchAlertSettings();
  late final Stream<int> _devices = _backend.watchPushDeviceCount();
  bool _busy = false;
  String? _pushError;

  Future<void> _togglePush(PushService push) async {
    setState(() {
      _busy = true;
      _pushError = null;
    });
    try {
      push.enabled ? await push.disable() : await push.enable();
    } catch (error) {
      if (mounted) setState(() => _pushError = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cleanUp() async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete old visit records?',
      message: 'Visits and project views older than 90 days are deleted. Leads and projects are not touched.',
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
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
    setState(() => _busy = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deleted $deleted old ${deleted == 1 ? 'record' : 'records'}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final push = context.watch<PushService>();
    final prefs = context.read<SharedPreferences>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        _Section(
          title: 'Push notifications',
          children: [
            Text(
              PushService.supported
                  ? 'Get a notification on this device when something happens on your site, even when this page is closed.'
                  : 'Push notifications work in the web dashboard and the Android app. Open the dashboard in a browser to turn them on.',
              style: sans(14.5, colors.prose, height: 1.5),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  push.enabled ? Icons.notifications_active_rounded : Icons.notifications_off_outlined,
                  size: 20,
                  color: push.enabled ? colors.live : colors.slate,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    push.enabled ? 'On for this device' : 'Off for this device',
                    style: sans(15, colors.ink, weight: FontWeight.w600),
                  ),
                ),
                FilledButton(
                  onPressed: _busy || !PushService.supported ? null : () => _togglePush(push),
                  child: Text(push.enabled ? 'Turn off' : 'Turn on'),
                ),
              ],
            ),
            if (_pushError case final error?) ...[
              const SizedBox(height: 10),
              Text(error, style: sans(14, Theme.of(context).colorScheme.error, height: 1.5)),
            ],
            const SizedBox(height: 10),
            StreamBuilder(
              stream: _devices,
              builder: (context, count) => Text(switch (count.data) {
                null => '',
                0 => 'No device gets notifications yet.',
                1 => '1 device gets notifications.',
                final n => '$n devices get notifications.',
              }, style: sans(13.5, colors.slate)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        StreamBuilder(
          stream: _settings,
          builder: (context, snapshot) {
            final settings = snapshot.data;
            void save(AlertSettings changed) =>
                attempt(context, () => _backend.saveAlertSettings(changed), failure: 'The change was not saved');
            return _Section(
              title: 'Notify me about',
              children: [
                if (snapshot.hasError)
                  Text('Could not load these settings. Publish the new Firestore rules first.', style: sans(14, colors.slate))
                else if (settings == null)
                  const LinearProgressIndicator()
                else ...[
                  _switch('New leads', 'Someone sends the form on your site', settings.leads, (on) => save(settings.copyWith(leads: on))),
                  _switch(
                    'New visitors',
                    'Someone opens your site, with their country',
                    settings.visits,
                    (on) => save(settings.copyWith(visits: on)),
                  ),
                  _switch(
                    'Project views',
                    'Someone opens one of your project pages',
                    settings.projectViews,
                    (on) => save(settings.copyWith(projectViews: on)),
                  ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'Visit counting',
          children: [
            if (kIsWeb)
              _switch(
                'Don\'t count my visits',
                'Your own visits to the site from this browser are left out of the overview',
                prefs.getBool(VisitTracker.skipKey) ?? false,
                (on) => setState(() => prefs.setBool(VisitTracker.skipKey, on)),
              ),
            const SizedBox(height: 4),
            Text(
              'Visitors\' countries come from their IP address; the address itself is never stored.',
              style: sans(13.5, colors.slate, height: 1.5),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _cleanUp,
                icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                label: const Text('Delete records older than 90 days'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _Section(
          title: 'Account',
          children: [
            _switch('Dark mode', null, context.isDark, (on) => context.read<ThemeProvider>().setDark(on)),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _backend.signOut,
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Sign out'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _switch(String title, String? subtitle, bool value, ValueChanged<bool> onChanged) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title, style: sans(15, context.colors.ink, weight: FontWeight.w500)),
    subtitle: subtitle == null ? null : Text(subtitle, style: sans(13.5, context.colors.slate, height: 1.4)),
    value: value,
    onChanged: onChanged,
  );
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: display(19, context.colors.ink)),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
}
