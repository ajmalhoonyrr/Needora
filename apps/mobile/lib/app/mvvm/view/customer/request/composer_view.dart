import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/request/composer_controller.dart';
import 'widgets/light_sheet_page.dart';

/// C-09 Problem Composer.
class ComposerView extends GetView<ComposerController> {
  const ComposerView({super.key});

  @override
  Widget build(BuildContext context) {
    return LightSheetPage(
      title: 'What is wrong?',
      subtitle: 'Describe it in your own words, record your voice, or add photos.',
      onBack: () => Get.back(),
      bottom: GestureDetector(
        onTap: controller.explainDisabled,
        child: Obx(
          () => PrimaryButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onTap: controller.canContinue ? controller.submit : null,
          ),
        ),
      ),
      children: [
        _textBox(),
        _attachments(),
        const SizedBox(height: 24),
        _mic(),
        const SizedBox(height: 22),
        Obx(
          () => Row(
            children: [
              for (final lang in ['English', 'Urdu']) ...[
                _languageChip(lang, controller.language.value == lang),
                const SizedBox(width: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _textBox() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.blue, width: 1.6),
      ),
      child: Column(
        children: [
          TextField(
            controller: controller.textController,
            onChanged: controller.onTextChanged,
            minLines: 3,
            maxLines: 5,
            maxLength: ComposerController.maxLength,
            style: AppTextStyles.body.copyWith(color: AppColors.navy),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              counterText: '',
              hintText: 'For example: water keeps leaking from the kitchen tap even when it is closed.',
              hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _mediaButton(Icons.photo_camera_outlined, 'Take a photo', () => controller.openCamera()),
              _mediaButton(Icons.videocam_outlined, 'Record a video', () => controller.openCamera(video: true)),
              _mediaButton(Icons.image_outlined, 'Choose from gallery', controller.addFromGallery),
              const Spacer(),
              Obx(
                () => Text('${controller.text.value.length}/${ComposerController.maxLength}',
                    style: AppTextStyles.caption),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mediaButton(IconData icon, String tooltip, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: AppColors.slateTint,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(width: 40, height: 40, child: Icon(icon, color: AppColors.navy, size: 21)),
          ),
        ),
      ),
    );
  }

  /// Thumbnails of added photos and chips for voice notes.
  Widget _attachments() {
    return Obx(() {
      final video = controller.video.value;
      if (controller.photos.isEmpty && controller.voiceNotes.isEmpty && video == null) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (var i = 0; i < controller.photos.length; i++)
              SizedBox(
                width: 64,
                child: PhotoTile(image: controller.photos[i], height: 64, onRemove: () => controller.removePhoto(i)),
              ),
            if (video != null) _videoChip(),
            for (var i = 0; i < controller.voiceNotes.length; i++) _voiceChip(i),
          ],
        ),
      );
    });
  }

  Widget _videoChip() {
    return _chip(icon: Icons.videocam_rounded, label: 'Video added', onRemove: controller.removeVideo);
  }

  Widget _voiceChip(int i) {
    final clip = controller.voiceNotes[i];
    final playing = controller.playingIndex.value == i;
    return _chip(
      icon: playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
      label: clip.seconds > 0 ? 'Voice note ${Fmt.clock(clip.seconds)}' : 'Voice note ${i + 1}',
      onTap: () => controller.togglePlay(i),
      onRemove: () => controller.removeVoice(i),
    );
  }

  Widget _chip({required IconData icon, required String label, VoidCallback? onTap, required VoidCallback onRemove}) {
    return Material(
      color: AppColors.blueTint,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.blue, size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label,
                    style: AppTextStyles.small.copyWith(color: AppColors.blue, fontWeight: FontWeight.w600)),
              ),
              InkWell(
                onTap: onRemove,
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.close_rounded, size: 16, color: AppColors.blue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mic() {
    return Obx(() {
      final recording = controller.recording.value;
      final tone = recording ? Tone.red : Tone.blue;
      return Column(
        children: [
          GestureDetector(
            onLongPressStart: (_) => controller.startRecording(),
            onLongPressEnd: (_) => controller.stopRecording(),
            onTap: () => AppToast.show('Hold to record'),
            child: Container(
              width: 150,
              height: 150,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: tone.tint.withValues(alpha: 0.7)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: recording ? 116 : 110,
                height: recording ? 116 : 110,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: tone.color.withValues(alpha: 0.14)),
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: tone.gradient,
                    boxShadow: [BoxShadow(color: tone.color.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8))],
                  ),
                  child: Icon(recording ? Icons.stop_rounded : Icons.mic_none_rounded, color: Colors.white, size: 36),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (recording) ...[
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                recording ? 'Recording ${Fmt.clock(controller.recordSeconds.value)}' : 'Hold to record',
                style: AppTextStyles.bodyStrong.copyWith(color: recording ? AppColors.error : AppColors.navy),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(recording ? 'Release to save' : 'Up to 2 minutes', style: AppTextStyles.small),
        ],
      );
    });
  }

  Widget _languageChip(String label, bool selected) {
    return Material(
      color: selected ? AppColors.blueTint : AppColors.white,
      shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.blue : AppColors.border, width: 1.2)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => controller.setLanguage(label),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          child: Text(
            label,
            style: AppTextStyles.small.copyWith(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? AppColors.blue : AppColors.navy,
            ),
          ),
        ),
      ),
    );
  }
}
