import 'dart:async';

import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/device_service.dart';
import '../../../../services/voice_recorder.dart';
import '../../../model/models.dart';

/// One recorded voice note: the audio file and its length in seconds.
class VoiceClip {
  const VoiceClip(this.path, this.seconds);

  final String path;
  final int seconds;
}

/// C-09 Problem Composer: text, photos, video and voice.
class ComposerController extends GetxController {
  ComposerController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const maxLength = 500;
  static const maxPhotos = 5;
  static const maxSeconds = 120;

  final textController = TextEditingController();
  final text = ''.obs;
  final language = 'English'.obs;
  final photos = <String>[].obs;
  final video = RxnString();

  final voiceNotes = <VoiceClip>[].obs;
  final recording = false.obs;
  final recordSeconds = 0.obs;

  /// Index of the voice note that is playing, -1 when none.
  final playingIndex = (-1).obs;

  VoiceRecorder? _recorderInstance;
  Timer? _recordTimer;
  DateTime? _recordStart;
  bool _holding = false;

  /// Lengths of the clips recorded so far, by file path, so they still
  /// show when the user comes back to this screen.
  static final Map<String, int> _clipSeconds = {};

  // Created on first use, so opening the screen never touches the plugins.
  VoiceRecorder get _recorder {
    return _recorderInstance ??= VoiceRecorder()..onPlaybackDone = () => playingIndex.value = -1;
  }

  RequestDraft get draft => _repo.draft;

  bool get canContinue =>
      text.value.trim().isNotEmpty || photos.isNotEmpty || voiceNotes.isNotEmpty || video.value != null;

  @override
  void onInit() {
    super.onInit();
    textController.text = draft.description;
    text.value = draft.description;
    language.value = draft.language;
    photos.assignAll(draft.photos);
    video.value = draft.video;
    voiceNotes.assignAll([for (final p in draft.voiceNotes) VoiceClip(p, _clipSeconds[p] ?? 0)]);
  }

  void onTextChanged(String value) {
    text.value = value;
    draft.description = value;
  }

  void setLanguage(String value) {
    language.value = value;
    draft.language = value;
  }

  Future<void> openCamera({bool video = false}) async {
    if (!video && photos.length >= maxPhotos) {
      AppToast.show('You can add up to $maxPhotos photos', error: true);
      return;
    }
    await stopPlaying();
    await Get.toNamed(AppRoutes.cCamera, arguments: {'video': video});
    photos.assignAll(draft.photos);
    this.video.value = draft.video;
  }

  Future<void> addFromGallery() async {
    final left = maxPhotos - draft.photos.length;
    if (left <= 0) {
      AppToast.show('You can add up to $maxPhotos photos', error: true);
      return;
    }
    final picked = await DeviceService.pickPhotos(limit: left);
    if (picked.isEmpty) return;
    final added = picked.take(left).toList();
    draft.photos.addAll(added);
    photos.assignAll(draft.photos);
    AppToast.show(added.length == 1 ? 'Photo added' : '${added.length} photos added');
  }

  void removePhoto(int index) {
    draft.photos.removeAt(index);
    photos.assignAll(draft.photos);
  }

  void removeVideo() {
    draft.video = null;
    video.value = null;
  }

  Future<void> startRecording() async {
    _holding = true;
    await stopPlaying();
    final started = await _recorder.start();
    if (!started) {
      _holding = false;
      return;
    }
    // the finger was already lifted while the mic was starting
    if (!_holding) {
      await _recorder.cancel();
      AppToast.show('Hold to record');
      return;
    }
    _recordStart = DateTime.now();
    recordSeconds.value = 0;
    recording.value = true;
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      recordSeconds.value++;
      if (recordSeconds.value >= maxSeconds) stopRecording();
    });
  }

  Future<void> stopRecording() async {
    _holding = false;
    if (!recording.value) return;
    _recordTimer?.cancel();
    recording.value = false;
    final held = DateTime.now().difference(_recordStart ?? DateTime.now());
    if (held < const Duration(seconds: 1)) {
      await _recorder.cancel();
      AppToast.show('Hold to record');
      return;
    }
    final path = await _recorder.stop();
    if (path == null) {
      AppToast.show('Could not save the voice note', error: true);
      return;
    }
    _clipSeconds[path] = held.inSeconds;
    draft.voiceNotes.add(path);
    voiceNotes.add(VoiceClip(path, held.inSeconds));
    AppToast.show('Voice note added');
  }

  Future<void> togglePlay(int index) async {
    if (playingIndex.value == index) {
      await stopPlaying();
      return;
    }
    playingIndex.value = index;
    await _recorder.play(voiceNotes[index].path);
  }

  Future<void> stopPlaying() async {
    if (playingIndex.value == -1) return;
    playingIndex.value = -1;
    await _recorder.stopPlaying();
  }

  Future<void> removeVoice(int index) async {
    if (playingIndex.value == index) await stopPlaying();
    if (playingIndex.value > index) playingIndex.value--;
    draft.voiceNotes.remove(voiceNotes[index].path);
    voiceNotes.removeAt(index);
  }

  void explainDisabled() {
    if (canContinue) return;
    AppToast.show('Type the problem, add a photo or hold the mic to record');
  }

  void submit() {
    if (!canContinue) return;
    stopPlaying();
    draft.description = text.value.trim();
    draft.language = language.value;
    Get.toNamed(AppRoutes.cAiProcessing);
  }

  @override
  void onClose() {
    _recordTimer?.cancel();
    _recorderInstance?.dispose();
    textController.dispose();
    super.onClose();
  }
}
