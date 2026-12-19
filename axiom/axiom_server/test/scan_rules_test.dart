import 'dart:io';

import 'package:axiom_server/src/scan/gs1.dart';
import 'package:axiom_server/src/scan/scan_rules.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 20, 12);

  test('the server applies the same GS1 rules file as the app', () {
    final server = File('lib/src/scan/gs1.dart').readAsStringSync();
    final app = File(
      '../axiom_flutter/lib/core/live/gs1.dart',
    ).readAsStringSync();
    expect(server, app);
  });

  group('ordinary retail codes', () {
    test('an EAN-13 that starts with 17 is never read as an expiry', () {
      final reading = readScan('1728010112344', CodeFormat.ean13, now: now);
      expect(reading.classification, 'retail');
      expect(reading.gtin, '01728010112344');
      expect(reading.expiry, isNull);
      expect(reading.bestBefore, isNull);
      expect(reading.lotCode, isNull);
    });

    test('leading zeros survive as part of the identifier', () {
      final reading = readScan('036000291452', CodeFormat.upcA, now: now);
      expect(reading.gtin, '00036000291452');
      expect(reading.gtin, hasLength(14));
    });

    test('a failed check digit makes the code invalid', () {
      final reading = readScan('1728010112345', CodeFormat.ean13, now: now);
      expect(reading.classification, 'invalid');
      expect(reading.gtin, isNull);
    });

    test('UPC-E is not guessed into a GTIN', () {
      final reading = readScan('01234565', CodeFormat.upcE, now: now);
      expect(reading.classification, 'retail');
      expect(reading.gtin, isNull);
    });
  });

  group('GS1 dates', () {
    ScanReading gs1(String date) => readScan(
      '(01)02001234000017(17)$date(10)DEMO-A1',
      CodeFormat.code128,
      now: now,
    );

    test('reads product, lot and expiry as separate fields', () {
      final reading = gs1('270331');
      expect(reading.classification, 'gs1');
      expect(reading.gtin, '02001234000017');
      expect(reading.lotCode, 'DEMO-A1');
      expect(reading.expiry, '2027-03-31');
    });

    test('day 00 means the last day of that month', () {
      expect(gs1('270200').expiry, '2027-02-28');
      expect(gs1('280200').expiry, '2028-02-29');
    });

    test('29 February exists only in leap years', () {
      expect(gs1('280229').expiry, '2028-02-29');
      expect(gs1('270229').classification, 'invalid');
    });

    test('impossible months and days invalidate the whole code', () {
      expect(gs1('271301').classification, 'invalid');
      expect(gs1('270431').classification, 'invalid');
      expect(gs1('271301').expiry, isNull);
    });

    test('two-digit years stay within the GS1 century window', () {
      expect(gs1('760101').expiry, '2076-01-01');
      expect(gs1('770101').expiry, '1977-01-01');
    });
  });

  group('date status at receipt', () {
    test('the day before, the same day and the day after', () {
      final late = DateTime.utc(2027, 3, 31, 23, 59, 59);
      expect(dateStatus('2027-03-30', late), 'expired');
      expect(dateStatus('2027-03-31', late), 'today');
      expect(dateStatus('2027-04-01', late), 'upcoming');
      expect(dateStatus(null, late), isNull);
    });

    test('judged on the UTC calendar day', () {
      final early = DateTime.utc(2027, 4, 1, 0, 0, 1);
      expect(dateStatus('2027-03-31', early), 'expired');
      expect(dateStatus('2027-04-01', early), 'today');
    });
  });

  test('AXIOM equipment labels are recognised by their prefix only', () {
    expect(
      readScan('AXIOM:EQ:TA1-DEMO-001', CodeFormat.qr, now: now).classification,
      'equipment',
    );
    expect(
      readScan('https://example.com', CodeFormat.qr, now: now).classification,
      'unrecognized',
    );
    expect(
      readScan('AXIOM:EQ:', CodeFormat.qr, now: now).classification,
      'unrecognized',
    );
  });
}
