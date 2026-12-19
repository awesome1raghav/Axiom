/// Classifying a scanned code before anything is read out of it, and reading
/// GS1 application identifiers only out of codes that are GS1 carriers.
///
/// The order matters. A retail EAN-13 such as 1728010112344 begins with the
/// digits 17, which in a GS1 payload would mean "expiry". Read blindly, that
/// product number becomes an expiry of 1 Jan 2028. So the symbology and the
/// carrier markers are checked first, and application identifiers are only
/// ever interpreted in a payload that is GS1 on its own evidence.
library;

/// The separator a GS1 carrier uses to end a variable-length field.
const String fnc1 = '\u001d';

/// The kinds of code the reader distinguishes. Kept independent of any
/// scanning package so the rules can be tested without a camera.
enum CodeFormat {
  ean13('EAN-13'),
  ean8('EAN-8'),
  upcA('UPC-A'),
  upcE('UPC-E'),
  code128('Code 128'),
  dataMatrix('Data Matrix'),
  qr('QR'),
  other('Barcode');

  const CodeFormat(this.label);
  final String label;

  /// Retail product symbologies. These carry a product number and nothing
  /// else, so they are never parsed for dates, lots or serials.
  bool get isRetail =>
      this == ean13 || this == ean8 || this == upcA || this == upcE;

  /// Symbologies that can carry a GS1 element string.
  bool get canCarryGs1 => this == code128 || this == dataMatrix || this == qr;
}

/// Fixed-length identifiers: the value length, excluding the identifier.
const Map<String, int> _fixedLength = {
  '00': 18,
  '01': 14,
  '02': 14,
  '11': 6,
  '12': 6,
  '13': 6,
  '15': 6,
  '16': 6,
  '17': 6,
  '20': 2,
};

/// Variable-length identifiers this reader supports, with maximum length.
/// Anything else stops the parse and is reported, because guessing its
/// length would corrupt every field after it.
const Map<String, int> _variableLength = {
  '10': 20,
  '21': 20,
  '22': 20,
  '240': 30,
  '241': 30,
  '30': 8,
  '37': 8,
  '400': 30,
  '401': 30,
};

const Set<String> _dateFields = {'11', '12', '13', '15', '16', '17'};

/// A GS1 element string that has been parsed and checked.
class Gs1Data {
  const Gs1Data({
    required this.fields,
    required this.issues,
    required this.now,
  });

  /// Identifier to raw value, in the order they appeared.
  final Map<String, String> fields;

  /// Everything that stops this payload being trusted: malformed, unknown,
  /// incomplete, repeated or conflicting fields, a failed check digit, an
  /// impossible date. Empty means every field was read and verified.
  final List<String> issues;

  /// When the code was read, which fixes the century of a two-digit year.
  final DateTime now;

  bool get isValid => issues.isEmpty && fields.isNotEmpty;

  String? get gtin => fields['01'] ?? fields['02'];
  String? get lot => fields['10'];
  String? get serial => fields['21'];

  DateTime? get bestBefore => gs1Date(fields['15'], now: now);
  DateTime? get expiry => gs1Date(fields['17'], now: now);
  DateTime? get production => gs1Date(fields['11'], now: now);

  /// The date that should drive a warning. Only a fully valid payload
  /// offers one: a date from a code with any problem is never acted on.
  ({DateTime date, String kind})? get useByDate {
    if (!isValid) return null;
    final expiryDate = expiry;
    if (expiryDate != null) return (date: expiryDate, kind: 'Expiry');
    final best = bestBefore;
    if (best != null) return (date: best, kind: 'Best before');
    return null;
  }
}

/// What a scanned payload is, decided before anything is interpreted.
sealed class CodeReading {
  const CodeReading(this.raw, this.format);
  final String raw;
  final CodeFormat format;
}

/// A retail product number (EAN/UPC). Carries no date, lot or serial.
class RetailCode extends CodeReading {
  const RetailCode(super.raw, super.format, {required this.checkDigitValid});

  /// False when the number fails its check digit: a misread, or not a real
  /// product number. Null for UPC-E, whose check needs expansion first.
  final bool? checkDigitValid;
}

/// A payload that is a GS1 element string on its own evidence.
class Gs1Code extends CodeReading {
  const Gs1Code(super.raw, super.format, this.data);
  final Gs1Data data;
}

/// Anything else: a URL, a workspace QR, an internal label.
class OtherCode extends CodeReading {
  const OtherCode(super.raw, super.format);
}

/// Classifies a payload. Application identifiers are interpreted only when
/// the code is a GS1 carrier: an explicit marker (symbology identifier,
/// leading FNC1, or bracketed identifiers), or a Code 128 / Data Matrix / QR
/// payload that parses completely, starts with a GTIN, and passes the GTIN
/// check digit.
CodeReading classifyCode(String raw, CodeFormat format, {DateTime? now}) {
  final moment = now ?? DateTime.now();

  if (format.isRetail) {
    return RetailCode(raw, format, checkDigitValid: _retailCheck(raw, format));
  }

  if (!format.canCarryGs1 && format != CodeFormat.other) {
    return OtherCode(raw, format);
  }

  final explicit = _explicitGs1Body(raw);
  if (explicit != null) {
    return Gs1Code(raw, format, _parse(explicit, now: moment));
  }

  // No marker. Some decoders drop the leading FNC1 of a GS1-128 code, so a
  // bare payload is accepted only on strong evidence of its own.
  if (format.canCarryGs1 && _looksDigitsAndSeparators(raw)) {
    final data = _parse(raw, now: moment);
    final gtin = data.fields['01'];
    if (data.isValid &&
        data.fields.keys.first == '01' &&
        gtin != null &&
        gtinCheckDigitValid(gtin)) {
      return Gs1Code(raw, format, data);
    }
  }

  return OtherCode(raw, format);
}

/// Returns the element string with any GS1 marker removed, or null when the
/// payload carries no marker at all.
String? _explicitGs1Body(String raw) {
  for (final prefix in const [']C1', ']e0', ']d2', ']Q3', ']J1']) {
    if (raw.startsWith(prefix)) return raw.substring(prefix.length);
  }
  if (raw.startsWith(fnc1)) return raw.substring(1);
  if (raw.startsWith('(')) return _stripBrackets(raw);
  return null;
}

bool _looksDigitsAndSeparators(String raw) {
  if (raw.isEmpty) return false;
  for (var i = 0; i < raw.length; i++) {
    final c = raw[i];
    if (c == fnc1) continue;
    final code = c.codeUnitAt(0);
    // Lots and serials may be alphanumeric, so allow letters after the
    // first field; the parse itself decides whether the shape holds.
    final isDigit = code >= 0x30 && code <= 0x39;
    final isUpper = code >= 0x41 && code <= 0x5A;
    final isLower = code >= 0x61 && code <= 0x7A;
    if (!isDigit && !isUpper && !isLower && c != '-') return false;
  }
  return true;
}

/// Parses an element string that is already known to be GS1.
Gs1Data parseGs1(String body, {DateTime? now}) =>
    _parse(body, now: now ?? DateTime.now());

Gs1Data _parse(String text, {required DateTime now}) {
  final fields = <String, String>{};
  final issues = <String>[];
  var index = 0;

  while (index < text.length) {
    if (text[index] == fnc1) {
      index++;
      continue;
    }
    final identifier = _identifierAt(text, index);
    if (identifier == null) {
      issues.add('Unreadable data from position ${index + 1}.');
      break;
    }
    index += identifier.length;

    String value;
    final fixed = _fixedLength[identifier];
    if (fixed != null) {
      if (index + fixed > text.length) {
        issues.add('Field ($identifier) is cut short.');
        break;
      }
      value = text.substring(index, index + fixed);
      index += fixed;
      if (!_isDigits(value)) {
        issues.add('Field ($identifier) must be digits only.');
      }
    } else {
      final max = _variableLength[identifier]!;
      var end = text.indexOf(fnc1, index);
      if (end < 0) end = text.length;
      if (end == index) {
        issues.add('Field ($identifier) is empty.');
      }
      if (end - index > max) {
        issues.add('Field ($identifier) is longer than $max characters.');
        end = index + max;
      }
      value = text.substring(index, end);
      index = end;
    }

    final previous = fields[identifier];
    if (previous != null) {
      issues.add(
        previous == value
            ? 'Field ($identifier) appears twice.'
            : 'Field ($identifier) appears twice with different values.',
      );
      continue;
    }
    fields[identifier] = value;
  }

  for (final id in const ['01', '02']) {
    final gtin = fields[id];
    if (gtin != null && _isDigits(gtin) && !gtinCheckDigitValid(gtin)) {
      issues.add('The product number in ($id) fails its check digit.');
    }
  }
  for (final id in _dateFields) {
    final value = fields[id];
    if (value != null && gs1Date(value, now: now) == null) {
      issues.add('The date in ($id) is not a real date.');
    }
  }
  if (fields.containsKey('01') && fields.containsKey('02')) {
    issues.add('Both (01) and (02) are present; only one may identify it.');
  }

  return Gs1Data(fields: fields, issues: issues, now: now);
}

String _stripBrackets(String text) {
  final buffer = StringBuffer();
  var index = 0;
  while (index < text.length) {
    if (text[index] != '(') {
      // Text outside brackets before the first identifier is malformed;
      // keep it so the parse reports it rather than dropping it silently.
      final next = text.indexOf('(', index);
      buffer.write(
        next < 0 ? text.substring(index) : text.substring(index, next),
      );
      if (next < 0) break;
      index = next;
      continue;
    }
    final close = text.indexOf(')', index);
    if (close < 0) {
      buffer.write(text.substring(index));
      break;
    }
    final identifier = text.substring(index + 1, close);
    final nextOpen = text.indexOf('(', close);
    final value = nextOpen < 0
        ? text.substring(close + 1)
        : text.substring(close + 1, nextOpen);
    buffer
      ..write(identifier)
      ..write(value);
    // A variable-length field needs its separator back, or the next
    // identifier would be read as part of this value.
    if (!_fixedLength.containsKey(identifier) && nextOpen >= 0) {
      buffer.write(fnc1);
    }
    index = nextOpen < 0 ? text.length : nextOpen;
  }
  return buffer.toString();
}

String? _identifierAt(String text, int index) {
  for (final length in const [2, 3, 4]) {
    if (index + length > text.length) break;
    final candidate = text.substring(index, index + length);
    if (!_isDigits(candidate)) return null;
    if (_fixedLength.containsKey(candidate) ||
        _variableLength.containsKey(candidate)) {
      return candidate;
    }
  }
  return null;
}

bool _isDigits(String value) {
  if (value.isEmpty) return false;
  for (var i = 0; i < value.length; i++) {
    final code = value.codeUnitAt(i);
    if (code < 0x30 || code > 0x39) return false;
  }
  return true;
}

/// The GS1 mod-10 check used by GTIN-8/12/13/14 alike.
bool gtinCheckDigitValid(String digits) {
  if (!_isDigits(digits) || digits.length < 8) return false;
  var sum = 0;
  final body = digits.substring(0, digits.length - 1);
  for (var i = 0; i < body.length; i++) {
    final digit = body.codeUnitAt(body.length - 1 - i) - 0x30;
    sum += i.isEven ? digit * 3 : digit;
  }
  final check = (10 - sum % 10) % 10;
  return check == digits.codeUnitAt(digits.length - 1) - 0x30;
}

bool? _retailCheck(String raw, CodeFormat format) {
  if (!_isDigits(raw)) return false;
  return switch (format) {
    CodeFormat.ean13 => raw.length == 13 && gtinCheckDigitValid(raw),
    CodeFormat.ean8 => raw.length == 8 && gtinCheckDigitValid(raw),
    CodeFormat.upcA => raw.length == 12 && gtinCheckDigitValid(raw),
    // UPC-E must be expanded to UPC-A before its check digit means anything.
    CodeFormat.upcE => raw.length == 8 ? null : false,
    _ => false,
  };
}

/// GS1 dates are YYMMDD. A day of 00 means the last day of that month.
/// Returns null for anything that is not a real calendar date.
DateTime? gs1Date(String? value, {required DateTime now}) {
  if (value == null || value.length != 6 || !_isDigits(value)) return null;
  final yy = int.parse(value.substring(0, 2));
  final month = int.parse(value.substring(2, 4));
  final day = int.parse(value.substring(4, 6));
  if (month < 1 || month > 12 || day > 31) return null;

  var year = (now.year ~/ 100) * 100 + yy;
  // GS1 century rule: keep the date in the window nearest to today.
  if (year - now.year >= 51) year -= 100;
  if (year - now.year < -49) year += 100;

  if (day == 0) return DateTime(year, month + 1, 0);
  final date = DateTime(year, month, day);
  if (date.month != month || date.day != day) return null;
  return date;
}
