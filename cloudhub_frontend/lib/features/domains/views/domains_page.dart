import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/domain_models.dart';
import '../providers/domain_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_badge.dart';

void _showDnsRecordsSheet(BuildContext context, Domain domain) {
  final records = [
    {'type': 'A', 'host': '@', 'value': '196.43.8.14', 'ttl': '3600'},
    {'type': 'A', 'host': 'www', 'value': '196.43.8.14', 'ttl': '3600'},
    {'type': 'MX', 'host': '@', 'value': 'mail.${domain.name}', 'ttl': '3600'},
    {
      'type': 'TXT',
      'host': '@',
      'value': 'v=spf1 include:_spf.cloudhub.mw ~all',
      'ttl': '3600'
    },
    {'type': 'CNAME', 'host': 'www', 'value': domain.name, 'ttl': '3600'},
  ];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, controller) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.dns_rounded,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text('DNS Records — ${domain.name}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 4),
            const Text('Demo data — connect DNS API for live records',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                controller: controller,
                child: DataTable(
                  headingRowColor:
                      WidgetStateProperty.all(AppColors.surfaceVariant),
                  columnSpacing: 16,
                  columns: const [
                    DataColumn(label: Text('Type')),
                    DataColumn(label: Text('Host')),
                    DataColumn(label: Text('Value')),
                    DataColumn(label: Text('TTL')),
                  ],
                  rows: records
                      .map((r) => DataRow(cells: [
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(r['type']!,
                                  style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12)),
                            )),
                            DataCell(Text(r['host']!,
                                style: const TextStyle(
                                    fontFamily: 'monospace', fontSize: 13))),
                            DataCell(
                              SizedBox(
                                width: 200,
                                child: Text(r['value']!,
                                    style: const TextStyle(
                                        fontFamily: 'monospace', fontSize: 12),
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ),
                            DataCell(Text(r['ttl']!,
                                style: const TextStyle(fontSize: 12))),
                          ]))
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _showRenewDialog(
    BuildContext context, WidgetRef ref, Domain domain) async {
  final newExpiry = domain.expirationDate.add(const Duration(days: 365));
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Renew Domain'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Renew ${domain.name} for 1 year?'),
          const SizedBox(height: 8),
          Text(
            'New expiry: ${DateFormat('d MMM yyyy').format(newExpiry)}',
            style: const TextStyle(
                color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style:
              FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: const Text('Renew'),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    await ref
        .read(domainActionsProvider.notifier)
        .update(domain.id, expirationDate: newExpiry);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${domain.name} renewed until '
              '${DateFormat('d MMM yyyy').format(newExpiry)}'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}

class DomainsPage extends ConsumerWidget {
  const DomainsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final domains = ref.watch(domainsProvider);
    final padding = ResponsiveUtils.pagePadding(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Domain Management',
                      style: Theme.of(context).textTheme.headlineMedium),
                  Text('Manage your registered domains and DNS settings',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _showAddDialog(context, ref),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Register Domain'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: domains.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary)),
              error: (e, _) => ErrorView(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(domainsProvider)),
              data: (list) {
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.language_outlined,
                    title: 'No domains registered',
                    subtitle: 'Register your first domain to get started.',
                    action: () => _showAddDialog(context, ref),
                    actionLabel: 'Register Domain',
                  );
                }
                return isDesktop
                    ? _DomainTable(domains: list, ref: ref)
                    : _DomainCards(domains: list, ref: ref);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => _DomainDialog(
        onSave: (name, expiry) async {
          await ref
              .read(domainActionsProvider.notifier)
              .create(name: name, expirationDate: expiry);
        },
      ),
    );
  }
}

class _DomainTable extends StatelessWidget {
  const _DomainTable({required this.domains, required this.ref});
  final List<Domain> domains;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Scrollbar(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor:
                WidgetStateProperty.all(AppColors.surfaceVariant),
            columnSpacing: 24,
            columns: const [
              DataColumn(label: Text('Domain Name')),
              DataColumn(label: Text('Expiration Date')),
              DataColumn(label: Text('DNS Status')),
              DataColumn(label: Text('Days Left')),
              DataColumn(label: Text('Actions')),
            ],
            rows: domains
                .map((d) => DataRow(
                      cells: [
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.language_rounded,
                                  size: 16, color: AppColors.primaryDark),
                              const SizedBox(width: 10),
                              Text(d.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        DataCell(Text(
                            DateFormat('d MMM yyyy').format(d.expirationDate))),
                        DataCell(StatusBadge(status: d.dnsStatus)),
                        DataCell(_DaysLeftChip(domain: d)),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextButton(
                                onPressed: () =>
                                    _showDnsRecordsSheet(context, d),
                                child: const Text('DNS Records'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _showRenewDialog(context, ref, d),
                                style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary),
                                child: const Text('Renew'),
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
    );
  }
}

class _DomainCards extends StatelessWidget {
  const _DomainCards({required this.domains, required this.ref});
  final List<Domain> domains;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: domains.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final d = domains[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.language_rounded,
                        color: AppColors.primaryDark, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(d.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                    StatusBadge(status: d.dnsStatus),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _InfoPill(
                        label: 'Expires',
                        value: DateFormat('d MMM yyyy')
                            .format(d.expirationDate)),
                    const SizedBox(width: 12),
                    _DaysLeftChip(domain: d),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () => _showDnsRecordsSheet(context, d),
                      child: const Text('DNS Records'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => _showRenewDialog(context, ref, d),
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary),
                      child: const Text('Renew'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DaysLeftChip extends StatelessWidget {
  const _DaysLeftChip({required this.domain});
  final Domain domain;

  @override
  Widget build(BuildContext context) {
    final days = domain.expirationDate.difference(DateTime.now()).inDays;
    final Color color;
    final String label;

    if (domain.isExpired) {
      color = AppColors.error;
      label = 'Expired';
    } else if (days < 30) {
      color = AppColors.warning;
      label = '$days days';
    } else {
      color = AppColors.success;
      label = '$days days';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ',
            style: Theme.of(context).textTheme.bodySmall),
        Text(value,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _DomainDialog extends StatefulWidget {
  const _DomainDialog({required this.onSave});
  final Future<void> Function(String name, DateTime expiry) onSave;

  @override
  State<_DomainDialog> createState() => _DomainDialogState();
}

class _DomainDialogState extends State<_DomainDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  DateTime _expiry = DateTime.now().add(const Duration(days: 365));
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Register Domain'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Domain Name',
                  hintText: 'yourdomain.co.mw',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Domain is required';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Registration Period'),
                subtitle: Text(
                    'Expires: ${DateFormat('d MMM yyyy').format(_expiry)}'),
                trailing: const Icon(Icons.calendar_today_outlined),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _expiry,
                    firstDate: DateTime.now().add(const Duration(days: 30)),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) setState(() => _expiry = picked);
                },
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
                    await widget.onSave(_nameCtrl.text.trim(), _expiry);
                    if (context.mounted) Navigator.pop(context);
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: const Text('Register'),
        ),
      ],
    );
  }
}
