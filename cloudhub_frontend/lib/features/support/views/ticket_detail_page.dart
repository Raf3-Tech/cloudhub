import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/ticket_models.dart';
import '../providers/ticket_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_badge.dart';

class TicketDetailPage extends ConsumerWidget {
  const TicketDetailPage({super.key, required this.ticketId});
  final String ticketId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticket = ref.watch(ticketDetailProvider(ticketId));
    final padding = ResponsiveUtils.pagePadding(context);

    return ticket.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(ticketDetailProvider(ticketId))),
      data: (t) => _TicketView(ticket: t, ref: ref, padding: padding),
    );
  }
}

class _TicketView extends StatefulWidget {
  const _TicketView(
      {required this.ticket, required this.ref, required this.padding});

  final Ticket ticket;
  final WidgetRef ref;
  final EdgeInsets padding;

  @override
  State<_TicketView> createState() => _TicketViewState();
}

class _TicketViewState extends State<_TicketView> {
  final _replyCtrl = TextEditingController();
  final messages = <TicketMessage>[];

  @override
  void initState() {
    super.initState();
    messages.addAll(TicketMessage.mockForTicket(widget.ticket.id));
  }

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  void _sendReply() {
    if (_replyCtrl.text.trim().isEmpty) return;
    setState(() {
      messages.add(TicketMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        ticketId: widget.ticket.id,
        authorName: 'You',
        isStaff: false,
        body: _replyCtrl.text.trim(),
        createdAt: DateTime.now(),
      ));
      _replyCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.ticket;
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return SingleChildScrollView(
      padding: widget.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TextButton.icon(
                onPressed: () => context.go(AppRoutes.support),
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Text('Support'),
                style:
                    TextButton.styleFrom(foregroundColor: AppColors.textMuted),
              ),
              const Icon(Icons.chevron_right,
                  size: 16, color: AppColors.textMuted),
              Text('Ticket #${t.id.split('-').last.toUpperCase()}',
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 16),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _ThreadPanel(
                    messages: messages,
                    replyCtrl: _replyCtrl,
                    onSend: _sendReply,
                    isClosed: t.status == 'closed',
                  ),
                ),
                const SizedBox(width: 24),
                SizedBox(
                  width: 280,
                  child: _TicketInfoPanel(ticket: t, ref: widget.ref),
                ),
              ],
            )
          else
            Column(
              children: [
                _TicketInfoPanel(ticket: t, ref: widget.ref),
                const SizedBox(height: 16),
                _ThreadPanel(
                  messages: messages,
                  replyCtrl: _replyCtrl,
                  onSend: _sendReply,
                  isClosed: t.status == 'closed',
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ThreadPanel extends StatelessWidget {
  const _ThreadPanel({
    required this.messages,
    required this.replyCtrl,
    required this.onSend,
    required this.isClosed,
  });

  final List<TicketMessage> messages;
  final TextEditingController replyCtrl;
  final VoidCallback onSend;
  final bool isClosed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!isClosed)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFFCA28).withOpacity(0.5)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 15, color: Color(0xFFF59E0B)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Replies are saved locally this session — a persistent messages API is coming soon.',
                    style: TextStyle(
                        color: Color(0xFF92400E),
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        Card(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            itemCount: messages.length,
            separatorBuilder: (_, __) => const SizedBox(height: 20),
            itemBuilder: (_, i) => _MessageBubble(message: messages[i]),
          ),
        ),
        if (!isClosed) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: replyCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Type your reply...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => onSend(),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: onSend,
                      icon: const Icon(Icons.send_rounded, size: 16),
                      label: const Text('Send Reply'),
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.lock_rounded,
                      size: 18, color: AppColors.textMuted),
                  const SizedBox(width: 8),
                  Text('This ticket is closed.',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final TicketMessage message;

  @override
  Widget build(BuildContext context) {
    final isStaff = message.isStaff;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor:
              isStaff ? AppColors.primaryDark : AppColors.primary,
          child: Text(
            message.authorName[0].toUpperCase(),
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    message.authorName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  if (isStaff) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Staff',
                        style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 10,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Text(
                    DateFormat('d MMM · HH:mm').format(message.createdAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isStaff
                      ? AppColors.primaryDark.withOpacity(0.05)
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  message.body,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(height: 1.6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TicketInfoPanel extends StatelessWidget {
  const _TicketInfoPanel({required this.ticket, required this.ref});

  final Ticket ticket;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ticket.subject,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            _InfoRow(label: 'Status', child: StatusBadge(status: ticket.status)),
            const SizedBox(height: 12),
            _InfoRow(
                label: 'Priority',
                child: PriorityBadge(priority: ticket.priority)),
            const SizedBox(height: 12),
            _InfoRow(
                label: 'Ticket ID',
                child: Text(
                  '#${ticket.id.split('-').last.toUpperCase()}',
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted),
                )),
            const SizedBox(height: 12),
            _InfoRow(
                label: 'Opened',
                child: Text(
                    DateFormat('d MMM yyyy').format(ticket.createdAt))),
            const SizedBox(height: 24),
            if (ticket.status != 'closed') ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    await ref
                        .read(ticketActionsProvider.notifier)
                        .updateStatus(ticket.id, 'closed');
                    if (context.mounted) context.go(AppRoutes.support);
                  },
                  child: const Text('Close Ticket'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        child,
      ],
    );
  }
}
