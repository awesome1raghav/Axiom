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

abstract class StoredInspection
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  StoredInspection._({
    this.id,
    required this.owner,
    required this.sessionKey,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
    required this.contentJson,
  });

  factory StoredInspection({
    int? id,
    required String owner,
    required String sessionKey,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int version,
    required String contentJson,
  }) = _StoredInspectionImpl;

  factory StoredInspection.fromJson(Map<String, dynamic> jsonSerialization) {
    return StoredInspection(
      id: jsonSerialization['id'] as int?,
      owner: jsonSerialization['owner'] as String,
      sessionKey: jsonSerialization['sessionKey'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
      version: jsonSerialization['version'] as int,
      contentJson: jsonSerialization['contentJson'] as String,
    );
  }

  static final t = StoredInspectionTable();

  static const db = StoredInspectionRepository._();

  @override
  int? id;

  String owner;

  String sessionKey;

  DateTime createdAt;

  DateTime updatedAt;

  int version;

  String contentJson;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [StoredInspection]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  StoredInspection copyWith({
    int? id,
    String? owner,
    String? sessionKey,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? version,
    String? contentJson,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StoredInspection',
      if (id != null) 'id': id,
      'owner': owner,
      'sessionKey': sessionKey,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      'version': version,
      'contentJson': contentJson,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static StoredInspectionInclude include() {
    return StoredInspectionInclude._();
  }

  static StoredInspectionIncludeList includeList({
    _is.WhereExpressionBuilder<StoredInspectionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoredInspectionTable>? orderBy,
    _is.OrderByListBuilder<StoredInspectionTable>? orderByList,
    StoredInspectionInclude? include,
  }) {
    return StoredInspectionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StoredInspection.t),
      orderByList: orderByList?.call(StoredInspection.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StoredInspectionImpl extends StoredInspection {
  _StoredInspectionImpl({
    int? id,
    required String owner,
    required String sessionKey,
    required DateTime createdAt,
    required DateTime updatedAt,
    required int version,
    required String contentJson,
  }) : super._(
         id: id,
         owner: owner,
         sessionKey: sessionKey,
         createdAt: createdAt,
         updatedAt: updatedAt,
         version: version,
         contentJson: contentJson,
       );

  /// Returns a shallow copy of this [StoredInspection]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  StoredInspection copyWith({
    Object? id = _Undefined,
    String? owner,
    String? sessionKey,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? version,
    String? contentJson,
  }) {
    return StoredInspection(
      id: id is int? ? id : this.id,
      owner: owner ?? this.owner,
      sessionKey: sessionKey ?? this.sessionKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
      contentJson: contentJson ?? this.contentJson,
    );
  }
}

class StoredInspectionUpdateTable
    extends _is.UpdateTable<StoredInspectionTable> {
  StoredInspectionUpdateTable(super.table);

  _is.ColumnValue<String, String> owner(String value) => _is.ColumnValue(
    table.owner,
    value,
  );

  _is.ColumnValue<String, String> sessionKey(String value) => _is.ColumnValue(
    table.sessionKey,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );

  _is.ColumnValue<int, int> version(int value) => _is.ColumnValue(
    table.version,
    value,
  );

  _is.ColumnValue<String, String> contentJson(String value) => _is.ColumnValue(
    table.contentJson,
    value,
  );
}

class StoredInspectionTable extends _is.Table<int?> {
  StoredInspectionTable({super.tableRelation})
    : super(tableName: 'axiom_inspection') {
    updateTable = StoredInspectionUpdateTable(this);
    owner = _is.ColumnString(
      'owner',
      this,
    );
    sessionKey = _is.ColumnString(
      'sessionKey',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
    version = _is.ColumnInt(
      'version',
      this,
    );
    contentJson = _is.ColumnString(
      'contentJson',
      this,
    );
  }

  late final StoredInspectionUpdateTable updateTable;

  late final _is.ColumnString owner;

  late final _is.ColumnString sessionKey;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  late final _is.ColumnInt version;

  late final _is.ColumnString contentJson;

  @override
  List<_is.Column> get columns => [
    id,
    owner,
    sessionKey,
    createdAt,
    updatedAt,
    version,
    contentJson,
  ];
}

class StoredInspectionInclude extends _is.IncludeObject {
  StoredInspectionInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => StoredInspection.t;
}

class StoredInspectionIncludeList extends _is.IncludeList {
  StoredInspectionIncludeList._({
    _is.WhereExpressionBuilder<StoredInspectionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(StoredInspection.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => StoredInspection.t;
}

class StoredInspectionRepository {
  const StoredInspectionRepository._();

  /// Returns a list of [StoredInspection]s matching the given query parameters.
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
  Future<List<StoredInspection>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoredInspectionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoredInspectionTable>? orderBy,
    _is.OrderByListBuilder<StoredInspectionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<StoredInspection>(
      where: where?.call(StoredInspection.t),
      orderBy: orderBy?.call(StoredInspection.t),
      orderByList: orderByList?.call(StoredInspection.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [StoredInspection]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `StoredInspection.t`.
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
  _ida.Stream<List<StoredInspection>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoredInspectionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoredInspectionTable>? orderBy,
    _is.OrderByListBuilder<StoredInspectionTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<StoredInspection>(
      where: where?.call(StoredInspection.t),
      orderBy: orderBy?.call(StoredInspection.t),
      orderByList: orderByList?.call(StoredInspection.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [StoredInspection] matching the given query parameters.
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
  Future<StoredInspection?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoredInspectionTable>? where,
    int? offset,
    _is.OrderByBuilder<StoredInspectionTable>? orderBy,
    _is.OrderByListBuilder<StoredInspectionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<StoredInspection>(
      where: where?.call(StoredInspection.t),
      orderBy: orderBy?.call(StoredInspection.t),
      orderByList: orderByList?.call(StoredInspection.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [StoredInspection] by its [id] or null if no such row exists.
  Future<StoredInspection?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<StoredInspection>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [StoredInspection]s in the list and returns the inserted rows.
  ///
  /// The returned [StoredInspection]s will have their `id` fields set.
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
  Future<List<StoredInspection>> insert(
    _is.DatabaseSession session,
    List<StoredInspection> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<StoredInspection>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [StoredInspection] and returns the inserted row.
  ///
  /// The returned [StoredInspection] will have its `id` field set.
  Future<StoredInspection> insertRow(
    _is.DatabaseSession session,
    StoredInspection row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<StoredInspection>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [StoredInspection]s in the list and returns the resulting rows.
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
  /// The returned [StoredInspection]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoredInspection>> upsert(
    _is.DatabaseSession session,
    List<StoredInspection> rows, {
    required _is.ColumnSelections<StoredInspectionTable> conflictColumns,
    _is.ColumnSelections<StoredInspectionTable>? updateColumns,
    _is.WhereExpressionBuilder<StoredInspectionTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<StoredInspection>(
      rows,
      conflictColumns: conflictColumns(StoredInspection.t),
      updateColumns: updateColumns?.call(StoredInspection.t),
      updateWhere: updateWhere?.call(StoredInspection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [StoredInspection] and returns the resulting row.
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
  /// The returned [StoredInspection] will have its `id` field set.
  Future<StoredInspection?> upsertRow(
    _is.DatabaseSession session,
    StoredInspection row, {
    required _is.ColumnSelections<StoredInspectionTable> conflictColumns,
    _is.ColumnSelections<StoredInspectionTable>? updateColumns,
    _is.WhereExpressionBuilder<StoredInspectionTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<StoredInspection>(
      row,
      conflictColumns: conflictColumns(StoredInspection.t),
      updateColumns: updateColumns?.call(StoredInspection.t),
      updateWhere: updateWhere?.call(StoredInspection.t),
      transaction: transaction,
    );
  }

  /// Updates all [StoredInspection]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoredInspection>> update(
    _is.DatabaseSession session,
    List<StoredInspection> rows, {
    _is.ColumnSelections<StoredInspectionTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<StoredInspection>(
      rows,
      columns: columns?.call(StoredInspection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [StoredInspection]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<StoredInspection> updateRow(
    _is.DatabaseSession session,
    StoredInspection row, {
    _is.ColumnSelections<StoredInspectionTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<StoredInspection>(
      row,
      columns: columns?.call(StoredInspection.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StoredInspection] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<StoredInspection?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<StoredInspectionUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<StoredInspection>(
      id,
      columnValues: columnValues(StoredInspection.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [StoredInspection]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoredInspection>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<StoredInspectionUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<StoredInspectionTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoredInspectionTable>? orderBy,
    _is.OrderByListBuilder<StoredInspectionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<StoredInspection>(
      columnValues: columnValues(StoredInspection.t.updateTable),
      where: where(StoredInspection.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StoredInspection.t),
      orderByList: orderByList?.call(StoredInspection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [StoredInspection]s in the list and returns the deleted rows.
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
  Future<List<StoredInspection>> delete(
    _is.DatabaseSession session,
    List<StoredInspection> rows, {
    _is.OrderByBuilder<StoredInspectionTable>? orderBy,
    _is.OrderByListBuilder<StoredInspectionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<StoredInspection>(
      rows,
      orderBy: orderBy?.call(StoredInspection.t),
      orderByList: orderByList?.call(StoredInspection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [StoredInspection].
  Future<StoredInspection> deleteRow(
    _is.DatabaseSession session,
    StoredInspection row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<StoredInspection>(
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
  Future<List<StoredInspection>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoredInspectionTable> where,
    _is.OrderByBuilder<StoredInspectionTable>? orderBy,
    _is.OrderByListBuilder<StoredInspectionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<StoredInspection>(
      where: where(StoredInspection.t),
      orderBy: orderBy?.call(StoredInspection.t),
      orderByList: orderByList?.call(StoredInspection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoredInspectionTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<StoredInspection>(
      where: where?.call(StoredInspection.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [StoredInspection] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoredInspectionTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<StoredInspection>(
      where: where(StoredInspection.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
