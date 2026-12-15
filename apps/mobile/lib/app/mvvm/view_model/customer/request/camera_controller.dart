import 'dart:async';

import 'package:camera/camera.dart' as cam;
import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/device_service.dart';

enum CameraState { starting, ready, failed }

/// C-10 Guided Camera Capture with a live camera preview.
class CameraController extends GetxController with WidgetsBindingObserver {
  CameraController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const maxVideoSeconds = 30;

  final state = CameraState.starting.obs;
  final failMessage = ''.obs;

  /// True when the camera failed because access was turned off.
  final permissionProblem = false.obs;

  final isVideo = false.obs;
  final reviewing = false.obs;
  final recording = false.obs;
  final busy = false.obs;
  final recordSeconds = 0.obs;
  final frontCamera = false.obs;

  /// Photo or video file waiting in the review sheet.
  final captured = RxnString();

  cam.CameraController? camera;
  List<cam.CameraDescription> _cameras = [];
  Timer? _timer;

  /// Last photo of the report, shown on the gallery button.
  String? get lastPhoto => _repo.draft.photos.isEmpty ? null : _repo.draft.photos.last;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    isVideo.value = args['video'] == true;
    WidgetsBinding.instance.addObserver(this);
  }

  /// Android takes the camera away when the app goes to the background, so
  /// release it there and open it again when the user comes back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    if (appState == AppLifecycleState.inactive || appState == AppLifecycleState.paused) {
      if (recording.value) return;
      final old = camera;
      camera = null;
      state.value = CameraState.starting;
      old?.dispose();
    } else if (appState == AppLifecycleState.resumed && camera == null && !reviewing.value) {
      startCamera();
    }
  }

  @override
  void onReady() {
    super.onReady();
    startCamera();
  }

  /// Opens the back (or front) camera. The phone shows its own permission
  /// prompt the first time.
  Future<void> startCamera() async {
    state.value = CameraState.starting;
    permissionProblem.value = false;
    try {
      if (_cameras.isEmpty) _cameras = await cam.availableCameras();
      if (_cameras.isEmpty) {
        _fail('No camera was found on this phone.');
        return;
      }
      final wanted = frontCamera.value ? cam.CameraLensDirection.front : cam.CameraLensDirection.back;
      final description = _cameras.firstWhere((c) => c.lensDirection == wanted, orElse: () => _cameras.first);

      final old = camera;
      camera = null;
      await old?.dispose();

      final next = cam.CameraController(description, cam.ResolutionPreset.high, enableAudio: true);
      await next.initialize();
      if (isClosed) {
        await next.dispose();
        return;
      }
      camera = next;
      state.value = CameraState.ready;
    } on cam.CameraException catch (e) {
      if (e.code.contains('AccessDenied') || e.code.contains('Permission')) {
        permissionProblem.value = true;
        _fail('Camera access is turned off. Allow it in settings to take photos of the problem.');
      } else {
        _fail('Could not start the camera.');
      }
    } catch (_) {
      _fail('The camera is not available right now.');
    }
  }

  void _fail(String message) {
    if (isClosed) return;
    failMessage.value = message;
    state.value = CameraState.failed;
  }

  void setMode(bool video) {
    if (recording.value) return;
    isVideo.value = video;
  }

  Future<void> shutter() async {
    final c = camera;
    if (c == null || state.value != CameraState.ready || busy.value) return;
    if (!isVideo.value) {
      busy.value = true;
      try {
        final file = await c.takePicture();
        captured.value = file.path;
        reviewing.value = true;
      } catch (_) {
        AppToast.show('Could not take the photo, try again', error: true);
      }
      busy.value = false;
      return;
    }
    if (recording.value) {
      await _stopVideo();
    } else {
      await _startVideo();
    }
  }

  Future<void> _startVideo() async {
    try {
      await camera!.startVideoRecording();
    } catch (_) {
      AppToast.show('Could not start the video', error: true);
      return;
    }
    recordSeconds.value = 0;
    recording.value = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      recordSeconds.value++;
      // short clips only, the spec limits videos to 30 seconds
      if (recordSeconds.value >= maxVideoSeconds) _stopVideo();
    });
  }

  Future<void> _stopVideo() async {
    if (!recording.value) return;
    _timer?.cancel();
    recording.value = false;
    busy.value = true;
    try {
      final file = await camera!.stopVideoRecording();
      captured.value = file.path;
      reviewing.value = true;
    } catch (_) {
      AppToast.show('Could not save the video', error: true);
    }
    busy.value = false;
  }

  Future<void> flip() async {
    if (recording.value || busy.value) return;
    if (_cameras.length < 2) {
      AppToast.show('This phone has only one camera');
      return;
    }
    frontCamera.toggle();
    await startCamera();
  }

  void retake() {
    captured.value = null;
    reviewing.value = false;
  }

  void useCapture() {
    final path = captured.value;
    if (path == null) return;
    if (isVideo.value) {
      _repo.draft.video = path;
      AppToast.show('Video added to your report');
    } else {
      _repo.draft.photos.add(path);
      AppToast.show('Photo added to your report');
    }
    Get.back();
  }

  Future<void> pickFromGallery() async {
    if (recording.value) return;
    final path = await DeviceService.pickPhoto();
    if (path == null) return;
    _repo.draft.photos.add(path);
    AppToast.show('Photo added from gallery');
    Get.back();
  }

  Future<void> openSettings() => DeviceService.openSettings();

  void close() => Get.back();

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    camera?.dispose();
    super.onClose();
  }
}
