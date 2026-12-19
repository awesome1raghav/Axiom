import 'frame_grab_stub.dart'
    if (dart.library.js_interop) 'frame_grab_web.dart'
    as impl;

/// Takes one JPEG of what the live preview is showing right now, base64
/// encoded, or null when it cannot. On the web this reads the scanner's own
/// video element, so no second camera session is opened.
Future<String?> grabPreviewFrame({int maxWidth = 640, double quality = 0.7}) =>
    impl.grabPreviewFrame(maxWidth: maxWidth, quality: quality);

/// Whether [grabPreviewFrame] can work on this platform. Elsewhere frames
/// come from the scanner itself, and only while a code is in view.
const bool canGrabPreviewFrames = impl.canGrab;
