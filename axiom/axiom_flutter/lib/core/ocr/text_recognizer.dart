import 'dart:typed_data';

import 'text_recognizer_stub.dart'
    if (dart.library.io) 'text_recognizer_native.dart';

/// Reads printed text from a photo. Only a real engine is ever behind this:
/// where none exists, [available] is false and the user types the date.
abstract class PrintedTextReader {
  bool get available;

  /// Shown with recognised text, so its origin is always visible.
  String get engine;

  /// Why recognition is not offered here, when [available] is false.
  String get unavailableReason;

  Future<String> read(Uint8List image);

  Future<void> close();
}

PrintedTextReader createPrintedTextReader() => createReader();
