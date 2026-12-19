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

/// A product identity: one GTIN, independent of any batch printed on a pack.
abstract class ScanProduct
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ScanProduct._({
    this.id,
    required this.gtin,
    required this.name,
    this.brand,
    required this.category,
    required this.source,
    required this.isDemo,
  });

  factory ScanProduct({
    int? id,
    required String gtin,
    required String name,
    String? brand,
    required String category,
    required String source,
    required bool isDemo,
  }) = _ScanProductImpl;

  factory ScanProduct.fromJson(Map<String, dynamic> jsonSerialization) {
    return ScanProduct(
      id: jsonSerialization['id'] as int?,
      gtin: jsonSerialization['gtin'] as String,
      name: jsonSerialization['name'] as String,
      brand: jsonSerialization['brand'] as String?,
      category: jsonSerialization['category'] as String,
      source: jsonSerialization['source'] as String,
      isDemo: _is.BoolJsonExtension.fromJson(jsonSerialization['isDemo']),
    );
  }

  static final t = ScanProductTable();

  static const db = ScanProductRepository._();

  @override
  int? id;

  /// Always stored as 14 digits, leading zeros kept. Never a number.
  String gtin;

  String name;

  String? brand;

  String category;

  /// Where this record came from, for example "AXIOM demo registry".
  String source;

  /// True for clearly labelled demonstration records.
  bool isDemo;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ScanProduct]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ScanProduct copyWith({
    int? id,
    String? gtin,
    String? name,
    String? brand,
    String? category,
    String? source,
    bool? isDemo,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ScanProduct',
      if (id != null) 'id': id,
      'gtin': gtin,
      'name': name,
      if (brand != null) 'brand': brand,
      'category': category,
      'source': source,
      'isDemo': isDemo,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ScanProduct',
      if (id != null) 'id': id,
      'gtin': gtin,
      'name': name,
      if (brand != null) 'brand': brand,
      'category': category,
      'source': source,
      'isDemo': isDemo,
    };
  }

  static ScanProductInclude include() {
    return ScanProductInclude._();
  }

  static ScanProductIncludeList includeList({
    _is.WhereExpressionBuilder<ScanProductTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScanProductTable>? orderBy,
    _is.OrderByListBuilder<ScanProductTable>? orderByList,
    ScanProductInclude? include,
  }) {
    return ScanProductIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ScanProduct.t),
      orderByList: orderByList?.call(ScanProduct.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ScanProductImpl extends ScanProduct {
  _ScanProductImpl({
    int? id,
    required String gtin,
    required String name,
    String? brand,
    required String category,
    required String source,
    required bool isDemo,
  }) : super._(
         id: id,
         gtin: gtin,
         name: name,
         brand: brand,
         category: category,
         source: source,
         isDemo: isDemo,
       );

  /// Returns a shallow copy of this [ScanProduct]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ScanProduct copyWith({
    Object? id = _Undefined,
    String? gtin,
    String? name,
    Object? brand = _Undefined,
    String? category,
    String? source,
    bool? isDemo,
  }) {
    return ScanProduct(
      id: id is int? ? id : this.id,
      gtin: gtin ?? this.gtin,
      name: name ?? this.name,
      brand: brand is String? ? brand : this.brand,
      category: category ?? this.category,
      source: source ?? this.source,
      isDemo: isDemo ?? this.isDemo,
    );
  }
}

class ScanProductUpdateTable extends _is.UpdateTable<ScanProductTable> {
  ScanProductUpdateTable(super.table);

  _is.ColumnValue<String, String> gtin(String value) => _is.ColumnValue(
    table.gtin,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> brand(String? value) => _is.ColumnValue(
    table.brand,
    value,
  );

  _is.ColumnValue<String, String> category(String value) => _is.ColumnValue(
    table.category,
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

class ScanProductTable extends _is.Table<int?> {
  ScanProductTable({super.tableRelation}) : super(tableName: 'axiom_product') {
    updateTable = ScanProductUpdateTable(this);
    gtin = _is.ColumnString(
      'gtin',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    brand = _is.ColumnString(
      'brand',
      this,
    );
    category = _is.ColumnString(
      'category',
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

  late final ScanProductUpdateTable updateTable;

  /// Always stored as 14 digits, leading zeros kept. Never a number.
  late final _is.ColumnString gtin;

  late final _is.ColumnString name;

  late final _is.ColumnString brand;

  late final _is.ColumnString category;

  /// Where this record came from, for example "AXIOM demo registry".
  late final _is.ColumnString source;

  /// True for clearly labelled demonstration records.
  late final _is.ColumnBool isDemo;

  @override
  List<_is.Column> get columns => [
    id,
    gtin,
    name,
    brand,
    category,
    source,
    isDemo,
  ];
}

class ScanProductInclude extends _is.IncludeObject {
  ScanProductInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ScanProduct.t;
}

class ScanProductIncludeList extends _is.IncludeList {
  ScanProductIncludeList._({
    _is.WhereExpressionBuilder<ScanProductTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ScanProduct.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ScanProduct.t;
}

class ScanProductRepository {
  const ScanProductRepository._();

  /// Returns a list of [ScanProduct]s matching the given query parameters.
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
  Future<List<ScanProduct>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScanProductTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScanProductTable>? orderBy,
    _is.OrderByListBuilder<ScanProductTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ScanProduct>(
      where: where?.call(ScanProduct.t),
      orderBy: orderBy?.call(ScanProduct.t),
      orderByList: orderByList?.call(ScanProduct.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ScanProduct]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ScanProduct.t`.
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
  _ida.Stream<List<ScanProduct>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScanProductTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScanProductTable>? orderBy,
    _is.OrderByListBuilder<ScanProductTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ScanProduct>(
      where: where?.call(ScanProduct.t),
      orderBy: orderBy?.call(ScanProduct.t),
      orderByList: orderByList?.call(ScanProduct.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ScanProduct] matching the given query parameters.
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
  Future<ScanProduct?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScanProductTable>? where,
    int? offset,
    _is.OrderByBuilder<ScanProductTable>? orderBy,
    _is.OrderByListBuilder<ScanProductTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ScanProduct>(
      where: where?.call(ScanProduct.t),
      orderBy: orderBy?.call(ScanProduct.t),
      orderByList: orderByList?.call(ScanProduct.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ScanProduct] by its [id] or null if no such row exists.
  Future<ScanProduct?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ScanProduct>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ScanProduct]s in the list and returns the inserted rows.
  ///
  /// The returned [ScanProduct]s will have their `id` fields set.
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
  Future<List<ScanProduct>> insert(
    _is.DatabaseSession session,
    List<ScanProduct> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ScanProduct>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ScanProduct] and returns the inserted row.
  ///
  /// The returned [ScanProduct] will have its `id` field set.
  Future<ScanProduct> insertRow(
    _is.DatabaseSession session,
    ScanProduct row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ScanProduct>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ScanProduct]s in the list and returns the resulting rows.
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
  /// The returned [ScanProduct]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ScanProduct>> upsert(
    _is.DatabaseSession session,
    List<ScanProduct> rows, {
    required _is.ColumnSelections<ScanProductTable> conflictColumns,
    _is.ColumnSelections<ScanProductTable>? updateColumns,
    _is.WhereExpressionBuilder<ScanProductTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ScanProduct>(
      rows,
      conflictColumns: conflictColumns(ScanProduct.t),
      updateColumns: updateColumns?.call(ScanProduct.t),
      updateWhere: updateWhere?.call(ScanProduct.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ScanProduct] and returns the resulting row.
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
  /// The returned [ScanProduct] will have its `id` field set.
  Future<ScanProduct?> upsertRow(
    _is.DatabaseSession session,
    ScanProduct row, {
    required _is.ColumnSelections<ScanProductTable> conflictColumns,
    _is.ColumnSelections<ScanProductTable>? updateColumns,
    _is.WhereExpressionBuilder<ScanProductTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ScanProduct>(
      row,
      conflictColumns: conflictColumns(ScanProduct.t),
      updateColumns: updateColumns?.call(ScanProduct.t),
      updateWhere: updateWhere?.call(ScanProduct.t),
      transaction: transaction,
    );
  }

  /// Updates all [ScanProduct]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ScanProduct>> update(
    _is.DatabaseSession session,
    List<ScanProduct> rows, {
    _is.ColumnSelections<ScanProductTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ScanProduct>(
      rows,
      columns: columns?.call(ScanProduct.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ScanProduct]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ScanProduct> updateRow(
    _is.DatabaseSession session,
    ScanProduct row, {
    _is.ColumnSelections<ScanProductTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ScanProduct>(
      row,
      columns: columns?.call(ScanProduct.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ScanProduct] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ScanProduct?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ScanProductUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ScanProduct>(
      id,
      columnValues: columnValues(ScanProduct.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ScanProduct]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ScanProduct>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ScanProductUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ScanProductTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScanProductTable>? orderBy,
    _is.OrderByListBuilder<ScanProductTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ScanProduct>(
      columnValues: columnValues(ScanProduct.t.updateTable),
      where: where(ScanProduct.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ScanProduct.t),
      orderByList: orderByList?.call(ScanProduct.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ScanProduct]s in the list and returns the deleted rows.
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
  Future<List<ScanProduct>> delete(
    _is.DatabaseSession session,
    List<ScanProduct> rows, {
    _is.OrderByBuilder<ScanProductTable>? orderBy,
    _is.OrderByListBuilder<ScanProductTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ScanProduct>(
      rows,
      orderBy: orderBy?.call(ScanProduct.t),
      orderByList: orderByList?.call(ScanProduct.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ScanProduct].
  Future<ScanProduct> deleteRow(
    _is.DatabaseSession session,
    ScanProduct row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ScanProduct>(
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
  Future<List<ScanProduct>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ScanProductTable> where,
    _is.OrderByBuilder<ScanProductTable>? orderBy,
    _is.OrderByListBuilder<ScanProductTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ScanProduct>(
      where: where(ScanProduct.t),
      orderBy: orderBy?.call(ScanProduct.t),
      orderByList: orderByList?.call(ScanProduct.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScanProductTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ScanProduct>(
      where: where?.call(ScanProduct.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ScanProduct] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ScanProductTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ScanProduct>(
      where: where(ScanProduct.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
