import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../data/backend.dart';
import '../models/lead.dart';
import '../theme/app_theme.dart';
import '../utils/launch.dart';
import 'feedback.dart';

class LeadPage extends StatefulWidget {
  final Lead lead;

  const LeadPage({super.key, required this.lead});

  @override
  State<LeadPage> createState() => _LeadPageState();
}

class _LeadPageState extends State<LeadPage> {
  late LeadStatus _status = widget.lead.status;

  Lead get _lead => widget.lead;

  Future<void> _setStatus(LeadStatus status) async {
    final previous = _status;
    setState(() => _status = status);
    final saved = await attempt(
      context,
      () => context.read<Backend>().setLeadStatus(_lead.id, status),
      failure: 'The status was not saved',
    );
    if (!saved && mounted) setState(() => _status = previous);
  }

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete this lead?',
      message: 'The request from ${_lead.request.name} will be removed for good.',
    );
    if (!confirmed || !mounted) return;
    final deleted = await attempt(context, () => context.read<Backend>().deleteLead(_lead.id), failure: 'The lead was not deleted');
    if (deleted && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final request = _lead.request;
    final phone = request.phone;
    final digits = phone?.replaceAll(RegExp('[^0-9]'), '') ?? '';
    final date = MaterialLocalizations.of(context).formatMediumDate(_lead.createdAt);
    final time = TimeOfDay.fromDateTime(_lead.createdAt).format(context);

    return Scaffold(
      appBar: AppBar(
        actions: [IconButton(onPressed: _delete, tooltip: 'Delete lead', icon: const Icon(Icons.delete_outline_rounded))],
      ),
      body: ListView(
        padding: readablePadding(context, top: 4, bottom: 40),
        children: [
          Text(request.name, style: display(30, colors.ink)),
          const SizedBox(height: 8),
          Text('$date, $time', style: sans(15, colors.slate)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _action(FontAwesomeIcons.envelope, 'Email', 'mailto:${request.email}?subject=${Uri.encodeComponent('Your app request')}'),
              if (digits.isNotEmpty) ...[
                _action(FontAwesomeIcons.phone, 'Call', 'tel:${phone!.startsWith('+') ? '+' : ''}$digits'),
                _action(FontAwesomeIcons.whatsapp, 'WhatsApp', 'https://wa.me/$digits'),
              ],
            ],
          ),
          const SizedBox(height: 28),
          Text('Status', style: sans(15, colors.ink, weight: FontWeight.w600)),
          const SizedBox(height: 10),
          SegmentedButton<LeadStatus>(
            segments: [for (final status in LeadStatus.values) ButtonSegment(value: status, label: Text(status.label))],
            selected: {_status},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => _setStatus(selection.first),
          ),
          const SizedBox(height: 28),
          for (final (label, value) in [
            ('Message', request.message),
            ('What they need', request.need),
            ('Budget', request.budget),
            ('Timeline', request.timeline),
            ('Email', request.email),
            ('Phone', phone),
            ('Company', request.company),
            ('Came from project', request.projectName),
          ])
            if (value != null) _detail(label, value),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, String url) => OutlinedButton.icon(
    onPressed: () => openUrl(context, url),
    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16)),
    icon: FaIcon(icon, size: 16),
    label: Text(label),
  );

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: sans(14, context.colors.slate)),
        const SizedBox(height: 4),
        SelectableText(value, style: sans(16, context.colors.ink, height: 1.6)),
      ],
    ),
  );
}
