import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'frame_grab_web.dart';
import 'screen_share.dart';

const bool supported = true;

ScreenShare create() => _WebScreenShare();

class _WebScreenShare implements ScreenShare {
  web.MediaStream? _stream;
  web.HTMLVideoElement? _video;

  @override
  bool get active => _stream != null;

  @override
  Future<String?> start({void Function()? onEnded}) async {
    if (_stream != null) return null;
    final devices = web.window.navigator.mediaDevices;
    final web.MediaStream stream;
    try {
      stream = await devices
          .getDisplayMedia(
            web.DisplayMediaStreamOptions(video: true.toJS, audio: false.toJS),
          )
          .toDart;
    } catch (_) {
      return 'Screen sharing was not started. Choose a screen or window in '
          'the browser’s picker to share it.';
    }
    // Kept out of the page so it is never mistaken for the camera preview.
    final video = web.HTMLVideoElement()
      ..muted = true
      ..autoplay = true
      ..playsInline = true
      ..srcObject = stream;
    try {
      await video.play().toDart;
    } catch (_) {
      _stopTracks(stream);
      return 'The shared screen could not be read.';
    }
    final tracks = stream.getVideoTracks().toDart;
    for (final track in tracks) {
      track.onended = (web.Event _) {
        stop();
        onEnded?.call();
      }.toJS;
    }
    _stream = stream;
    _video = video;
    return null;
  }

  @override
  String? grab({int maxWidth = 960, double quality = 0.7}) {
    final video = _video;
    if (video == null) return null;
    return grabFromVideo(video, maxWidth: maxWidth, quality: quality);
  }

  @override
  Future<void> stop() async {
    final stream = _stream;
    _stream = null;
    _video?.srcObject = null;
    _video = null;
    if (stream != null) _stopTracks(stream);
  }

  void _stopTracks(web.MediaStream stream) {
    for (final track in stream.getTracks().toDart) {
      track.stop();
    }
  }
}
