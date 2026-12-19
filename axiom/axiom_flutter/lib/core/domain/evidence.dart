import 'package:flutter/foundation.dart';

/// Where a claim in the interface came from.
///
/// The kind is deliberately separate from confidence and from whether a source
/// is reachable: an inference can be confident and unsourced, an observation
/// can be real and uncertain. Mixing them is how an interface starts lying.
enum EvidenceKind {
  /// Directly visible in a real camera frame or a real photograph.
  observed('Observed'),

  /// A value, geometry or claim taken from an identified reference.
  reference('Reference'),

  /// An actual reading, with units, from an instrument or a recorded value.
  measured('Measured'),

  /// Something the person stated or confirmed themselves.
  userConfirmed('User confirmed'),

  /// A model-derived hypothesis. Always shown with its uncertainty.
  inferred('Inferred');

  const EvidenceKind(this.label);

  final String label;
}

@immutable
class EvidenceItem {
  const EvidenceItem({
    required this.id,
    required this.sessionId,
    required this.kind,
    required this.summary,
    required this.createdAt,
    this.sourceId,
    this.captureId,
    this.componentId,
    this.limitations,
    this.isSample = false,
  });

  final String id;
  final String sessionId;
  final EvidenceKind kind;
  final String summary;
  final DateTime createdAt;

  /// The reference this came from, when it came from one.
  final String? sourceId;

  /// The photograph this came from, when it came from one.
  final String? captureId;

  /// The component it is about, by stable id — never by displayed name.
  final String? componentId;

  /// What this evidence cannot tell you. Shown, never hidden in a tooltip.
  final String? limitations;

  /// A development fixture. May accompany any kind; never upgrades to real.
  final bool isSample;

  /// The badges to print, in order. Sample is additive, never a replacement.
  List<String> get badges => [kind.label, if (isSample) 'Sample'];
}

enum MeasurementOrigin {
  /// Typed in by the person, from their own instrument or notes.
  userEntered('Entered by you'),

  /// Delivered by a connected instrument adapter. None exists yet.
  instrument('From instrument');

  const MeasurementOrigin(this.label);

  final String label;
}

/// A reading with a unit. The camera never produces one of these.
@immutable
class Measurement {
  const Measurement({
    required this.id,
    required this.quantity,
    required this.value,
    required this.unit,
    required this.origin,
    required this.recordedAt,
    this.componentId,
    this.conditions,
    this.instrumentName,
  });

  final String id;

  /// What was measured — resistance, clearance, temperature.
  final String quantity;
  final double value;
  final String unit;
  final MeasurementOrigin origin;
  final DateTime recordedAt;
  final String? componentId;

  /// The circumstances that make the number mean anything.
  final String? conditions;
  final String? instrumentName;

  String get display => '$value $unit';
}
