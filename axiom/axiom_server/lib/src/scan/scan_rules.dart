import 'gs1.dart';

/// The label prefix of a registered equipment unit's QR code.
const String equipmentLabelPrefix = 'AXIOM:EQ:';

/// What a raw scan says on its own, before any registry is consulted.
///
/// The GS1 rules in `gs1.dart` are the same file the app uses for its local
/// labels (a test keeps the two copies identical), so the server and the
/// on-camera label can never disagree about what a code contains.
class ScanReading {
  ScanReading._({
    required this.classification,
    required this.format,
    required this.issues,
    this.checkDigitValid,
    this.gtin,
    this.lotCode,
    this.expiry,
    this.bestBefore,
    this.equipmentLabel,
  });

  /// retail, gs1, equipment, unrecognized or invalid.
  final String classification;
  final CodeFormat format;
  final List<String> issues;
  final bool? checkDigitValid;

  /// 14 digits with leading zeros kept, or null when the code gives none.
  final String? gtin;
  final String? lotCode;

  /// Date-only values as printed in the code: YYYY-MM-DD.
  final String? expiry;
  final String? bestBefore;
  final String? equipmentLabel;

  bool get usable => classification != 'invalid';
}

/// Maps the app's format name to the shared rules. Unknown names are null.
CodeFormat? formatNamed(String name) {
  for (final value in CodeFormat.values) {
    if (value.name == name) return value;
  }
  return null;
}

/// Reads a raw payload. [now] fixes the century of GS1 two-digit years.
ScanReading readScan(String raw, CodeFormat format, {required DateTime now}) {
  final reading = classifyCode(raw, format, now: now);
  switch (reading) {
    case RetailCode(:final checkDigitValid):
      if (checkDigitValid == false) {
        return ScanReading._(
          classification: 'invalid',
          format: format,
          checkDigitValid: false,
          issues: ['The ${format.label} number fails its check digit.'],
        );
      }
      // UPC-E must be expanded before it is a GTIN; that is not done yet,
      // so it is reported rather than guessed at.
      final gtin = format == CodeFormat.upcE ? null : raw.padLeft(14, '0');
      return ScanReading._(
        classification: 'retail',
        format: format,
        checkDigitValid: checkDigitValid,
        gtin: gtin,
        issues: const [],
      );
    case Gs1Code(:final data):
      if (!data.isValid) {
        return ScanReading._(
          classification: 'invalid',
          format: format,
          issues: data.issues.isEmpty
              ? const ['The GS1 data could not be read.']
              : List.of(data.issues),
        );
      }
      return ScanReading._(
        classification: 'gs1',
        format: format,
        checkDigitValid: data.gtin == null ? null : true,
        gtin: data.gtin,
        lotCode: data.lot,
        expiry: _day(data.expiry),
        bestBefore: _day(data.bestBefore),
        issues: const [],
      );
    case OtherCode():
      if (raw.startsWith(equipmentLabelPrefix) &&
          raw.length > equipmentLabelPrefix.length) {
        return ScanReading._(
          classification: 'equipment',
          format: format,
          equipmentLabel: raw,
          issues: const [],
        );
      }
      return ScanReading._(
        classification: 'unrecognized',
        format: format,
        issues: const [],
      );
  }
}

/// expired, today or upcoming, comparing date-only values.
String? dateStatus(String? date, DateTime receivedAt) {
  if (date == null) return null;
  final today = _day(receivedAt.toUtc())!;
  final order = date.compareTo(today);
  if (order < 0) return 'expired';
  if (order == 0) return 'today';
  return 'upcoming';
}

String? _day(DateTime? date) {
  if (date == null) return null;
  String two(int value) => value.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-'
      '${two(date.day)}';
}
