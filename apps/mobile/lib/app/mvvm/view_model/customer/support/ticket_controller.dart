import 'package:get/get.dart';

import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// C-51 Support ticket detail, with the thread from GET /support/tickets/{id}.
class TicketController extends GetxController {
  TicketController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String ticketId;
  final messages = <Map>[].obs;
  List<String> screenshots = const [];

  SupportTicket get ticket =>
      _repo.tickets.firstWhereOrNull((t) => t.id == ticketId) ??
      SupportTicket(id: ticketId, category: '', subject: '', description: '', created: '');

  /// My messages after the first one (the first one is the ticket itself).
  int get replies => (messages.where((m) => m['from_staff'] != true).length - 1).clamp(0, 999);

  int get supportReplies => messages.where((m) => m['from_staff'] == true).length;

  bool get resolved => ticket.status == 'Resolved' || ticket.status == 'Closed';

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    ticketId = args['ticketId'] as String? ?? (_repo.tickets.isEmpty ? '' : _repo.tickets.first.id);
    final shots = args['screenshots'];
    if (shots is List<String>) screenshots = shots;
    load();
  }

  Future<void> load() async {
    if (ticketId.isEmpty) return;
    try {
      messages.assignAll(await _repo.loadTicketMessages(ticketId));
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  Future<void> sendReply(String? text) async {
    if (text == null || text.trim().isEmpty) return;
    try {
      messages.assignAll(await _repo.replyTicket(ticketId, text.trim()));
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    }
    AppToast.show('Reply sent to support');
  }
}
