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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

/// A registered equipment unit, found through the QR label on it.
abstract class EquipmentRecord
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  EquipmentRecord._({
    this.id,
    required this.labelCode,
    required this.name,
    required this.referenceId,
    this.revision,
    this.serial,
    required this.source,
    required this.isDemo,
  });

  factory EquipmentRecord({
    int? id,
    required String labelCode,
    required String name,
    required String referenceId,
    String? revision,
    String? serial,
    required String source,
    required bool isDemo,
  }) = _EquipmentRecordImpl;

  factory EquipmentRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return EquipmentRecord(
      id: jsonSerialization['id'] as int?,
      labelCode: jsonSerialization['labelCode'] as String,
      name: jsonSerialization['name'] as String,
      referenceId: jsonSerialization['referenceId'] as String,
      revision: jsonSerialization['revision'] as String?,
      serial: jsonSerialization['serial'] as String?,
      source: jsonSerialization['source'] as String,
      isDemo: _is.BoolJsonExtension.fromJson(jsonSerialization['isDemo']),
    );
  }

  static final t = EquipmentRecordTable();

  static const db = EquipmentRecordRepository._();

  @override
  int? id;

  /// The exact payload of the unit's QR label.
  String labelCode;

  String name;

  /// The library reference this unit is an instance of.
  String referenceId;

  String? revision;

  String? serial;

  String source;

  bool isDemo;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [EquipmentRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  EquipmentRecord copyWith({
    int? id,
    String? labelCode,
    String? name,
    String? referenceId,
    String? revision,
    String? serial,
    String? source,
    bool? isDemo,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EquipmentRecord',
      if (id != null) 'id': id,
      'labelCode': labelCode,
      'name': name,
      'referenceId': referenceId,
      if (revision != null) 'revision': revision,
      if (serial != null) 'serial': serial,
      'source': source,
      'isDemo': isDemo,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EquipmentRecord',
      if (id != null) 'id': id,
      'labelCode': labelCode,
      'name': name,
      'referenceId': referenceId,
      if (revision != null) 'revision': revision,
      if (serial != null) 'serial': serial,
      'source': source,
      'isDemo': isDemo,
    };
  }

  static EquipmentRecordInclude include() {
    return EquipmentRecordInclude._();
  }

  static EquipmentRecordIncludeList includeList({
    _is.WhereExpressionBuilder<EquipmentRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EquipmentRecordTable>? orderBy,
    _is.OrderByListBuilder<EquipmentRecordTable>? orderByList,
    EquipmentRecordInclude? include,
  }) {
    return EquipmentRecordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EquipmentRecord.t),
      orderByList: orderByList?.call(EquipmentRecord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EquipmentRecordImpl extends EquipmentRecord {
  _EquipmentRecordImpl({
    int? id,
    required String labelCode,
    required String name,
    required String referenceId,
    String? revision,
    String? serial,
    required String source,
    required bool isDemo,
  }) : super._(
         id: id,
         labelCode: labelCode,
         name: name,
         referenceId: referenceId,
         revision: revision,
         serial: serial,
         source: source,
         isDemo: isDemo,
       );

  /// Returns a shallow copy of this [EquipmentRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  EquipmentRecord copyWith({
    Object? id = _Undefined,
    String? labelCode,
    String? name,
    String? referenceId,
    Object? revision = _Undefined,
    Object? serial = _Undefined,
    String? source,
    bool? isDemo,
  }) {
    return EquipmentRecord(
      id: id is int? ? id : this.id,
      labelCode: labelCode ?? this.labelCode,
      name: name ?? this.name,
      referenceId: referenceId ?? this.referenceId,
      revision: revision is String? ? revision : this.revision,
      serial: serial is String? ? serial : this.serial,
      source: source ?? this.source,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}

class EquipmentRecordUpdateTable extends _is.UpdateTable<EquipmentRecordTable> {
  EquipmentRecordUpdateTable(super.table);

  _is.ColumnValue<String, String> labelCode(String value) => _is.ColumnValue(
    table.labelCode,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> referenceId(String value) => _is.ColumnValue(
    table.referenceId,
    value,
  );

  _is.ColumnValue<String, String> revision(String? value) => _is.ColumnValue(
    table.revision,
    value,
  );

  _is.ColumnValue<String, String> serial(String? value) => _is.ColumnValue(
    table.serial,
    value,
  );

  _is.ColumnValue<String, String> source(String value) => _is.ColumnValue(
    table.source,
    value,
  );

  _is.ColumnValue<bool, bool> isDemo(bool value) => _is.ColumnValue(
    table.isDemo,
    value,
  );
}

class EquipmentRecordTable extends _is.Table<int?> {
  EquipmentRecordTable({super.tableRelation})
    : super(tableName: 'axiom_equipment') {
    updateTable = EquipmentRecordUpdateTable(this);
    labelCode = _is.ColumnString(
      'labelCode',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    referenceId = _is.ColumnString(
      'referenceId',
      this,
    );
    revision = _is.ColumnString(
      'revision',
      this,
    );
    serial = _is.ColumnString(
      'serial',
      this,
    );
    source = _is.ColumnString(
      'source',
      this,
    );
    isDemo = _is.ColumnBool(
      'isDemo',
      this,
    );
  }

  late final EquipmentRecordUpdateTable updateTable;

  /// The exact payload of the unit's QR label.
  late final _is.ColumnString labelCode;

  late final _is.ColumnString name;

  /// The library reference this unit is an instance of.
  late final _is.ColumnString referenceId;

  late final _is.ColumnString revision;

  late final _is.ColumnString serial;

  late final _is.ColumnString source;

  late final _is.ColumnBool isDemo;

  @override
  List<_is.Column> get columns => [
    id,
    labelCode,
    name,
    referenceId,
    revision,
    serial,
    source,
    isDemo,
  ];
}

class EquipmentRecordInclude extends _is.IncludeObject {
  EquipmentRecordInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => EquipmentRecord.t;
}

class EquipmentRecordIncludeList extends _is.IncludeList {
  EquipmentRecordIncludeList._({
    _is.WhereExpressionBuilder<EquipmentRecordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(EquipmentRecord.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => EquipmentRecord.t;
}

class EquipmentRecordRepository {
  const EquipmentRecordRepository._();

  /// Returns a list of [EquipmentRecord]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<EquipmentRecord>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EquipmentRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EquipmentRecordTable>? orderBy,
    _is.OrderByListBuilder<EquipmentRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<EquipmentRecord>(
      where: where?.call(EquipmentRecord.t),
      orderBy: orderBy?.call(EquipmentRecord.t),
      orderByList: orderByList?.call(EquipmentRecord.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [EquipmentRecord]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `EquipmentRecord.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<EquipmentRecord>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EquipmentRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EquipmentRecordTable>? orderBy,
    _is.OrderByListBuilder<EquipmentRecordTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<EquipmentRecord>(
      where: where?.call(EquipmentRecord.t),
      orderBy: orderBy?.call(EquipmentRecord.t),
      orderByList: orderByList?.call(EquipmentRecord.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [EquipmentRecord] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<EquipmentRecord?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EquipmentRecordTable>? where,
    int? offset,
    _is.OrderByBuilder<EquipmentRecordTable>? orderBy,
    _is.OrderByListBuilder<EquipmentRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<EquipmentRecord>(
      where: where?.call(EquipmentRecord.t),
      orderBy: orderBy?.call(EquipmentRecord.t),
      orderByList: orderByList?.call(EquipmentRecord.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [EquipmentRecord] by its [id] or null if no such row exists.
  Future<EquipmentRecord?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<EquipmentRecord>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [EquipmentRecord]s in the list and returns the inserted rows.
  ///
  /// The returned [EquipmentRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EquipmentRecord>> insert(
    _is.DatabaseSession session,
    List<EquipmentRecord> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<EquipmentRecord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [EquipmentRecord] and returns the inserted row.
  ///
  /// The returned [EquipmentRecord] will have its `id` field set.
  Future<EquipmentRecord> insertRow(
    _is.DatabaseSession session,
    EquipmentRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<EquipmentRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [EquipmentRecord]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [EquipmentRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EquipmentRecord>> upsert(
    _is.DatabaseSession session,
    List<EquipmentRecord> rows, {
    required _is.ColumnSelections<EquipmentRecordTable> conflictColumns,
    _is.ColumnSelections<EquipmentRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<EquipmentRecordTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<EquipmentRecord>(
      rows,
      conflictColumns: conflictColumns(EquipmentRecord.t),
      updateColumns: updateColumns?.call(EquipmentRecord.t),
      updateWhere: updateWhere?.call(EquipmentRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [EquipmentRecord] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [EquipmentRecord] will have its `id` field set.
  Future<EquipmentRecord?> upsertRow(
    _is.DatabaseSession session,
    EquipmentRecord row, {
    required _is.ColumnSelections<EquipmentRecordTable> conflictColumns,
    _is.ColumnSelections<EquipmentRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<EquipmentRecordTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<EquipmentRecord>(
      row,
      conflictColumns: conflictColumns(EquipmentRecord.t),
      updateColumns: updateColumns?.call(EquipmentRecord.t),
      updateWhere: updateWhere?.call(EquipmentRecord.t),
      transaction: transaction,
    );
  }

  /// Updates all [EquipmentRecord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EquipmentRecord>> update(
    _is.DatabaseSession session,
    List<EquipmentRecord> rows, {
    _is.ColumnSelections<EquipmentRecordTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<EquipmentRecord>(
      rows,
      columns: columns?.call(EquipmentRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [EquipmentRecord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<EquipmentRecord> updateRow(
    _is.DatabaseSession session,
    EquipmentRecord row, {
    _is.ColumnSelections<EquipmentRecordTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<EquipmentRecord>(
      row,
      columns: columns?.call(EquipmentRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [EquipmentRecord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<EquipmentRecord?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<EquipmentRecordUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<EquipmentRecord>(
      id,
      columnValues: columnValues(EquipmentRecord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [EquipmentRecord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EquipmentRecord>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<EquipmentRecordUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<EquipmentRecordTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<EquipmentRecordTable>? orderBy,
    _is.OrderByListBuilder<EquipmentRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<EquipmentRecord>(
      columnValues: columnValues(EquipmentRecord.t.updateTable),
      where: where(EquipmentRecord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(EquipmentRecord.t),
      orderByList: orderByList?.call(EquipmentRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [EquipmentRecord]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EquipmentRecord>> delete(
    _is.DatabaseSession session,
    List<EquipmentRecord> rows, {
    _is.OrderByBuilder<EquipmentRecordTable>? orderBy,
    _is.OrderByListBuilder<EquipmentRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<EquipmentRecord>(
      rows,
      orderBy: orderBy?.call(EquipmentRecord.t),
      orderByList: orderByList?.call(EquipmentRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [EquipmentRecord].
  Future<EquipmentRecord> deleteRow(
    _is.DatabaseSession session,
    EquipmentRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<EquipmentRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<EquipmentRecord>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<EquipmentRecordTable> where,
    _is.OrderByBuilder<EquipmentRecordTable>? orderBy,
    _is.OrderByListBuilder<EquipmentRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<EquipmentRecord>(
      where: where(EquipmentRecord.t),
      orderBy: orderBy?.call(EquipmentRecord.t),
      orderByList: orderByList?.call(EquipmentRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<EquipmentRecordTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<EquipmentRecord>(
      where: where?.call(EquipmentRecord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [EquipmentRecord] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<EquipmentRecordTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<EquipmentRecord>(
      where: where(EquipmentRecord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
