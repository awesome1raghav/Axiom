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

abstract class CatalogSource
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CatalogSource._({
    required this.id,
    required this.title,
    required this.status,
    this.url,
    this.assetPath,
    this.revision,
    this.license,
    required this.isSample,
  });

  factory CatalogSource({
    required String id,
    required String title,
    required String status,
    String? url,
    String? assetPath,
    String? revision,
    String? license,
    required bool isSample,
  }) = _CatalogSourceImpl;

  factory CatalogSource.fromJson(Map<String, dynamic> jsonSerialization) {
    return CatalogSource(
      id: jsonSerialization['id'] as String,
      title: jsonSerialization['title'] as String,
      status: jsonSerialization['status'] as String,
      url: jsonSerialization['url'] as String?,
      assetPath: jsonSerialization['assetPath'] as String?,
      revision: jsonSerialization['revision'] as String?,
      license: jsonSerialization['license'] as String?,
      isSample: _isc.BoolJsonExtension.fromJson(jsonSerialization['isSample']),
    );
  }

  String id;

  String title;

  String status;

  String? url;

  String? assetPath;

  String? revision;

  String? license;

  bool isSample;

  /// Returns a shallow copy of this [CatalogSource]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CatalogSource copyWith({
    String? id,
    String? title,
    String? status,
    String? url,
    String? assetPath,
    String? revision,
    String? license,
    bool? isSample,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CatalogSource',
      'id': id,
      'title': title,
      'status': status,
      if (url != null) 'url': url,
      if (assetPath != null) 'assetPath': assetPath,
      if (revision != null) 'revision': revision,
      if (license != null) 'license': license,
      'isSample': isSample,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CatalogSource',
      'id': id,
      'title': title,
      'status': status,
      if (url != null) 'url': url,
      if (assetPath != null) 'assetPath': assetPath,
      if (revision != null) 'revision': revision,
      if (license != null) 'license': license,
      'isSample': isSample,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CatalogSourceImpl extends CatalogSource {
  _CatalogSourceImpl({
    required String id,
    required String title,
    required String status,
    String? url,
    String? assetPath,
    String? revision,
    String? license,
    required bool isSample,
  }) : super._(
         id: id,
         title: title,
         status: status,
         url: url,
         assetPath: assetPath,
         revision: revision,
         license: license,
         isSample: isSample,
       );

  /// Returns a shallow copy of this [CatalogSource]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CatalogSource copyWith({
    String? id,
    String? title,
    String? status,
    Object? url = _Undefined,
    Object? assetPath = _Undefined,
    Object? revision = _Undefined,
    Object? license = _Undefined,
    bool? isSample,
  }) {
    return CatalogSource(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
      url: url is String? ? url : this.url,
      assetPath: assetPath is String? ? assetPath : this.assetPath,
      revision: revision is String? ? revision : this.revision,
      license: license is String? ? license : this.license,
      isSample: isSample ?? this.isSample,
    );
  }
}
