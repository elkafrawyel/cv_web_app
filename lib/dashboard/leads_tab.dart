import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/lead.dart';
import '../theme/app_theme.dart';
import 'lead_editor_page.dart';
import 'lead_page.dart';
import 'ui.dart';

/// Requests sent from the site. On a wide screen the open lead shows beside the list.
class LeadsTab extends StatefulWidget {
  final AsyncSnapshot<List<Lead>> leads;

  const LeadsTab({super.key, required this.leads});

  @override
  State<LeadsTab> createState() => _LeadsTabState();
}

class _LeadsTabState extends State<LeadsTab> {
  final _search = TextEditingController();
  LeadStatus? _filter;
  String _query = '';
  String? _selectedId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final messenger = ScaffoldMessenger.of(context);
    final id = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const LeadEditorPage()));
    if (id == null || !mounted) return;
    // Clears the search and filter, so the new lead is in sight and opens beside the list
    _search.clear();
    setState(() {
      _selectedId = id;
      _filter = null;
      _query = '';
    });
    messenger.showSnackBar(const SnackBar(content: Text('Lead added')));
  }

  bool _matches(Lead lead) {
    if (_filter != null && lead.status != _filter) return false;
    if (_query.isEmpty) return true;
    final request = lead.request;
    return [
      request.name,
      request.email,
      request.message,
      request.company,
      request.projectName,
      request.need,
    ].nonNulls.any((text) => text.toLowerCase().contains(_query));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final split = constraints.maxWidth >= 960;
        final narrow = constraints.maxWidth < 640;
        final gutter = narrow ? 16.0 : 32.0;
        final all = widget.leads.data;
        final header = Padding(
          padding: EdgeInsets.fromLTRB(gutter, narrow ? 12 : 28, gutter, 0),
          child: PageHeader(
            title: 'Leads',
            actions: [FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add_rounded, size: 20), label: const Text('Add lead'))],
            subtitle: all == null
                ? 'Requests sent from your site'
                : '${all.length} ${all.length == 1 ? 'request' : 'requests'}, '
                      '${all.where((lead) => lead.status == LeadStatus.fresh).length} waiting for a reply',
          ),
        );

        Widget body;
        if (widget.leads.hasError) {
          body = const EmptyNote(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load leads',
            message: 'Check your connection and reload.',
          );
        } else if (all == null) {
          body = const Center(child: CircularProgressIndicator());
        } else if (all.isEmpty) {
          body = EmptyNote(
            icon: Icons.inbox_outlined,
            title: 'No leads yet',
            message: 'When someone sends the form on your site, their request shows up here. You can also add one yourself.',
            action: OutlinedButton.icon(onPressed: _add, icon: const Icon(Icons.add_rounded, size: 20), label: const Text('Add lead')),
          );
        } else {
          final visible = all.where(_matches).toList();
          final selected = split ? (all.where((lead) => lead.id == _selectedId).firstOrNull ?? visible.firstOrNull) : null;
          final list = _LeadList(
            leads: visible,
            all: all,
            filter: _filter,
            search: _search,
            selectedId: selected?.id,
            onFilter: (filter) => setState(() => _filter = filter),
            onSearch: (query) => setState(() => _query = query.trim().toLowerCase()),
            onOpen: (lead) => split
                ? setState(() => _selectedId = lead.id)
                : Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LeadPage(lead: lead))),
            padding: EdgeInsets.symmetric(horizontal: split ? 0 : gutter),
          );
          body = !split
              ? list
              : Padding(
                  padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: math.min(420, constraints.maxWidth * 0.4), child: list),
                      const SizedBox(width: 24),
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: context.colors.line),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: selected == null
                                ? const EmptyNote(
                                    icon: Icons.mark_email_read_outlined,
                                    title: 'No lead selected',
                                    message: 'Pick a lead from the list to read it.',
                                  )
                                : LeadDetails(
                                    key: ValueKey(selected.id),
                                    lead: selected,
                                    onDeleted: () => setState(() => _selectedId = null),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            SizedBox(height: narrow ? 16 : 22),
            Expanded(child: body),
          ],
        );
      },
    );
  }
}

class _LeadList extends StatelessWidget {
  final List<Lead> leads;
  final List<Lead> all;
  final LeadStatus? filter;
  final TextEditingController search;
  final String? selectedId;
  final ValueChanged<LeadStatus?> onFilter;
  final ValueChanged<String> onSearch;
  final ValueChanged<Lead> onOpen;
  final EdgeInsets padding;

  const _LeadList({
    required this.leads,
    required this.all,
    required this.filter,
    required this.search,
    required this.selectedId,
    required this.onFilter,
    required this.onSearch,
    required this.onOpen,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SearchField(controller: search, hint: 'Search name, email or message', onChanged: onSearch),
              const SizedBox(height: 12),
              FilterTabs<LeadStatus?>(
                options: [
                  (null, 'All', all.length),
                  for (final status in LeadStatus.values) (status, status.label, all.where((lead) => lead.status == status).length),
                ],
                selected: filter,
                onSelected: onFilter,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: leads.isEmpty
              ? const EmptyNote(icon: Icons.search_off_rounded, title: 'No matching leads', message: 'Try another search or filter.')
              : ListView.separated(
                  padding: padding.copyWith(bottom: 24),
                  itemCount: leads.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) =>
                      _LeadRow(lead: leads[index], selected: leads[index].id == selectedId, onTap: () => onOpen(leads[index])),
                ),
        ),
      ],
    );
  }
}

class _LeadRow extends StatelessWidget {
  final Lead lead;
  final bool selected;
  final VoidCallback onTap;

  const _LeadRow({required this.lead, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = accentOf(context);
    final fresh = lead.status == LeadStatus.fresh;
    return Material(
      color: selected ? tint(context, accent) : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? accent.withValues(alpha: 0.5) : colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(lead.request.name, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (fresh) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            lead.request.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: sans(15, colors.ink, weight: fresh ? FontWeight.w700 : FontWeight.w500, height: 1.3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(formatAge(lead.createdAt), style: sans(12.5, colors.slate, height: 1.3)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(lead.request.message, maxLines: 2, overflow: TextOverflow.ellipsis, style: sans(13.5, colors.prose, height: 1.45)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusChip(lead.status),
                        if (lead.request.source case final source?) Tag('Via $source', icon: Icons.call_received_rounded),
                        if (lead.request.need case final need?) Tag(need),
                        if (lead.request.projectName case final project?) Tag(project, icon: Icons.ads_click_rounded),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
