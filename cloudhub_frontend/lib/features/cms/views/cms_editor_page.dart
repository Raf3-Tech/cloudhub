import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/cms_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../core/utils/validators.dart';
import '../../websites/providers/website_provider.dart';

class CmsEditorPage extends ConsumerStatefulWidget {
  const CmsEditorPage({super.key, this.pageId});
  final String? pageId;

  @override
  ConsumerState<CmsEditorPage> createState() => _CmsEditorPageState();
}

class _CmsEditorPageState extends ConsumerState<CmsEditorPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _slugCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  bool _published = false;
  bool _previewMode = false;
  bool _saving = false;
  String? _selectedWebsiteId;

  bool get _isEditing => widget.pageId != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl.addListener(_autoSlug);
    if (_isEditing) _loadPage();
  }

  void _autoSlug() {
    if (_isEditing) return;
    final slug = _titleCtrl.text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '-');
    _slugCtrl.text = slug;
  }

  Future<void> _loadPage() async {
    final page = await ref.read(cmsPageDetailProvider(widget.pageId!).future);
    if (mounted) {
      _titleCtrl.text = page.title;
      _slugCtrl.text = page.slug;
      _contentCtrl.text = page.content;
      setState(() {
        _published = page.published;
        _selectedWebsiteId = page.websiteId;
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.removeListener(_autoSlug);
    _titleCtrl.dispose();
    _slugCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save({bool publish = false}) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedWebsiteId == null && !_isEditing) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a website')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await ref.read(cmsActionsProvider.notifier).update(
              widget.pageId!,
              title: _titleCtrl.text.trim(),
              content: _contentCtrl.text,
              published: publish ? true : _published,
            );
      } else {
        await ref.read(cmsActionsProvider.notifier).create(
              websiteId: _selectedWebsiteId!,
              title: _titleCtrl.text.trim(),
              slug: _slugCtrl.text.trim(),
              content: _contentCtrl.text,
              published: publish,
            );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(publish ? 'Page published!' : 'Page saved.'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go(AppRoutes.cms);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(e.toString()),
              backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final websites = ref.watch(websitesProvider);
    final padding = ResponsiveUtils.pagePadding(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Toolbar
          Row(
            children: [
              TextButton.icon(
                onPressed: () => context.go(AppRoutes.cms),
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Text('Pages'),
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.textMuted),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () =>
                    setState(() => _previewMode = !_previewMode),
                icon: Icon(
                    _previewMode
                        ? Icons.edit_outlined
                        : Icons.preview_outlined,
                    size: 16),
                label: Text(_previewMode ? 'Edit' : 'Preview'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _saving ? null : () => _save(),
                child: const Text('Save Draft'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _saving ? null : () => _save(publish: true),
                icon: const Icon(Icons.publish_rounded, size: 16),
                label: const Text('Publish'),
                style:
                    FilledButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _previewMode
                ? _PreviewPanel(content: _contentCtrl.text, title: _titleCtrl.text)
                : Form(
                    key: _formKey,
                    child: isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: _EditorPanel(titleCtrl: _titleCtrl, slugCtrl: _slugCtrl, contentCtrl: _contentCtrl)),
                              const SizedBox(width: 24),
                              SizedBox(
                                width: 280,
                                child: _SettingsPanel(
                                  websites: websites,
                                  selectedWebsiteId: _selectedWebsiteId,
                                  published: _published,
                                  isEditing: _isEditing,
                                  onWebsiteChanged: (v) => setState(() => _selectedWebsiteId = v),
                                  onPublishedChanged: (v) => setState(() => _published = v ?? false),
                                ),
                              ),
                            ],
                          )
                        : SingleChildScrollView(
                            child: Column(
                              children: [
                                _EditorPanel(titleCtrl: _titleCtrl, slugCtrl: _slugCtrl, contentCtrl: _contentCtrl),
                                const SizedBox(height: 16),
                                _SettingsPanel(
                                  websites: websites,
                                  selectedWebsiteId: _selectedWebsiteId,
                                  published: _published,
                                  isEditing: _isEditing,
                                  onWebsiteChanged: (v) => setState(() => _selectedWebsiteId = v),
                                  onPublishedChanged: (v) => setState(() => _published = v ?? false),
                                ),
                              ],
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _EditorPanel extends StatelessWidget {
  const _EditorPanel({
    required this.titleCtrl,
    required this.slugCtrl,
    required this.contentCtrl,
  });

  final TextEditingController titleCtrl;
  final TextEditingController slugCtrl;
  final TextEditingController contentCtrl;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Page Content', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            TextFormField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Page Title',
                hintText: 'Enter page title...',
              ),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              validator: (v) => Validators.required(v, field: 'Title'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: slugCtrl,
              decoration: const InputDecoration(
                labelText: 'URL Slug',
                prefixText: '/',
                hintText: 'page-slug',
                helperText: 'Lowercase letters, numbers, and hyphens only',
              ),
              validator: Validators.slug,
            ),
            const SizedBox(height: 24),
            Text('Content', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _ContentToolbar(controller: contentCtrl),
            const SizedBox(height: 8),
            TextFormField(
              controller: contentCtrl,
              maxLines: 20,
              decoration: const InputDecoration(
                hintText: 'Write your page content here (HTML supported)...',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContentToolbar extends StatelessWidget {
  const _ContentToolbar({required this.controller});
  final TextEditingController controller;

  void _insert(String open, String close) {
    final selection = controller.selection;
    final text = controller.text;
    final selected = selection.textInside(text);
    final replacement = '$open$selected$close';
    controller.text = text.replaceRange(
        selection.start, selection.end, replacement);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      children: [
        _ToolBtn('H1', () => _insert('<h1>', '</h1>')),
        _ToolBtn('H2', () => _insert('<h2>', '</h2>')),
        _ToolBtn('B', () => _insert('<strong>', '</strong>')),
        _ToolBtn('I', () => _insert('<em>', '</em>')),
        _ToolBtn('P', () => _insert('<p>', '</p>')),
        _ToolBtn('UL', () => _insert('<ul>\n  <li>', '</li>\n</ul>')),
        _ToolBtn('Link', () => _insert('<a href="url">', '</a>')),
        _ToolBtn('Img', () => _insert('<img src="', '" alt="">')),
      ],
    );
  }
}

class _ToolBtn extends StatelessWidget {
  const _ToolBtn(this.label, this.onPressed);
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        minimumSize: const Size(0, 32),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({
    required this.websites,
    required this.selectedWebsiteId,
    required this.published,
    required this.isEditing,
    required this.onWebsiteChanged,
    required this.onPublishedChanged,
  });

  final AsyncValue websites;
  final String? selectedWebsiteId;
  final bool published;
  final bool isEditing;
  final ValueChanged<String?> onWebsiteChanged;
  final ValueChanged<bool?> onPublishedChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Page Settings',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            if (!isEditing) ...[
              Text('Website', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              websites.when(
                loading: () => const CircularProgressIndicator(
                    color: AppColors.primary, strokeWidth: 2),
                error: (_, __) =>
                    const Text('Failed to load websites'),
                data: (list) => DropdownButtonFormField<String>(
                  value: selectedWebsiteId,
                  hint: const Text('Select website'),
                  items: (list as List)
                      .map((w) => DropdownMenuItem(
                            value: w.id as String,
                            child: Text(w.name as String),
                          ))
                      .toList(),
                  onChanged: onWebsiteChanged,
                  decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10)),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Text('Visibility', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('Published'),
              subtitle: const Text('Make page publicly visible'),
              value: published,
              onChanged: onPublishedChanged,
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewPanel extends StatelessWidget {
  const _PreviewPanel({required this.content, required this.title});

  final String content;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Preview Mode',
                style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 24),
            Text(title.isEmpty ? 'Untitled Page' : title,
                style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),
            Text(
              content.isEmpty
                  ? 'No content yet. Start writing in the editor.'
                  : content.replaceAll(RegExp(r'<[^>]*>'), ''),
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(height: 1.8),
            ),
          ],
        ),
      ),
    );
  }
}
