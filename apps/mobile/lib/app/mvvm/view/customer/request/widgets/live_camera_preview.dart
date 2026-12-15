import 'package:camera/camera.dart' as cam;

import '../../../../../custom_widgets/widgets.dart';

/// Live picture from the phone camera, filling the screen like a normal
/// camera app (cropped, never stretched).
class LiveCameraPreview extends StatelessWidget {
  const LiveCameraPreview(this.camera, {super.key});

  final cam.CameraController camera;

  @override
  Widget build(BuildContext context) {
    final size = camera.value.previewSize;
    if (size == null) return cam.CameraPreview(camera);
    // previewSize is reported in landscape, the screen is portrait
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: size.height, height: size.width, child: cam.CameraPreview(camera)),
      ),
    );
  }
}
