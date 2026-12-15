import 'dart:async';

import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/app_routes.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../repository/session_repository.dart';
import '../../../../services/api_client.dart';
import '../../../../services/device_service.dart';
import '../../../../services/live_service.dart';
import '../../../model/models.dart';

/// C-20 In-Job Chat. The Pro app opens the same screen with side = 'pro'.
/// Arguments: {'jobId': ..., 'side': 'customer' | 'pro', 'name': ..., 'subtitle': ...}
/// Messages come from GET /jobs/{id}/messages and new ones arrive by the
/// chat.message live event, so both sides see each other right away.
class ChatController extends GetxController {
  ChatController({CustomerRepository? repo, SessionRepository? session})
      : _repo = repo ?? Get.find<CustomerRepository>(),
        _session = session ?? Get.find<SessionRepository>();

  final CustomerRepository _repo;
  final SessionRepository _session;

  final input = TextEditingController();
  final scroll = ScrollController();
  final canSend = false.obs;
  final sending = false.obs;
  final messages = <ChatMessage>[].obs;

  late final bool isPro;
  late final String jobId;
  late final String name;
  late final String subtitle;
  StreamSubscription? _live;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    isPro = args['side'] == 'pro';
    jobId = args['jobId'] as String? ?? (isPro ? '' : _repo.currentJobId.value);
    if (isPro) {
      name = args['name'] as String? ?? 'Customer';
      subtitle = args['subtitle'] as String? ?? 'Customer';
    } else {
      final pro = _repo.pro(_repo.job(jobId).proId);
      name = args['name'] as String? ?? pro.name;
      subtitle = args['subtitle'] as String? ?? pro.trade;
    }
    input.addListener(() => canSend.value = input.text.trim().isNotEmpty);
    _live = Get.find<LiveService>().on('chat.message').listen((e) {
      if (e['job_id'] == jobId) load();
    });
    load();
  }

  Future<void> load() async {
    if (jobId.isEmpty) return;
    try {
      messages.assignAll(await _repo.loadMessages(jobId, _session.userId));
      _scrollDown();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    _send(text);
  }

  /// Camera or gallery photo, sent with whatever is typed in the box.
  Future<void> attachPhoto() async {
    final photo = await DeviceService.photoFromCameraOrGallery(title: 'Send a photo');
    if (photo == null) return;
    await _send(input.text.trim(), image: photo);
  }

  Future<void> _send(String text, {String? image}) async {
    if (sending.value) return;
    if (jobId.isEmpty) {
      AppToast.show('Chat opens once the job is booked', error: true);
      return;
    }
    sending.value = true;
    try {
      final sent = await _repo.sendMessage(jobId, _session.userId, text, imagePath: image);
      // the live event may have loaded it already
      if (!messages.any((m) => m.id == sent.id)) messages.add(sent);
      input.clear();
      _scrollDown();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
    sending.value = false;
  }

  void _scrollDown() {
    Future.delayed(const Duration(milliseconds: 80), () {
      if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
    });
  }

  void openAttachment(ChatMessage m) {
    if (m.image == null) return;
    Get.toNamed(AppRoutes.cAttachment, arguments: {'image': m.image, 'sender': m.mine ? 'You' : name, 'time': 'Today, ${m.time}'});
  }

  @override
  void onClose() {
    _live?.cancel();
    input.dispose();
    scroll.dispose();
    super.onClose();
  }
}
