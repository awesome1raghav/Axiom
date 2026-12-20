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
import 'package:axiom_client/src/protocol/protocol.dart' as _igkz5b3x;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../voice/lot_expiry_entry.dart' as _iuevklk6;

/// Which stored lot expires first, worked out by the server from stored
/// records. The voice reads [statement]; it never computes dates itself.
abstract class LotExpiryAnswer
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LotExpiryAnswer._({
    this.gtin,
    this.productName,
    required this.isDemoProduct,
    required this.basis,
    required this.entries,
    required this.issues,
    required this.statement,
  });

  factory LotExpiryAnswer({
    String? gtin,
    String? productName,
    required bool isDemoProduct,
    required String basis,
    required List<_iuevklk6.LotExpiryEntry> entries,
    required List<String> issues,
    required String statement,
  }) = _LotExpiryAnswerImpl;

  factory LotExpiryAnswer.fromJson(Map<String, dynamic> jsonSerialization) {
    return LotExpiryAnswer(
      gtin: jsonSerialization['gtin'] as String?,
      productName: jsonSerialization['productName'] as String?,
      isDemoProduct: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isDemoProduct'],
      ),
      basis: jsonSerialization['basis'] as String,
      entries: _igkz5b3x.Protocol().deserialize<List<_iuevklk6.LotExpiryEntry>>(
        jsonSerialization['entries'],
      ),
      issues: _igkz5b3x.Protocol().deserialize<List<String>>(
        jsonSerialization['issues'],
      ),
      statement: jsonSerialization['statement'] as String,
    );
  }

  String? gtin;

  String? productName;

  bool isDemoProduct;

  /// requested, last_scan or none.
  String basis;

  List<_iuevklk6.LotExpiryEntry> entries;

  List<String> issues;

  /// The exact sentence to show and speak.
  String statement;

  /// Returns a shallow copy of this [LotExpiryAnswer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LotExpiryAnswer copyWith({
    String? gtin,
    String? productName,
    bool? isDemoProduct,
    String? basis,
    List<_iuevklk6.LotExpiryEntry>? entries,
    List<String>? issues,
    String? statement,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LotExpiryAnswer',
      if (gtin != null) 'gtin': gtin,
      if (productName != null) 'productName': productName,
      'isDemoProduct': isDemoProduct,
      'basis': basis,
      'entries': entries.toJson(valueToJson: (v) => v.toJson()),
      'issues': issues.toJson(),
      'statement': statement,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LotExpiryAnswer',
      if (gtin != null) 'gtin': gtin,
      if (productName != null) 'productName': productName,
      'isDemoProduct': isDemoProduct,
      'basis': basis,
      'entries': entries.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'issues': issues.toJson(),
      'statement': statement,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LotExpiryAnswerImpl extends LotExpiryAnswer {
  _LotExpiryAnswerImpl({
    String? gtin,
    String? productName,
    required bool isDemoProduct,
    required String basis,
    required List<_iuevklk6.LotExpiryEntry> entries,
    required List<String> issues,
    required String statement,
  }) : super._(
         gtin: gtin,
         productName: productName,
         isDemoProduct: isDemoProduct,
         basis: basis,
         entries: entries,
         issues: issues,
         statement: statement,
       );

  /// Returns a shallow copy of this [LotExpiryAnswer]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LotExpiryAnswer copyWith({
    Object? gtin = _Undefined,
    Object? productName = _Undefined,
    bool? isDemoProduct,
    String? basis,
    List<_iuevklk6.LotExpiryEntry>? entries,
    List<String>? issues,
    String? statement,
  }) {
    return LotExpiryAnswer(
      gtin: gtin is String? ? gtin : this.gtin,
      productName: productName is String? ? productName : this.productName,
      isDemoProduct: isDemoProduct ?? this.isDemoProduct,
      basis: basis ?? this.basis,
      entries: entries ?? this.entries.map((e0) => e0.copyWith()).toList(),
      issues: issues ?? this.issues.map((e0) => e0).toList(),
      statement: statement ?? this.statement,
    );
  }
}
