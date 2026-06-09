import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/website_models.dart';
import '../providers/website_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_badge.dart';

class WebsitesPage extends ConsumerStatefulWidget {
  const WebsitesPage({super.key});

  @override
  ConsumerState<WebsitesPage> createState() => _WebsitesPageState();
}

class _WebsitesPageState extends ConsumerState<WebsitesPage> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final websites = ref.watch(websitesProvider);
    final padding = ResponsiveUtils.pagePadding(context);

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(onAdd: () => _showCreateDialog(context)),
          const SizedBox(height: 20),
          _SearchBar(
            onChanged: (v) => setState(() => _search = v),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: websites.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary)),
              error: (e, _) => ErrorView(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(websitesProvider)),
              data: (list) {
                final filtered = list
                    .where((w) =>
                        w.name
                            .toLowerCase()
                            .contains(_search.toLowerCase()) ||
                        w.domain
                            .toLowerCase()
                            .contains(_search.toLowerCase()))
                    .toList();
                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: Icons.dns_outlined,
                    title: 'No websites found',
                    subtitle: _search.isEmpty
                        ? 'Add your first website to get started.'
                        : 'No results for "$_search".',
                    action: _search.isEmpty
                        ? () => _showCreateDialog(context)
                        : null,
                    actionLabel: 'Add Website',
                  );
                }
                return _WebsiteTable(
                  websites: filtered,
                  onView: (w) => context.go(AppRoutes.websiteDetail(w.id)),
                  onEdit: (w) => _showEditDialog(context, w),
                  onDelete: (w) => _confirmDelete(context, w),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _WebsiteDialog(
        onSave: (name, domain, ssl) async {
          await ref
              .read(websiteActionsProvider.notifier)
              .create(name: name, domain: domain, sslEnabled: ssl);
        },
      ),
    );
  }

  void _showEditDialog(BuildContext context, Website website) {
    showDialog(
      context: context,
      builder: (_) => _WebsiteDialog(
        website: website,
        onSave: (name, domain, ssl) async {
          await ref
              .read(websiteActionsProvider.notifier)
              .update(website.id, name: name, domain: domain, sslEnabled: ssl);
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Website website) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Website'),
        content:
            Text('Delete "${website.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref
                  .read(websiteActionsProvider.notifier)
                  .delete(website.id);
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Website Management',
                style: Theme.of(context).textTheme.headlineMedium),
            Text('Manage all your hosted websites',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const Spacer(),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Website'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: const InputDecoration(
        hintText: 'Search by name or domain...',
        prefixIcon: Icon(Icons.search_rounded),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
    );
  }
}

class _WebsiteTable extends StatelessWidget {
  const _WebsiteTable({
    required this.websites,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Website> websites;
  final ValueChanged<Website> onView;
  final ValueChanged<Website> onEdit;
  final ValueChanged<Website> onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Scrollbar(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            child: DataTable(
              columnSpacing: 24,
              headingRowColor: WidgetStateProperty.all(AppColors.surfaceVariant),
              columns: const [
                DataColumn(label: Text('Website Name')),
                DataColumn(label: Text('Domain')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('SSL')),
                DataColumn(label: Text('Last Updated')),
                DataColumn(label: Text('Actions')),
              ],
              rows: websites
                  .map((w) => DataRow(
                        cells: [
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(Icons.dns_rounded,
                                      size: 16, color: AppColors.primary),
                                ),
                                const SizedBox(width: 12),
                                Text(w.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          DataCell(Text(w.domain,
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontFamily: 'monospace'))),
                          DataCell(StatusBadge(status: w.status)),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  w.sslEnabled
                                      ? Icons.lock_rounded
                                      : Icons.lock_open_rounded,
                                  size: 16,
                                  color: w.sslEnabled
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  w.sslEnabled ? 'Active' : 'None',
                                  style: TextStyle(
                                    color: w.sslEnabled
                                        ? AppColors.success
                                        : AppColors.warning,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(Text(
                            DateFormat('d MMM yyyy').format(w.updatedAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          )),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.visibility_outlined,
                                      size: 18),
                                  onPressed: () => onView(w),
                                  tooltip: 'View',
                                  color: AppColors.primary,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined,
                                      size: 18),
                                  onPressed: () => onEdit(w),
                                  tooltip: 'Edit',
                                  color: AppColors.textSecondary,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outlined,
                                      size: 18),
                                  onPressed: () => onDelete(w),
                                  tooltip: 'Delete',
                                  color: AppColors.error,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ))
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _WebsiteDialog extends StatefulWidget {
  const _WebsiteDialog({this.website, required this.onSave});

  final Website? website;
  final Future<void> Function(String name, String domain, bool ssl) onSave;

  @override
  State<_WebsiteDialog> createState() => _WebsiteDialogState();
}

class _WebsiteDialogState extends State<_WebsiteDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _domain;
  bool _ssl = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.website?.name);
    _domain = TextEditingController(text: widget.website?.domain);
    _ssl = widget.website?.sslEnabled ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _domain.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.website != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Website' : 'Add Website'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Website Name'),
                validator: (v) =>
                    Validators.required(v, field: 'Website name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _domain,
                decoration:
                    const InputDecoration(labelText: 'Domain', hintText: 'example.co.mw'),
                validator: Validators.domain,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Enable SSL / HTTPS'),
                subtitle: const Text('Recommended for all websites'),
                value: _ssl,
                onChanged: (v) => setState(() => _ssl = v),
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  if (!_formKey.currentState!.validate()) return;
                  setState(() => _saving = true);
                  try {
                    await widget.onSave(
                        _name.text.trim(), _domain.text.trim(), _ssl);
                    if (context.mounted) Navigator.pop(context);
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : Text(isEdit ? 'Save Changes' : 'Add Website'),
        ),
      ],
    );
  }
}
