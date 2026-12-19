import 'screen_share_stub.dart'
    if (dart.library.js_interop) 'screen_share_web.dart'
    as impl;

/// Sharing a screen with the live model, only through the platform's own
/// picker, which the user must confirm each time. Nothing is captured
/// without it, and the browser shows its own sharing indicator.
abstract interface class ScreenShare {
  /// Opens the picker. Returns null on success, or a reason it did not
  /// start (declined, unsupported).
  Future<String?> start({void Function()? onEnded});

  /// One JPEG of the shared screen, base64, or null.
  String? grab({int maxWidth = 960, double quality = 0.7});

  bool get active;

  Future<void> stop();
}

/// Where same-device observation is possible in this build.
const bool screenShareSupported = impl.supported;

/// What to tell the user on platforms without it.
const String screenShareLimitation =
    'Screen guidance works in a desktop browser, which asks you to pick a '
    'screen or window. On Android it needs a screen-capture permission and '
    'a foreground service that this build does not include yet; on iPhone '
    'it needs a broadcast extension. A camera cannot watch the screen of '
    'the phone it runs on, so use Camera guidance pointed at a second '
    'device instead.';

ScreenShare createScreenShare() => impl.create();
