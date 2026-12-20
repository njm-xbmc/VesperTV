// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only

import 'package:sqflite/sqflite.dart';

/// What a database was busy with when [DbPings] waited on it
/// (claude/stall-diag, 2026-12-19). The owner's Homatics (LOG-FZA7RM) had
/// `dbWait catalog=19714ms` 90 s after launch and nothing said what held
/// the catalog. sqflite runs one database's calls one at a time, so the
/// calls still out when a ping waits are, oldest first, the one running
/// and those queued behind it.
///
/// [DbBusy.track] hands out a [Database] that records each call while it
/// is out (operation + table, the catalog method that made it and who
/// called that); [DbBusy.describe] is the `busy[...]` part of `MainStall:`.
/// No SQL text or values are kept: only table and method names.
/// Diagnostics only: every call goes to the real database unchanged.
class DbBusy {
  DbBusy._();

  static final Map<String, List<_Call>> _out = {};
  static int _seq = 0;

  /// [db] with its calls recorded under [label] (`catalog`).
  static Database track(String label, Database db) =>
      db is _TrackedDatabase ? db : _TrackedDatabase(label, db);

  static _Call _start(String label, String what) {
    final call = _Call(++_seq, what, StackTrace.current, DateTime.now());
    (_out[label] ??= []).add(call);
    return call;
  }

  static void _end(String label, _Call call) => _out[label]?.remove(call);

  /// The calls out on [label], oldest first, at most [max]:
  /// `query vod_channels in vodTmdbIds<-TrackerSync.sync 18.4s`, plus
  /// `+N more`. Null when none.
  static String? describe(String label, {int max = 3, DateTime? now}) {
    final out = _out[label];
    if (out == null || out.isEmpty) return null;
    final at = now ?? DateTime.now();
    final shown = [
      for (final c in out.take(max))
        '${c.what}${c.where} '
            '${(at.difference(c.started).inMilliseconds / 1000).toStringAsFixed(1)}s'
    ];
    final more = out.length - shown.length;
    return '$label busy[${shown.join(', ')}${more > 0 ? ', +$more more' : ''}]';
  }

  /// `select vod_channels`: the statement's first word and the table it
  /// names (FROM / INTO / UPDATE / TABLE / INDEX ... ON), never its values.
  static String summarize(String sql) {
    final s = sql.trimLeft();
    final op = RegExp(r'^\w+').firstMatch(s)?.group(0)?.toLowerCase() ?? '?';
    final table = RegExp(
            r'\b(?:from|into|update|table|on)\s+["`\[]?([A-Za-z_][\w]*)',
            caseSensitive: false)
        .firstMatch(s)
        ?.group(1);
    return table == null ? op : '$op $table';
  }

  static void debugReset() {
    _out.clear();
    _seq = 0;
  }
}

class _Call {
  _Call(this.id, this.what, this._stack, this.started);
  final int id;
  final String what;
  final StackTrace _stack;
  final DateTime started;

  String? _where;

  /// ` in method<-caller`: the first two app frames outside this file.
  String get where => _where ??= _whereOf(_stack);

  static String _whereOf(StackTrace stack) {
    final frame =
        RegExp(r'#\d+\s+(.+?) \((?:package:nox_iptv/|[^)]*/test/)([^)]+)\)');
    final names = <String>[];
    for (final line in stack.toString().split('\n')) {
      final m = frame.firstMatch(line);
      if (m == null || m.group(2)!.contains('db_busy.dart')) continue;
      var name = m.group(1)!.replaceAll('<anonymous closure>', '<closure>');
      // CatalogDatabase.vodTmdbIds -> vodTmdbIds (the class is the label).
      if (names.isEmpty) name = name.replaceFirst(RegExp(r'^\w+\.'), '');
      names.add(name);
      if (names.length == 2) break;
    }
    return names.isEmpty ? '' : ' in ${names.join('<-')}';
  }
}

class _TrackedDatabase implements Database {
  _TrackedDatabase(this._label, this._db);
  final String _label;
  final Database _db;

  Future<T> _track<T>(String what, Future<T> Function() body) async {
    final call = DbBusy._start(_label, what);
    try {
      return await body();
    } finally {
      DbBusy._end(_label, call);
    }
  }

  @override
  Database get database => _db;

  @override
  String get path => _db.path;

  @override
  bool get isOpen => _db.isOpen;

  @override
  Future<void> close() => _db.close();

  @override
  Future<T> transaction<T>(Future<T> Function(Transaction txn) action,
          {bool? exclusive}) =>
      _track(
          'transaction', () => _db.transaction(action, exclusive: exclusive));

  @override
  Future<T> readTransaction<T>(Future<T> Function(Transaction txn) action) =>
      _track('readTransaction', () => _db.readTransaction(action));

  @override
  Batch batch() => _TrackedBatch(this, _db.batch());

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) =>
      _track(DbBusy.summarize(sql), () => _db.execute(sql, arguments));

  @override
  Future<int> rawInsert(String sql, [List<Object?>? arguments]) =>
      _track(DbBusy.summarize(sql), () => _db.rawInsert(sql, arguments));

  @override
  Future<int> insert(String table, Map<String, Object?> values,
          {String? nullColumnHack, ConflictAlgorithm? conflictAlgorithm}) =>
      _track(
          'insert $table',
          () => _db.insert(table, values,
              nullColumnHack: nullColumnHack,
              conflictAlgorithm: conflictAlgorithm));

  @override
  Future<List<Map<String, Object?>>> query(String table,
          {bool? distinct,
          List<String>? columns,
          String? where,
          List<Object?>? whereArgs,
          String? groupBy,
          String? having,
          String? orderBy,
          int? limit,
          int? offset}) =>
      _track(
          'query $table',
          () => _db.query(table,
              distinct: distinct,
              columns: columns,
              where: where,
              whereArgs: whereArgs,
              groupBy: groupBy,
              having: having,
              orderBy: orderBy,
              limit: limit,
              offset: offset));

  @override
  Future<List<Map<String, Object?>>> rawQuery(String sql,
          [List<Object?>? arguments]) =>
      _track(DbBusy.summarize(sql), () => _db.rawQuery(sql, arguments));

  @override
  Future<QueryCursor> rawQueryCursor(String sql, List<Object?>? arguments,
          {int? bufferSize}) =>
      _track(DbBusy.summarize(sql),
          () => _db.rawQueryCursor(sql, arguments, bufferSize: bufferSize));

  @override
  Future<QueryCursor> queryCursor(String table,
          {bool? distinct,
          List<String>? columns,
          String? where,
          List<Object?>? whereArgs,
          String? groupBy,
          String? having,
          String? orderBy,
          int? limit,
          int? offset,
          int? bufferSize}) =>
      _track(
          'query $table',
          () => _db.queryCursor(table,
              distinct: distinct,
              columns: columns,
              where: where,
              whereArgs: whereArgs,
              groupBy: groupBy,
              having: having,
              orderBy: orderBy,
              limit: limit,
              offset: offset,
              bufferSize: bufferSize));

  @override
  Future<int> rawUpdate(String sql, [List<Object?>? arguments]) =>
      _track(DbBusy.summarize(sql), () => _db.rawUpdate(sql, arguments));

  @override
  Future<int> update(String table, Map<String, Object?> values,
          {String? where,
          List<Object?>? whereArgs,
          ConflictAlgorithm? conflictAlgorithm}) =>
      _track(
          'update $table',
          () => _db.update(table, values,
              where: where,
              whereArgs: whereArgs,
              conflictAlgorithm: conflictAlgorithm));

  @override
  Future<int> rawDelete(String sql, [List<Object?>? arguments]) =>
      _track(DbBusy.summarize(sql), () => _db.rawDelete(sql, arguments));

  @override
  Future<int> delete(String table, {String? where, List<Object?>? whereArgs}) =>
      _track('delete $table',
          () => _db.delete(table, where: where, whereArgs: whereArgs));

  @override
  // ignore: deprecated_member_use
  Future<T> devInvokeMethod<T>(String method, [Object? arguments]) =>
      // ignore: deprecated_member_use
      _db.devInvokeMethod<T>(method, arguments);

  @override
  // ignore: deprecated_member_use
  Future<T> devInvokeSqlMethod<T>(String method, String sql,
          [List<Object?>? arguments]) =>
      // ignore: deprecated_member_use
      _db.devInvokeSqlMethod<T>(method, sql, arguments);
}

/// A batch's commit / apply is recorded as `batch N ops` (its first
/// statement's summary).
class _TrackedBatch implements Batch {
  _TrackedBatch(this._owner, this._batch);
  final _TrackedDatabase _owner;
  final Batch _batch;
  String? _first;

  void _saw(String what) => _first ??= what;

  String get _what =>
      'batch ${_batch.length}${_first == null ? '' : ' $_first'}';

  @override
  Future<List<Object?>> commit(
          {bool? exclusive, bool? noResult, bool? continueOnError}) =>
      _owner._track(
          _what,
          () => _batch.commit(
              exclusive: exclusive,
              noResult: noResult,
              continueOnError: continueOnError));

  @override
  Future<List<Object?>> apply({bool? noResult, bool? continueOnError}) =>
      _owner._track(
          _what,
          () => _batch.apply(
              noResult: noResult, continueOnError: continueOnError));

  @override
  int get length => _batch.length;

  @override
  void rawInsert(String sql, [List<Object?>? arguments]) {
    _saw(DbBusy.summarize(sql));
    _batch.rawInsert(sql, arguments);
  }

  @override
  void insert(String table, Map<String, Object?> values,
      {String? nullColumnHack, ConflictAlgorithm? conflictAlgorithm}) {
    _saw('insert $table');
    _batch.insert(table, values,
        nullColumnHack: nullColumnHack, conflictAlgorithm: conflictAlgorithm);
  }

  @override
  void rawUpdate(String sql, [List<Object?>? arguments]) {
    _saw(DbBusy.summarize(sql));
    _batch.rawUpdate(sql, arguments);
  }

  @override
  void update(String table, Map<String, Object?> values,
      {String? where,
      List<Object?>? whereArgs,
      ConflictAlgorithm? conflictAlgorithm}) {
    _saw('update $table');
    _batch.update(table, values,
        where: where,
        whereArgs: whereArgs,
        conflictAlgorithm: conflictAlgorithm);
  }

  @override
  void rawDelete(String sql, [List<Object?>? arguments]) {
    _saw(DbBusy.summarize(sql));
    _batch.rawDelete(sql, arguments);
  }

  @override
  void delete(String table, {String? where, List<Object?>? whereArgs}) {
    _saw('delete $table');
    _batch.delete(table, where: where, whereArgs: whereArgs);
  }

  @override
  void execute(String sql, [List<Object?>? arguments]) {
    _saw(DbBusy.summarize(sql));
    _batch.execute(sql, arguments);
  }

  @override
  void query(String table,
      {bool? distinct,
      List<String>? columns,
      String? where,
      List<Object?>? whereArgs,
      String? groupBy,
      String? having,
      String? orderBy,
      int? limit,
      int? offset}) {
    _saw('query $table');
    _batch.query(table,
        distinct: distinct,
        columns: columns,
        where: where,
        whereArgs: whereArgs,
        groupBy: groupBy,
        having: having,
        orderBy: orderBy,
        limit: limit,
        offset: offset);
  }

  @override
  void rawQuery(String sql, [List<Object?>? arguments]) {
    _saw(DbBusy.summarize(sql));
    _batch.rawQuery(sql, arguments);
  }
}
