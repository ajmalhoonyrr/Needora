import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/request/camera_controller.dart';
import 'widgets/live_camera_preview.dart';

/// C-10 Guided Camera Capture, with the "Review your photo" state.
class CameraView extends GetView<CameraController> {
  const CameraView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Obx(_background),
            SafeArea(
              child: Column(
                children: [
                  _topBar(),
                  Expanded(
                    child: Obx(
                      () => controller.state.value == CameraState.failed && !controller.reviewing.value
                          ? _failedMessage()
                          : _frame(),
                    ),
                  ),
                  Obx(() => controller.reviewing.value ? const SizedBox(height: 0) : _controls()),
                ],
              ),
            ),
            Obx(
              () => controller.reviewing.value
                  ? Positioned(left: 0, right: 0, bottom: 0, child: _reviewSheet(context))
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  /// Live camera, the taken photo while reviewing, or a plain dark screen.
  Widget _background() {
    final captured = controller.captured.value;
    if (controller.reviewing.value && !controller.isVideo.value && captured != null) {
      return AppImage(captured);
    }
    final camera = controller.camera;
    if (controller.state.value == CameraState.ready && camera != null) {
      return LiveCameraPreview(camera);
    }
    if (controller.state.value == CameraState.starting) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    return const ColoredBox(color: AppColors.navyDeep);
  }

  /// Shown when the camera cannot start, so the screen is never just black.
  Widget _failedMessage() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography_outlined, color: Colors.white, size: 48),
            const SizedBox(height: 14),
            Text('Camera not available', style: AppTextStyles.h2.copyWith(color: Colors.white)),
            const SizedBox(height: 8),
            Text(
              controller.failMessage.value,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: Colors.white.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 20),
            if (controller.permissionProblem.value) ...[
              PrimaryButton(label: 'Open settings', icon: Icons.settings_outlined, onTap: controller.openSettings),
              const SizedBox(height: 10),
            ],
            SecondaryButton(label: 'Choose from gallery', onTap: controller.pickFromGallery),
            const SizedBox(height: 12),
            InkWell(
              onTap: controller.startCamera,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text('Try again',
                    style: AppTextStyles.bodyStrong.copyWith(color: Colors.white, decoration: TextDecoration.underline)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          _roundButton(Icons.close_rounded, controller.close),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(24)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.info_outline_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text('Show the breaker board', style: AppTextStyles.small.copyWith(color: Colors.white, fontSize: 14)),
              ],
            ),
          ),
          const Spacer(),
          Obx(
            () => controller.recording.value
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(20)),
                    child: Text(Fmt.clock(controller.recordSeconds.value),
                        style: AppTextStyles.small.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  /// Green corner brackets that frame the problem area.
  Widget _frame() {
    const side = BorderSide(color: AppColors.sparkGreen, width: 3);
    Widget corner(Border border) => Container(width: 44, height: 44, decoration: BoxDecoration(border: border));
    return Center(
      child: SizedBox(
        width: 300,
        height: 390,
        child: Stack(
          children: [
            Positioned(left: 0, top: 0, child: corner(const Border(left: side, top: side))),
            Positioned(right: 0, top: 0, child: corner(const Border(right: side, top: side))),
            Positioned(left: 0, bottom: 0, child: corner(const Border(left: side, bottom: side))),
            Positioned(right: 0, bottom: 0, child: corner(const Border(right: side, bottom: side))),
          ],
        ),
      ),
    );
  }

  Widget _controls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 0, 40, 30),
      child: Column(
        children: [
          Obx(
            () => Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(24)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _modeChip('Photo', !controller.isVideo.value, () => controller.setMode(false)),
                  _modeChip('Video', controller.isVideo.value, () => controller.setMode(true)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: controller.pickFromGallery,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: controller.lastPhoto == null
                        ? const SizedBox(
                            width: 58,
                            height: 58,
                            child: Icon(Icons.photo_library_outlined, color: Colors.white, size: 26),
                          )
                        : AppImage(controller.lastPhoto!, width: 58, height: 58),
                  ),
                ),
              ),
              _shutter(),
              _roundButton(Icons.cameraswitch_outlined, controller.flip, size: 58),
            ],
          ),
        ],
      ),
    );
  }

  Widget _shutter() {
    return GestureDetector(
      onTap: controller.shutter,
      child: Obx(
        () => Opacity(
          opacity: controller.state.value == CameraState.ready && !controller.busy.value ? 1 : 0.4,
          child: _shutterRing(),
        ),
      ),
    );
  }

  Widget _shutterRing() {
    return Container(
      width: 96,
      height: 96,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
      child: Obx(
        () => Container(
          decoration: BoxDecoration(
            color: controller.isVideo.value ? AppColors.error : Colors.white,
            shape: controller.recording.value ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: controller.recording.value ? BorderRadius.circular(10) : null,
          ),
          margin: controller.recording.value ? const EdgeInsets.all(18) : EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _modeChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(color: selected ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(20)),
        child: Text(
          label,
          style: AppTextStyles.small.copyWith(
            color: selected ? AppColors.navy : Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap, {double size = 46}) {
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: size, height: size, child: Icon(icon, color: Colors.white, size: 24)),
      ),
    );
  }

  Widget _reviewSheet(BuildContext context) {
    final video = controller.isVideo.value;
    return Container(
      padding: EdgeInsets.fromLTRB(22, 24, 22, 20 + MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(video ? 'Review your video' : 'Review your photo', style: AppTextStyles.h2),
          const SizedBox(height: 10),
          Text('Make sure the problem is clearly visible before we analyse it.', style: AppTextStyles.body),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: SecondaryButton(label: 'Retake', onTap: controller.retake)),
              const SizedBox(width: 14),
              Expanded(
                child: PrimaryButton(label: video ? 'Use video' : 'Use photo', onTap: controller.useCapture),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
