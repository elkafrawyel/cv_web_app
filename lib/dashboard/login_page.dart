import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/backend.dart';
import '../models/lead.dart';
import '../theme/app_theme.dart';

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
    final colors = context.colors;
    final notice = _notice;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Portfolio Dashboard', style: display(30, colors.ink)),
                    const SizedBox(height: 8),
                    Text('Manage your leads and projects', style: sans(16, colors.slate)),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _email,
                      decoration: const InputDecoration(labelText: 'Email'),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      autofillHints: const [AutofillHints.username],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _password,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _signIn(),
                    ),
                    if (notice != null) ...[
                      const SizedBox(height: 16),
                      Text(notice, style: sans(14, _failed ? Theme.of(context).colorScheme.error : colors.prose, weight: FontWeight.w500)),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(onPressed: _busy ? null : _signIn, child: Text(_busy ? 'Please wait…' : 'Sign in')),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _run(
                              (backend, email) => backend.sendPasswordReset(email),
                              success: 'If that account exists, a reset link is on its way',
                            ),
                      child: const Text('Forgot password?'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
