import 'package:flutter/foundation.dart';

enum SourceStatus {
  /// The document or asset is present and can be opened.
  available('Source available'),

  /// Named in the reference, but not bundled or reachable.
  missing('Source unavailable'),

  /// Present, but nobody qualified has checked it.
  unverified('Unverified source');

  const SourceStatus(this.label);

  final String label;
}

/// A document, drawing or asset a claim can be traced back to.
///
/// Never invented. A reference with nothing behind it is recorded with
/// [SourceStatus.missing] rather than given a plausible-looking citation.
@immutable
class SourceReference {
  const SourceReference({
    required this.id,
    required this.title,
    required this.status,
    this.url,
    this.assetPath,
    this.revision,
    this.license,
    this.isSample = false,
  });

  final String id;
  final String title;
  final SourceStatus status;
  final String? url;
  final String? assetPath;
  final String? revision;
  final String? license;
  final bool isSample;

  bool get canOpen =>
      status == SourceStatus.available && (url != null || assetPath != null);
}

enum ComponentRelationKind {
  partOf('Part of'),
  contains('Contains'),
  connectsTo('Connects to'),
  adjacentTo('Next to'),
  drivenBy('Driven by');

  const ComponentRelationKind(this.label);

  final String label;
}

@immutable
class ComponentRelation {
  const ComponentRelation(this.kind, this.componentId);

  final ComponentRelationKind kind;
  final String componentId;
}

/// One documented part of a reference object.
///
/// [id] is what the whole app selects by. [modelNodeName] is set only when the
/// 3D asset really contains a node by that name, which is what makes isolate
/// and explode honest rather than decorative.
@immutable
class ComponentRef {
  const ComponentRef({
    required this.id,
    required this.referenceId,
    required this.name,
    this.description,
    this.modelNodeName,
    this.relations = const [],
    this.sourceIds = const [],
  });

  final String id;
  final String referenceId;
  final String name;
  final String? description;
  final String? modelNodeName;
  final List<ComponentRelation> relations;
  final List<String> sourceIds;

  bool get hasModelNode => modelNodeName != null;
}

enum ReferenceAvailability {
  /// Imagery, component metadata and a usable model are all present.
  complete('Reference complete'),

  /// Documented, but there is no 3D asset to explore.
  modelUnavailable('3D model unavailable'),

  /// Listed, but the documentation behind it is not bundled.
  sourceMissing('Source unavailable'),

  /// Known to exist and nothing more. Cannot open a session.
  unavailable('Reference unavailable');

  const ReferenceAvailability(this.label);

  final String label;

  bool get canOpenSession => this != ReferenceAvailability.unavailable;
  bool get hasModel => this == ReferenceAvailability.complete;
}

@immutable
class ObjectReference {
  const ObjectReference({
    required this.id,
    required this.name,
    required this.availability,
    required this.summary,
    required this.category,
    this.manufacturer,
    this.model,
    this.revision,
    this.previewAsset,
    this.modelAsset,
    this.componentIds = const [],
    this.sourceIds = const [],
    this.guideIds = const [],
    this.isSample = false,
  });

  final String id;
  final String name;
  final ReferenceAvailability availability;
  final String summary;
  final String category;
  final String? manufacturer;
  final String? model;
  final String? revision;

  /// A bundled still of the object, if one exists.
  final String? previewAsset;

  /// A bundled GLB/glTF, if one exists. Null is an honest answer.
  final String? modelAsset;

  final List<String> componentIds;
  final List<String> sourceIds;
  final List<String> guideIds;
  final bool isSample;

  /// `TA-1 · Revision B`, or just the model, or nothing.
  String get designation {
    final parts = [
      ?model,
      if (revision != null) 'Revision $revision',
    ];
    return parts.join(' · ');
  }
}

/// A prepared procedure. Steps are confirmed by the person, never by the app.
@immutable
class GuideStep {
  const GuideStep({
    required this.id,
    required this.instruction,
    this.prerequisite,
    this.componentId,
    this.checkpoint,
    this.limitation,
  });

  final String id;
  final String instruction;
  final String? prerequisite;
  final String? componentId;

  /// What the person is asked to confirm before moving on.
  final String? checkpoint;
  final String? limitation;
}

@immutable
class Guide {
  const Guide({
    required this.id,
    required this.referenceId,
    required this.title,
    required this.steps,
    this.summary,
    this.sourceIds = const [],
    this.prerequisites = const [],
    this.isApproved = false,
    this.isSample = false,
  });

  final String id;
  final String referenceId;
  final String title;
  final List<GuideStep> steps;
  final String? summary;
  final List<String> sourceIds;
  final List<String> prerequisites;

  /// Reviewed by someone qualified. A sample procedure never is.
  final bool isApproved;
  final bool isSample;
}
