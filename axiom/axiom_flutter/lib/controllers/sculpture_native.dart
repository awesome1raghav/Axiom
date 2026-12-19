import 'package:flutter/widgets.dart';

void registerSculptureView() {}

class SculptureStage extends StatelessWidget {
  const SculptureStage({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class SculptureController extends ChangeNotifier {
  SculptureController({required TickerProvider vsync});

  bool get ready => false;
  Future<void> start({required bool compact, required bool reduced}) async {}
  void setProgress(double value) {}
  void setView(Rect rect) {}
  void setCapability(int index) {}
  void setPointer(double x, double y) {}
  void setDark(bool value) {}
  void setReduced(bool value) {}
  void setVisible(bool value) {}
  void jump(double value) {}
  void intro() {}
  void pulse(int index) {}
  void release(int index) {}
  void resize({required bool compact}) {}
  void setConnections(List<Offset> anchors, double opacity) {}
}
