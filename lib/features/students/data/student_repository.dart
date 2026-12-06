import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/student_entity.dart';

/// Repository for student CRUD operations.
class StudentRepository {
  StudentRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  /// Stream of all non-deleted students.
  Stream<List<Student>> watchStudents({String? batchId, String? status}) {
    final query = _db.select(_db.students)
      ..where((s) => s.isDeleted.equals(false));

    if (status != null && status != 'all') {
      query.where((s) => s.status.equals(status));
    }

    if (batchId != null && batchId.isNotEmpty) {
      final studentIdsInBatch = _db.selectOnly(_db.studentBatches)
        ..addColumns([_db.studentBatches.studentId])
        ..where(_db.studentBatches.batchId.equals(batchId));
      query.where((s) => s.id.isInQuery(studentIdsInBatch));
    }

    query.orderBy([(s) => OrderingTerm.asc(s.name)]);

    return query.watch().map((rows) => rows.map(_fromRow).toList());
  }

  /// Get a single student by id.
  Future<Student?> getStudent(String id) async {
    final row = await (_db.select(_db.students)
          ..where((s) => s.id.equals(id) & s.isDeleted.equals(false)))
        .getSingleOrNull();
    return row != null ? _fromRow(row) : null;
  }

  /// Create a new student.
  Future<String> createStudent(Student student) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.students).insert(
          StudentsCompanion(
            id: Value(id),
            name: Value(student.name),
            photoPath: Value(student.photoPath),
            guardianName: Value(student.guardianName),
            guardianPhone: Value(student.guardianPhone),
            studentPhone: Value(student.studentPhone),
            address: Value(student.address),
            school: Value(student.school),
            classLevel: Value(student.classLevel),
            joinedOn: Value(student.joinedOn),
            status: Value(student.status),
            notes: Value(student.notes),
            monthlyFeeOverride: Value(student.monthlyFeeOverride),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return id;
  }

  /// Update an existing student.
  Future<void> updateStudent(Student student) async {
    await _db.update(_db.students).replace(
          StudentsCompanion(
            id: Value(student.id),
            name: Value(student.name),
            photoPath: Value(student.photoPath),
            guardianName: Value(student.guardianName),
            guardianPhone: Value(student.guardianPhone),
            studentPhone: Value(student.studentPhone),
            address: Value(student.address),
            school: Value(student.school),
            classLevel: Value(student.classLevel),
            joinedOn: Value(student.joinedOn),
            status: Value(student.status),
            notes: Value(student.notes),
            monthlyFeeOverride: Value(student.monthlyFeeOverride),
            createdAt: Value(student.createdAt),
            updatedAt: Value(DateTime.now()),
            isDeleted: Value(student.isDeleted),
          ),
        );
  }

  /// Soft-delete a student.
  Future<void> deleteStudent(String id) async {
    await (_db.update(_db.students)..where((s) => s.id.equals(id))).write(
      StudentsCompanion(
        status: const Value('left'),
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Restore a soft-deleted student.
  Future<void> restoreStudent(String id) async {
    await (_db.update(_db.students)..where((s) => s.id.equals(id))).write(
      StudentsCompanion(
        status: const Value('active'),
        isDeleted: const Value(false),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Check if a phone number already exists (for duplicate detection).
  Future<bool> phoneExists(String phone, {String? excludeId}) async {
    var query = _db.select(_db.students)
      ..where((s) =>
          (s.guardianPhone.equals(phone) | s.studentPhone.equals(phone)) &
          s.isDeleted.equals(false));

    if (excludeId != null) {
      query = query..where((s) => s.id.isNotValue(excludeId));
    }

    final result = await query.get();
    return result.isNotEmpty;
  }

  /// Add student to a batch.
  Future<void> addToBatch(String studentId, String batchId) async {
    await _db.into(_db.studentBatches).insert(
          StudentBatchesCompanion(
            studentId: Value(studentId),
            batchId: Value(batchId),
          ),
        );
  }

  /// Remove student from a batch.
  Future<void> removeFromBatch(String studentId, String batchId) async {
    await (_db.delete(_db.studentBatches)
      ..where((sb) =>
          sb.studentId.equals(studentId) & sb.batchId.equals(batchId)))
        .go();
  }

  Student _fromRow(StudentRow row) => Student(
        id: row.id,
        name: row.name,
        photoPath: row.photoPath,
        guardianName: row.guardianName,
        guardianPhone: row.guardianPhone,
        studentPhone: row.studentPhone,
        address: row.address,
        school: row.school,
        classLevel: row.classLevel,
        joinedOn: row.joinedOn,
        status: row.status,
        notes: row.notes,
        monthlyFeeOverride: row.monthlyFeeOverride,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
        isDeleted: row.isDeleted,
      );
}
