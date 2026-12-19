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

/// One registered batch of a product. A GTIN can have many lots.
abstract class ProductLot
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ProductLot._({
    this.id,
    required this.gtin,
    required this.lotCode,
    this.expiryDate,
    this.bestBeforeDate,
    required this.source,
    required this.isDemo,
  });

  factory ProductLot({
    int? id,
    required String gtin,
    required String lotCode,
    String? expiryDate,
    String? bestBeforeDate,
    required String source,
    required bool isDemo,
  }) = _ProductLotImpl;

  factory ProductLot.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProductLot(
      id: jsonSerialization['id'] as int?,
      gtin: jsonSerialization['gtin'] as String,
      lotCode: jsonSerialization['lotCode'] as String,
      expiryDate: jsonSerialization['expiryDate'] as String?,
      bestBeforeDate: jsonSerialization['bestBeforeDate'] as String?,
      source: jsonSerialization['source'] as String,
      isDemo: _is.BoolJsonExtension.fromJson(jsonSerialization['isDemo']),
    );
  }

  static final t = ProductLotTable();

  static const db = ProductLotRepository._();

  @override
  int? id;

  /// The product's 14-digit GTIN, leading zeros kept.
  String gtin;

  String lotCode;

  /// Date-only, YYYY-MM-DD, as printed. Null when not registered.
  String? expiryDate;

  String? bestBeforeDate;

  String source;

  bool isDemo;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ProductLot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ProductLot copyWith({
    int? id,
    String? gtin,
    String? lotCode,
    String? expiryDate,
    String? bestBeforeDate,
    String? source,
    bool? isDemo,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProductLot',
      if (id != null) 'id': id,
      'gtin': gtin,
      'lotCode': lotCode,
      if (expiryDate != null) 'expiryDate': expiryDate,
      if (bestBeforeDate != null) 'bestBeforeDate': bestBeforeDate,
      'source': source,
      'isDemo': isDemo,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProductLot',
      if (id != null) 'id': id,
      'gtin': gtin,
      'lotCode': lotCode,
      if (expiryDate != null) 'expiryDate': expiryDate,
      if (bestBeforeDate != null) 'bestBeforeDate': bestBeforeDate,
      'source': source,
      'isDemo': isDemo,
    };
  }

  static ProductLotInclude include() {
    return ProductLotInclude._();
  }

  static ProductLotIncludeList includeList({
    _is.WhereExpressionBuilder<ProductLotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProductLotTable>? orderBy,
    _is.OrderByListBuilder<ProductLotTable>? orderByList,
    ProductLotInclude? include,
  }) {
    return ProductLotIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ProductLot.t),
      orderByList: orderByList?.call(ProductLot.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductLotImpl extends ProductLot {
  _ProductLotImpl({
    int? id,
    required String gtin,
    required String lotCode,
    String? expiryDate,
    String? bestBeforeDate,
    required String source,
    required bool isDemo,
  }) : super._(
         id: id,
         gtin: gtin,
         lotCode: lotCode,
         expiryDate: expiryDate,
         bestBeforeDate: bestBeforeDate,
         source: source,
         isDemo: isDemo,
       );

  /// Returns a shallow copy of this [ProductLot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ProductLot copyWith({
    Object? id = _Undefined,
    String? gtin,
    String? lotCode,
    Object? expiryDate = _Undefined,
    Object? bestBeforeDate = _Undefined,
    String? source,
    bool? isDemo,
  }) {
    return ProductLot(
      id: id is int? ? id : this.id,
      gtin: gtin ?? this.gtin,
      lotCode: lotCode ?? this.lotCode,
      expiryDate: expiryDate is String? ? expiryDate : this.expiryDate,
      bestBeforeDate: bestBeforeDate is String?
          ? bestBeforeDate
          : this.bestBeforeDate,
      source: source ?? this.source,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}

class ProductLotUpdateTable extends _is.UpdateTable<ProductLotTable> {
  ProductLotUpdateTable(super.table);

  _is.ColumnValue<String, String> gtin(String value) => _is.ColumnValue(
    table.gtin,
    value,
  );

  _is.ColumnValue<String, String> lotCode(String value) => _is.ColumnValue(
    table.lotCode,
    value,
  );

  _is.ColumnValue<String, String> expiryDate(String? value) => _is.ColumnValue(
    table.expiryDate,
    value,
  );

  _is.ColumnValue<String, String> bestBeforeDate(String? value) =>
      _is.ColumnValue(
        table.bestBeforeDate,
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

class ProductLotTable extends _is.Table<int?> {
  ProductLotTable({super.tableRelation})
    : super(tableName: 'axiom_product_lot') {
    updateTable = ProductLotUpdateTable(this);
    gtin = _is.ColumnString(
      'gtin',
      this,
    );
    lotCode = _is.ColumnString(
      'lotCode',
      this,
    );
    expiryDate = _is.ColumnString(
      'expiryDate',
      this,
    );
    bestBeforeDate = _is.ColumnString(
      'bestBeforeDate',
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

  late final ProductLotUpdateTable updateTable;

  /// The product's 14-digit GTIN, leading zeros kept.
  late final _is.ColumnString gtin;

  late final _is.ColumnString lotCode;

  /// Date-only, YYYY-MM-DD, as printed. Null when not registered.
  late final _is.ColumnString expiryDate;

  late final _is.ColumnString bestBeforeDate;

  late final _is.ColumnString source;

  late final _is.ColumnBool isDemo;

  @override
  List<_is.Column> get columns => [
    id,
    gtin,
    lotCode,
    expiryDate,
    bestBeforeDate,
    source,
    isDemo,
  ];
}

class ProductLotInclude extends _is.IncludeObject {
  ProductLotInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ProductLot.t;
}

class ProductLotIncludeList extends _is.IncludeList {
  ProductLotIncludeList._({
    _is.WhereExpressionBuilder<ProductLotTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ProductLot.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ProductLot.t;
}

class ProductLotRepository {
  const ProductLotRepository._();

  /// Returns a list of [ProductLot]s matching the given query parameters.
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
  Future<List<ProductLot>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProductLotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProductLotTable>? orderBy,
    _is.OrderByListBuilder<ProductLotTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ProductLot>(
      where: where?.call(ProductLot.t),
      orderBy: orderBy?.call(ProductLot.t),
      orderByList: orderByList?.call(ProductLot.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ProductLot]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ProductLot.t`.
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
  _ida.Stream<List<ProductLot>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProductLotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProductLotTable>? orderBy,
    _is.OrderByListBuilder<ProductLotTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ProductLot>(
      where: where?.call(ProductLot.t),
      orderBy: orderBy?.call(ProductLot.t),
      orderByList: orderByList?.call(ProductLot.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ProductLot] matching the given query parameters.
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
  Future<ProductLot?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProductLotTable>? where,
    int? offset,
    _is.OrderByBuilder<ProductLotTable>? orderBy,
    _is.OrderByListBuilder<ProductLotTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ProductLot>(
      where: where?.call(ProductLot.t),
      orderBy: orderBy?.call(ProductLot.t),
      orderByList: orderByList?.call(ProductLot.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ProductLot] by its [id] or null if no such row exists.
  Future<ProductLot?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ProductLot>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ProductLot]s in the list and returns the inserted rows.
  ///
  /// The returned [ProductLot]s will have their `id` fields set.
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
  Future<List<ProductLot>> insert(
    _is.DatabaseSession session,
    List<ProductLot> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ProductLot>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ProductLot] and returns the inserted row.
  ///
  /// The returned [ProductLot] will have its `id` field set.
  Future<ProductLot> insertRow(
    _is.DatabaseSession session,
    ProductLot row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ProductLot>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ProductLot]s in the list and returns the resulting rows.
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
  /// The returned [ProductLot]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ProductLot>> upsert(
    _is.DatabaseSession session,
    List<ProductLot> rows, {
    required _is.ColumnSelections<ProductLotTable> conflictColumns,
    _is.ColumnSelections<ProductLotTable>? updateColumns,
    _is.WhereExpressionBuilder<ProductLotTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ProductLot>(
      rows,
      conflictColumns: conflictColumns(ProductLot.t),
      updateColumns: updateColumns?.call(ProductLot.t),
      updateWhere: updateWhere?.call(ProductLot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ProductLot] and returns the resulting row.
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
  /// The returned [ProductLot] will have its `id` field set.
  Future<ProductLot?> upsertRow(
    _is.DatabaseSession session,
    ProductLot row, {
    required _is.ColumnSelections<ProductLotTable> conflictColumns,
    _is.ColumnSelections<ProductLotTable>? updateColumns,
    _is.WhereExpressionBuilder<ProductLotTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ProductLot>(
      row,
      conflictColumns: conflictColumns(ProductLot.t),
      updateColumns: updateColumns?.call(ProductLot.t),
      updateWhere: updateWhere?.call(ProductLot.t),
      transaction: transaction,
    );
  }

  /// Updates all [ProductLot]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ProductLot>> update(
    _is.DatabaseSession session,
    List<ProductLot> rows, {
    _is.ColumnSelections<ProductLotTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ProductLot>(
      rows,
      columns: columns?.call(ProductLot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ProductLot]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ProductLot> updateRow(
    _is.DatabaseSession session,
    ProductLot row, {
    _is.ColumnSelections<ProductLotTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ProductLot>(
      row,
      columns: columns?.call(ProductLot.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ProductLot] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ProductLot?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ProductLotUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ProductLot>(
      id,
      columnValues: columnValues(ProductLot.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ProductLot]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ProductLot>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ProductLotUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ProductLotTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ProductLotTable>? orderBy,
    _is.OrderByListBuilder<ProductLotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ProductLot>(
      columnValues: columnValues(ProductLot.t.updateTable),
      where: where(ProductLot.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ProductLot.t),
      orderByList: orderByList?.call(ProductLot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ProductLot]s in the list and returns the deleted rows.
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
  Future<List<ProductLot>> delete(
    _is.DatabaseSession session,
    List<ProductLot> rows, {
    _is.OrderByBuilder<ProductLotTable>? orderBy,
    _is.OrderByListBuilder<ProductLotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ProductLot>(
      rows,
      orderBy: orderBy?.call(ProductLot.t),
      orderByList: orderByList?.call(ProductLot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ProductLot].
  Future<ProductLot> deleteRow(
    _is.DatabaseSession session,
    ProductLot row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ProductLot>(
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
  Future<List<ProductLot>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ProductLotTable> where,
    _is.OrderByBuilder<ProductLotTable>? orderBy,
    _is.OrderByListBuilder<ProductLotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ProductLot>(
      where: where(ProductLot.t),
      orderBy: orderBy?.call(ProductLot.t),
      orderByList: orderByList?.call(ProductLot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ProductLotTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ProductLot>(
      where: where?.call(ProductLot.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ProductLot] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ProductLotTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ProductLot>(
      where: where(ProductLot.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
