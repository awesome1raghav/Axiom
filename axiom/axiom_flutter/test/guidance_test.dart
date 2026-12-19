import 'package:axiom/core/live/gs1.dart';
import 'package:axiom/core/live/guidance.dart';
import 'package:flutter_test/flutter_test.dart';

/// A fixed "now" so every expiry assertion is reproducible.
final DateTime now = DateTime(2026, 12, 19, 10, 30);

const gtin = '09501101530003';

void main() {
  group('classifying before interpreting', () {
    test('regression: EAN-13 1728010112344 is a product number, not 2028', () {
      final reading = classifyCode('1728010112344', CodeFormat.ean13, now: now);
      expect(reading, isA<RetailCode>());
      final mark = readMark(
        rawValue: '1728010112344',
        format: CodeFormat.ean13,
        now: now,
      );
      expect(mark.headline, 'Product code only');
      expect(mark.date, isNull);
      expect(mark.tone, MarkTone.neutral);
      expect(mark.headline, isNot(contains('2028')));
    });

    test('the same digits in a bare Code 128 are not read as GS1', () {
      expect(
        classifyCode('1728010112344', CodeFormat.code128, now: now),
        isA<OtherCode>(),
      );
    });

    test('retail symbologies are never parsed, whatever the digits', () {
      for (final format in const [
        CodeFormat.ean13,
        CodeFormat.ean8,
        CodeFormat.upcA,
        CodeFormat.upcE,
      ]) {
        expect(
          classifyCode('0109501101530003', format, now: now),
          isA<RetailCode>(),
          reason: format.label,
        );
      }
    });

    test('a failed retail check digit is reported, not trusted', () {
      final mark = readMark(
        rawValue: '8901491101838',
        format: CodeFormat.ean13,
        now: now,
      );
      expect(mark.headline, 'Product code did not verify');
      expect(mark.tone, MarkTone.neutral);
    });

    test('explicit carriers are GS1: brackets, FNC1, symbology identifier', () {
      for (final raw in [
        '(01)$gtin(17)270601',
        '\u001d01${gtin}17270601',
        ']C101${gtin}17270601',
        ']d201${gtin}17270601',
      ]) {
        expect(
          classifyCode(raw, CodeFormat.code128, now: now),
          isA<Gs1Code>(),
          reason: raw,
        );
      }
    });

    test('a bare payload counts as GS1 only with a verified leading GTIN', () {
      expect(
        classifyCode('01${gtin}17270601', CodeFormat.dataMatrix, now: now),
        isA<Gs1Code>(),
      );
      // Same shape, but the GTIN fails its check digit.
      expect(
        classifyCode(
          '010950110153000417270601',
          CodeFormat.dataMatrix,
          now: now,
        ),
        isA<OtherCode>(),
      );
      // Starts with a date field instead of a GTIN.
      expect(
        classifyCode('17270601', CodeFormat.code128, now: now),
        isA<OtherCode>(),
      );
    });
  });

  group('GS1 validation', () {
    Gs1Data parse(String raw) =>
        (classifyCode(raw, CodeFormat.code128, now: now) as Gs1Code).data;

    test('reads GTIN, lot and expiry from a clean payload', () {
      final data = parse('(01)$gtin(17)261231(10)L7A');
      expect(data.isValid, isTrue);
      expect(data.gtin, gtin);
      expect(data.lot, 'L7A');
      expect(data.expiry, DateTime(2026, 12, 31));
    });

    test('a raw payload with a separator after the lot', () {
      final data = parse(']C101${gtin}10L7A\u001d17261231');
      expect(data.isValid, isTrue);
      expect(data.lot, 'L7A');
      expect(data.expiry, DateTime(2026, 12, 31));
    });

    test('a day of 00 means the last day of that month', () {
      expect(parse('(01)$gtin(17)270200').expiry, DateTime(2027, 2, 28));
    });

    test('a two-digit year lands in the nearest century', () {
      expect(parse('(01)$gtin(11)990101').production, DateTime(1999, 1, 1));
    });

    test('an impossible date invalidates the payload', () {
      final data = parse('(01)$gtin(17)260230');
      expect(data.isValid, isFalse);
      expect(data.useByDate, isNull);
    });

    test('a repeated field with different values is a conflict', () {
      final data = parse('(01)$gtin(17)270601(17)280101');
      expect(data.isValid, isFalse);
      expect(data.issues.join(), contains('different values'));
      expect(data.useByDate, isNull);
    });

    test('a repeated identical field is still flagged', () {
      expect(parse('(01)$gtin(17)270601(17)270601').isValid, isFalse);
    });

    test('a cut-short fixed field is incomplete', () {
      final data = parse('(01)$gtin(17)2706');
      expect(data.isValid, isFalse);
      expect(data.useByDate, isNull);
    });

    test('an unknown identifier stops the parse and is reported', () {
      expect(parse('(01)$gtin(99)ABC').isValid, isFalse);
    });

    test('a GTIN that fails its check digit is reported', () {
      expect(parse('(01)09501101530004(17)270601').isValid, isFalse);
    });

    test('an overlong lot is reported', () {
      expect(parse('(01)$gtin(10)${'A' * 21}').isValid, isFalse);
    });
  });

  group('what the label says', () {
    GuidanceMark read(String raw, {CodeFormat format = CodeFormat.code128}) =>
        readMark(rawValue: raw, format: format, now: now);

    test('a passed date reads as an alert', () {
      final mark = read('(01)$gtin(17)261201');
      expect(mark.tone, MarkTone.alert);
      expect(mark.headline, 'Expiry passed 18 days ago');
      expect(mark.detail, contains('1 Dec 2026'));
    });

    test('a date today reads as an alert', () {
      expect(read('(01)$gtin(17)261219').headline, 'Expiry is today');
    });

    test('a date inside the window reads as caution', () {
      final mark = read('(01)$gtin(17)261229');
      expect(mark.tone, MarkTone.caution);
      expect(mark.headline, 'Expiry in 10 days');
    });

    test('a date well ahead states the date and nothing more', () {
      final mark = read('(01)$gtin(17)280101');
      expect(mark.tone, MarkTone.confirmed);
      expect(mark.headline, 'Expiry 1 Jan 2028');
      expect(mark.basis, contains('says nothing else'));
    });

    test('best before is used when there is no expiry', () {
      expect(read('(01)$gtin(15)280101').headline, 'Best before 1 Jan 2028');
    });

    test('an invalid payload never produces a dated warning', () {
      final mark = read('(01)$gtin(17)261201(17)261202');
      expect(mark.tone, MarkTone.neutral);
      expect(mark.date, isNull);
      expect(mark.headline, 'Code could not be verified');
    });

    test('a GS1 code without a date says so', () {
      final mark = read('(01)$gtin(10)L7A');
      expect(mark.tone, MarkTone.neutral);
      expect(mark.headline, 'No date in this code');
      expect(mark.detail, contains('Lot L7A'));
    });

    test('no unknown is ever presented as fine', () {
      for (final mark in [
        read('8901491101837', format: CodeFormat.ean13),
        read('https://example.test/a', format: CodeFormat.qr),
        read('(01)$gtin'),
        read('(01)$gtin(17)261332'),
      ]) {
        expect(mark.tone, MarkTone.neutral, reason: mark.rawValue);
        expect(mark.date, isNull, reason: mark.rawValue);
        expect(mark.basis, isNotEmpty, reason: mark.rawValue);
      }
    });
  });
}
