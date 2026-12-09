import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/backend.dart';
import '../models/lead.dart';
import '../theme/app_theme.dart';
import 'feedback.dart';
import 'ui.dart';

/// Pills for each stage, in pipeline order, colored like the status chips.
class StagePicker extends StatelessWidget {
  final LeadStatus selected;
  final ValueChanged<LeadStatus> onSelected;

  const StagePicker({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final status in [...LeadStatus.offered, if (selected == LeadStatus.closed) LeadStatus.closed])
          Builder(
            builder: (context) {
              final chosen = status == selected;
              final (color, background) = statusColors(context, status);
              return Semantics(
                button: true,
                selected: chosen,
                child: Material(
                  color: chosen ? background : Colors.transparent,
                  shape: StadiumBorder(side: BorderSide(color: chosen ? color.withValues(alpha: 0.6) : colors.line, width: 1.5)),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => onSelected(status),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (chosen) ...[Icon(Icons.check_rounded, size: 16, color: color), const SizedBox(width: 5)],
                          Text(status.label, style: sans(13.5, chosen ? color : colors.prose, weight: FontWeight.w600, height: 1.2)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// A one-line summary of a lead's next step, such as "Overdue · Send proposal", with its color.
/// Null when the lead is closed and there is nothing to show.
(String, Color, IconData)? nextStepSummary(BuildContext context, Lead lead, {DateTime? now}) {
  final colors = context.colors;
  final today = now ?? DateTime.now();
  final action = lead.followUp.nextAction;
  final due = lead.followUp.dueOn;
  final what = action ?? 'Follow up';
  if (lead.isOverdue(today)) return ('Overdue since ${formatDay(due!)} · $what', colors.danger, Icons.error_outline_rounded);
  if (lead.isDueToday(today)) return ('Today · $what', colors.progress, Icons.today_rounded);
  if (!lead.status.isActive) return null;
  if (lead.needsNextStep) {
    return (action == null ? 'No next step planned' : '$action · no date', colors.slate, Icons.help_outline_rounded);
  }
  return ('${formatDay(due!)} · $what', colors.prose, Icons.event_outlined);
}

/// The plan for a lead: next action and its day, priority, notes, why it was lost and when you last spoke.
class FollowUpPanel extends StatefulWidget {
  final Lead lead;

  /// The stage shown on the page, which may not be saved yet.
  final LeadStatus status;

  const FollowUpPanel({super.key, required this.lead, required this.status});

  @override
  State<FollowUpPanel> createState() => _FollowUpPanelState();
}

class _FollowUpPanelState extends State<FollowUpPanel> {
  final _action = TextEditingController();
  final _notes = TextEditingController();
  final _reason = TextEditingController();
  LeadPriority _priority = LeadPriority.normal;
  DateTime? _due;
  bool _saving = false;

  LeadFollowUp get _saved => widget.lead.followUp;

  static String? _text(TextEditingController controller) => controller.text.trim().isEmpty ? null : controller.text.trim();

  LeadFollowUp get _current => LeadFollowUp(
    priority: _priority,
    nextAction: _text(_action),
    dueOn: _due,
    notes: _text(_notes),
    // Kept only while the lead is lost
    lostReason: widget.status == LeadStatus.lost ? _text(_reason) : null,
  );

  bool get _dirty {
    final current = _current;
    return current.priority != _saved.priority ||
        current.nextAction != _saved.nextAction ||
        current.dueOn != _saved.dueOn ||
        current.notes != _saved.notes ||
        current.lostReason != (widget.status == LeadStatus.lost ? _saved.lostReason : null);
  }

  @override
  void initState() {
    super.initState();
    _load();
    for (final controller in [_action, _notes, _reason]) {
      controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  void _load() {
    _action.text = _saved.nextAction ?? '';
    _notes.text = _saved.notes ?? '';
    _reason.text = _saved.lostReason ?? '';
    _priority = _saved.priority;
    _due = _saved.dueOn;
  }

  @override
  void didUpdateWidget(FollowUpPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follows saves from elsewhere, but never throws away unsaved typing
    final old = oldWidget.lead.followUp;
    final untouched =
        _text(_action) == old.nextAction &&
        _text(_notes) == old.notes &&
        _priority == old.priority &&
        _due == old.dueOn &&
        _text(_reason) == old.lostReason;
    if (oldWidget.lead.id != widget.lead.id || untouched) _load();
  }

  @override
  void dispose() {
    for (final controller in [_action, _notes, _reason]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final saved = await attempt(
      context,
      () => context.read<Backend>().setLeadFollowUp(widget.lead.id, _current),
      failure: 'The next step was not saved',
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Next step saved')));
    }
  }

  Future<void> _logContact() =>
      attempt(context, () => context.read<Backend>().logLeadContact(widget.lead.id), failure: 'The contact was not logged');

  Future<void> _pickDay() async {
    final today = LeadFollowUp.dayOf(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _due ?? today.add(const Duration(days: 1)),
      firstDate: DateTime(today.year - 2),
      lastDate: DateTime(today.year + 3),
      helpText: 'Follow up on',
    );
    if (picked != null) setState(() => _due = LeadFollowUp.dayOf(picked));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final today = LeadFollowUp.dayOf(DateTime.now());
    final preview = Lead(
      id: widget.lead.id,
      request: widget.lead.request,
      status: widget.status,
      createdAt: widget.lead.createdAt,
      followUp: _current,
    );
    final summary = nextStepSummary(context, preview);
    final lastContact = widget.lead.lastContactAt;
    final quickDays = [('Today', 0), ('Tomorrow', 1), ('In 3 days', 3), ('Next week', 7)];

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: sans(13, colors.slate, weight: FontWeight.w600)),
    );

    Widget suggestions(List<String> options, TextEditingController controller) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final option in options)
            if (option != controller.text.trim())
              ActionChip(
                label: Text(option),
                labelStyle: sans(12.5, colors.prose, weight: FontWeight.w500),
                visualDensity: VisualDensity.compact,
                onPressed: () => controller.text = option,
              ),
        ],
      ),
    );

    return Panel(
      title: 'Next step',
      subtitle: switch (summary) {
        (final text, _, _) => text,
        null => widget.status.isFinished ? 'This lead is closed' : 'Parked for now',
      },
      trailing: summary == null ? null : Icon(summary.$3, color: summary.$2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label('What to do next'),
          TextField(
            controller: _action,
            maxLength: LeadFollowUp.actionLimit,
            decoration: const InputDecoration(hintText: 'e.g. Send proposal', counterText: ''),
          ),
          suggestions(leadNextActions, _action),
          const SizedBox(height: 18),
          label('When'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final (name, days) in quickDays)
                ChoiceChip(
                  label: Text(name),
                  selected: _due == today.add(Duration(days: days)),
                  onSelected: (_) => setState(() => _due = today.add(Duration(days: days))),
                ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickDay,
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      side: BorderSide(color: colors.line, width: 1.5),
                    ),
                    icon: const Icon(Icons.calendar_month_outlined, size: 18),
                    label: Text(_due == null ? 'Pick a date' : formatDay(_due!, withYear: _due!.year != today.year)),
                  ),
                  if (_due != null)
                    IconButton(
                      tooltip: 'Clear the date',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(() => _due = null),
                      icon: Icon(Icons.close_rounded, size: 20, color: colors.slate),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          label('Priority'),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterTabs<LeadPriority>(
              options: [for (final priority in LeadPriority.values) (priority, priority.label, null)],
              selected: _priority,
              onSelected: (priority) => setState(() => _priority = priority),
            ),
          ),
          if (widget.status == LeadStatus.lost) ...[
            const SizedBox(height: 18),
            label('Why it was lost'),
            TextField(
              controller: _reason,
              maxLength: LeadFollowUp.reasonLimit,
              decoration: const InputDecoration(hintText: 'e.g. Budget too low', counterText: ''),
            ),
            suggestions(leadLostReasons, _reason),
          ],
          const SizedBox(height: 18),
          label('Notes'),
          TextField(
            controller: _notes,
            maxLength: LeadFollowUp.notesLimit,
            minLines: 3,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText: 'Anything to remember: decision maker, requirements, salary, what was agreed',
              counterText: '',
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.forum_outlined, size: 18, color: colors.slate),
                  const SizedBox(width: 8),
                  Text(
                    lastContact == null ? 'No contact logged' : 'Last contact: ${formatAge(lastContact)}',
                    style: sans(13.5, colors.slate),
                  ),
                  const SizedBox(width: 4),
                  TextButton(onPressed: _logContact, child: const Text('Log contact today')),
                ],
              ),
              FilledButton(onPressed: _dirty && !_saving ? _save : null, child: Text(_saving ? 'Saving…' : 'Save next step')),
            ],
          ),
        ],
      ),
    );
  }
}
