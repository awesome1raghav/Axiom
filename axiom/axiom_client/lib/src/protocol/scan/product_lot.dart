/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// One registered batch of a product. A GTIN can have many lots.
abstract class ProductLot
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ProductLot._({
    this.id,
    required this.gtin,
    required this.lotCode,
    this.expiryDate,
    this.bestBeforeDate,
    required this.source,
    required this.isDemo,
  });

  factory ProductLot({
    int? id,
    required String gtin,
    required String lotCode,
    String? expiryDate,
    String? bestBeforeDate,
    required String source,
    required bool isDemo,
  }) = _ProductLotImpl;

  factory ProductLot.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProductLot(
      id: jsonSerialization['id'] as int?,
      gtin: jsonSerialization['gtin'] as String,
      lotCode: jsonSerialization['lotCode'] as String,
      expiryDate: jsonSerialization['expiryDate'] as String?,
      bestBeforeDate: jsonSerialization['bestBeforeDate'] as String?,
      source: jsonSerialization['source'] as String,
      isDemo: _isc.BoolJsonExtension.fromJson(jsonSerialization['isDemo']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// The product's 14-digit GTIN, leading zeros kept.
  String gtin;

  String lotCode;

  /// Date-only, YYYY-MM-DD, as printed. Null when not registered.
  String? expiryDate;

  String? bestBeforeDate;

  String source;

  bool isDemo;

  /// Returns a shallow copy of this [ProductLot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ProductLot copyWith({
    int? id,
    String? gtin,
    String? lotCode,
    String? expiryDate,
    String? bestBeforeDate,
    String? source,
    bool? isDemo,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProductLot',
      if (id != null) 'id': id,
      'gtin': gtin,
      'lotCode': lotCode,
      if (expiryDate != null) 'expiryDate': expiryDate,
      if (bestBeforeDate != null) 'bestBeforeDate': bestBeforeDate,
      'source': source,
      'isDemo': isDemo,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProductLot',
      if (id != null) 'id': id,
      'gtin': gtin,
      'lotCode': lotCode,
      if (expiryDate != null) 'expiryDate': expiryDate,
      if (bestBeforeDate != null) 'bestBeforeDate': bestBeforeDate,
      'source': source,
      'isDemo': isDemo,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductLotImpl extends ProductLot {
  _ProductLotImpl({
    int? id,
    required String gtin,
    required String lotCode,
    String? expiryDate,
    String? bestBeforeDate,
    required String source,
    required bool isDemo,
  }) : super._(
         id: id,
         gtin: gtin,
         lotCode: lotCode,
         expiryDate: expiryDate,
         bestBeforeDate: bestBeforeDate,
         source: source,
         isDemo: isDemo,
       );

  /// Returns a shallow copy of this [ProductLot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ProductLot copyWith({
    Object? id = _Undefined,
    String? gtin,
    String? lotCode,
    Object? expiryDate = _Undefined,
    Object? bestBeforeDate = _Undefined,
    String? source,
    bool? isDemo,
  }) {
    return ProductLot(
      id: id is int? ? id : this.id,
      gtin: gtin ?? this.gtin,
      lotCode: lotCode ?? this.lotCode,
      expiryDate: expiryDate is String? ? expiryDate : this.expiryDate,
      bestBeforeDate: bestBeforeDate is String?
          ? bestBeforeDate
          : this.bestBeforeDate,
      source: source ?? this.source,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}
