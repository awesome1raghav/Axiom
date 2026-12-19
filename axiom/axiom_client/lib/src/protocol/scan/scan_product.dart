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

/// A product identity: one GTIN, independent of any batch printed on a pack.
abstract class ScanProduct
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ScanProduct._({
    this.id,
    required this.gtin,
    required this.name,
    this.brand,
    required this.category,
    required this.source,
    required this.isDemo,
  });

  factory ScanProduct({
    int? id,
    required String gtin,
    required String name,
    String? brand,
    required String category,
    required String source,
    required bool isDemo,
  }) = _ScanProductImpl;

  factory ScanProduct.fromJson(Map<String, dynamic> jsonSerialization) {
    return ScanProduct(
      id: jsonSerialization['id'] as int?,
      gtin: jsonSerialization['gtin'] as String,
      name: jsonSerialization['name'] as String,
      brand: jsonSerialization['brand'] as String?,
      category: jsonSerialization['category'] as String,
      source: jsonSerialization['source'] as String,
      isDemo: _isc.BoolJsonExtension.fromJson(jsonSerialization['isDemo']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Always stored as 14 digits, leading zeros kept. Never a number.
  String gtin;

  String name;

  String? brand;

  String category;

  /// Where this record came from, for example "AXIOM demo registry".
  String source;

  /// True for clearly labelled demonstration records.
  bool isDemo;

  /// Returns a shallow copy of this [ScanProduct]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ScanProduct copyWith({
    int? id,
    String? gtin,
    String? name,
    String? brand,
    String? category,
    String? source,
    bool? isDemo,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScanProduct',
      if (id != null) 'id': id,
      'gtin': gtin,
      'name': name,
      if (brand != null) 'brand': brand,
      'category': category,
      'source': source,
      'isDemo': isDemo,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScanProduct',
      if (id != null) 'id': id,
      'gtin': gtin,
      'name': name,
      if (brand != null) 'brand': brand,
      'category': category,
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

class _ScanProductImpl extends ScanProduct {
  _ScanProductImpl({
    int? id,
    required String gtin,
    required String name,
    String? brand,
    required String category,
    required String source,
    required bool isDemo,
  }) : super._(
         id: id,
         gtin: gtin,
         name: name,
         brand: brand,
         category: category,
         source: source,
         isDemo: isDemo,
       );

  /// Returns a shallow copy of this [ScanProduct]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ScanProduct copyWith({
    Object? id = _Undefined,
    String? gtin,
    String? name,
    Object? brand = _Undefined,
    String? category,
    String? source,
    bool? isDemo,
  }) {
    return ScanProduct(
      id: id is int? ? id : this.id,
      gtin: gtin ?? this.gtin,
      name: name ?? this.name,
      brand: brand is String? ? brand : this.brand,
      category: category ?? this.category,
      source: source ?? this.source,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}
