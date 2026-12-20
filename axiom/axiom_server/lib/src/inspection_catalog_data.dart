import 'generated/protocol.dart';

/// Public training fixtures. All catalog records are illustrative.
abstract final class InspectionCatalogData {
  // ---------------------------------------------------------------- sources

  static final CatalogSource assemblyDrawing = CatalogSource(
    id: 'src-ta1-assembly',
    title: 'Training Assembly TA-1 — assembly drawing (sample)',
    status: 'unverified',
    revision: 'A',
    isSample: true,
  );

  static final CatalogSource serviceNote = CatalogSource(
    id: 'src-ta1-service',
    title: 'TA-1 bearing block service note (sample)',
    status: 'unverified',
    revision: 'A',
    isSample: true,
  );

  static final CatalogSource revisionBChangeList = CatalogSource(
    id: 'src-ta2-changes',
    title: 'TA-1 to TA-2 change list (not bundled)',
    status: 'missing',
    isSample: true,
  );

  static final CatalogSource breadboardSheet = CatalogSource(
    id: 'src-bb-sheet',
    title: 'Teaching breadboard layout sheet (not bundled)',
    status: 'missing',
    isSample: true,
  );

  static final List<CatalogSource> sources = [
    assemblyDrawing,
    serviceNote,
    revisionBChangeList,
    breadboardSheet,
  ];

  // ------------------------------------------------------------- components

  static final List<CatalogComponent> _ta1Components = [
    CatalogComponent(
      id: 'cmp-ta1-housing',
      referenceId: 'ref-ta1',
      modelNodeName: 'cmp-ta1-housing',
      name: 'Housing',
      description:
          'Open frame that carries the shaft supports. Unpowered on this '
          'training assembly.',
      relations: [
        CatalogRelation(kind: 'contains', componentId: 'cmp-ta1-shaft'),
        CatalogRelation(kind: 'contains', componentId: 'cmp-ta1-bearing'),
      ],
      sourceIds: ['src-ta1-assembly'],
    ),
    CatalogComponent(
      id: 'cmp-ta1-shaft',
      referenceId: 'ref-ta1',
      modelNodeName: 'cmp-ta1-shaft',
      name: 'Drive shaft',
      description: 'Hand-turned shaft, 12 mm, running between two supports.',
      relations: [
        CatalogRelation(kind: 'partOf', componentId: 'cmp-ta1-housing'),
        CatalogRelation(kind: 'connectsTo', componentId: 'cmp-ta1-coupling'),
      ],
      sourceIds: ['src-ta1-assembly'],
    ),
    CatalogComponent(
      id: 'cmp-ta1-bearing',
      referenceId: 'ref-ta1',
      modelNodeName: 'cmp-ta1-bearing',
      name: 'Bearing block',
      description: 'Split block holding the shaft at the drive end.',
      relations: [
        CatalogRelation(kind: 'partOf', componentId: 'cmp-ta1-housing'),
        CatalogRelation(kind: 'adjacentTo', componentId: 'cmp-ta1-shaft'),
      ],
      sourceIds: ['src-ta1-assembly', 'src-ta1-service'],
    ),
    CatalogComponent(
      id: 'cmp-ta1-coupling',
      referenceId: 'ref-ta1',
      modelNodeName: 'cmp-ta1-coupling',
      name: 'Coupling',
      description: 'Jaw coupling at the free end. Removed on some units.',
      relations: [
        CatalogRelation(kind: 'connectsTo', componentId: 'cmp-ta1-shaft'),
      ],
      sourceIds: ['src-ta1-assembly'],
    ),
    CatalogComponent(
      id: 'cmp-ta1-sensor-mount',
      referenceId: 'ref-ta1',
      modelNodeName: 'cmp-ta1-sensor-mount',
      name: 'Sensor mount',
      description:
          'Bracket for an optional sensor. Nothing is fitted on the sample.',
      relations: [
        CatalogRelation(kind: 'partOf', componentId: 'cmp-ta1-housing'),
      ],
    ),
  ];

  static final List<CatalogComponent> _ta2Components = [
    CatalogComponent(
      id: 'cmp-ta2-housing',
      referenceId: 'ref-ta2',
      name: 'Housing (revision B)',
      description: 'As TA-1, with a taller bearing seat.',
      sourceIds: ['src-ta2-changes'],
    ),
    CatalogComponent(
      id: 'cmp-ta2-bearing',
      referenceId: 'ref-ta2',
      name: 'Bearing block (revision B)',
      description:
          'Different bore to TA-1. This is the difference that makes '
          'confirming the revision matter.',
      sourceIds: ['src-ta2-changes'],
    ),
  ];

  static final List<CatalogComponent> components = [
    ..._ta1Components,
    ..._ta2Components,
  ];

  // ------------------------------------------------------------- references

  static final CatalogReference trainingAssemblyOne = CatalogReference(
    id: 'ref-ta1',
    name: 'Training Assembly TA-1 (sample)',
    availability: 'complete',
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

  static final CatalogReference trainingAssemblyTwo = CatalogReference(
    id: 'ref-ta2',
    name: 'Training Assembly TA-2 (sample)',
    availability: 'sourceMissing',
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

  static final CatalogReference breadboardTrainer = CatalogReference(
    id: 'ref-bb1',
    name: 'Teaching breadboard (sample)',
    availability: 'unavailable',
    summary:
        'Listed so the library has an entry that cannot be opened. Nothing '
        'is bundled for it: no imagery, no components, no documentation.',
    category: 'Electronics',
    isSample: true,
  );

  static final List<CatalogReference> references = [
    trainingAssemblyOne,
    trainingAssemblyTwo,
    breadboardTrainer,
  ];

  // ------------------------------------------------------------------ guide

  static final CatalogGuide bearingGuide = CatalogGuide(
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
      CatalogStep(
        id: 'step-1',
        instruction: 'Confirm the shaft turns freely by hand.',
        componentId: 'cmp-ta1-shaft',
        checkpoint: 'Did the shaft turn without catching?',
      ),
      CatalogStep(
        id: 'step-2',
        instruction: 'Look at the split line of the bearing block.',
        componentId: 'cmp-ta1-bearing',
        checkpoint: 'Is the split line even along its length?',
        limitation:
            'Wear inside the block cannot be seen from outside. This step '
            'cannot tell you the bearing is sound.',
      ),
      CatalogStep(
        id: 'step-3',
        instruction: 'Record what you saw, in your own words.',
        checkpoint: 'Added to the session?',
      ),
    ],
  );

  static final List<CatalogGuide> guides = [bearingGuide];
}
