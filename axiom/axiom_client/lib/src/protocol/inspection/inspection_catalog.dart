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
import '../inspection/catalog_component.dart' as _ippnvyrv;
import '../inspection/catalog_guide.dart' as _ipiyljhq;
import '../inspection/catalog_reference.dart' as _ifxsrsz0;
import '../inspection/catalog_source.dart' as _id030fi8;

abstract class InspectionCatalog
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InspectionCatalog._({
    required this.references,
    required this.components,
    required this.sources,
    required this.guides,
  });

  factory InspectionCatalog({
    required List<_ifxsrsz0.CatalogReference> references,
    required List<_ippnvyrv.CatalogComponent> components,
    required List<_id030fi8.CatalogSource> sources,
    required List<_ipiyljhq.CatalogGuide> guides,
  }) = _InspectionCatalogImpl;

  factory InspectionCatalog.fromJson(Map<String, dynamic> jsonSerialization) {
    return InspectionCatalog(
      references: _igkz5b3x.Protocol()
          .deserialize<List<_ifxsrsz0.CatalogReference>>(
            jsonSerialization['references'],
          ),
      components: _igkz5b3x.Protocol()
          .deserialize<List<_ippnvyrv.CatalogComponent>>(
            jsonSerialization['components'],
          ),
      sources: _igkz5b3x.Protocol().deserialize<List<_id030fi8.CatalogSource>>(
        jsonSerialization['sources'],
      ),
      guides: _igkz5b3x.Protocol().deserialize<List<_ipiyljhq.CatalogGuide>>(
        jsonSerialization['guides'],
      ),
    );
  }

  List<_ifxsrsz0.CatalogReference> references;

  List<_ippnvyrv.CatalogComponent> components;

  List<_id030fi8.CatalogSource> sources;

  List<_ipiyljhq.CatalogGuide> guides;

  /// Returns a shallow copy of this [InspectionCatalog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InspectionCatalog copyWith({
    List<_ifxsrsz0.CatalogReference>? references,
    List<_ippnvyrv.CatalogComponent>? components,
    List<_id030fi8.CatalogSource>? sources,
    List<_ipiyljhq.CatalogGuide>? guides,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InspectionCatalog',
      'references': references.toJson(valueToJson: (v) => v.toJson()),
      'components': components.toJson(valueToJson: (v) => v.toJson()),
      'sources': sources.toJson(valueToJson: (v) => v.toJson()),
      'guides': guides.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InspectionCatalog',
      'references': references.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'components': components.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'sources': sources.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'guides': guides.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _InspectionCatalogImpl extends InspectionCatalog {
  _InspectionCatalogImpl({
    required List<_ifxsrsz0.CatalogReference> references,
    required List<_ippnvyrv.CatalogComponent> components,
    required List<_id030fi8.CatalogSource> sources,
    required List<_ipiyljhq.CatalogGuide> guides,
  }) : super._(
         references: references,
         components: components,
         sources: sources,
         guides: guides,
       );

  /// Returns a shallow copy of this [InspectionCatalog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InspectionCatalog copyWith({
    List<_ifxsrsz0.CatalogReference>? references,
    List<_ippnvyrv.CatalogComponent>? components,
    List<_id030fi8.CatalogSource>? sources,
    List<_ipiyljhq.CatalogGuide>? guides,
  }) {
    return InspectionCatalog(
      references:
          references ?? this.references.map((e0) => e0.copyWith()).toList(),
      components:
          components ?? this.components.map((e0) => e0.copyWith()).toList(),
      sources: sources ?? this.sources.map((e0) => e0.copyWith()).toList(),
      guides: guides ?? this.guides.map((e0) => e0.copyWith()).toList(),
    );
  }
}
