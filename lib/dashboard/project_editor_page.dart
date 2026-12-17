import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/backend.dart';
import '../models/project.dart';
import '../theme/app_theme.dart';
import '../utils/color_utils.dart';
import '../widgets/common.dart';
import 'feedback.dart';
import 'ui.dart';

const _palette = [
  '#2563EB', '#06B6D4', '#10B981', '#34C759', '#EAB308', '#FF9500', //
  '#EF4444', '#E91E63', '#9333EA', '#6366F1', '#795548', '#607D8B',
];

/// Adds a project, or edits [project] when given.
class ProjectEditorPage extends StatefulWidget {
  /// All current projects, used to pick a free address and the next position.
  final List<Project> existing;
  final Project? project;

  const ProjectEditorPage({super.key, required this.existing, this.project});

  @override
  State<ProjectEditorPage> createState() => _ProjectEditorPageState();
}

class _ProjectEditorPageState extends State<ProjectEditorPage> {
  final _formKey = GlobalKey<FormState>();

  late final Project? _original = widget.project;
  late final _name = TextEditingController(text: _original?.name);
  late final _description = TextEditingController(text: _original?.description);
  late final _tech = TextEditingController(text: _original?.techStack.join(', '));
  late final _links = TextEditingController(text: _original?.links.join('\n'));
  late final _screenshots = TextEditingController(text: _original?.screenshots.join('\n'));
  late final _summary = TextEditingController(text: _original?.summary);
  late final _summaryAr = TextEditingController(text: _original?.summaryAr);
  late final _descriptionAr = TextEditingController(text: _original?.descriptionAr);

  late String _category = _original?.category ?? projectCategories.first;
  late String _platform = _original?.platform ?? projectPlatforms.first;
  late String _color = _original?.colorHex ?? _palette.first;
  late ProjectStatus _status = _original?.stage ?? ProjectStatus.delivered;
  late bool _featured = _original?.featured ?? false;
  late bool _published = _original?.published ?? true;
  bool _edited = false;
  bool _saving = false;

  List<TextEditingController> get _controllers => [_name, _summary, _description, _summaryAr, _descriptionAr, _tech, _links, _screenshots];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _change(VoidCallback change) => setState(() {
    change();
    _edited = true;
  });

  Project _build() {
    final orders = widget.existing.map((project) => project.order);

    return Project(
      id: _original?.id ?? uniqueSlug(slugify(_name.text), {for (final project in widget.existing) project.id}),
      name: _name.text.trim(),
      description: _description.text.trim(),
      category: _category,
      platform: _platform,
      summary: _summary.text.trim(),
      summaryAr: _summaryAr.text.trim(),
      descriptionAr: _descriptionAr.text.trim(),
      colorHex: _color,
      links: _linesOf(_links.text),
      screenshots: _linesOf(_screenshots.text),
      techStack: _tech.text.split(',').map((tech) => tech.trim()).where((tech) => tech.isNotEmpty).toList(),
      inProgress: _status == ProjectStatus.inProgress,
      chosenStatus: _status,
      featured: _featured,
      published: _published,
      // New projects go to the top of the site
      order: _original?.order ?? (orders.isEmpty ? 0 : orders.reduce((a, b) => a < b ? a : b) - 1),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final saved = await attempt(context, () => context.read<Backend>().saveProject(_build()), failure: 'The project was not saved');
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (saved) _edited = false;
    });
    if (saved) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final project = _original!;
    final confirmed = await confirmDelete(
      context,
      title: 'Delete ${project.name}?',
      message: 'It will be removed from your site for good. To only hide it, turn off "Show on site" instead.',
    );
    if (!confirmed || !mounted) return;
    final deleted = await attempt(context, () => context.read<Backend>().deleteProject(project.id), failure: 'The project was not deleted');
    if (!deleted || !mounted) return;
    setState(() => _edited = false);
    Navigator.of(context).pop();
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard your changes?'),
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

  static List<String> _linesOf(String text) => text.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty).toList();

  static String? _validateLinks(String? value) {
    for (final line in _linesOf(value ?? '')) {
      final uri = Uri.tryParse(line);
      if (uri == null || uri.scheme != 'https' || !uri.host.contains('.')) return 'Not a full https:// link: $line';
    }
    return null;
  }

  static String? Function(String?) _required(String message) =>
      (value) => (value ?? '').trim().isEmpty ? message : null;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Keeps a custom color from the stored project selectable
    final swatches = {_original?.colorHex ?? _palette.first, ..._palette};
    final preview = _build();

    final basics = Panel(
      title: 'Basics',
      subtitle: 'What visitors see on the project card',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(_name, 'Name', limit: 80, validator: _required('Enter a name')),
          _field(
            _summary,
            'Summary',
            lines: 2,
            limit: 200,
            helper: 'One sentence, shown on the project card',
            validator: _required('Enter a summary'),
          ),
          LayoutBuilder(
            builder: (context, box) {
              final category = _dropdown('Category', projectCategories, _category, (value) => _category = value);
              final platform = _dropdown('Platform', projectPlatforms, _platform, (value) => _platform = value);
              return box.maxWidth < 480
                  ? Column(children: [category, platform])
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: category),
                        const SizedBox(width: 14),
                        Expanded(child: platform),
                      ],
                    );
            },
          ),
        ],
      ),
    );

    final story = Panel(
      title: 'Description',
      subtitle: 'The full story on the project page',
      child: _field(
        _description,
        'Full description',
        lines: 10,
        helper:
            'Start with a paragraph. End a line with ":" to start a feature group, and begin each feature with "- ". '
            'Text after the features becomes the closing note.',
        validator: _required('Enter a description'),
      ),
    );

    final arabic = Panel(
      title: 'Arabic',
      subtitle: 'Shown on the Arabic site. Leave empty to show the English there too',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(_summaryAr, 'Summary in Arabic', lines: 2, limit: 200, rightToLeft: true),
          _field(
            _descriptionAr,
            'Full description in Arabic',
            lines: 10,
            rightToLeft: true,
            helper: 'The same format as the English one: a line ending in ":" starts a feature group, and each feature begins with "- ".',
          ),
        ],
      ),
    );

    final media = Panel(
      title: 'Links and media',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(_tech, 'Tech stack', lines: 2, helper: 'Separate with commas: Flutter, Dart, Firebase'),
          _field(
            _links,
            'Store links',
            lines: 2,
            helper: 'One per line. Google Play, App Store, AppGallery, GitHub or a website',
            keyboard: TextInputType.url,
            validator: _validateLinks,
          ),
          _field(
            _screenshots,
            'Screenshot links',
            lines: 3,
            helper: 'One image link per line, shown in a gallery on the project page',
            keyboard: TextInputType.url,
            validator: _validateLinks,
          ),
        ],
      ),
    );

    final previewPanel = Panel(
      title: 'Preview',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(preview, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  preview.name.isEmpty ? 'Project name' : preview.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: sans(16, preview.name.isEmpty ? colors.slate : colors.ink, weight: FontWeight.w700, height: 1.3),
                ),
                const SizedBox(height: 4),
                Text(
                  preview.summary.isEmpty ? 'A one-sentence summary' : preview.summary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: sans(13.5, colors.slate, height: 1.45),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Tag(preview.status),
                    Tag(preview.category),
                    if (preview.featured) const Tag('Featured', icon: Icons.star_rounded),
                    if (!preview.published) const Tag('Hidden', icon: Icons.visibility_off_outlined),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final visibility = Panel(
      title: 'Status and visibility',
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilterTabs<ProjectStatus>(
            options: [for (final status in ProjectStatus.values) (status, status.label, null)],
            selected: _status,
            onSelected: (status) => _change(() => _status = status),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 8, 8, 8),
            child: Text(switch (_status) {
              ProjectStatus.live when !preview.stores.any((store) => store.isStore) =>
                'Shown with a Live badge. Add a store link below so visitors can get it.',
              ProjectStatus.live => 'Released: shown with a Live badge and listed first.',
              ProjectStatus.inProgress => 'Still being built: shown as in progress.',
              ProjectStatus.delivered => 'Finished and handed over, not on a public store.',
            }, style: sans(13, colors.slate, height: 1.45)),
          ),
          _switch('Show on site', 'Hidden projects stay here only', _published, (value) => _published = value),
          _switch('Featured', 'A large card at the top of your work', _featured, (value) => _featured = value),
        ],
      ),
    );

    final color = Panel(
      title: 'Brand color',
      subtitle: 'Used for the icon and the project page',
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final hex in swatches)
            _choice(
              selected: hex == _color,
              label: 'Color $hex',
              onTap: () => _change(() => _color = hex),
              child: CircleAvatar(radius: 14, backgroundColor: parseHexColor(hex)),
            ),
        ],
      ),
    );

    final saveButton = FilledButton.icon(
      onPressed: _saving ? null : _save,
      icon: _saving
          ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: colors.onButton))
          : const Icon(Icons.check_rounded, size: 20),
      label: Text(_original == null ? 'Add project' : 'Save changes'),
    );

    return PopScope(
      canPop: !_edited,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmLeave();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 1000;
          final narrow = constraints.maxWidth < 640;
          const gap = SizedBox(height: 20);
          final side = (constraints.maxWidth - 1200).clamp(narrow ? 32.0 : 64.0, double.infinity) / 2;

          return Scaffold(
            appBar: AppBar(
              titleSpacing: 0,
              title: Text(
                _original == null ? 'New project' : 'Edit ${_original.name}',
                style: sans(17, colors.ink, weight: FontWeight.w600),
              ),
              actions: [
                if (_original != null)
                  IconButton(
                    onPressed: _saving ? null : _delete,
                    tooltip: 'Delete project',
                    icon: Icon(Icons.delete_outline_rounded, color: colors.danger),
                  ),
                if (!narrow) ...[const SizedBox(width: 8), saveButton],
                const SizedBox(width: 16),
              ],
            ),
            bottomNavigationBar: narrow ? SafeArea(minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: saveButton) : null,
            body: Form(
              key: _formKey,
              // Every change, so the preview keeps up
              onChanged: () => setState(() => _edited = true),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(side, narrow ? 8 : 20, side, 40),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Column(children: [basics, gap, story, gap, arabic, gap, media])),
                          const SizedBox(width: 24),
                          SizedBox(width: 360, child: Column(children: [previewPanel, gap, visibility, gap, color])),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [previewPanel, gap, basics, gap, visibility, gap, color, gap, story, gap, arabic, gap, media],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _dropdown(String label, List<String> options, String value, ValueSetter<String> onChanged) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final option in {...options, value}) DropdownMenuItem(value: option, child: Text(option)),
      ],
      onChanged: _saving ? null : (selected) => _change(() => onChanged(selected!)),
    ),
  );

  Widget _switch(String title, String? subtitle, bool value, ValueSetter<bool> onChanged) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title, style: sans(15, context.colors.ink, weight: FontWeight.w500)),
    subtitle: subtitle == null ? null : Text(subtitle, style: sans(13, context.colors.slate)),
    value: value,
    onChanged: _saving ? null : (selected) => _change(() => onChanged(selected)),
  );

  Widget _choice({required bool selected, required String label, required VoidCallback onTap, required Widget child}) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 46,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? context.colors.ink : context.colors.line, width: selected ? 2 : 1),
        ),
        child: child,
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    int lines = 1,
    int? limit,
    String? helper,
    TextInputType? keyboard,
    bool rightToLeft = false,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: TextFormField(
      controller: controller,
      enabled: !_saving,
      minLines: lines,
      // Grows with the text: a scrolling field would trap the page's scrolling
      maxLines: lines == 1 ? 1 : null,
      maxLength: limit,
      keyboardType: lines > 1 ? TextInputType.multiline : keyboard,
      textDirection: rightToLeft ? TextDirection.rtl : null,
      autocorrect: keyboard != TextInputType.url,
      decoration: InputDecoration(labelText: label, alignLabelWithHint: true, helperText: helper, helperMaxLines: 4, counterText: ''),
      validator: validator,
    ),
  );
}
