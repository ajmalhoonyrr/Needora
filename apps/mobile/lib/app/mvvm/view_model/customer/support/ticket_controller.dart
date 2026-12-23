import 'dart:async';

import 'package:get/get.dart';

import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../config/app_routes.dart';
import '../../../../services/api_client.dart';
import '../../../../services/live_service.dart';
import '../../../../config/utils.dart';
import '../../../model/models.dart';

/// C-51 Support ticket detail, with the thread from GET /support/tickets/{id}.
class TicketController extends GetxController {
  TicketController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  late final String ticketId;
  final messages = <Map>[].obs;
  List<String> screenshots = const [];
  StreamSubscription? _live;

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
    // a reply from the team shows up while the screen is open
    if (Get.isRegistered<LiveService>()) {
      _live = Get.find<LiveService>().on('ticket.updated').where((e) => e['ticket_id'] == ticketId).listen((_) => load());
    }
  }

  @override
  void onClose() {
    _live?.cancel();
    super.onClose();
  }

  bool get closed => ticket.status == 'Closed';

  String timeOf(Map message) {
    final at = DateTime.tryParse('${message['created_at']}')?.toLocal();
    return at == null ? '' : Fmt.time(at);
  }

  List<String> photosOf(Map message) => [for (final p in (message['attachments'] as List? ?? const [])) '$p'];

  void newTicket() => Get.offNamed(AppRoutes.cNewTicket);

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
