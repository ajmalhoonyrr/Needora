import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../custom_widgets/dialogs.dart';

/// Records voice notes with the microphone and plays them back.
/// One instance per screen; call [dispose] in the controller's onClose.
class VoiceRecorder {
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  StreamSubscription<void>? _done;

  /// Path of the clip that is playing right now, if any.
  String? playing;

  /// Called when playback ends so the screen can reset its play button.
  void Function()? onPlaybackDone;

  VoiceRecorder() {
    _done = _player.onPlayerComplete.listen((_) {
      playing = null;
      onPlaybackDone?.call();
    });
  }

  /// Starts recording. Returns false when the microphone is not allowed.
  Future<bool> start() async {
    try {
      if (!await _recorder.hasPermission()) {
        AppToast.show('Allow microphone access to record a voice note.', error: true);
        return false;
      }
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      return true;
    } catch (_) {
      AppToast.show('Could not start recording.', error: true);
      return false;
    }
  }

  /// Stops recording and returns the saved file, or null if nothing was kept.
  Future<String?> stop() async {
    try {
      final path = await _recorder.stop();
      if (path == null || !File(path).existsSync()) return null;
      return path;
    } catch (_) {
      return null;
    }
  }

  /// Stops recording and throws the clip away (for very short presses).
  Future<void> cancel() async {
    final path = await stop();
    if (path != null) File(path).deleteSync();
  }

  Future<void> play(String path) async {
    await _player.stop();
    playing = path;
    await _player.play(DeviceFileSource(path));
  }

  Future<void> stopPlaying() async {
    playing = null;
    await _player.stop();
  }

  Future<void> dispose() async {
    await _done?.cancel();
    await _recorder.dispose();
    await _player.dispose();
  }
}
