import 'dart:typed_data';
import 'package:axiom_server/src/reconstruction/local_worker.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('worker disabled outside local development', () {
    expect(LocalReconstructionWorker.configured('production'), isNull);
    expect(LocalReconstructionWorker.configured('test'), isNull);
  });
  test('transport uses loopback and bearer authentication', () async {
    final worker = LocalReconstructionWorker(
      Uri.parse('http://127.0.0.1:8766'),
      'test-token',
      client: MockClient((request) async {
        expect(request.url.host, '127.0.0.1');
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.url.path, '/jobs');
        return http.Response('{}', 202);
      }),
    );
    addTearDown(worker.close);
    expect(
      (await worker.call('/jobs', body: {'id': 'example'})).statusCode,
      202,
    );
  });
  test('GLB validation rejects wrong signature, version and length', () {
    final bytes = Uint8List(24)..setAll(0, [103, 108, 84, 70]);
    final data = ByteData.sublistView(bytes)
      ..setUint32(4, 2, Endian.little)
      ..setUint32(8, 24, Endian.little);
    expect(LocalReconstructionWorker.validGlb(bytes), isTrue);
    data.setUint32(8, 40, Endian.little);
    expect(LocalReconstructionWorker.validGlb(bytes), isFalse);
    data
      ..setUint32(8, 24, Endian.little)
      ..setUint32(4, 1, Endian.little);
    expect(LocalReconstructionWorker.validGlb(bytes), isFalse);
  });
}
