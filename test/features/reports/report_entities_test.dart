import 'package:flutter_test/flutter_test.dart';
import 'package:tuition_mate/features/reports/domain/report_entities.dart';

void main() {
  group('DashboardSummary', () {
    test('calculates collection rate correctly', () {
      const summary = DashboardSummary(
        expected: 10000,
        collected: 7500,
        pending: 2500,
        collectionRate: 0.75,
        overdueCount: 5,
        todayClassesCount: 3,
        todayAttendanceTaken: 2,
        recentPaymentsSum: 1500,
      );

      expect(summary.collectionRate, 0.75);
      expect(summary.pending, 2500);
    });

    test('zero expected gives zero collection rate', () {
      const summary = DashboardSummary(
        expected: 0,
        collected: 0,
        pending: 0,
        collectionRate: 0,
        overdueCount: 0,
        todayClassesCount: 0,
        todayAttendanceTaken: 0,
        recentPaymentsSum: 0,
      );

      expect(summary.collectionRate, 0);
    });
  });

  group('ReportDateRange', () {
    test('formats label correctly', () {
      final range = ReportDateRange(
        start: DateTime(2024, 1, 15),
        end: DateTime(2024, 6, 20),
      );

      expect(range.label, '15 Jan 2024 - 20 Jun 2024');
    });
  });

  group('AgingBucket', () {
    test('creates correctly', () {
      const bucket = AgingBucket(
        label: '0-30 days',
        amount: 5000,
        count: 3,
        color: Color(0xFF16A34A),
      );

      expect(bucket.label, '0-30 days');
      expect(bucket.amount, 5000);
      expect(bucket.count, 3);
    });
  });

  group('BatchIncomeSummary', () {
    test('calculates collection rate', () {
      const summary = BatchIncomeSummary(
        batchId: 'b1',
        batchName: 'Batch A',
        collected: 8000,
        expected: 10000,
        studentCount: 20,
        collectionRate: 0.8,
      );

      expect(summary.collectionRate, 0.8);
    });
  });

  group('PaymentMethodBreakdown', () {
    test('calculates percentage', () {
      const breakdown = PaymentMethodBreakdown(
        method: 'cash',
        amount: 5000,
        count: 10,
        percentage: 0.5,
      );

      expect(breakdown.percentage, 0.5);
    });
  });

  group('ProfitSummary', () {
    test('calculates net profit and margin', () {
      const profit = ProfitSummary(
        totalIncome: 100000,
        totalExpenses: 30000,
        netProfit: 70000,
        profitMargin: 0.7,
      );

      expect(profit.netProfit, 70000);
      expect(profit.profitMargin, 0.7);
    });

    test('handles zero income', () {
      const profit = ProfitSummary(
        totalIncome: 0,
        totalExpenses: 10000,
        netProfit: -10000,
        profitMargin: 0,
      );

      expect(profit.profitMargin, 0);
    });
  });

  group('MonthlyIncome', () {
    test('creates correctly', () {
      const income = MonthlyIncome(
        period: '2024-01',
        amount: 50000,
        expected: 60000,
        invoiceCount: 25,
      );

      expect(income.period, '2024-01');
      expect(income.amount, 50000);
    });
  });

  group('OverdueStudent', () {
    test('urgency label for critical', () {
      final student = OverdueStudent(
        studentId: '1',
        studentName: 'Test',
        guardianName: 'Guardian',
        guardianPhone: '01712345678',
        batchName: 'Batch A',
        amountDue: 5000,
        overdueDays: 65,
        dueDate: DateTime.now().subtract(const Duration(days: 65)),
      );

      expect(student.urgencyLabel, 'Critical');
    });

    test('urgency label for high', () {
      final student = OverdueStudent(
        studentId: '1',
        studentName: 'Test',
        guardianName: 'Guardian',
        guardianPhone: '01712345678',
        batchName: 'Batch A',
        amountDue: 5000,
        overdueDays: 45,
        dueDate: DateTime.now().subtract(const Duration(days: 45)),
      );

      expect(student.urgencyLabel, 'High');
    });

    test('urgency label for medium', () {
      final student = OverdueStudent(
        studentId: '1',
        studentName: 'Test',
        guardianName: 'Guardian',
        guardianPhone: '01712345678',
        batchName: 'Batch A',
        amountDue: 5000,
        overdueDays: 20,
        dueDate: DateTime.now().subtract(const Duration(days: 20)),
      );

      expect(student.urgencyLabel, 'Medium');
    });

    test('urgency label for low', () {
      final student = OverdueStudent(
        studentId: '1',
        studentName: 'Test',
        guardianName: 'Guardian',
        guardianPhone: '01712345678',
        batchName: 'Batch A',
        amountDue: 5000,
        overdueDays: 5,
        dueDate: DateTime.now().subtract(const Duration(days: 5)),
      );

      expect(student.urgencyLabel, 'Low');
    });
  });

  group('TodayClass', () {
    test('creates correctly', () {
      final cls = TodayClass(
        batchId: 'b1',
        batchName: 'Batch A',
        subject: 'Math',
        classLevel: 'Grade 8',
        startTime: '16:00',
        endTime: '17:30',
        totalStudents: 15,
        attendanceTaken: 0,
        isScheduled: true,
      );

      expect(cls.timeRange, '16:00 - 17:30');
    });
  });
}
