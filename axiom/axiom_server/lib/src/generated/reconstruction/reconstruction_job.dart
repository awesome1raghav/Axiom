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

/// Private local photo-to-3D approximation. Never a verified reference model.
abstract class ReconstructionJob
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ReconstructionJob._({
    this.id,
    required this.owner,
    required this.sessionKey,
    required this.requestId,
    required this.workerId,
    required this.inputDigest,
    required this.createdAt,
    required this.status,
    required this.message,
    this.modelPath,
    this.triangles,
  });

  factory ReconstructionJob({
    int? id,
    required String owner,
    required String sessionKey,
    required String requestId,
    required String workerId,
    required String inputDigest,
    required DateTime createdAt,
    required String status,
    required String message,
    String? modelPath,
    int? triangles,
  }) = _ReconstructionJobImpl;

  factory ReconstructionJob.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReconstructionJob(
      id: jsonSerialization['id'] as int?,
      owner: jsonSerialization['owner'] as String,
      sessionKey: jsonSerialization['sessionKey'] as String,
      requestId: jsonSerialization['requestId'] as String,
      workerId: jsonSerialization['workerId'] as String,
      inputDigest: jsonSerialization['inputDigest'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      status: jsonSerialization['status'] as String,
      message: jsonSerialization['message'] as String,
      modelPath: jsonSerialization['modelPath'] as String?,
      triangles: jsonSerialization['triangles'] as int?,
    );
  }

  static final t = ReconstructionJobTable();

  static const db = ReconstructionJobRepository._();

  @override
  int? id;

  String owner;

  String sessionKey;

  String requestId;

  String workerId;

  String inputDigest;

  DateTime createdAt;

  String status;

  String message;

  String? modelPath;

  int? triangles;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ReconstructionJob]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ReconstructionJob copyWith({
    int? id,
    String? owner,
    String? sessionKey,
    String? requestId,
    String? workerId,
    String? inputDigest,
    DateTime? createdAt,
    String? status,
    String? message,
    String? modelPath,
    int? triangles,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReconstructionJob',
      if (id != null) 'id': id,
      'owner': owner,
      'sessionKey': sessionKey,
      'requestId': requestId,
      'workerId': workerId,
      'inputDigest': inputDigest,
      'createdAt': createdAt.toJson(),
      'status': status,
      'message': message,
      if (modelPath != null) 'modelPath': modelPath,
      if (triangles != null) 'triangles': triangles,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReconstructionJob',
      if (id != null) 'id': id,
      'owner': owner,
      'sessionKey': sessionKey,
      'requestId': requestId,
      'workerId': workerId,
      'inputDigest': inputDigest,
      'createdAt': createdAt.toJson(),
      'status': status,
      'message': message,
      if (modelPath != null) 'modelPath': modelPath,
      if (triangles != null) 'triangles': triangles,
    };
  }

  static ReconstructionJobInclude include() {
    return ReconstructionJobInclude._();
  }

  static ReconstructionJobIncludeList includeList({
    _is.WhereExpressionBuilder<ReconstructionJobTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReconstructionJobTable>? orderBy,
    _is.OrderByListBuilder<ReconstructionJobTable>? orderByList,
    ReconstructionJobInclude? include,
  }) {
    return ReconstructionJobIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ReconstructionJob.t),
      orderByList: orderByList?.call(ReconstructionJob.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReconstructionJobImpl extends ReconstructionJob {
  _ReconstructionJobImpl({
    int? id,
    required String owner,
    required String sessionKey,
    required String requestId,
    required String workerId,
    required String inputDigest,
    required DateTime createdAt,
    required String status,
    required String message,
    String? modelPath,
    int? triangles,
  }) : super._(
         id: id,
         owner: owner,
         sessionKey: sessionKey,
         requestId: requestId,
         workerId: workerId,
         inputDigest: inputDigest,
         createdAt: createdAt,
         status: status,
         message: message,
         modelPath: modelPath,
         triangles: triangles,
       );

  /// Returns a shallow copy of this [ReconstructionJob]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ReconstructionJob copyWith({
    Object? id = _Undefined,
    String? owner,
    String? sessionKey,
    String? requestId,
    String? workerId,
    String? inputDigest,
    DateTime? createdAt,
    String? status,
    String? message,
    Object? modelPath = _Undefined,
    Object? triangles = _Undefined,
  }) {
    return ReconstructionJob(
      id: id is int? ? id : this.id,
      owner: owner ?? this.owner,
      sessionKey: sessionKey ?? this.sessionKey,
      requestId: requestId ?? this.requestId,
      workerId: workerId ?? this.workerId,
      inputDigest: inputDigest ?? this.inputDigest,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      message: message ?? this.message,
      modelPath: modelPath is String? ? modelPath : this.modelPath,
      triangles: triangles is int? ? triangles : this.triangles,
    );
  }
}

class ReconstructionJobUpdateTable
    extends _is.UpdateTable<ReconstructionJobTable> {
  ReconstructionJobUpdateTable(super.table);

  _is.ColumnValue<String, String> owner(String value) => _is.ColumnValue(
    table.owner,
    value,
  );

  _is.ColumnValue<String, String> sessionKey(String value) => _is.ColumnValue(
    table.sessionKey,
    value,
  );

  _is.ColumnValue<String, String> requestId(String value) => _is.ColumnValue(
    table.requestId,
    value,
  );

  _is.ColumnValue<String, String> workerId(String value) => _is.ColumnValue(
    table.workerId,
    value,
  );

  _is.ColumnValue<String, String> inputDigest(String value) => _is.ColumnValue(
    table.inputDigest,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> message(String value) => _is.ColumnValue(
    table.message,
    value,
  );

  _is.ColumnValue<String, String> modelPath(String? value) => _is.ColumnValue(
    table.modelPath,
    value,
  );

  _is.ColumnValue<int, int> triangles(int? value) => _is.ColumnValue(
    table.triangles,
    value,
  );
}

class ReconstructionJobTable extends _is.Table<int?> {
  ReconstructionJobTable({super.tableRelation})
    : super(tableName: 'axiom_reconstruction_job') {
    updateTable = ReconstructionJobUpdateTable(this);
    owner = _is.ColumnString(
      'owner',
      this,
    );
    sessionKey = _is.ColumnString(
      'sessionKey',
      this,
    );
    requestId = _is.ColumnString(
      'requestId',
      this,
    );
    workerId = _is.ColumnString(
      'workerId',
      this,
    );
    inputDigest = _is.ColumnString(
      'inputDigest',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    message = _is.ColumnString(
      'message',
      this,
    );
    modelPath = _is.ColumnString(
      'modelPath',
      this,
    );
    triangles = _is.ColumnInt(
      'triangles',
      this,
    );
  }

  late final ReconstructionJobUpdateTable updateTable;

  late final _is.ColumnString owner;

  late final _is.ColumnString sessionKey;

  late final _is.ColumnString requestId;

  late final _is.ColumnString workerId;

  late final _is.ColumnString inputDigest;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnString status;

  late final _is.ColumnString message;

  late final _is.ColumnString modelPath;

  late final _is.ColumnInt triangles;

  @override
  List<_is.Column> get columns => [
    id,
    owner,
    sessionKey,
    requestId,
    workerId,
    inputDigest,
    createdAt,
    status,
    message,
    modelPath,
    triangles,
  ];
}

class ReconstructionJobInclude extends _is.IncludeObject {
  ReconstructionJobInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ReconstructionJob.t;
}

class ReconstructionJobIncludeList extends _is.IncludeList {
  ReconstructionJobIncludeList._({
    _is.WhereExpressionBuilder<ReconstructionJobTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ReconstructionJob.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ReconstructionJob.t;
}

class ReconstructionJobRepository {
  const ReconstructionJobRepository._();

  /// Returns a list of [ReconstructionJob]s matching the given query parameters.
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
  Future<List<ReconstructionJob>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReconstructionJobTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReconstructionJobTable>? orderBy,
    _is.OrderByListBuilder<ReconstructionJobTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ReconstructionJob>(
      where: where?.call(ReconstructionJob.t),
      orderBy: orderBy?.call(ReconstructionJob.t),
      orderByList: orderByList?.call(ReconstructionJob.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ReconstructionJob]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ReconstructionJob.t`.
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
  _ida.Stream<List<ReconstructionJob>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReconstructionJobTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReconstructionJobTable>? orderBy,
    _is.OrderByListBuilder<ReconstructionJobTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ReconstructionJob>(
      where: where?.call(ReconstructionJob.t),
      orderBy: orderBy?.call(ReconstructionJob.t),
      orderByList: orderByList?.call(ReconstructionJob.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ReconstructionJob] matching the given query parameters.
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
  Future<ReconstructionJob?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReconstructionJobTable>? where,
    int? offset,
    _is.OrderByBuilder<ReconstructionJobTable>? orderBy,
    _is.OrderByListBuilder<ReconstructionJobTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ReconstructionJob>(
      where: where?.call(ReconstructionJob.t),
      orderBy: orderBy?.call(ReconstructionJob.t),
      orderByList: orderByList?.call(ReconstructionJob.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ReconstructionJob] by its [id] or null if no such row exists.
  Future<ReconstructionJob?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ReconstructionJob>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ReconstructionJob]s in the list and returns the inserted rows.
  ///
  /// The returned [ReconstructionJob]s will have their `id` fields set.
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
  Future<List<ReconstructionJob>> insert(
    _is.DatabaseSession session,
    List<ReconstructionJob> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ReconstructionJob>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ReconstructionJob] and returns the inserted row.
  ///
  /// The returned [ReconstructionJob] will have its `id` field set.
  Future<ReconstructionJob> insertRow(
    _is.DatabaseSession session,
    ReconstructionJob row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ReconstructionJob>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ReconstructionJob]s in the list and returns the resulting rows.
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
  /// The returned [ReconstructionJob]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ReconstructionJob>> upsert(
    _is.DatabaseSession session,
    List<ReconstructionJob> rows, {
    required _is.ColumnSelections<ReconstructionJobTable> conflictColumns,
    _is.ColumnSelections<ReconstructionJobTable>? updateColumns,
    _is.WhereExpressionBuilder<ReconstructionJobTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ReconstructionJob>(
      rows,
      conflictColumns: conflictColumns(ReconstructionJob.t),
      updateColumns: updateColumns?.call(ReconstructionJob.t),
      updateWhere: updateWhere?.call(ReconstructionJob.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ReconstructionJob] and returns the resulting row.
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
  /// The returned [ReconstructionJob] will have its `id` field set.
  Future<ReconstructionJob?> upsertRow(
    _is.DatabaseSession session,
    ReconstructionJob row, {
    required _is.ColumnSelections<ReconstructionJobTable> conflictColumns,
    _is.ColumnSelections<ReconstructionJobTable>? updateColumns,
    _is.WhereExpressionBuilder<ReconstructionJobTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ReconstructionJob>(
      row,
      conflictColumns: conflictColumns(ReconstructionJob.t),
      updateColumns: updateColumns?.call(ReconstructionJob.t),
      updateWhere: updateWhere?.call(ReconstructionJob.t),
      transaction: transaction,
    );
  }

  /// Updates all [ReconstructionJob]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ReconstructionJob>> update(
    _is.DatabaseSession session,
    List<ReconstructionJob> rows, {
    _is.ColumnSelections<ReconstructionJobTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ReconstructionJob>(
      rows,
      columns: columns?.call(ReconstructionJob.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ReconstructionJob]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ReconstructionJob> updateRow(
    _is.DatabaseSession session,
    ReconstructionJob row, {
    _is.ColumnSelections<ReconstructionJobTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ReconstructionJob>(
      row,
      columns: columns?.call(ReconstructionJob.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ReconstructionJob] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ReconstructionJob?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ReconstructionJobUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ReconstructionJob>(
      id,
      columnValues: columnValues(ReconstructionJob.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ReconstructionJob]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ReconstructionJob>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ReconstructionJobUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<ReconstructionJobTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReconstructionJobTable>? orderBy,
    _is.OrderByListBuilder<ReconstructionJobTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ReconstructionJob>(
      columnValues: columnValues(ReconstructionJob.t.updateTable),
      where: where(ReconstructionJob.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ReconstructionJob.t),
      orderByList: orderByList?.call(ReconstructionJob.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ReconstructionJob]s in the list and returns the deleted rows.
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
  Future<List<ReconstructionJob>> delete(
    _is.DatabaseSession session,
    List<ReconstructionJob> rows, {
    _is.OrderByBuilder<ReconstructionJobTable>? orderBy,
    _is.OrderByListBuilder<ReconstructionJobTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ReconstructionJob>(
      rows,
      orderBy: orderBy?.call(ReconstructionJob.t),
      orderByList: orderByList?.call(ReconstructionJob.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ReconstructionJob].
  Future<ReconstructionJob> deleteRow(
    _is.DatabaseSession session,
    ReconstructionJob row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ReconstructionJob>(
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
  Future<List<ReconstructionJob>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ReconstructionJobTable> where,
    _is.OrderByBuilder<ReconstructionJobTable>? orderBy,
    _is.OrderByListBuilder<ReconstructionJobTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ReconstructionJob>(
      where: where(ReconstructionJob.t),
      orderBy: orderBy?.call(ReconstructionJob.t),
      orderByList: orderByList?.call(ReconstructionJob.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReconstructionJobTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ReconstructionJob>(
      where: where?.call(ReconstructionJob.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ReconstructionJob] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ReconstructionJobTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ReconstructionJob>(
      where: where(ReconstructionJob.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
