import 'package:flutter_test/flutter_test.dart';
import 'package:tuition_mate/features/reminders/data/reminder_template_engine.dart';
import 'package:tuition_mate/features/reminders/domain/reminder_entities.dart';

void main() {
  group('ReminderTemplateEngine.fill', () {
    const ctx = ReminderContext(
      studentName: 'Ayesha Rahman',
      guardianName: 'Mr. Rahman',
      periodMonth: 'January 2026',
      amount: 2500,
      dueDate: DateTime(2026, 1, 15),
      teacherName: 'Mrs. Karim',
      instituteName: 'Bright Minds Coaching',
    );

    test('replaces all variables correctly', () {
      const template =
          'Hi {guardian}, {student} owes ৳{amount} for {month} due {due_date}. — {teacher}, {institute}';
      final filled = ReminderTemplateEngine.fill(template, ctx);

      expect(filled, contains('Mr. Rahman'));
      expect(filled, contains('Ayesha Rahman'));
      expect(filled, contains('2500'));
      expect(filled, contains('January 2026'));
      expect(filled, contains('15 Jan 2026'));
      expect(filled, contains('Mrs. Karim'));
      expect(filled, contains('Bright Minds Coaching'));
    });

    test('handles missing variables gracefully', () {
      const template = 'Hi {guardian}, {unknown}';
      final filled = ReminderTemplateEngine.fill(template, ctx);

      expect(filled, contains('Mr. Rahman'));
      expect(filled, contains('{unknown}')); // unchanged
    });

    test('works with Bengali template', () {
      const template = 'প্রিয় {guardian}, {student}-এর {month} মাসের ফি (৳{amount}) {due_date} তারিখে বাকি ছিল। — {teacher}, {institute}';
      final filled = ReminderTemplateEngine.fill(template, ctx);

      expect(filled, contains('প্রিয় Mr. Rahman'));
      expect(filled, contains('Ayesha Rahman'));
      expect(filled, contains('2500'));
      expect(filled, contains('January 2026'));
    });
  });

  group('ReminderTemplateEngine.extractVariables', () {
    test('extracts all variable names', () {
      const template = 'Hi {guardian}, {student} owes ৳{amount} for {month} due {due_date}. — {teacher}, {institute}';
      final vars = ReminderTemplateEngine.extractVariables(template);

      expect(vars, equals({'guardian', 'student', 'amount', 'month', 'due_date', 'teacher', 'institute'}));
    });

    test('handles duplicates', () {
      const template = 'Hi {guardian}, {guardian}';
      final vars = ReminderTemplateEngine.extractVariables(template);

      expect(vars, equals({'guardian'}));
    });
  });

  group('ReminderCandidate.urgencyScore', () {
    test('higher for more overdue days', () {
      final candidate1 = ReminderCandidate(
        studentId: '1',
        studentName: 'A',
        guardianName: 'G',
        guardianPhone: '01712345678',
        invoiceId: 'inv-1',
        periodMonth: '2026-01',
        amount: 1000,
        dueDate: DateTime.now().subtract(const Duration(days: 30)),
        overdueDays: 30,
      );

      final candidate2 = ReminderCandidate(
        studentId: '2',
        studentName: 'B',
        guardianName: 'G',
        guardianPhone: '01712345678',
        invoiceId: 'inv-2',
        periodMonth: '2026-01',
        amount: 1000,
        dueDate: DateTime.now().subtract(const Duration(days: 5)),
        overdueDays: 5,
      );

      expect(candidate1.urgencyScore, greaterThan(candidate2.urgencyScore));
    });

    test('higher for larger amount', () {
      final candidate1 = ReminderCandidate(
        studentId: '1',
        studentName: 'A',
        guardianName: 'G',
        guardianPhone: '01712345678',
        invoiceId: 'inv-1',
        periodMonth: '2026-01',
        amount: 5000,
        dueDate: DateTime.now().subtract(const Duration(days: 10)),
        overdueDays: 10,
      );

      final candidate2 = ReminderCandidate(
        studentId: '2',
        studentName: 'B',
        guardianName: 'G',
        guardianPhone: '01712345678',
        invoiceId: 'inv-2',
        periodMonth: '2026-01',
        amount: 1000,
        dueDate: DateTime.now().subtract(const Duration(days: 10)),
        overdueDays: 10,
      );

      expect(candidate1.urgencyScore, greaterThan(candidate2.urgencyScore));
    });

    test('penalizes recently reminded', () {
      final candidate1 = ReminderCandidate(
        studentId: '1',
        studentName: 'A',
        guardianName: 'G',
        guardianPhone: '01712345678',
        invoiceId: 'inv-1',
        periodMonth: '2026-01',
        amount: 1000,
        dueDate: DateTime.now().subtract(const Duration(days: 10)),
        overdueDays: 10,
        lastRemindedAt: DateTime.now().subtract(const Duration(days: 1)),
      );

      final candidate2 = ReminderCandidate(
        studentId: '2',
        studentName: 'B',
        guardianName: 'G',
        guardianPhone: '01712345678',
        invoiceId: 'inv-2',
        periodMonth: '2026-01',
        amount: 1000,
        dueDate: DateTime.now().subtract(const Duration(days: 10)),
        overdueDays: 10,
        lastRemindedAt: null,
      );

      expect(candidate1.urgencyScore, lessThan(candidate2.urgencyScore));
    });
  });

  group('ReminderCandidate.lastRemindedLabel', () {
    test('never reminded', () {
      final candidate = ReminderCandidate(
        studentId: '1',
        studentName: 'A',
        guardianName: 'G',
        guardianPhone: '01712345678',
        invoiceId: 'inv-1',
        periodMonth: '2026-01',
        amount: 1000,
        dueDate: DateTime.now(),
        overdueDays: 10,
        lastRemindedAt: null,
      );

      expect(candidate.lastRemindedLabel, 'Never reminded');
    });

    test('reminded today', () {
      final candidate = ReminderCandidate(
        studentId: '1',
        studentName: 'A',
        guardianName: 'G',
        guardianPhone: '01712345678',
        invoiceId: 'inv-1',
        periodMonth: '2026-01',
        amount: 1000,
        dueDate: DateTime.now(),
        overdueDays: 10,
        lastRemindedAt: DateTime.now(),
      );

      expect(candidate.lastRemindedLabel, 'Reminded today');
    });

    test('reminded yesterday', () {
      final candidate = ReminderCandidate(
        studentId: '1',
        studentName: 'A',
        guardianName: 'G',
        guardianPhone: '01712345678',
        invoiceId: 'inv-1',
        periodMonth: '2026-01',
        amount: 1000,
        dueDate: DateTime.now(),
        overdueDays: 10,
        lastRemindedAt: DateTime.now().subtract(const Duration(days: 1)),
      );

      expect(candidate.lastRemindedLabel, 'Reminded yesterday');
    });

    test('reminded N days ago', () {
      final candidate = ReminderCandidate(
        studentId: '1',
        studentName: 'A',
        guardianName: 'G',
        guardianPhone: '01712345678',
        invoiceId: 'inv-1',
        periodMonth: '2026-01',
        amount: 1000,
        dueDate: DateTime.now(),
        overdueDays: 10,
        lastRemindedAt: DateTime.now().subtract(const Duration(days: 3)),
      );

      expect(candidate.lastRemindedLabel, 'Last reminded 3 days ago');
    });
  });

  group('Default templates exist', () {
    test('has all 6 default templates', () {
      expect(ReminderTemplateEngine.defaults.length, 6);
    });

    test('has en/gentle, en/neutral, en/firm', () {
      expect(ReminderTemplateEngine.defaults.containsKey('en-gentle'), true);
      expect(ReminderTemplateEngine.defaults.containsKey('en-neutral'), true);
      expect(ReminderTemplateEngine.defaults.containsKey('en-firm'), true);
    });

    test('has bn/gentle, bn/neutral, bn/firm', () {
      expect(ReminderTemplateEngine.defaults.containsKey('bn-gentle'), true);
      expect(ReminderTemplateEngine.defaults.containsKey('bn-neutral'), true);
      expect(ReminderTemplateEngine.defaults.containsKey('bn-firm'), true);
    });
  });
}
