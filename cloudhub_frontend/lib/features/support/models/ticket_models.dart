class Ticket {
  final String id;
  final String userId;
  final String subject;
  final String description;
  final String status;
  final String priority;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Ticket({
    required this.id,
    required this.userId,
    required this.subject,
    required this.description,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Ticket.fromJson(Map<String, dynamic> j) => Ticket(
        id: j['id'] as String,
        userId: j['user_id'] as String,
        subject: j['subject'] as String,
        description: j['description'] as String,
        status: j['status'] as String? ?? 'open',
        priority: j['priority'] as String? ?? 'medium',
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );

  static List<Ticket> mockList() => [
        Ticket(
          id: 'tkt-001',
          userId: 'usr-001',
          subject: 'SSL certificate not renewing automatically',
          description:
              'Our SSL certificate on example.co.mw expired 2 days ago and the auto-renewal didn\'t trigger. The site is now showing security warnings.',
          status: 'open',
          priority: 'high',
          createdAt: DateTime(2026, 6, 7, 9, 34),
          updatedAt: DateTime(2026, 6, 7, 14, 12),
        ),
        Ticket(
          id: 'tkt-002',
          userId: 'usr-001',
          subject: 'DNS propagation taking too long',
          description:
              'I updated my DNS records 48 hours ago but the changes still haven\'t propagated globally.',
          status: 'in_progress',
          priority: 'medium',
          createdAt: DateTime(2026, 6, 5, 15, 20),
          updatedAt: DateTime(2026, 6, 6, 10, 0),
        ),
        Ticket(
          id: 'tkt-003',
          userId: 'usr-001',
          subject: 'Billing query for May invoice',
          description:
              'I noticed a discrepancy in my May invoice. The bandwidth charges appear higher than expected based on my plan.',
          status: 'closed',
          priority: 'low',
          createdAt: DateTime(2026, 5, 31, 11, 5),
          updatedAt: DateTime(2026, 6, 2, 16, 30),
        ),
        Ticket(
          id: 'tkt-004',
          userId: 'usr-001',
          subject: 'Unable to access cPanel',
          description:
              'Getting a 403 error when trying to log into cPanel for my staging site.',
          status: 'open',
          priority: 'medium',
          createdAt: DateTime(2026, 6, 8, 8, 15),
          updatedAt: DateTime(2026, 6, 8, 8, 15),
        ),
      ];
}

class TicketMessage {
  final String id;
  final String ticketId;
  final String authorName;
  final bool isStaff;
  final String body;
  final DateTime createdAt;

  const TicketMessage({
    required this.id,
    required this.ticketId,
    required this.authorName,
    required this.isStaff,
    required this.body,
    required this.createdAt,
  });

  static List<TicketMessage> mockForTicket(String ticketId) => [
        TicketMessage(
          id: 'msg-001',
          ticketId: ticketId,
          authorName: 'Demo User',
          isStaff: false,
          body: 'Our SSL certificate on example.co.mw expired 2 days ago and the auto-renewal didn\'t trigger. The site is now showing security warnings to visitors. Please help urgently.',
          createdAt: DateTime(2026, 6, 7, 9, 34),
        ),
        TicketMessage(
          id: 'msg-002',
          ticketId: ticketId,
          authorName: 'CloudHub Support',
          isStaff: true,
          body: 'Thank you for reaching out. We\'ve identified the issue — the auto-renewal job failed due to a DNS validation timeout. We\'re manually triggering the renewal now. You should see the certificate restored within 30 minutes.',
          createdAt: DateTime(2026, 6, 7, 10, 12),
        ),
        TicketMessage(
          id: 'msg-003',
          ticketId: ticketId,
          authorName: 'Demo User',
          isStaff: false,
          body: 'Thank you! The site is back to showing green in the browser. Could you also check why the auto-renewal failed so this doesn\'t happen again?',
          createdAt: DateTime(2026, 6, 7, 10, 45),
        ),
        TicketMessage(
          id: 'msg-004',
          ticketId: ticketId,
          authorName: 'CloudHub Support',
          isStaff: true,
          body: 'Absolutely. We\'ve applied a fix to the DNS validation retry logic and added monitoring alerts to notify us before certificates expire. Your next renewal in 90 days will be handled automatically. We\'ll close this ticket once confirmed.',
          createdAt: DateTime(2026, 6, 7, 14, 12),
        ),
      ];
}
