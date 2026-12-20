import 'dart:typed_data';

import 'text_recognizer.dart';

PrintedTextReader createReader() => _Unavailable();

class _Unavailable implements PrintedTextReader {
  @override
  bool get available => false;

  @override
  String get engine => 'none';

  @override
  String get unavailableReason =>
      'Text recognition is not available in the browser. Type the date '
      'exactly as printed; the photo is kept as evidence.';

  @override
  Future<String> read(Uint8List image) =>
      throw UnsupportedError(unavailableReason);

  @override
  Future<void> close() async {}
}
