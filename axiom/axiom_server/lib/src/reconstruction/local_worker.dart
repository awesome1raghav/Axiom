import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Development-only, authenticated loopback transport. Never accepts a URL
/// from the app. The production server cannot send photographs to this worker.
class LocalReconstructionWorker {
  LocalReconstructionWorker(this.url, this.token, {http.Client? client})
    : client = client ?? http.Client();
  final Uri url;
  final String token;
  final http.Client client;

  static LocalReconstructionWorker? configured(String runMode) {
    if (runMode != 'development') return null;
    final file = File('../../.local/triposr/worker.json');
    if (!file.existsSync()) return null;
    final data = jsonDecode(file.readAsStringSync()) as Map;
    final url = Uri.parse(data['url'] as String);
    if (url.scheme != 'http' || url.host != '127.0.0.1' || url.port != 8766) {
      return null;
    }
    return LocalReconstructionWorker(url, data['token'] as String);
  }

  Future<http.Response> call(String path, {Map<String, Object?>? body}) {
    final headers = {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
    return (body == null
            ? client.get(url.resolve(path), headers: headers)
            : client.post(
                url.resolve(path),
                headers: headers,
                body: jsonEncode(body),
              ))
        .timeout(const Duration(seconds: 15));
  }

  void close() => client.close();

  static bool validGlb(Uint8List bytes) =>
      bytes.length >= 20 &&
      bytes.length <= 8 * 1024 * 1024 &&
      ascii.decode(bytes.sublist(0, 4), allowInvalid: true) == 'glTF' &&
      ByteData.sublistView(bytes).getUint32(4, Endian.little) == 2 &&
      ByteData.sublistView(bytes).getUint32(8, Endian.little) == bytes.length;
}
