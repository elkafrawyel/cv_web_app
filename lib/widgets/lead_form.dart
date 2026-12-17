import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/profile.dart';
import '../l10n/site_strings.dart';
import '../models/lead.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import 'common.dart';
import 'site_scaffold.dart';

typedef LeadSender = Future<void> Function(LeadDraft draft);

enum _SendState { editing, sending, failed, sent }

/// Project and quote requests, which land in the dashboard.
class LeadForm extends StatefulWidget {
  const LeadForm({super.key});

  @override
  State<LeadForm> createState() => _LeadFormState();
}

class _LeadFormState extends State<LeadForm> {
  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _company = TextEditingController();
  final _confirmationFocus = FocusNode();

  late final SiteNavigator _navigator = context.read<SiteNavigator>();
  int _handledRequests = 0;
  String? _need;
  String? _budget;
  String? _timeline;
  String? _projectName;
  _SendState _state = _SendState.editing;

  @override
  void initState() {
    super.initState();
    _navigator.addListener(_onNavigate);
    _onNavigate();
  }

  @override
  void dispose() {
    _navigator.removeListener(_onNavigate);
    for (final controller in [_message, _name, _email, _phone, _company]) {
      controller.dispose();
    }
    _confirmationFocus.dispose();
    super.dispose();
  }

  void _onNavigate() {
    // Only the visitor's own requests: not scrolling, nor passing the form again with back and forward
    if (_navigator.requests == _handledRequests) return;
    _handledRequests = _navigator.requests;
    if (_navigator.target != SiteSection.contact) return;
    if (_navigator.hiring) {
      if (_state == _SendState.sent) _reset();
      setState(() => _need = hiringNeed);
    } else if (_isHiring && _state == _SendState.editing) {
      setState(() => _need = null);
    }
    _onProjectRequested();
  }

  bool get _isHiring => _need == hiringNeed;

  /// Starts the message for visitors coming from a project page, without touching what they wrote.
  void _onProjectRequested() {
    final project = _navigator.projectName;
    if (project == null || project == _projectName) return;
    final previous = _projectName;
    _projectName = project;
    // In either language, since the visitor may have switched since
    final untouched = previous != null && [SiteStrings.english, SiteStrings.arabic].any((s) => _message.text == s.opening(previous));
    if (_message.text.isEmpty || untouched) {
      _message.text = context.strings.opening(project);
    }
    if (_state == _SendState.sent) setState(() => _state = _SendState.editing);
  }

  static String? _optional(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  LeadDraft _buildDraft() => LeadDraft(
    name: _name.text.trim(),
    email: _email.text.trim(),
    message: _message.text.trim(),
    need: _need,
    // Project budgets make no sense for a job, so the question is hidden then
    budget: _isHiring ? null : _budget,
    timeline: _timeline,
    phone: _optional(_phone),
    company: _optional(_company),
    projectName: _projectName,
  );

  Future<void> _submit() async {
    if (_state == _SendState.sending || !_formKey.currentState!.validate()) return;
    setState(() => _state = _SendState.sending);
    try {
      await context.read<LeadSender>()(_buildDraft()).timeout(const Duration(seconds: 20));
      if (!mounted) return;
      setState(() => _state = _SendState.sent);
      // The focused button is gone now, so give keyboards and screen readers a new starting point
      WidgetsBinding.instance.addPostFrameCallback((_) => _confirmationFocus.requestFocus());
    } catch (error) {
      debugPrint('Could not send the request: $error');
      if (mounted) setState(() => _state = _SendState.failed);
    }
  }

  void _reset() {
    _navigator.projectName = null;
    _message.clear();
    setState(() {
      _need = _budget = _timeline = _projectName = null;
      _state = _SendState.editing;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSmall = context.isSmall;
    return Container(
      padding: isSmall ? const EdgeInsets.symmetric(horizontal: 18, vertical: 22) : const EdgeInsets.all(34),
      decoration: BoxDecoration(
        color: colors.paper,
        borderRadius: BorderRadius.circular(isSmall ? 22 : 28),
        border: Border.all(color: colors.line),
        boxShadow: [BoxShadow(color: colors.shadow.withValues(alpha: 0.3), blurRadius: 60, spreadRadius: -40, offset: const Offset(0, 30))],
      ),
      // The hidden form keeps its height: with a screen reader on, the web page loses its scroll position if it shrinks
      child: Stack(
        children: [
          Visibility(
            visible: _state != _SendState.sent,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: _buildForm(colors),
          ),
          // At the bottom on phones, where the visitor just tapped the button
          if (_state == _SendState.sent)
            Positioned.fill(
              child: Align(alignment: isSmall ? Alignment.bottomCenter : Alignment.center, child: _buildSent(colors)),
            ),
        ],
      ),
    );
  }

  Widget _buildSent(AppColors colors) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: colors.liveBackground, shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, color: colors.live, size: 36),
          ),
          const SizedBox(height: 18),
          Heading(context.strings.requestSent, size: 25),
          const SizedBox(height: 10),
          Text(context.strings.thanks(_email.text.trim()), textAlign: TextAlign.center, style: sans(16, colors.slate)),
          const SizedBox(height: 24),
          OutlinedButton(focusNode: _confirmationFocus, onPressed: _reset, child: Text(context.strings.sendAnother)),
        ],
      ),
    ),
  );

  Widget _buildForm(AppColors colors) {
    final sending = _state == _SendState.sending;
    final strings = context.strings;

    final submit = FilledButton(
      // Stays enabled while sending so it keeps the focus; _submit ignores repeated taps
      onPressed: _submit,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        padding: const EdgeInsets.symmetric(horizontal: 30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: sans(16.8, colors.onButton, weight: FontWeight.w600),
      ),
      child: Text(sending ? strings.sending : strings.sendRequest),
    );
    final note = Text(strings.freeNote, style: sans(14, colors.slate));

    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _pick(strings.whatDoYouNeed, leadNeeds, _need, (value) => _need = value),
            const SizedBox(height: 22),
            if (_isHiring)
              _pick(strings.timeline, leadTimelines, _timeline, (value) => _timeline = value)
            else
              _pair(
                _pick(strings.budget, leadBudgets, _budget, (value) => _budget = value),
                _pick(strings.timeline, leadTimelines, _timeline, (value) => _timeline = value),
              ),
            const SizedBox(height: 22),
            _field(
              'Tell me about it',
              strings.tellMeAboutIt,
              _message,
              limit: LeadDraft.messageLimit,
              lines: 4,
              hint: _isHiring ? strings.hiringHint : strings.projectHint,
              validator: (value) => value.length < LeadDraft.messageMin ? strings.addMoreDetail : null,
            ),
            const SizedBox(height: 22),
            _pair(
              _field(
                'Your name',
                strings.yourName,
                _name,
                limit: LeadDraft.nameLimit,
                autofill: AutofillHints.name,
                validator: (value) => value.isEmpty ? strings.enterName : null,
              ),
              _field(
                'Email',
                strings.email,
                _email,
                limit: LeadDraft.emailLimit,
                autofill: AutofillHints.email,
                keyboard: TextInputType.emailAddress,
                validator: (value) => LeadDraft.isValidEmail(value) ? null : strings.enterEmail,
              ),
            ),
            const SizedBox(height: 22),
            _pair(
              _field(
                'WhatsApp or phone',
                strings.whatsappOrPhone,
                _phone,
                limit: LeadDraft.phoneLimit,
                optional: true,
                autofill: AutofillHints.telephoneNumber,
                keyboard: TextInputType.phone,
              ),
              _field(
                'Company',
                strings.companyLabel,
                _company,
                limit: LeadDraft.companyLimit,
                optional: true,
                autofill: AutofillHints.organizationName,
              ),
            ),
            if (_state == _SendState.failed) ...[const SizedBox(height: 22), _buildFailure(colors)],
            const SizedBox(height: 26),
            if (context.isSmall) ...[
              submit,
              const SizedBox(height: 14),
              Center(child: note),
            ] else
              Row(
                children: [
                  submit,
                  const SizedBox(width: 18),
                  Expanded(child: note),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFailure(AppColors colors) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: colors.danger.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.strings.notSent, style: sans(15, colors.ink)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => openUrl(context, Profile.whatsappUrl(_buildDraft().toMessage())),
            child: Text(context.strings.sendOnWhatsapp),
          ),
        ],
      ),
    ),
  );

  Widget _pair(Widget first, Widget second) => context.isSmall
      ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [first, const SizedBox(height: 22), second])
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 16),
            Expanded(child: second),
          ],
        );

  Widget _pick(String label, List<String> options, String? selected, ValueSetter<String?> onChanged) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: sans(15.2, context.colors.ink, weight: FontWeight.w600)),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final option in options)
            ChoicePill(
              label: context.strings.leadOption(option),
              selected: option == selected,
              showDot: true,
              // Tapping the chosen answer again clears it
              onTap: () => setState(() => onChanged(option == selected ? null : option)),
            ),
        ],
      ),
    ],
  );

  /// [id] names the field for tests and stays the same in every language.
  Widget _field(
    String id,
    String label,
    TextEditingController controller, {
    required int limit,
    int lines = 1,
    bool optional = false,
    String? hint,
    String? autofill,
    TextInputType? keyboard,
    String? Function(String value)? validator,
  }) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              text: label,
              children: [if (optional) TextSpan(text: ' ${context.strings.optional}', style: sans(15.2, colors.slate))],
            ),
            style: sans(15.2, colors.ink, weight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextFormField(
            key: ValueKey(id),
            controller: controller,
            readOnly: _state == _SendState.sending,
            maxLength: limit,
            minLines: lines,
            maxLines: lines == 1 ? 1 : lines + 6,
            autofillHints: autofill == null ? null : [autofill],
            keyboardType: lines > 1 ? TextInputType.multiline : keyboard,
            // Addresses and numbers are typed left to right on the Arabic page too
            textDirection: keyboard == TextInputType.emailAddress || keyboard == TextInputType.phone ? TextDirection.ltr : null,
            textInputAction: lines > 1 ? TextInputAction.newline : TextInputAction.next,
            style: sans(16, colors.ink),
            decoration: InputDecoration(hintText: hint, hintMaxLines: 3, counterText: ''),
            validator: validator == null ? null : (value) => validator((value ?? '').trim()),
          ),
        ),
      ],
    );
  }
}
