import '../domain/domain.dart';

/// Development fixtures.
///
/// Every object here is marked `isSample: true` and carries a name that says
/// so, because the one thing a fixture must never do is pass for a real
/// machine. The set is chosen to exercise the honest paths rather than the
/// flattering one: a reference with no 3D asset, a near-identical revision
/// that makes confirmation matter, and a reference whose documentation is not
/// bundled at all.
abstract final class AxiomFixtures {
  static final DateTime _epoch = DateTime.utc(2026, 1, 6, 9, 30);

  // ---------------------------------------------------------------- sources

  static const SourceReference assemblyDrawing = SourceReference(
    id: 'src-ta1-assembly',
    title: 'Training Assembly TA-1 — assembly drawing (sample)',
    status: SourceStatus.unverified,
    revision: 'A',
    isSample: true,
  );

  static const SourceReference serviceNote = SourceReference(
    id: 'src-ta1-service',
    title: 'TA-1 bearing block service note (sample)',
    status: SourceStatus.unverified,
    revision: 'A',
    isSample: true,
  );

  static const SourceReference revisionBChangeList = SourceReference(
    id: 'src-ta2-changes',
    title: 'TA-1 to TA-2 change list (not bundled)',
    status: SourceStatus.missing,
    isSample: true,
  );

  static const SourceReference breadboardSheet = SourceReference(
    id: 'src-bb-sheet',
    title: 'Teaching breadboard layout sheet (not bundled)',
    status: SourceStatus.missing,
    isSample: true,
  );

  static const List<SourceReference> sources = [
    assemblyDrawing,
    serviceNote,
    revisionBChangeList,
    breadboardSheet,
  ];

  // ------------------------------------------------------------- components

  static const List<ComponentRef> _ta1Components = [
    ComponentRef(
      id: 'cmp-ta1-housing',
      referenceId: 'ref-ta1',
      modelNodeName: 'cmp-ta1-housing',
      name: 'Housing',
      description:
          'Open frame that carries the shaft supports. Unpowered on this '
          'training assembly.',
      relations: [
        ComponentRelation(ComponentRelationKind.contains, 'cmp-ta1-shaft'),
        ComponentRelation(ComponentRelationKind.contains, 'cmp-ta1-bearing'),
      ],
      sourceIds: ['src-ta1-assembly'],
    ),
    ComponentRef(
      id: 'cmp-ta1-shaft',
      referenceId: 'ref-ta1',
      modelNodeName: 'cmp-ta1-shaft',
      name: 'Drive shaft',
      description: 'Hand-turned shaft, 12 mm, running between two supports.',
      relations: [
        ComponentRelation(ComponentRelationKind.partOf, 'cmp-ta1-housing'),
        ComponentRelation(ComponentRelationKind.connectsTo, 'cmp-ta1-coupling'),
      ],
      sourceIds: ['src-ta1-assembly'],
    ),
    ComponentRef(
      id: 'cmp-ta1-bearing',
      referenceId: 'ref-ta1',
      modelNodeName: 'cmp-ta1-bearing',
      name: 'Bearing block',
      description: 'Split block holding the shaft at the drive end.',
      relations: [
        ComponentRelation(ComponentRelationKind.partOf, 'cmp-ta1-housing'),
        ComponentRelation(ComponentRelationKind.adjacentTo, 'cmp-ta1-shaft'),
      ],
      sourceIds: ['src-ta1-assembly', 'src-ta1-service'],
    ),
    ComponentRef(
      id: 'cmp-ta1-coupling',
      referenceId: 'ref-ta1',
      modelNodeName: 'cmp-ta1-coupling',
      name: 'Coupling',
      description: 'Jaw coupling at the free end. Removed on some units.',
      relations: [
        ComponentRelation(ComponentRelationKind.connectsTo, 'cmp-ta1-shaft'),
      ],
      sourceIds: ['src-ta1-assembly'],
    ),
    ComponentRef(
      id: 'cmp-ta1-sensor-mount',
      referenceId: 'ref-ta1',
      modelNodeName: 'cmp-ta1-sensor-mount',
      name: 'Sensor mount',
      description:
          'Bracket for an optional sensor. Nothing is fitted on the sample.',
      relations: [
        ComponentRelation(ComponentRelationKind.partOf, 'cmp-ta1-housing'),
      ],
    ),
  ];

  static const List<ComponentRef> _ta2Components = [
    ComponentRef(
      id: 'cmp-ta2-housing',
      referenceId: 'ref-ta2',
      name: 'Housing (revision B)',
      description: 'As TA-1, with a taller bearing seat.',
      sourceIds: ['src-ta2-changes'],
    ),
    ComponentRef(
      id: 'cmp-ta2-bearing',
      referenceId: 'ref-ta2',
      name: 'Bearing block (revision B)',
      description:
          'Different bore to TA-1. This is the difference that makes '
          'confirming the revision matter.',
      sourceIds: ['src-ta2-changes'],
    ),
  ];

  static const List<ComponentRef> components = [
    ..._ta1Components,
    ..._ta2Components,
  ];

  // ------------------------------------------------------------- references

  static const ObjectReference trainingAssemblyOne = ObjectReference(
    id: 'ref-ta1',
    name: 'Training Assembly TA-1 (sample)',
    availability: ReferenceAvailability.complete,
    modelAsset: 'assets/models/ta1-rev-a.glb',
    summary:
        'An unpowered teaching rig: an open frame, a hand-turned shaft and a '
        'split bearing block. Used here to exercise the interface without '
        'standing in for real equipment anyone owns.',
    category: 'Mechanical',
    manufacturer: 'AXIOM training set',
    model: 'TA-1',
    revision: 'A',
    componentIds: [
      'cmp-ta1-housing',
      'cmp-ta1-shaft',
      'cmp-ta1-bearing',
      'cmp-ta1-coupling',
      'cmp-ta1-sensor-mount',
    ],
    sourceIds: ['src-ta1-assembly', 'src-ta1-service'],
    guideIds: ['guide-ta1-bearing'],
    isSample: true,
  );

  static const ObjectReference trainingAssemblyTwo = ObjectReference(
    id: 'ref-ta2',
    name: 'Training Assembly TA-2 (sample)',
    availability: ReferenceAvailability.sourceMissing,
    summary:
        'Visually almost identical to TA-1 and dimensionally not. The change '
        'list behind it is not bundled, so the differences cannot be shown.',
    category: 'Mechanical',
    manufacturer: 'AXIOM training set',
    model: 'TA-2',
    revision: 'B',
    componentIds: ['cmp-ta2-housing', 'cmp-ta2-bearing'],
    sourceIds: ['src-ta2-changes'],
    isSample: true,
  );

  static const ObjectReference breadboardTrainer = ObjectReference(
    id: 'ref-bb1',
    name: 'Teaching breadboard (sample)',
    availability: ReferenceAvailability.unavailable,
    summary:
        'Listed so the library has an entry that cannot be opened. Nothing '
        'is bundled for it: no imagery, no components, no documentation.',
    category: 'Electronics',
    isSample: true,
  );

  static const List<ObjectReference> references = [
    trainingAssemblyOne,
    trainingAssemblyTwo,
    breadboardTrainer,
  ];

  // ------------------------------------------------------------------ guide

  static const Guide bearingGuide = Guide(
    id: 'guide-ta1-bearing',
    referenceId: 'ref-ta1',
    title: 'Check the bearing block (sample procedure)',
    summary:
        'A short illustration of how a procedure is presented. It has not '
        'been reviewed by anyone and is not a maintenance instruction.',
    isApproved: false,
    isSample: true,
    sourceIds: ['src-ta1-service'],
    prerequisites: ['The assembly is at rest and not clamped to anything.'],
    steps: [
      GuideStep(
        id: 'step-1',
        instruction: 'Confirm the shaft turns freely by hand.',
        componentId: 'cmp-ta1-shaft',
        checkpoint: 'Did the shaft turn without catching?',
      ),
      GuideStep(
        id: 'step-2',
        instruction: 'Look at the split line of the bearing block.',
        componentId: 'cmp-ta1-bearing',
        checkpoint: 'Is the split line even along its length?',
        limitation:
            'Wear inside the block cannot be seen from outside. This step '
            'cannot tell you the bearing is sound.',
      ),
      GuideStep(
        id: 'step-3',
        instruction: 'Record what you saw, in your own words.',
        checkpoint: 'Added to the session?',
      ),
    ],
  );

  static const List<Guide> guides = [bearingGuide];

  // --------------------------------------------------------------- sessions

  /// Two sessions that between them show the states Home and Sessions have to
  /// handle: one identified and unconfirmed, one with no reference at all.
  static List<InspectionSession> sessions() {
    final identified = InspectionSession(
      id: 'ses-sample-1',
      title: 'Training Assembly TA-1',
      createdAt: _epoch,
      updatedAt: _epoch.add(const Duration(minutes: 14)),
      saveState: SaveState.memoryOnly,
      referenceId: 'ref-ta1',
      revisionStatus: RevisionStatus.unconfirmed,
      isSample: true,
      match: const MatchCandidate(
        referenceId: 'ref-ta1',
        basis: MatchBasis.sampleFixture,
        limitations:
            'Paired by a fixture, not by recognition. Nothing has compared '
            'this to a real object.',
      ),
      evidence: [
        EvidenceItem(
          id: 'ev-1',
          sessionId: 'ses-sample-1',
          kind: EvidenceKind.reference,
          summary: 'Bearing block is a split design at the drive end.',
          sourceId: 'src-ta1-assembly',
          componentId: 'cmp-ta1-bearing',
          createdAt: _epoch.add(const Duration(minutes: 2)),
          isSample: true,
        ),
        EvidenceItem(
          id: 'ev-2',
          sessionId: 'ses-sample-1',
          kind: EvidenceKind.userConfirmed,
          summary: 'No coupling fitted on this unit.',
          componentId: 'cmp-ta1-coupling',
          createdAt: _epoch.add(const Duration(minutes: 6)),
          isSample: true,
        ),
      ],
      conversation: [
        ConversationTurn(
          id: 'turn-1',
          sessionId: 'ses-sample-1',
          role: TurnRole.person,
          text: 'What holds the shaft at the drive end?',
          status: TurnStatus.answered,
          createdAt: _epoch.add(const Duration(minutes: 1)),
          isSample: true,
        ),
        ConversationTurn(
          id: 'turn-2',
          sessionId: 'ses-sample-1',
          role: TurnRole.axiom,
          text:
              'The split bearing block, according to the assembly drawing. '
              'Nothing here has looked at your object.',
          status: TurnStatus.sample,
          componentId: 'cmp-ta1-bearing',
          evidenceIds: ['ev-1'],
          createdAt: _epoch.add(const Duration(minutes: 2)),
          isSample: true,
        ),
      ],
    );

    final unidentified = InspectionSession(
      id: 'ses-sample-2',
      title: 'Unidentified object',
      createdAt: _epoch.subtract(const Duration(days: 2)),
      updatedAt: _epoch.subtract(const Duration(days: 2, minutes: 51)),
      saveState: SaveState.memoryOnly,
      revisionStatus: RevisionStatus.unknown,
      isSample: true,
      evidence: [
        EvidenceItem(
          id: 'ev-3',
          sessionId: 'ses-sample-2',
          kind: EvidenceKind.userConfirmed,
          summary: 'Cast housing, roughly 180 mm across, no visible markings.',
          createdAt: _epoch.subtract(const Duration(days: 2, minutes: 55)),
          limitations:
              'Nothing in the library matches this. It stays unidentified.',
          isSample: true,
        ),
      ],
    );

    return [identified, unidentified];
  }
}
