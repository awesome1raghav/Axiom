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

abstract class ProviderConnections
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ProviderConnections._({
    required this.providers,
    required this.textProvider,
    required this.vaultReady,
  });

  factory ProviderConnections({
    required List<String> providers,
    required String textProvider,
    required bool vaultReady,
  }) = _ProviderConnectionsImpl;

  factory ProviderConnections.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProviderConnections(
      providers: _igkz5b3x.Protocol().deserialize<List<String>>(
        jsonSerialization['providers'],
      ),
      textProvider: jsonSerialization['textProvider'] as String,
      vaultReady: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['vaultReady'],
      ),
    );
  }

  List<String> providers;

  String textProvider;

  bool vaultReady;

  /// Returns a shallow copy of this [ProviderConnections]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ProviderConnections copyWith({
    List<String>? providers,
    String? textProvider,
    bool? vaultReady,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProviderConnections',
      'providers': providers.toJson(),
      'textProvider': textProvider,
      'vaultReady': vaultReady,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProviderConnections',
      'providers': providers.toJson(),
      'textProvider': textProvider,
      'vaultReady': vaultReady,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ProviderConnectionsImpl extends ProviderConnections {
  _ProviderConnectionsImpl({
    required List<String> providers,
    required String textProvider,
    required bool vaultReady,
  }) : super._(
         providers: providers,
         textProvider: textProvider,
         vaultReady: vaultReady,
       );

  /// Returns a shallow copy of this [ProviderConnections]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ProviderConnections copyWith({
    List<String>? providers,
    String? textProvider,
    bool? vaultReady,
  }) {
    return ProviderConnections(
      providers: providers ?? this.providers.map((e0) => e0).toList(),
      textProvider: textProvider ?? this.textProvider,
      vaultReady: vaultReady ?? this.vaultReady,
    );
  }
}
