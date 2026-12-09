import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/backend.dart';
import '../models/lead.dart';
import '../theme/app_theme.dart';
import 'feedback.dart';
import 'ui.dart';

/// Adds a lead that came in some other way than the site's form. Pops with the new lead's id.
class LeadEditorPage extends StatefulWidget {
  const LeadEditorPage({super.key});

  @override
  State<LeadEditorPage> createState() => _LeadEditorPageState();
}

class _LeadEditorPageState extends State<LeadEditorPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _company = TextEditingController();
  final _message = TextEditingController();

  String? _source = leadSources.first;
  String? _need;
  String? _budget;
  String? _timeline;
  var _status = LeadStatus.fresh;
  bool _edited = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in [_name, _email, _phone, _company, _message]) {
      controller.dispose();
    }
    super.dispose();
  }

  static String? _optional(String text) => text.trim().isEmpty ? null : text.trim();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final draft = LeadDraft(
      name: _name.text.trim(),
      email: _email.text.trim(),
      message: _message.text.trim(),
      phone: _optional(_phone.text),
      company: _optional(_company.text),
      need: _need,
      budget: _budget,
      timeline: _timeline,
      source: _source,
    );
    String? id;
    final saved = await attempt(
      context,
      () async => id = await context.read<Backend>().addLead(draft, _status),
      failure: 'The lead was not saved',
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) return;
    setState(() => _edited = false);
    // After the frame in which PopScope starts allowing it
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(id);
    });
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard this lead?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep editing')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Discard')),
        ],
      ),
    );
    if (leave != true || !mounted) return;
    setState(() => _edited = false);
    // After the frame in which PopScope starts allowing it
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final saveButton = FilledButton.icon(
      onPressed: _saving ? null : _save,
      icon: _saving
          ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: colors.onButton))
          : const Icon(Icons.check_rounded, size: 20),
      label: const Text('Add lead'),
    );

    return PopScope(
      canPop: !_edited,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmLeave();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 640;
          final side = ((constraints.maxWidth - 760) / 2).clamp(16.0, double.infinity);
          const gap = SizedBox(height: 20);

          return Scaffold(
            appBar: AppBar(
              titleSpacing: 0,
              title: Text('New lead', style: sans(17, colors.ink, weight: FontWeight.w600)),
              actions: [if (!narrow) saveButton, const SizedBox(width: 16)],
            ),
            bottomNavigationBar: narrow ? SafeArea(minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: saveButton) : null,
            body: Form(
              key: _formKey,
              onChanged: () {
                if (!_edited) setState(() => _edited = true);
              },
              child: ListView(
                padding: EdgeInsets.fromLTRB(side, narrow ? 8 : 20, side, 40),
                children: [
                  Text(
                    'For requests that reached you outside your site, so every lead is in one place.',
                    style: sans(14.5, colors.slate, height: 1.5),
                  ),
                  gap,
                  Panel(
                    title: 'Contact',
                    subtitle: 'An email or a phone number is enough',
                    child: Column(
                      children: [
                        _field(_name, 'Name', limit: LeadDraft.nameLimit, required: 'Enter their name', icon: Icons.person_outline_rounded),
                        _pair(
                          _field(
                            _email,
                            'Email',
                            limit: LeadDraft.emailLimit,
                            keyboard: TextInputType.emailAddress,
                            icon: Icons.mail_outline_rounded,
                            validator: (value) {
                              final email = (value ?? '').trim();
                              if (email.isNotEmpty && !LeadDraft.isValidEmail(email)) return 'Not a valid email';
                              if (email.isEmpty && _phone.text.trim().isEmpty) return 'Enter an email or a phone number';
                              return null;
                            },
                          ),
                          _field(
                            _phone,
                            'Phone or WhatsApp',
                            limit: LeadDraft.phoneLimit,
                            keyboard: TextInputType.phone,
                            icon: Icons.phone_outlined,
                          ),
                        ),
                        _field(_company, 'Company', limit: LeadDraft.companyLimit, icon: Icons.business_rounded),
                        _dropdown('Came in through', leadSources, _source, (value) => _source = value, allowNone: false),
                      ],
                    ),
                  ),
                  gap,
                  Panel(
                    title: 'Request',
                    child: Column(
                      children: [
                        _field(
                          _message,
                          'What they asked for',
                          lines: 5,
                          limit: LeadDraft.messageLimit,
                          required: 'Write down what they need',
                        ),
                        _dropdown('What they need', leadNeeds, _need, (value) => _need = value),
                        _pair(
                          _dropdown('Budget', leadBudgets, _budget, (value) => _budget = value),
                          _dropdown('Timeline', leadTimelines, _timeline, (value) => _timeline = value),
                        ),
                      ],
                    ),
                  ),
                  gap,
                  Panel(
                    title: 'Stage',
                    subtitle: 'Where this lead stands now',
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FilterTabs<LeadStatus>(
                        options: [for (final status in LeadStatus.values) (status, status.label, null)],
                        selected: _status,
                        onSelected: (status) => setState(() {
                          _status = status;
                          _edited = true;
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _pair(Widget a, Widget b) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < 480
        ? Column(children: [a, b])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: a),
              const SizedBox(width: 14),
              Expanded(child: b),
            ],
          ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    int lines = 1,
    int? limit,
    String? required,
    IconData? icon,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      key: ValueKey(label),
      controller: controller,
      enabled: !_saving,
      minLines: lines,
      maxLines: lines == 1 ? 1 : null,
      maxLength: limit,
      keyboardType: lines > 1 ? TextInputType.multiline : keyboard,
      autocorrect: keyboard == null,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: true,
        counterText: '',
        prefixIcon: icon == null ? null : Icon(icon, size: 20, color: context.colors.slate),
      ),
      validator: validator ?? (required == null ? null : (value) => (value ?? '').trim().isEmpty ? required : null),
    ),
  );

  Widget _dropdown(String label, List<String> options, String? value, ValueSetter<String?> onChanged, {bool allowNone = true}) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: DropdownButtonFormField<String?>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        if (allowNone)
          DropdownMenuItem(
            value: null,
            child: Text('Not set', style: TextStyle(color: context.colors.slate)),
          ),
        for (final option in options) DropdownMenuItem(value: option, child: Text(option)),
      ],
      onChanged: _saving
          ? null
          : (selected) => setState(() {
              onChanged(selected);
              _edited = true;
            }),
    ),
  );
}
