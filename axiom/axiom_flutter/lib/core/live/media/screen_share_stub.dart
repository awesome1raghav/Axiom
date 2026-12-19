import 'screen_share.dart';

const bool supported = false;

ScreenShare create() => _Unsupported();

class _Unsupported implements ScreenShare {
  @override
  Future<String?> start({void Function()? onEnded}) async =>
      screenShareLimitation;

  @override
  String? grab({int maxWidth = 960, double quality = 0.7}) => null;

  @override
  bool get active => false;

  @override
  Future<void> stop() async {}
}
