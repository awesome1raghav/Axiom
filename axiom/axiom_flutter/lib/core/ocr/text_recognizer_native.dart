import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'text_recognizer.dart';

PrintedTextReader createReader() =>
    Platform.isAndroid || Platform.isIOS ? _MlKitReader() : _Desktop();

/// Google ML Kit on-device Latin text recognition. The photo never leaves
/// the device for this step.
class _MlKitReader implements PrintedTextReader {
  final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  @override
  bool get available => true;

  @override
  String get engine => 'ML Kit text recognition (on device)';

  @override
  String get unavailableReason => '';

  @override
  Future<String> read(Uint8List image) async {
    final file = File(
      '${Directory.systemTemp.path}/axiom-date-${DateTime.now().microsecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(image, flush: true);
    try {
      final result = await _recognizer.processImage(
        InputImage.fromFilePath(file.path),
      );
      return result.text;
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  @override
  Future<void> close() => _recognizer.close();
}

class _Desktop implements PrintedTextReader {
  @override
  bool get available => false;

  @override
  String get engine => 'none';

  @override
  String get unavailableReason =>
      'Text recognition runs on Android and iOS. Type the date exactly as '
      'printed.';

  @override
  Future<String> read(Uint8List image) =>
      throw UnsupportedError(unavailableReason);

  @override
  Future<void> close() async {}
}
