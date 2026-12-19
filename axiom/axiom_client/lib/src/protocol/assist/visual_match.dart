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

abstract class VisualMatch
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  VisualMatch._({
    required this.title,
    required this.url,
    required this.source,
  });

  factory VisualMatch({
    required String title,
    required String url,
    required String source,
  }) = _VisualMatchImpl;

  factory VisualMatch.fromJson(Map<String, dynamic> jsonSerialization) {
    return VisualMatch(
      title: jsonSerialization['title'] as String,
      url: jsonSerialization['url'] as String,
      source: jsonSerialization['source'] as String,
    );
  }

  String title;

  String url;

  String source;

  /// Returns a shallow copy of this [VisualMatch]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  VisualMatch copyWith({
    String? title,
    String? url,
    String? source,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VisualMatch',
      'title': title,
      'url': url,
      'source': source,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'VisualMatch',
      'title': title,
      'url': url,
      'source': source,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _VisualMatchImpl extends VisualMatch {
  _VisualMatchImpl({
    required String title,
    required String url,
    required String source,
  }) : super._(
         title: title,
         url: url,
         source: source,
       );

  /// Returns a shallow copy of this [VisualMatch]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  VisualMatch copyWith({
    String? title,
    String? url,
    String? source,
  }) {
    return VisualMatch(
      title: title ?? this.title,
      url: url ?? this.url,
      source: source ?? this.source,
    );
  }
}
