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

/// One date read from printed text, with how sure the reading is.
abstract class DateCandidate
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DateCandidate._({
    required this.text,
    required this.kind,
    required this.precision,
    this.value,
    required this.alternatives,
    required this.note,
  });

  factory DateCandidate({
    required String text,
    required String kind,
    required String precision,
    String? value,
    required List<String> alternatives,
    required String note,
  }) = _DateCandidateImpl;

  factory DateCandidate.fromJson(Map<String, dynamic> jsonSerialization) {
    return DateCandidate(
      text: jsonSerialization['text'] as String,
      kind: jsonSerialization['kind'] as String,
      precision: jsonSerialization['precision'] as String,
      value: jsonSerialization['value'] as String?,
      alternatives: _igkz5b3x.Protocol().deserialize<List<String>>(
        jsonSerialization['alternatives'],
      ),
      note: jsonSerialization['note'] as String,
    );
  }

  /// The exact text this was read from.
  String text;

  /// expiry, use_by, best_before, manufactured or unknown.
  String kind;

  /// day or month.
  String precision;

  /// YYYY-MM-DD or YYYY-MM. Null when the text is ambiguous.
  String? value;

  /// Every valid reading of ambiguous text, such as 03/04 vs 04/03.
  List<String> alternatives;

  String note;

  /// Returns a shallow copy of this [DateCandidate]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DateCandidate copyWith({
    String? text,
    String? kind,
    String? precision,
    String? value,
    List<String>? alternatives,
    String? note,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DateCandidate',
      'text': text,
      'kind': kind,
      'precision': precision,
      if (value != null) 'value': value,
      'alternatives': alternatives.toJson(),
      'note': note,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DateCandidate',
      'text': text,
      'kind': kind,
      'precision': precision,
      if (value != null) 'value': value,
      'alternatives': alternatives.toJson(),
      'note': note,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DateCandidateImpl extends DateCandidate {
  _DateCandidateImpl({
    required String text,
    required String kind,
    required String precision,
    String? value,
    required List<String> alternatives,
    required String note,
  }) : super._(
         text: text,
         kind: kind,
         precision: precision,
         value: value,
         alternatives: alternatives,
         note: note,
       );

  /// Returns a shallow copy of this [DateCandidate]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DateCandidate copyWith({
    String? text,
    String? kind,
    String? precision,
    Object? value = _Undefined,
    List<String>? alternatives,
    String? note,
  }) {
    return DateCandidate(
      text: text ?? this.text,
      kind: kind ?? this.kind,
      precision: precision ?? this.precision,
      value: value is String? ? value : this.value,
      alternatives: alternatives ?? this.alternatives.map((e0) => e0).toList(),
      note: note ?? this.note,
    );
  }
}
