import 'package:drift/drift.dart' hide Batch;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/batch_entity.dart';

/// Repository for batch CRUD operations.
class BatchRepository {
  BatchRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Stream of all batches (active first, then archived).
  Stream<List<Batch>> watchBatches({bool? isActive}) {
    final query = _db.select(_db.batches)
      ..where((b) => b.isDeleted.equals(false));

    if (isActive != null) {
      query..where((b) => b.isActive.equals(isActive));
    }

    query..orderBy([(b) => OrderingTerm.asc(b.name)]);

    return query.watch().map((rows) => rows.map(_fromRow).toList());
  }

  /// Get a single batch by id.
  Future<Batch?> getBatch(String id) async {
    final row = await (_db.select(_db.batches)
          ..where((b) => b.id.equals(id) & b.isDeleted.equals(false)))
        .getSingleOrNull();
    return row != null ? _fromRow(row) : null;
  }

  /// Create a new batch.
  Future<String> createBatch(Batch batch) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.batches).insert(
          BatchesCompanion(
            id: Value(id),
            name: Value(batch.name),
            subject: Value(batch.subject),
            classLevel: Value(batch.classLevel),
            scheduleDays: Value(batch.scheduleDays.join(',')),
            startTime: Value(batch.startTime),
            endTime: Value(batch.endTime),
            defaultMonthlyFee: Value(batch.defaultMonthlyFee),
            isActive: Value(batch.isActive),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return id;
  }

  /// Update an existing batch.
  Future<void> updateBatch(Batch batch) async {
    await _db.update(_db.batches).replace(
          BatchesCompanion(
            id: Value(batch.id),
            name: Value(batch.name),
            subject: Value(batch.subject),
            classLevel: Value(batch.classLevel),
            scheduleDays: Value(batch.scheduleDays.join(',')),
            startTime: Value(batch.startTime),
            endTime: Value(batch.endTime),
            defaultMonthlyFee: Value(batch.defaultMonthlyFee),
            isActive: Value(batch.isActive),
            createdAt: Value(batch.createdAt),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  /// Soft-delete a batch (archive).
  Future<void> archiveBatch(String id) async {
    await (_db.update(_db.batches)..where((b) => b.id.equals(id))).write(
      BatchesCompanion(
        isActive: const Value(false),
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Restore an archived batch.
  Future<void> restoreBatch(String id) async {
    await (_db.update(_db.batches)..where((b) => b.id.equals(id))).write(
      BatchesCompanion(
        isActive: const Value(true),
        isDeleted: const Value(false),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Batch _fromRow(BatchRow row) => Batch(
        id: row.id,
        name: row.name,
        subject: row.subject,
        classLevel: row.classLevel,
        scheduleDays: (row.scheduleDays ?? '').split(',').where((e) => e.isNotEmpty).toList(),
        startTime: row.startTime,
        endTime: row.endTime,
        defaultMonthlyFee: row.defaultMonthlyFee,
        isActive: row.isActive,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );
}
