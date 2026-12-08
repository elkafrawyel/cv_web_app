import 'package:flutter/material.dart';
import '../models/lead.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'feedback.dart';
import 'lead_page.dart';

class LeadStatusPill extends StatelessWidget {
  final LeadStatus status;

  const LeadStatusPill(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (color, background) = switch (status) {
      LeadStatus.fresh => (colors.onButton, colors.button),
      LeadStatus.contacted => (colors.progress, colors.progressBackground),
      LeadStatus.closed => (colors.live, colors.liveBackground),
    };
    return Pill(status.label, color: color, background: background, weight: FontWeight.w600);
  }
}

class LeadsTab extends StatefulWidget {
  final AsyncSnapshot<List<Lead>> leads;

  const LeadsTab({super.key, required this.leads});

  @override
  State<LeadsTab> createState() => _LeadsTabState();
}

class _LeadsTabState extends State<LeadsTab> {
  LeadStatus? _filter;

  @override
  Widget build(BuildContext context) {
    if (widget.leads.hasError) {
      return const EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load leads',
        message: 'Sign out and in again, or try later.',
      );
    }
    final all = widget.leads.data;
    if (all == null) return const Center(child: CircularProgressIndicator());
    if (all.isEmpty) {
      return const EmptyState(
        icon: Icons.inbox_outlined,
        title: 'No leads yet',
        message: 'Requests sent from the form on your site appear here.',
      );
    }

    final visible = _filter == null ? all : all.where((lead) => lead.status == _filter).toList();
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              for (final status in [null, ...LeadStatus.values])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoicePill(
                    label: '${status?.label ?? 'All'} (${status == null ? all.length : all.where((l) => l.status == status).length})',
                    selected: _filter == status,
                    onTap: () => setState(() => _filter = status),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? EmptyState(icon: Icons.filter_list_rounded, title: 'Nothing here', message: 'No leads are marked "${_filter!.label}".')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _LeadCard(visible[index]),
                ),
        ),
      ],
    );
  }
}

class _LeadCard extends StatelessWidget {
  final Lead lead;

  const _LeadCard(this.lead);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LeadPage(lead: lead))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  lead.request.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: sans(17, colors.ink, weight: lead.status == LeadStatus.fresh ? FontWeight.w700 : FontWeight.w500),
                ),
              ),
              const SizedBox(width: 12),
              Text(formatAge(lead.createdAt), style: sans(13, colors.slate)),
            ],
          ),
          const SizedBox(height: 6),
          Text(lead.request.message, maxLines: 2, overflow: TextOverflow.ellipsis, style: sans(14.5, colors.prose, height: 1.5)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              LeadStatusPill(lead.status),
              for (final answer in [lead.request.need, lead.request.budget, lead.request.timeline].nonNulls)
                Pill(answer, background: colors.paper, border: colors.line),
              if (lead.request.projectName case final project?) Pill('Like $project', background: colors.paper, border: colors.line),
            ],
          ),
        ],
      ),
    );
  }
}

String formatAge(DateTime time) {
  final age = DateTime.now().difference(time);
  if (age.inMinutes < 1) return 'Just now';
  if (age.inHours < 1) return '${age.inMinutes} min ago';
  if (age.inDays < 1) return '${age.inHours} h ago';
  if (age.inDays < 7) return '${age.inDays} d ago';
  return '${time.day}/${time.month}/${time.year}';
}
