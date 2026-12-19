import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Clearly labelled demonstration records. These identifiers are synthetic
/// fixtures in this registry; their prefix does not guarantee global uniqueness.
class DemoRegistry {
  static const source = 'AXIOM demo registry (not a real product record)';
  static const productGtin = '02001234000017';
  static const equipmentLabel = 'AXIOM:EQ:TA1-DEMO-001';

  static ScanProduct get product => ScanProduct(
    gtin: productGtin,
    name: 'Demo coolant concentrate, 1 L (sample)',
    brand: 'AXIOM demo',
    category: 'Consumable',
    source: source,
    isDemo: true,
  );

  static List<ProductLot> get lots => [
    ProductLot(
      gtin: productGtin,
      lotCode: 'DEMO-A1',
      expiryDate: '2027-03-31',
      source: source,
      isDemo: true,
    ),
    ProductLot(
      gtin: productGtin,
      lotCode: 'DEMO-B2',
      expiryDate: '2027-09-30',
      source: source,
      isDemo: true,
    ),
  ];

  static EquipmentRecord get equipment => EquipmentRecord(
    labelCode: equipmentLabel,
    name: 'Training Assembly TA-1, demo unit 001',
    referenceId: 'ref-ta1',
    revision: 'Rev B (demo record)',
    serial: 'DEMO-001',
    source: source,
    isDemo: true,
  );

  /// Inserts any demo record that is missing. Safe to call repeatedly and
  /// concurrently: unique indexes decide, and a lost race is ignored.
  static Future<void> ensure(Session session) async {
    final present = await ScanProduct.db.findFirstRow(
      session,
      where: (row) => row.gtin.equals(productGtin),
    );
    final equipmentPresent = await EquipmentRecord.db.findFirstRow(
      session,
      where: (row) => row.labelCode.equals(equipmentLabel),
    );
    if (present != null && equipmentPresent != null) {
      final count = await ProductLot.db.count(
        session,
        where: (row) => row.gtin.equals(productGtin),
      );
      if (count >= lots.length) return;
    }
    Future<void> quietly(Future<void> Function() insert) async {
      try {
        await insert();
      } on DatabaseUniqueViolationException {
        // Another request seeded it first.
      }
    }

    if (present == null) {
      await quietly(() => ScanProduct.db.insertRow(session, product));
    }
    for (final lot in lots) {
      final existing = await ProductLot.db.findFirstRow(
        session,
        where: (row) =>
            row.gtin.equals(lot.gtin) & row.lotCode.equals(lot.lotCode),
      );
      if (existing == null) {
        await quietly(() => ProductLot.db.insertRow(session, lot));
      }
    }
    if (equipmentPresent == null) {
      await quietly(() => EquipmentRecord.db.insertRow(session, equipment));
    }
  }
}
