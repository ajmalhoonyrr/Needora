import 'dart:async';

import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// P-11 Request Detail with the accept countdown. Arguments: {'requestId': lead id}
class RequestDetailController extends GetxController {
  RequestDetailController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  final req = Rxn<JobRequest>();
  final secondsLeft = 0.obs;
  final accepting = false.obs;
  Timer? _timer;
  StreamSubscription? _closed;
  late final String _id;

  JobRequest get request => req.value!;

  /// First customer photo, null when they sent none.
  String? get photo {
    final photos = _pro.leadInfo[_id]?.photos ?? const [];
    return photos.isEmpty ? null : photos.first;
  }

  List<(String, String)> get rows => [
        ('Category', request.category),
        ('Preferred time', request.time),
        ('Urgency', request.urgent ? 'Urgent' : 'Normal'),
        ('Visit fee', Fmt.rs(request.visitFee)),
      ];

  String get countdown {
    final m = secondsLeft.value ~/ 60;
    final s = (secondsLeft.value % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    _id = (args['requestId'] ?? '') as String;
    req.value = _pro.requests.firstWhereOrNull((r) => r.id == _id);
    _load();
  }

  Future<void> _load() async {
    // opened without a request (e.g. an old notification), nothing to fetch
    if (_id.isEmpty) return;
    try {
      req.value = await _pro.loadLead(_id);
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      if (req.value == null) Get.back();
      return;
    }
    secondsLeft.value = _pro.leadInfo[_id]?.secondsLeft ?? 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    // Another pro took the job: the server closes this lead.
    _closed = _pro.requests.listen((list) {
      if (!accepting.value && !list.any((r) => r.id == _id) && Get.currentRoute == AppRoutes.pRequestDetail) {
        _timer?.cancel();
        Get.offNamed(AppRoutes.pExpired);
      }
    });
  }

  void _tick() {
    if (secondsLeft.value <= 1) {
      _timer?.cancel();
      _closed?.cancel();
      secondsLeft.value = 0;
      _pro.requests.removeWhere((r) => r.id == _id);
      if (Get.currentRoute == AppRoutes.pRequestDetail) Get.offNamed(AppRoutes.pExpired);
      return;
    }
    secondsLeft.value--;
  }

  Future<void> accept() async {
    if (req.value == null || accepting.value) return;
    final current = _pro.activeJob;
    if (current != null) {
      final ok = await AppDialogs.confirm(
        title: 'You already have an active job',
        message: '${current.title} is still open. If you accept this one, it is added to your booked jobs.',
        confirmText: 'Accept anyway',
        cancelText: 'Not now',
      );
      if (!ok) return;
    }
    accepting.value = true;
    try {
      await _pro.acceptRequest(request);
    } on ApiException catch (e) {
      accepting.value = false;
      AppToast.show(e.message, error: true);
      if (e.status == 409) Get.offAllNamed(AppRoutes.pShell, arguments: {'tab': 1});
      return;
    }
    _timer?.cancel();
    accepting.value = false;
    AppToast.show('Job accepted. Head to ${request.area}.');
    Get.offNamed(AppRoutes.pActiveJob);
  }

  void decline() => Get.toNamed(AppRoutes.pDecline, arguments: {'requestId': _id});

  @override
  void onClose() {
    _timer?.cancel();
    _closed?.cancel();
    super.onClose();
  }
}
