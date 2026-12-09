import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../data/backend.dart';
import '../models/lead.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import 'feedback.dart';
import 'lead_editor_page.dart';
import 'lead_follow_up.dart';
import 'ui.dart';

/// One lead on its own page, for phones and links from the overview. Follows changes, such as edits.
class LeadPage extends StatefulWidget {
  final Lead lead;

  const LeadPage({super.key, required this.lead});

  @override
  State<LeadPage> createState() => _LeadPageState();
}

class _LeadPageState extends State<LeadPage> {
  late final Stream<Lead?> _lead = context.read<Backend>().watchLead(widget.lead.id);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Lead', style: sans(17, context.colors.ink, weight: FontWeight.w600)),
    ),
    body: StreamBuilder(
      stream: _lead,
      initialData: widget.lead,
      builder: (context, snapshot) {
        // Deleted, perhaps from another device
        final lead = snapshot.data;
        if (lead == null) {
          return const EmptyNote(icon: Icons.delete_outline_rounded, title: 'This lead was deleted', message: 'Go back to see the others.');
        }
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: LeadDetails(lead: lead, onDeleted: () => Navigator.of(context).pop()),
          ),
        );
      },
    ),
  );
}

/// Everything about a lead, with ways to reply and to move it along.
class LeadDetails extends StatefulWidget {
  final Lead lead;
  final VoidCallback onDeleted;

  const LeadDetails({super.key, required this.lead, required this.onDeleted});

  @override
  State<LeadDetails> createState() => _LeadDetailsState();
}

class _LeadDetailsState extends State<LeadDetails> {
  /// Shown at once while the change is saved; null when it matches the lead.
  LeadStatus? _pending;

  Lead get _lead => widget.lead;

  LeadStatus get _status => _pending ?? _lead.status;

  @override
  void didUpdateWidget(LeadDetails oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lead.id != _lead.id || _pending == _lead.status) _pending = null;
  }

  Future<void> _setStatus(LeadStatus status) async {
    if (status == _status) return;
    setState(() => _pending = status);
    final saved = await attempt(
      context,
      () => context.read<Backend>().setLeadStatus(_lead.id, status),
      failure: 'The status was not saved',
    );
    if (!saved && mounted) setState(() => _pending = null);
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete this lead?',
      message: 'The request from ${_lead.request.name} will be removed for good.',
    );
    if (!confirmed || !mounted) return;
    final deleted = await attempt(context, () => context.read<Backend>().deleteLead(_lead.id), failure: 'The lead was not deleted');
    if (deleted && mounted) widget.onDeleted();
  }

  void _edit() => Navigator.of(context).push(MaterialPageRoute<String>(builder: (_) => LeadEditorPage(lead: _lead)));

  void _copy(String text, String what) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$what copied')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final request = _lead.request;
    final phone = request.phone;
    final digits = phone?.replaceAll(RegExp('[^0-9]'), '') ?? '';
    final time = TimeOfDay.fromDateTime(_lead.createdAt).format(context);
    final subject = Uri.encodeComponent(request.projectName == null ? 'Your request' : 'Your request about ${request.projectName}');

    final hasEmail = request.email.isNotEmpty;
    final facts = [
      (Icons.call_received_rounded, 'Came in through', request.source),
      (Icons.lightbulb_outline_rounded, 'What they need', request.need),
      (Icons.payments_outlined, 'Budget', request.budget),
      (Icons.schedule_rounded, 'Timeline', request.timeline),
      (Icons.business_rounded, 'Company', request.company),
      (Icons.phone_outlined, 'Phone', phone),
      (Icons.ads_click_rounded, 'Came from project', request.projectName),
    ].where((fact) => fact.$3 != null).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 560;
        return ListView(
          padding: EdgeInsets.fromLTRB(narrow ? 16 : 28, narrow ? 8 : 26, narrow ? 16 : 28, 40),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InitialsAvatar(request.name, size: narrow ? 48 : 60),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(request.name, style: display(narrow ? 22 : 26, colors.ink)),
                      const SizedBox(height: 6),
                      Text(hasEmail ? request.email : (phone ?? ''), style: sans(14.5, colors.prose)),
                      const SizedBox(height: 2),
                      Text(
                        '${request.source == null ? 'Received' : 'Added'} ${formatDay(_lead.createdAt, withYear: true)} at $time',
                        style: sans(13.5, colors.slate),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<void Function()>(
                  tooltip: 'More',
                  icon: Icon(Icons.more_horiz_rounded, color: colors.slate),
                  onSelected: (action) => action(),
                  itemBuilder: (context) => [
                    PopupMenuItem(value: _edit, child: const Text('Edit lead')),
                    if (hasEmail) PopupMenuItem(value: () => _copy(request.email, 'Email'), child: const Text('Copy email')),
                    if (phone != null) PopupMenuItem(value: () => _copy(phone, 'Phone number'), child: const Text('Copy phone number')),
                    PopupMenuItem(
                      value: _delete,
                      child: Text('Delete lead', style: TextStyle(color: colors.danger)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (hasEmail)
                  FilledButton.icon(
                    onPressed: () => openUrl(context, 'mailto:${request.email}?subject=$subject'),
                    icon: const Icon(Icons.reply_rounded, size: 18),
                    label: const Text('Reply by email'),
                  ),
                if (digits.isNotEmpty) ...[
                  _action(FaIcon(FontAwesomeIcons.whatsapp, size: 16), 'WhatsApp', 'https://wa.me/$digits'),
                  _action(const Icon(Icons.call_outlined, size: 18), 'Call', 'tel:${phone!.startsWith('+') ? '+' : ''}$digits'),
                ],
                _action(const Icon(Icons.edit_outlined, size: 18), 'Edit', null),
              ],
            ),
            const SizedBox(height: 24),
            Panel(
              title: 'Stage',
              subtitle: 'Where this lead stands',
              child: Align(
                alignment: Alignment.centerLeft,
                child: StagePicker(selected: _status, onSelected: _setStatus),
              ),
            ),
            const SizedBox(height: 16),
            FollowUpPanel(lead: _lead, status: _status),
            const SizedBox(height: 16),
            Panel(
              title: 'Message',
              child: SelectableText(request.message, style: sans(15.5, colors.ink, height: 1.65)),
            ),
            if (facts.isNotEmpty) ...[
              const SizedBox(height: 16),
              Panel(
                title: 'Details',
                child: LayoutBuilder(
                  builder: (context, box) {
                    final columns = box.maxWidth >= 520 ? 2 : 1;
                    final width = (box.maxWidth - (columns - 1) * 12) / columns;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final (icon, label, value) in facts)
                          SizedBox(
                            width: width,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: colors.paper, borderRadius: BorderRadius.circular(12)),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(icon, size: 18, color: colors.slate),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(label, style: sans(12.5, colors.slate, height: 1.3)),
                                        const SizedBox(height: 2),
                                        SelectableText(value!, style: sans(14.5, colors.ink, weight: FontWeight.w500, height: 1.4)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  /// Opens [url], or the editor when there is none.
  Widget _action(Widget icon, String label, String? url) => OutlinedButton.icon(
    onPressed: url == null ? _edit : () => openUrl(context, url),
    style: OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      side: BorderSide(color: context.colors.line, width: 1.5),
    ),
    icon: icon,
    label: Text(label),
  );
}
