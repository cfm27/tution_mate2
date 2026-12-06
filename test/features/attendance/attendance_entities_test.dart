import 'package:flutter_test/flutter_test.dart';
import 'package:tuition_mate/features/attendance/domain/attendance_entities.dart';

void main() {
  group('AttendanceRecord', () {
    test('normalizedDate strips time component', () {
      final record = AttendanceRecord(
        id: '1',
        studentId: 'stu-1',
        batchId: 'batch-1',
        date: DateTime(2024, 1, 15, 14, 30, 45),
        status: AttendanceStatus.present,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(record.normalizedDate, DateTime(2024, 1, 15));
    });

    test('statusLabel returns correct labels', () {
      expect(AttendanceRecord(
        id: '1', studentId: 's', batchId: 'b',
        date: DateTime.now(), status: AttendanceStatus.present,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      ).statusLabel, 'Present');

      expect(AttendanceRecord(
        id: '1', studentId: 's', batchId: 'b',
        date: DateTime.now(), status: AttendanceStatus.absent,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      ).statusLabel, 'Absent');

      expect(AttendanceRecord(
        id: '1', studentId: 's', batchId: 'b',
        date: DateTime.now(), status: AttendanceStatus.late,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      ).statusLabel, 'Late');

      expect(AttendanceRecord(
        id: '1', studentId: 's', batchId: 'b',
        date: DateTime.now(), status: AttendanceStatus.excused,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      ).statusLabel, 'Excused');
    });

    test('statusShort returns correct abbreviations', () {
      expect(AttendanceRecord(
        id: '1', studentId: 's', batchId: 'b',
        date: DateTime.now(), status: AttendanceStatus.present,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      ).statusShort, 'P');

      expect(AttendanceRecord(
        id: '1', studentId: 's', batchId: 'b',
        date: DateTime.now(), status: AttendanceStatus.absent,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      ).statusShort, 'A');

      expect(AttendanceRecord(
        id: '1', studentId: 's', batchId: 'b',
        date: DateTime.now(), status: AttendanceStatus.late,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      ).statusShort, 'L');

      expect(AttendanceRecord(
        id: '1', studentId: 's', batchId: 'b',
        date: DateTime.now(), status: AttendanceStatus.excused,
        createdAt: DateTime.now(), updatedAt: DateTime.now(),
      ).statusShort, 'E');
    });
  });

  group('MonthlyAttendanceSummary', () {
    test('percentage calculation', () {
      final summary = MonthlyAttendanceSummary(
        studentId: '1',
        studentName: 'Test',
        batchId: 'b1',
        year: 2024,
        month: 1,
        classesHeld: 10,
        presentCount: 8,
        absentCount: 2,
        lateCount: 0,
        excusedCount: 0,
        percentage: 80.0,
      );

      expect(summary.totalRecorded, 10);
      expect(summary.percentage, 80.0);
    });

    test('zero classes held gives zero percentage', () {
      final summary = MonthlyAttendanceSummary(
        studentId: '1',
        studentName: 'Test',
        batchId: 'b1',
        year: 2024,
        month: 1,
        classesHeld: 0,
        presentCount: 0,
        absentCount: 0,
        lateCount: 0,
        excusedCount: 0,
        percentage: 0.0,
      );

      expect(summary.totalRecorded, 0);
      expect(summary.percentage, 0.0);
    });
  });

  group('BatchBillingConfig', () {
    test('monthly fixed mode returns fixed fee', () {
      final config = BatchBillingConfig(
        batchId: 'b1',
        mode: BillingMode.monthlyFixed,
        monthlyFixedFee: 5000,
        perClassFee: 200,
        minClassesPerMonth: 8,
      );

      final summary = MonthlyAttendanceSummary(
        studentId: '1',
        studentName: 'Test',
        batchId: 'b1',
        year: 2024,
        month: 1,
        classesHeld: 10,
        presentCount: 5,
        absentCount: 5,
        lateCount: 0,
        excusedCount: 0,
        percentage: 50.0,
      );

      expect(config.calculateFee(summary), 5000);
    });

    test('per class mode calculates based on attendance', () {
      final config = BatchBillingConfig(
        batchId: 'b1',
        mode: BillingMode.perClass,
        monthlyFixedFee: 5000,
        perClassFee: 200,
        minClassesPerMonth: 8,
      );

      final summary = MonthlyAttendanceSummary(
        studentId: '1',
        studentName: 'Test',
        batchId: 'b1',
        year: 2024,
        month: 1,
        classesHeld: 10,
        presentCount: 6,
        absentCount: 4,
        lateCount: 0,
        excusedCount: 0,
        percentage: 60.0,
      );

      // 6 present + 0 late = 6 billable, but min 8 => 8 * 200 = 1600
      expect(config.calculateFee(summary), 1600);
    });

    test('per class mode respects minimum when attendance is high', () {
      final config = BatchBillingConfig(
        batchId: 'b1',
        mode: BillingMode.perClass,
        monthlyFixedFee: 5000,
        perClassFee: 200,
        minClassesPerMonth: 8,
      );

      final summary = MonthlyAttendanceSummary(
        studentId: '1',
        studentName: 'Test',
        batchId: 'b1',
        year: 2024,
        month: 1,
        classesHeld: 12,
        presentCount: 10,
        absentCount: 2,
        lateCount: 0,
        excusedCount: 0,
        percentage: 83.3,
      );

      // 10 billable > min 8 => 10 * 200 = 2000
      expect(config.calculateFee(summary), 2000);
    });
  });

  group('LowAttendanceStudent', () {
    test('creates correctly', () {
      final student = LowAttendanceStudent(
        studentId: '1',
        studentName: 'Test Student',
        batchId: 'b1',
        percentage: 65.0,
        classesMissed: 5,
      );

      expect(student.studentName, 'Test Student');
      expect(student.percentage, 65.0);
      expect(student.classesMissed, 5);
    });
  });
}
