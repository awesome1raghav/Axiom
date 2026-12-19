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

abstract class StoredProviderKey
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  StoredProviderKey._({
    this.id,
    required this.owner,
    required this.provider,
    required this.encryptedKey,
    required this.updatedAt,
    this.selectedAt,
  });

  factory StoredProviderKey({
    int? id,
    required String owner,
    required String provider,
    required String encryptedKey,
    required DateTime updatedAt,
    DateTime? selectedAt,
  }) = _StoredProviderKeyImpl;

  factory StoredProviderKey.fromJson(Map<String, dynamic> jsonSerialization) {
    return StoredProviderKey(
      id: jsonSerialization['id'] as int?,
      owner: jsonSerialization['owner'] as String,
      provider: jsonSerialization['provider'] as String,
      encryptedKey: jsonSerialization['encryptedKey'] as String,
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
      selectedAt: jsonSerialization['selectedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['selectedAt']),
    );
  }

  static final t = StoredProviderKeyTable();

  static const db = StoredProviderKeyRepository._();

  @override
  int? id;

  String owner;

  String provider;

  String encryptedKey;

  DateTime updatedAt;

  DateTime? selectedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [StoredProviderKey]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  StoredProviderKey copyWith({
    int? id,
    String? owner,
    String? provider,
    String? encryptedKey,
    DateTime? updatedAt,
    DateTime? selectedAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StoredProviderKey',
      if (id != null) 'id': id,
      'owner': owner,
      'provider': provider,
      'encryptedKey': encryptedKey,
      'updatedAt': updatedAt.toJson(),
      if (selectedAt != null) 'selectedAt': selectedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static StoredProviderKeyInclude include() {
    return StoredProviderKeyInclude._();
  }

  static StoredProviderKeyIncludeList includeList({
    _is.WhereExpressionBuilder<StoredProviderKeyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoredProviderKeyTable>? orderBy,
    _is.OrderByListBuilder<StoredProviderKeyTable>? orderByList,
    StoredProviderKeyInclude? include,
  }) {
    return StoredProviderKeyIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StoredProviderKey.t),
      orderByList: orderByList?.call(StoredProviderKey.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StoredProviderKeyImpl extends StoredProviderKey {
  _StoredProviderKeyImpl({
    int? id,
    required String owner,
    required String provider,
    required String encryptedKey,
    required DateTime updatedAt,
    DateTime? selectedAt,
  }) : super._(
         id: id,
         owner: owner,
         provider: provider,
         encryptedKey: encryptedKey,
         updatedAt: updatedAt,
         selectedAt: selectedAt,
       );

  /// Returns a shallow copy of this [StoredProviderKey]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  StoredProviderKey copyWith({
    Object? id = _Undefined,
    String? owner,
    String? provider,
    String? encryptedKey,
    DateTime? updatedAt,
    DateTime? selectedAt = const _is.$UndefinedDateTime(),
  }) {
    return StoredProviderKey(
      id: id is int? ? id : this.id,
      owner: owner ?? this.owner,
      provider: provider ?? this.provider,
      encryptedKey: encryptedKey ?? this.encryptedKey,
      updatedAt: updatedAt ?? this.updatedAt,
      selectedAt: selectedAt is _is.UndefinedSentinel
          ? this.selectedAt
          : selectedAt,
    );
  }
}

class StoredProviderKeyUpdateTable
    extends _is.UpdateTable<StoredProviderKeyTable> {
  StoredProviderKeyUpdateTable(super.table);

  _is.ColumnValue<String, String> owner(String value) => _is.ColumnValue(
    table.owner,
    value,
  );

  _is.ColumnValue<String, String> provider(String value) => _is.ColumnValue(
    table.provider,
    value,
  );

  _is.ColumnValue<String, String> encryptedKey(String value) => _is.ColumnValue(
    table.encryptedKey,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> selectedAt(DateTime? value) =>
      _is.ColumnValue(
        table.selectedAt,
        value,
      );
}

class StoredProviderKeyTable extends _is.Table<int?> {
  StoredProviderKeyTable({super.tableRelation})
    : super(tableName: 'axiom_provider_key') {
    updateTable = StoredProviderKeyUpdateTable(this);
    owner = _is.ColumnString(
      'owner',
      this,
    );
    provider = _is.ColumnString(
      'provider',
      this,
    );
    encryptedKey = _is.ColumnString(
      'encryptedKey',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
    selectedAt = _is.ColumnDateTime(
      'selectedAt',
      this,
    );
  }

  late final StoredProviderKeyUpdateTable updateTable;

  late final _is.ColumnString owner;

  late final _is.ColumnString provider;

  late final _is.ColumnString encryptedKey;

  late final _is.ColumnDateTime updatedAt;

  late final _is.ColumnDateTime selectedAt;

  @override
  List<_is.Column> get columns => [
    id,
    owner,
    provider,
    encryptedKey,
    updatedAt,
    selectedAt,
  ];
}

class StoredProviderKeyInclude extends _is.IncludeObject {
  StoredProviderKeyInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => StoredProviderKey.t;
}

class StoredProviderKeyIncludeList extends _is.IncludeList {
  StoredProviderKeyIncludeList._({
    _is.WhereExpressionBuilder<StoredProviderKeyTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(StoredProviderKey.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => StoredProviderKey.t;
}

class StoredProviderKeyRepository {
  const StoredProviderKeyRepository._();

  /// Returns a list of [StoredProviderKey]s matching the given query parameters.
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
  Future<List<StoredProviderKey>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoredProviderKeyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoredProviderKeyTable>? orderBy,
    _is.OrderByListBuilder<StoredProviderKeyTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<StoredProviderKey>(
      where: where?.call(StoredProviderKey.t),
      orderBy: orderBy?.call(StoredProviderKey.t),
      orderByList: orderByList?.call(StoredProviderKey.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [StoredProviderKey]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `StoredProviderKey.t`.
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
  _ida.Stream<List<StoredProviderKey>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoredProviderKeyTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoredProviderKeyTable>? orderBy,
    _is.OrderByListBuilder<StoredProviderKeyTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<StoredProviderKey>(
      where: where?.call(StoredProviderKey.t),
      orderBy: orderBy?.call(StoredProviderKey.t),
      orderByList: orderByList?.call(StoredProviderKey.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [StoredProviderKey] matching the given query parameters.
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
  Future<StoredProviderKey?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoredProviderKeyTable>? where,
    int? offset,
    _is.OrderByBuilder<StoredProviderKeyTable>? orderBy,
    _is.OrderByListBuilder<StoredProviderKeyTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<StoredProviderKey>(
      where: where?.call(StoredProviderKey.t),
      orderBy: orderBy?.call(StoredProviderKey.t),
      orderByList: orderByList?.call(StoredProviderKey.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [StoredProviderKey] by its [id] or null if no such row exists.
  Future<StoredProviderKey?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<StoredProviderKey>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [StoredProviderKey]s in the list and returns the inserted rows.
  ///
  /// The returned [StoredProviderKey]s will have their `id` fields set.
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
  Future<List<StoredProviderKey>> insert(
    _is.DatabaseSession session,
    List<StoredProviderKey> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<StoredProviderKey>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [StoredProviderKey] and returns the inserted row.
  ///
  /// The returned [StoredProviderKey] will have its `id` field set.
  Future<StoredProviderKey> insertRow(
    _is.DatabaseSession session,
    StoredProviderKey row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<StoredProviderKey>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [StoredProviderKey]s in the list and returns the resulting rows.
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
  /// The returned [StoredProviderKey]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoredProviderKey>> upsert(
    _is.DatabaseSession session,
    List<StoredProviderKey> rows, {
    required _is.ColumnSelections<StoredProviderKeyTable> conflictColumns,
    _is.ColumnSelections<StoredProviderKeyTable>? updateColumns,
    _is.WhereExpressionBuilder<StoredProviderKeyTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<StoredProviderKey>(
      rows,
      conflictColumns: conflictColumns(StoredProviderKey.t),
      updateColumns: updateColumns?.call(StoredProviderKey.t),
      updateWhere: updateWhere?.call(StoredProviderKey.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [StoredProviderKey] and returns the resulting row.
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
  /// The returned [StoredProviderKey] will have its `id` field set.
  Future<StoredProviderKey?> upsertRow(
    _is.DatabaseSession session,
    StoredProviderKey row, {
    required _is.ColumnSelections<StoredProviderKeyTable> conflictColumns,
    _is.ColumnSelections<StoredProviderKeyTable>? updateColumns,
    _is.WhereExpressionBuilder<StoredProviderKeyTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<StoredProviderKey>(
      row,
      conflictColumns: conflictColumns(StoredProviderKey.t),
      updateColumns: updateColumns?.call(StoredProviderKey.t),
      updateWhere: updateWhere?.call(StoredProviderKey.t),
      transaction: transaction,
    );
  }

  /// Updates all [StoredProviderKey]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoredProviderKey>> update(
    _is.DatabaseSession session,
    List<StoredProviderKey> rows, {
    _is.ColumnSelections<StoredProviderKeyTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<StoredProviderKey>(
      rows,
      columns: columns?.call(StoredProviderKey.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [StoredProviderKey]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<StoredProviderKey> updateRow(
    _is.DatabaseSession session,
    StoredProviderKey row, {
    _is.ColumnSelections<StoredProviderKeyTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<StoredProviderKey>(
      row,
      columns: columns?.call(StoredProviderKey.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StoredProviderKey] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<StoredProviderKey?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<StoredProviderKeyUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<StoredProviderKey>(
      id,
      columnValues: columnValues(StoredProviderKey.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [StoredProviderKey]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoredProviderKey>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<StoredProviderKeyUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<StoredProviderKeyTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoredProviderKeyTable>? orderBy,
    _is.OrderByListBuilder<StoredProviderKeyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<StoredProviderKey>(
      columnValues: columnValues(StoredProviderKey.t.updateTable),
      where: where(StoredProviderKey.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StoredProviderKey.t),
      orderByList: orderByList?.call(StoredProviderKey.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [StoredProviderKey]s in the list and returns the deleted rows.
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
  Future<List<StoredProviderKey>> delete(
    _is.DatabaseSession session,
    List<StoredProviderKey> rows, {
    _is.OrderByBuilder<StoredProviderKeyTable>? orderBy,
    _is.OrderByListBuilder<StoredProviderKeyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<StoredProviderKey>(
      rows,
      orderBy: orderBy?.call(StoredProviderKey.t),
      orderByList: orderByList?.call(StoredProviderKey.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [StoredProviderKey].
  Future<StoredProviderKey> deleteRow(
    _is.DatabaseSession session,
    StoredProviderKey row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<StoredProviderKey>(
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
  Future<List<StoredProviderKey>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoredProviderKeyTable> where,
    _is.OrderByBuilder<StoredProviderKeyTable>? orderBy,
    _is.OrderByListBuilder<StoredProviderKeyTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<StoredProviderKey>(
      where: where(StoredProviderKey.t),
      orderBy: orderBy?.call(StoredProviderKey.t),
      orderByList: orderByList?.call(StoredProviderKey.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoredProviderKeyTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<StoredProviderKey>(
      where: where?.call(StoredProviderKey.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [StoredProviderKey] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoredProviderKeyTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<StoredProviderKey>(
      where: where(StoredProviderKey.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
