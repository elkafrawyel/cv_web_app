import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/backend.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'push.dart';

/// Private app for managing leads and the projects shown on the site.
class DashboardApp extends StatelessWidget {
  final SharedPreferences prefs;
  final Future<Backend> backend;

  const DashboardApp({super.key, required this.prefs, required this.backend});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(prefs),
      child: FutureBuilder(
        future: backend,
        builder: (context, snapshot) {
          final themeProvider = context.watch<ThemeProvider>();
          final connected = snapshot.data;
          Route<void> route() => MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/admin'),
            builder: (_) => snapshot.hasError
                ? StatusPage(title: 'Could not start Firebase', message: '${snapshot.error}')
                : connected == null
                ? const LoadingPage()
                : const _AccessGate(),
          );
          final app = MaterialApp(
            // Starts over once Firebase is ready, as the first page is only built once
            key: ValueKey((connected != null, snapshot.hasError)),
            title: 'Portfolio Dashboard',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeProvider.mode,
            debugShowCheckedModeBanner: false,
            // Named, so the browser keeps showing /admin
            onGenerateRoute: (_) => route(),
            onGenerateInitialRoutes: (_) => [route()],
          );
          // Above the navigator, so pushed pages can reach them too
          return connected == null
              ? app
              : MultiProvider(
                  providers: [
                    Provider.value(value: connected),
                    Provider.value(value: prefs),
                    ChangeNotifierProvider(create: (_) => PushService(connected, prefs)),
                  ],
                  child: app,
                );
        },
      ),
    );
  }
}

/// Shows the dashboard only to signed-in admins.
class _AccessGate extends StatefulWidget {
  const _AccessGate();

  @override
  State<_AccessGate> createState() => _AccessGateState();
}

class _AccessGateState extends State<_AccessGate> {
  late final Backend _backend = context.read<Backend>();
  late final Stream<User?> _user = _backend.user;

  String? _checkedUid;
  Future<bool>? _isAdmin;

  Future<bool> _checkAccess(String uid, {bool retry = false}) {
    if (_checkedUid != uid || retry) {
      _checkedUid = uid;
      _isAdmin = _backend.isAdmin(uid);
    }
    return _isAdmin!;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _user,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const LoadingPage();
        final user = snapshot.data;
        if (user == null) {
          _checkedUid = null;
          return const LoginPage();
        }

        return FutureBuilder(
          future: _checkAccess(user.uid),
          builder: (context, access) {
            if (access.connectionState != ConnectionState.done) return const LoadingPage();
            if (access.data == true) return const DashboardHomePage();

            final failed = access.hasError;
            return StatusPage(
              title: failed ? 'Could not check your access' : 'This account is not an admin',
              message: failed
                  ? 'Check your connection and try again.'
                  : 'In the Firebase console, open Firestore and add a document to "admins" with this ID:\n\n${user.uid}',
              actions: [
                if (!failed)
                  FilledButton(
                    onPressed: () => Clipboard.setData(ClipboardData(text: user.uid)),
                    child: const Text('Copy ID'),
                  ),
                OutlinedButton(onPressed: () => setState(() => _checkAccess(user.uid, retry: true)), child: const Text('Try again')),
                TextButton(onPressed: _backend.signOut, child: const Text('Sign out')),
              ],
            );
          },
        );
      },
    );
  }
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class StatusPage extends StatelessWidget {
  final String title;
  final String message;
  final List<Widget> actions;

  const StatusPage({super.key, required this.title, required this.message, this.actions = const []});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: display(24, context.colors.ink)),
              const SizedBox(height: 12),
              SelectableText(message, style: sans(16, context.colors.prose, height: 1.6)),
              const SizedBox(height: 24),
              Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: actions),
            ],
          ),
        ),
      ),
    ),
  );
}
