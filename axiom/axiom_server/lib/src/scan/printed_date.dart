import '../generated/protocol.dart';

/// Reads dates out of printed or recognised text, without guessing.
///
/// * A cue word (EXP, USE BY, BEST BEFORE, MFG...) on the same line, or the
///   line above, decides the kind. No cue means `unknown`, never expiry.
/// * 03/04/2027 could be 3 April or 4 March. When both are real dates and
///   differ, the candidate keeps both as alternatives and has no value.
/// * Month and year only (04/2027, APR 2027) stays month precision.
/// * Impossible dates (31/04, 29/02 outside leap years) are dropped.
List<DateCandidate> readPrintedDates(String text) {
  final lines = text.toUpperCase().split(RegExp(r'[\r\n]+'));
  final found = <DateCandidate>[];
  String? carried;
  for (final line in lines) {
    final cues = _cues(line);
    var used = false;
    for (final match in _datePattern.allMatches(line)) {
      // The nearest cue before this date on the line, else one carried
      // from a line that had a cue but no date.
      final before = cues.where((c) => c.$1 <= match.start).toList();
      final kind = before.isNotEmpty ? before.last.$2 : (carried ?? 'unknown');
      final candidate = _read(match, kind);
      if (candidate != null) {
        found.add(candidate);
        used = true;
      }
    }
    carried = !used && cues.isNotEmpty ? cues.last.$2 : null;
  }
  return found;
}

/// The single date the server may propose, or null. Only an unambiguous
/// date whose kind is about use, not manufacture. Still needs review.
DateCandidate? proposal(List<DateCandidate> candidates) {
  const order = ['expiry', 'use_by', 'best_before'];
  for (final kind in order) {
    final matches = candidates
        .where((c) => c.kind == kind && c.value != null)
        .map((c) => c.value)
        .toSet();
    if (matches.length == 1) {
      return candidates.firstWhere((c) => c.kind == kind && c.value != null);
    }
    if (matches.length > 1) return null;
  }
  return null;
}

/// Checks a reviewed date: `YYYY-MM-DD` for day precision, `YYYY-MM` for
/// month precision, and a real calendar date.
bool validReviewedDate(String value, String precision) {
  final day = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  final month = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(value);
  if (precision == 'day' && day != null) {
    return _real(
      int.parse(day[1]!),
      int.parse(day[2]!),
      int.parse(day[3]!),
    );
  }
  if (precision == 'month' && month != null) {
    final m = int.parse(month[2]!);
    return m >= 1 && m <= 12;
  }
  return false;
}

const dateKinds = {
  'expiry',
  'use_by',
  'best_before',
  'manufactured',
  'unknown',
};

const _months = {
  'JAN': 1,
  'FEB': 2,
  'MAR': 3,
  'APR': 4,
  'MAY': 5,
  'JUN': 6,
  'JUL': 7,
  'AUG': 8,
  'SEP': 9,
  'SEPT': 9,
  'OCT': 10,
  'NOV': 11,
  'DEC': 12,
};

final _cuePattern = RegExp(
  r'\b(USE\s*BY|USE\s*BEFORE|BEST\s*BEFORE(?:\s*END)?|BEST\s*BY|BBE|BB|'
  r'EXPIRY|EXPIRES|EXPIRATION|EXP|MFG|MFD|MANUFACTURED|PROD(?:UCED)?|'
  r'PKD|PACKED|DOM)\b',
);

List<(int, String)> _cues(String line) => [
  for (final m in _cuePattern.allMatches(line)) (m.start, _kindOf(m[1]!)),
];

String _kindOf(String cue) {
  final c = cue.replaceAll(RegExp(r'\s+'), ' ');
  if (c.startsWith('USE')) return 'use_by';
  if (c.startsWith('BEST') || c == 'BBE' || c == 'BB') return 'best_before';
  if (c.startsWith('EXP')) return 'expiry';
  return 'manufactured';
}

const _monthNames = 'JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEPT|SEP|OCT|NOV|DEC';

final _datePattern = RegExp(
  // 2027-03-31, 2027/03/31, 2027.03.31
  r'\b(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})\b'
          // 31 MAR 2027, 31-MAR-27, 31MAR2027
          r'|\b(\d{1,2})[\s\-/.]?(' +
      _monthNames +
      r')[\s\-/.]?(\d{4}|\d{2})\b'
          // MAR 2027, MAR-27
          r'|\b(' +
      _monthNames +
      r')[\s\-/.]?(\d{4}|\d{2})\b'
          // 31/03/2027, 03.04.27
          r'|\b(\d{1,2})[-/.](\d{1,2})[-/.](\d{4}|\d{2})\b'
          // 04/2027, 04/27
          r'|\b(\d{1,2})[-/.](\d{4}|\d{2})\b',
);

DateCandidate? _read(RegExpMatch m, String kind) {
  final text = m[0]!.trim();
  DateCandidate day(int y, int mo, int d, String note) => DateCandidate(
    text: text,
    kind: kind,
    precision: 'day',
    value: _fmt(y, mo, d),
    alternatives: [_fmt(y, mo, d)],
    note: note,
  );
  DateCandidate month(int y, int mo) => DateCandidate(
    text: text,
    kind: kind,
    precision: 'month',
    value: _fmtMonth(y, mo),
    alternatives: [_fmtMonth(y, mo)],
    note: 'Month and year only; no day was printed.',
  );

  if (m[1] != null) {
    final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
    return _real(y, mo, d) ? day(y, mo, d, 'Year-first date.') : null;
  }
  if (m[4] != null) {
    final mo = _months[m[5]];
    if (mo == null) return null;
    final y = _year(m[6]!), d = int.parse(m[4]!);
    return _real(y, mo, d) ? day(y, mo, d, 'Month written as a word.') : null;
  }
  if (m[7] != null) {
    final mo = _months[m[7]];
    if (mo == null) return null;
    return month(_year(m[8]!), mo);
  }
  if (m[9] != null) {
    final a = int.parse(m[9]!), b = int.parse(m[10]!), y = _year(m[11]!);
    final dmy = _real(y, b, a) ? _fmt(y, b, a) : null;
    final mdy = _real(y, a, b) ? _fmt(y, a, b) : null;
    final options = {?dmy, ?mdy}.toList();
    if (options.isEmpty) return null;
    if (options.length == 1) {
      return DateCandidate(
        text: text,
        kind: kind,
        precision: 'day',
        value: options.single,
        alternatives: options,
        note: dmy != null && mdy != null
            ? 'Day and month are the same number.'
            : 'Only one reading of day and month is a real date.',
      );
    }
    return DateCandidate(
      text: text,
      kind: kind,
      precision: 'day',
      value: null,
      alternatives: options,
      note: 'Ambiguous: could be day/month or month/day. Choose one.',
    );
  }
  if (m[12] != null) {
    final mo = int.parse(m[12]!);
    if (mo < 1 || mo > 12) return null;
    return month(_year(m[13]!), mo);
  }
  return null;
}

int _year(String y) => y.length == 2 ? 2000 + int.parse(y) : int.parse(y);

bool _real(int y, int m, int d) {
  if (m < 1 || m > 12 || d < 1) return false;
  final date = DateTime.utc(y, m, d);
  return date.year == y && date.month == m && date.day == d;
}

String _two(int v) => v.toString().padLeft(2, '0');
String _fmt(int y, int m, int d) => '$y-${_two(m)}-${_two(d)}';
String _fmtMonth(int y, int m) => '$y-${_two(m)}';
