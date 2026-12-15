import 'package:get/get.dart';

import '../../../../config/app_images.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../services/device_service.dart';

/// C-45 Chat attachment viewer.
/// Arguments: {'image', 'sender', 'time', 'name'} - all optional.
class AttachmentController extends GetxController {
  late final String image;
  late final String sender;
  late final String time;
  late final String fileName;

  final saving = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    image = args['image'] as String? ?? AppImages.pipes;
    sender = args['sender'] as String? ?? 'Bilal Ahmed';
    time = args['time'] as String? ?? 'Today, 3:47 PM';
    fileName = args['name'] as String? ?? (image == AppImages.pipes ? 'pipe-joint.jpg' : image.split('/').last);
  }

  Future<void> save() async {
    saving.value = true;
    final ok = await DeviceService.saveToGallery(image);
    saving.value = false;
    if (ok) AppToast.show('$fileName saved to your gallery');
  }

  void backToChat() => Get.back();
}
