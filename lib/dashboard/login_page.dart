import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/profile.dart';
import '../data/backend.dart';
import '../models/lead.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'ui.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _failed = false;
  bool _showPassword = false;
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _show(String notice, {required bool failed}) => setState(() {
    _notice = notice;
    _failed = failed;
  });

  Future<void> _run(Future<void> Function(Backend backend, String email) action, {String? success}) async {
    final email = _email.text.trim();
    if (!LeadDraft.isValidEmail(email)) return _show('Enter your email first', failed: true);
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      await action(context.read<Backend>(), email);
      if (mounted && success != null) _show(success, failed: false);
    } on FirebaseAuthException catch (error) {
      if (mounted) _show(_describe(error), failed: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _describe(FirebaseAuthException error) => switch (error.code) {
    'invalid-credential' || 'wrong-password' || 'user-not-found' => 'Wrong email or password',
    'network-request-failed' => 'No connection. Try again when you are online',
    'too-many-requests' => 'Too many attempts. Wait a few minutes and try again',
    'operation-not-allowed' => 'Email sign-in is turned off in the Firebase console',
    _ => error.message ?? 'Could not sign in',
  };

  void _signIn() => _run((backend, email) => backend.signIn(email, _password.text));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final form = _form(context);
          if (constraints.maxWidth < 900) {
            return SafeArea(
              child: Center(
                child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: form),
              ),
            );
          }
          return Row(
            children: [
              const Expanded(flex: 5, child: _Showcase()),
              Expanded(
                flex: 6,
                child: Center(
                  child: SingleChildScrollView(padding: const EdgeInsets.all(48), child: form),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _form(BuildContext context) {
    final colors = context.colors;
    final notice = _notice;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(alignment: Alignment.centerLeft, child: Avatar(size: 56)),
            const SizedBox(height: 24),
            Text('Welcome back', style: display(32, colors.ink)),
            const SizedBox(height: 8),
            Text('Sign in to manage your site, leads and projects.', style: sans(15.5, colors.slate)),
            const SizedBox(height: 32),
            _label('Email'),
            TextField(
              controller: _email,
              decoration: InputDecoration(
                hintText: 'you@example.com',
                prefixIcon: Icon(Icons.mail_outline_rounded, color: colors.slate, size: 20),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.username],
            ),
            const SizedBox(height: 18),
            _label('Password'),
            TextField(
              controller: _password,
              decoration: InputDecoration(
                hintText: 'Your password',
                prefixIcon: Icon(Icons.lock_outline_rounded, color: colors.slate, size: 20),
                suffixIcon: IconButton(
                  tooltip: _showPassword ? 'Hide password' : 'Show password',
                  onPressed: () => setState(() => _showPassword = !_showPassword),
                  icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: colors.slate, size: 20),
                ),
              ),
              obscureText: !_showPassword,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _signIn(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy
                    ? null
                    : () => _run(
                        (backend, email) => backend.sendPasswordReset(email),
                        success: 'If that account exists, a reset link is on its way',
                      ),
                child: const Text('Forgot password?'),
              ),
            ),
            if (notice != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _failed ? colors.danger.withValues(alpha: 0.1) : colors.liveBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      _failed ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                      size: 18,
                      color: _failed ? colors.danger : colors.live,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(notice, style: sans(14, _failed ? colors.danger : colors.live, weight: FontWeight.w500, height: 1.4)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _busy ? null : _signIn,
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              child: _busy
                  ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: colors.onButton))
                  : const Text('Sign in'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: sans(14, context.colors.ink, weight: FontWeight.w600)),
  );
}

/// The left half on wide screens: what the dashboard is for.
class _Showcase extends StatelessWidget {
  const _Showcase();

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF0E1526);
    const blue = Color(0xFF2563EB);
    const light = Color(0xFFE8ECF5);
    return Container(
      margin: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(28)),
      child: Stack(
        children: [
          // Soft glows of color
          Positioned(top: -120, right: -100, child: _Glow(color: blue.withValues(alpha: 0.55), size: 420)),
          Positioned(bottom: -160, left: -120, child: _Glow(color: const Color(0xFF7C3AED).withValues(alpha: 0.4), size: 460)),
          Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconTile(Icons.space_dashboard_rounded, color: light, size: 40),
                    const SizedBox(width: 12),
                    Text('Portfolio dashboard', style: sans(16, light, weight: FontWeight.w600)),
                  ],
                ),
                const Spacer(),
                Text('Your site,\nat a glance.', style: display(48, Colors.white)),
                const SizedBox(height: 16),
                Text(
                  'See who visits and from where, answer new requests, and keep the work on ${Profile.name.split(' ').first}\'s site up to date.',
                  style: sans(16, light.withValues(alpha: 0.75), height: 1.6),
                ),
                const SizedBox(height: 36),
                for (final (icon, text) in const [
                  (Icons.public_rounded, 'Visitors by country, live'),
                  (Icons.inbox_rounded, 'Every lead in one place'),
                  (Icons.grid_view_rounded, 'Edit projects without a release'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(9)),
                          child: Icon(icon, size: 17, color: light),
                        ),
                        const SizedBox(width: 12),
                        Text(text, style: sans(15, light, weight: FontWeight.w500)),
                      ],
                    ),
                  ),
                const Spacer(),
                Text('© ${DateTime.now().year} ${Profile.name}', style: sans(13, light.withValues(alpha: 0.5))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;

  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}
