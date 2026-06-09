import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/ticket_models.dart';
import '../providers/ticket_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_badge.dart';

class TicketsPage extends ConsumerStatefulWidget {
  const TicketsPage({super.key});

  @override
  ConsumerState<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends ConsumerState<TicketsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  static const _tabs = ['All', 'Open', 'In Progress', 'Closed'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context, ) {
    final tickets = ref.watch(ticketsProvider);
    final padding = ResponsiveUtils.pagePadding(context);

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
                  Text('Support',
                      style: Theme.of(context).textTheme.headlineMedium),
                  Text('View and manage your support tickets',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _showNewTicketDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Ticket'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TabBar(
            controller: _tab,
            tabs: _tabs.map((t) => Tab(text: t)).toList(),
            isScrollable: true,
            tabAlignment: TabAlignment.start,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: tickets.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary)),
              error: (e, _) => ErrorView(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(ticketsProvider)),
              data: (list) {
                return TabBarView(
                  controller: _tab,
                  children: [
                    _TicketList(tickets: list, filter: null),
                    _TicketList(tickets: list, filter: 'open'),
                    _TicketList(tickets: list, filter: 'in_progress'),
                    _TicketList(tickets: list, filter: 'closed'),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showNewTicketDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _NewTicketDialog(
        onSave: (subject, description, priority) async {
          await ref.read(ticketActionsProvider.notifier).create(
                subject: subject,
                description: description,
                priority: priority,
              );
        },
      ),
    );
  }
}

class _TicketList extends StatelessWidget {
  const _TicketList({required this.tickets, required this.filter});

  final List<Ticket> tickets;
  final String? filter;

  @override
  Widget build(BuildContext context) {
    final filtered = filter == null
        ? tickets
        : tickets.where((t) => t.status == filter).toList();

    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.inbox_rounded,
        title: 'No tickets',
        subtitle: filter == null
            ? 'You have no support tickets yet.'
            : 'No ${filter!.replaceAll('_', ' ')} tickets.',
      );
    }

    return ListView.separated(
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _TicketCard(ticket: filtered[i]),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket});
  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => context.go(AppRoutes.ticketDetail(ticket.id)),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _priorityColor(ticket.priority).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.confirmation_num_outlined,
                  color: _priorityColor(ticket.priority),
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ticket.subject,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(status: ticket.status, small: true),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket.description,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        PriorityBadge(priority: ticket.priority),
                        const SizedBox(width: 12),
                        Text(
                          '#${ticket.id.split('-').last.toUpperCase()}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                              fontFamily: 'monospace'),
                        ),
                        const Spacer(),
                        Text(
                          DateFormat('d MMM yyyy').format(ticket.createdAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Color _priorityColor(String priority) => switch (priority.toLowerCase()) {
        'high' => AppColors.error,
        'medium' => AppColors.warning,
        'low' => AppColors.success,
        _ => AppColors.textMuted,
      };
}

class _NewTicketDialog extends StatefulWidget {
  const _NewTicketDialog({required this.onSave});
  final Future<void> Function(String subject, String description, String priority) onSave;

  @override
  State<_NewTicketDialog> createState() => _NewTicketDialogState();
}

class _NewTicketDialogState extends State<_NewTicketDialog> {
  final _formKey = GlobalKey<FormState>();
  final _subjectCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _priority = 'medium';
  bool _saving = false;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Support Ticket'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _subjectCtrl,
                decoration: const InputDecoration(labelText: 'Subject'),
                validator: (v) => Validators.minLength(v, 5, field: 'Subject'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe your issue in detail...',
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                validator: (v) =>
                    Validators.minLength(v, 20, field: 'Description'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: ['low', 'medium', 'high']
                    .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text(
                            p[0].toUpperCase() + p.substring(1))))
                    .toList(),
                onChanged: (v) => setState(() => _priority = v ?? 'medium'),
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
                        _subjectCtrl.text.trim(),
                        _descCtrl.text.trim(),
                        _priority);
                    if (context.mounted) Navigator.pop(context);
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: const Text('Submit Ticket'),
        ),
      ],
    );
  }
}
