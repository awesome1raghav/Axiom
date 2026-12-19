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
import 'package:axiom_server/src/generated/protocol.dart' as _i3t61h49;
import 'package:serverpod/serverpod.dart' as _is;

abstract class MotionRun
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  MotionRun._({
    this.id,
    required this.owner,
    required this.targets,
    required this.startedAt,
    this.completedAt,
    this.points,
  });

  factory MotionRun({
    int? id,
    required String owner,
    required List<int> targets,
    required DateTime startedAt,
    DateTime? completedAt,
    int? points,
  }) = _MotionRunImpl;

  factory MotionRun.fromJson(Map<String, dynamic> jsonSerialization) {
    return MotionRun(
      id: jsonSerialization['id'] as int?,
      owner: jsonSerialization['owner'] as String,
      targets: _i3t61h49.Protocol().deserialize<List<int>>(
        jsonSerialization['targets'],
      ),
      startedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['startedAt'],
      ),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
      points: jsonSerialization['points'] as int?,
    );
  }

  static final t = MotionRunTable();

  static const db = MotionRunRepository._();

  @override
  int? id;

  String owner;

  List<int> targets;

  DateTime startedAt;

  DateTime? completedAt;

  int? points;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [MotionRun]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MotionRun copyWith({
    int? id,
    String? owner,
    List<int>? targets,
    DateTime? startedAt,
    DateTime? completedAt = const _is.$UndefinedDateTime(),
    int? points,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MotionRun',
      if (id != null) 'id': id,
      'owner': owner,
      'targets': targets.toJson(),
      'startedAt': startedAt.toJson(),
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
      if (points != null) 'points': points,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MotionRun',
      if (id != null) 'id': id,
      'owner': owner,
      'targets': targets.toJson(),
      'startedAt': startedAt.toJson(),
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
      if (points != null) 'points': points,
    };
  }

  static MotionRunInclude include() {
    return MotionRunInclude._();
  }

  static MotionRunIncludeList includeList({
    _is.WhereExpressionBuilder<MotionRunTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MotionRunTable>? orderBy,
    _is.OrderByListBuilder<MotionRunTable>? orderByList,
    MotionRunInclude? include,
  }) {
    return MotionRunIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MotionRun.t),
      orderByList: orderByList?.call(MotionRun.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MotionRunImpl extends MotionRun {
  _MotionRunImpl({
    int? id,
    required String owner,
    required List<int> targets,
    required DateTime startedAt,
    DateTime? completedAt,
    int? points,
  }) : super._(
         id: id,
         owner: owner,
         targets: targets,
         startedAt: startedAt,
         completedAt: completedAt,
         points: points,
       );

  /// Returns a shallow copy of this [MotionRun]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MotionRun copyWith({
    Object? id = _Undefined,
    String? owner,
    List<int>? targets,
    DateTime? startedAt,
    DateTime? completedAt = const _is.$UndefinedDateTime(),
    Object? points = _Undefined,
  }) {
    return MotionRun(
      id: id is int? ? id : this.id,
      owner: owner ?? this.owner,
      targets: targets ?? this.targets.map((e0) => e0).toList(),
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt is _is.UndefinedSentinel
          ? this.completedAt
          : completedAt,
      points: points is int? ? points : this.points,
    );
  }
}

class MotionRunUpdateTable extends _is.UpdateTable<MotionRunTable> {
  MotionRunUpdateTable(super.table);

  _is.ColumnValue<String, String> owner(String value) => _is.ColumnValue(
    table.owner,
    value,
  );

  _is.ColumnValue<List<int>, List<int>> targets(List<int> value) =>
      _is.ColumnValue(
        table.targets,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> startedAt(DateTime value) =>
      _is.ColumnValue(
        table.startedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> completedAt(DateTime? value) =>
      _is.ColumnValue(
        table.completedAt,
        value,
      );

  _is.ColumnValue<int, int> points(int? value) => _is.ColumnValue(
    table.points,
    value,
  );
}

class MotionRunTable extends _is.Table<int?> {
  MotionRunTable({super.tableRelation}) : super(tableName: 'axiom_motion_run') {
    updateTable = MotionRunUpdateTable(this);
    owner = _is.ColumnString(
      'owner',
      this,
    );
    targets = _is.ColumnSerializable<List<int>>(
      'targets',
      this,
    );
    startedAt = _is.ColumnDateTime(
      'startedAt',
      this,
    );
    completedAt = _is.ColumnDateTime(
      'completedAt',
      this,
    );
    points = _is.ColumnInt(
      'points',
      this,
    );
  }

  late final MotionRunUpdateTable updateTable;

  late final _is.ColumnString owner;

  late final _is.ColumnSerializable<List<int>> targets;

  late final _is.ColumnDateTime startedAt;

  late final _is.ColumnDateTime completedAt;

  late final _is.ColumnInt points;

  @override
  List<_is.Column> get columns => [
    id,
    owner,
    targets,
    startedAt,
    completedAt,
    points,
  ];
}

class MotionRunInclude extends _is.IncludeObject {
  MotionRunInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => MotionRun.t;
}

class MotionRunIncludeList extends _is.IncludeList {
  MotionRunIncludeList._({
    _is.WhereExpressionBuilder<MotionRunTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MotionRun.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => MotionRun.t;
}

class MotionRunRepository {
  const MotionRunRepository._();

  /// Returns a list of [MotionRun]s matching the given query parameters.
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
  Future<List<MotionRun>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MotionRunTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MotionRunTable>? orderBy,
    _is.OrderByListBuilder<MotionRunTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<MotionRun>(
      where: where?.call(MotionRun.t),
      orderBy: orderBy?.call(MotionRun.t),
      orderByList: orderByList?.call(MotionRun.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [MotionRun]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `MotionRun.t`.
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
  _ida.Stream<List<MotionRun>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MotionRunTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MotionRunTable>? orderBy,
    _is.OrderByListBuilder<MotionRunTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<MotionRun>(
      where: where?.call(MotionRun.t),
      orderBy: orderBy?.call(MotionRun.t),
      orderByList: orderByList?.call(MotionRun.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [MotionRun] matching the given query parameters.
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
  Future<MotionRun?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MotionRunTable>? where,
    int? offset,
    _is.OrderByBuilder<MotionRunTable>? orderBy,
    _is.OrderByListBuilder<MotionRunTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<MotionRun>(
      where: where?.call(MotionRun.t),
      orderBy: orderBy?.call(MotionRun.t),
      orderByList: orderByList?.call(MotionRun.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [MotionRun] by its [id] or null if no such row exists.
  Future<MotionRun?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<MotionRun>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [MotionRun]s in the list and returns the inserted rows.
  ///
  /// The returned [MotionRun]s will have their `id` fields set.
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
  Future<List<MotionRun>> insert(
    _is.DatabaseSession session,
    List<MotionRun> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<MotionRun>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [MotionRun] and returns the inserted row.
  ///
  /// The returned [MotionRun] will have its `id` field set.
  Future<MotionRun> insertRow(
    _is.DatabaseSession session,
    MotionRun row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<MotionRun>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [MotionRun]s in the list and returns the resulting rows.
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
  /// The returned [MotionRun]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MotionRun>> upsert(
    _is.DatabaseSession session,
    List<MotionRun> rows, {
    required _is.ColumnSelections<MotionRunTable> conflictColumns,
    _is.ColumnSelections<MotionRunTable>? updateColumns,
    _is.WhereExpressionBuilder<MotionRunTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<MotionRun>(
      rows,
      conflictColumns: conflictColumns(MotionRun.t),
      updateColumns: updateColumns?.call(MotionRun.t),
      updateWhere: updateWhere?.call(MotionRun.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [MotionRun] and returns the resulting row.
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
  /// The returned [MotionRun] will have its `id` field set.
  Future<MotionRun?> upsertRow(
    _is.DatabaseSession session,
    MotionRun row, {
    required _is.ColumnSelections<MotionRunTable> conflictColumns,
    _is.ColumnSelections<MotionRunTable>? updateColumns,
    _is.WhereExpressionBuilder<MotionRunTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<MotionRun>(
      row,
      conflictColumns: conflictColumns(MotionRun.t),
      updateColumns: updateColumns?.call(MotionRun.t),
      updateWhere: updateWhere?.call(MotionRun.t),
      transaction: transaction,
    );
  }

  /// Updates all [MotionRun]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MotionRun>> update(
    _is.DatabaseSession session,
    List<MotionRun> rows, {
    _is.ColumnSelections<MotionRunTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<MotionRun>(
      rows,
      columns: columns?.call(MotionRun.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [MotionRun]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MotionRun> updateRow(
    _is.DatabaseSession session,
    MotionRun row, {
    _is.ColumnSelections<MotionRunTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<MotionRun>(
      row,
      columns: columns?.call(MotionRun.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MotionRun] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MotionRun?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<MotionRunUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<MotionRun>(
      id,
      columnValues: columnValues(MotionRun.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MotionRun]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<MotionRun>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<MotionRunUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<MotionRunTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<MotionRunTable>? orderBy,
    _is.OrderByListBuilder<MotionRunTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<MotionRun>(
      columnValues: columnValues(MotionRun.t.updateTable),
      where: where(MotionRun.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MotionRun.t),
      orderByList: orderByList?.call(MotionRun.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [MotionRun]s in the list and returns the deleted rows.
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
  Future<List<MotionRun>> delete(
    _is.DatabaseSession session,
    List<MotionRun> rows, {
    _is.OrderByBuilder<MotionRunTable>? orderBy,
    _is.OrderByListBuilder<MotionRunTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<MotionRun>(
      rows,
      orderBy: orderBy?.call(MotionRun.t),
      orderByList: orderByList?.call(MotionRun.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [MotionRun].
  Future<MotionRun> deleteRow(
    _is.DatabaseSession session,
    MotionRun row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MotionRun>(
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
  Future<List<MotionRun>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MotionRunTable> where,
    _is.OrderByBuilder<MotionRunTable>? orderBy,
    _is.OrderByListBuilder<MotionRunTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<MotionRun>(
      where: where(MotionRun.t),
      orderBy: orderBy?.call(MotionRun.t),
      orderByList: orderByList?.call(MotionRun.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<MotionRunTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<MotionRun>(
      where: where?.call(MotionRun.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [MotionRun] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<MotionRunTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<MotionRun>(
      where: where(MotionRun.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
