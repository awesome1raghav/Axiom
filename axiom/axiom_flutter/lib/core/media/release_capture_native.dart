import 'dart:io';

Future<void> releaseCapture(String path) async {
  try {
    await File(path).delete();
  } on FileSystemException {
    // The OS can also reclaim this camera cache file.
  }
}
