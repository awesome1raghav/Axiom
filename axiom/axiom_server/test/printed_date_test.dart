import 'package:axiom_server/src/scan/printed_date.dart';
import 'package:test/test.dart';

void main() {
  test('expiry cue and an unambiguous day', () {
    final c = readPrintedDates('EXP 31/03/2027').single;
    expect(c.kind, 'expiry');
    expect(c.value, '2027-03-31');
    expect(c.precision, 'day');
  });

  test('day/month ambiguity is never resolved silently', () {
    final c = readPrintedDates('USE BY 03/04/2027').single;
    expect(c.kind, 'use_by');
    expect(c.value, isNull);
    expect(c.alternatives, unorderedEquals(['2027-04-03', '2027-03-04']));
    expect(proposal([c]), isNull);
  });

  test('same day and month is not ambiguous', () {
    expect(readPrintedDates('EXP 05/05/2027').single.value, '2027-05-05');
  });

  test('month and year only stay month precision', () {
    final a = readPrintedDates('BEST BEFORE 04/2027').single;
    expect(a.precision, 'month');
    expect(a.value, '2027-04');
    expect(a.kind, 'best_before');
    expect(readPrintedDates('BBE APR 2027').single.value, '2027-04');
  });

  test('month names and year-first dates', () {
    expect(readPrintedDates('EXP 31 MAR 2027').single.value, '2027-03-31');
    expect(readPrintedDates('EXP 2027-03-31').single.value, '2027-03-31');
    expect(readPrintedDates('EXP 31-MAR-27').single.value, '2027-03-31');
  });

  test('leap days and impossible dates', () {
    expect(readPrintedDates('EXP 29/02/2028').single.value, '2028-02-29');
    expect(readPrintedDates('EXP 29/02/2027'), isEmpty);
    expect(readPrintedDates('EXP 31/04/2027'), isEmpty);
  });

  test('manufacturing dates are kept apart from expiry', () {
    final all = readPrintedDates('MFG 01/02/2026\nEXP 31/01/2028');
    expect(all.map((c) => c.kind), ['manufactured', 'expiry']);
    expect(proposal(all)!.value, '2028-01-31');
  });

  test('a cue on the line above applies; no cue means unknown', () {
    expect(readPrintedDates('USE BY\n31/12/2027').single.kind, 'use_by');
    final bare = readPrintedDates('31/12/2027').single;
    expect(bare.kind, 'unknown');
    expect(proposal([bare]), isNull);
  });

  test('two different expiry dates are not proposed', () {
    expect(proposal(readPrintedDates('EXP 31/12/2027 EXP 30/11/2027')), isNull);
  });

  test('reviewed dates are checked for precision and reality', () {
    expect(validReviewedDate('2028-02-29', 'day'), isTrue);
    expect(validReviewedDate('2027-02-29', 'day'), isFalse);
    expect(validReviewedDate('2027-04', 'month'), isTrue);
    expect(validReviewedDate('2027-04', 'day'), isFalse);
    expect(validReviewedDate('2027-13', 'month'), isFalse);
  });
}
