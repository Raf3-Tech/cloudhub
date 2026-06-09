import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/ticket_models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

final ticketsProvider = FutureProvider.autoDispose<List<Ticket>>((ref) async {
  final client = ref.read(apiClientProvider);
  try {
    final res = await client.get<List<dynamic>>(ApiEndpoints.tickets);
    return (res.data ?? [])
        .cast<Map<String, dynamic>>()
        .map(Ticket.fromJson)
        .toList();
  } on DioException catch (_) {
    return Ticket.mockList();
  }
});

final ticketDetailProvider =
    FutureProvider.autoDispose.family<Ticket, String>((ref, id) async {
  final client = ref.read(apiClientProvider);
  try {
    final res =
        await client.get<Map<String, dynamic>>(ApiEndpoints.ticketById(id));
    return Ticket.fromJson(res.data!);
  } on DioException catch (_) {
    return Ticket.mockList().firstWhere((t) => t.id == id,
        orElse: () => Ticket.mockList().first);
  }
});

final ticketActionsProvider =
    NotifierProvider<TicketActionsNotifier, void>(TicketActionsNotifier.new);

class TicketActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> create({
    required String subject,
    required String description,
    String priority = 'medium',
  }) async {
    final client = ref.read(apiClientProvider);
    await client.post(ApiEndpoints.tickets, data: {
      'subject': subject,
      'description': description,
      'priority': priority,
    });
    ref.invalidate(ticketsProvider);
  }

  Future<void> updateStatus(String id, String status) async {
    final client = ref.read(apiClientProvider);
    await client.put(ApiEndpoints.ticketById(id), data: {'status': status});
    ref.invalidate(ticketsProvider);
    ref.invalidate(ticketDetailProvider(id));
  }
}
