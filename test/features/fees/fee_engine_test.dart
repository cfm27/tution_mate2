import 'package:flutter_test/flutter_test.dart';
import 'package:tuition_mate/features/fees/domain/fee_entities.dart';
import 'package:tuition_mate/features/fees/domain/fee_engine.dart';

void main() {
  group('FeeEngine', () {
    final engine = FeeEngine();

    group('applyPayment', () {
      test('full payment marks invoice as paid', () {
        final invoice = Invoice(
          id: 'inv-1',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee - Jan 2024',
          amount: 5000,
          discount: 500,
          lateFee: 100,
          total: 4600,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final result = engine.applyPayment(
          invoice: invoice,
          totalPaid: 0,
          paymentAmount: 4600,
        );

        expect(result.invoice.status, InvoiceStatus.paid);
        expect(result.overpayment, 0);
        expect(result.invoice.paidDate, isNotNull);
      });

      test('partial payment marks invoice as partial', () {
        final invoice = Invoice(
          id: 'inv-2',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee - Jan 2024',
          amount: 5000,
          discount: 0,
          lateFee: 0,
          total: 5000,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final result = engine.applyPayment(
          invoice: invoice,
          totalPaid: 0,
          paymentAmount: 2000,
        );

        expect(result.invoice.status, InvoiceStatus.partial);
        expect(result.overpayment, 0);
        expect(result.invoice.paidDate, isNull);
      });

      test('overpayment creates credit', () {
        final invoice = Invoice(
          id: 'inv-3',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee - Jan 2024',
          amount: 5000,
          discount: 0,
          lateFee: 0,
          total: 5000,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final result = engine.applyPayment(
          invoice: invoice,
          totalPaid: 0,
          paymentAmount: 5500,
        );

        expect(result.invoice.status, InvoiceStatus.paid);
        expect(result.overpayment, 500);
      });

      test('multiple partial payments accumulate', () {
        final invoice = Invoice(
          id: 'inv-4',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee - Jan 2024',
          amount: 5000,
          discount: 0,
          lateFee: 0,
          total: 5000,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // First payment
        var result = engine.applyPayment(
          invoice: invoice,
          totalPaid: 0,
          paymentAmount: 1500,
        );
        expect(result.invoice.status, InvoiceStatus.partial);

        // Second payment
        result = engine.applyPayment(
          invoice: result.invoice,
          totalPaid: 1500,
          paymentAmount: 2000,
        );
        expect(result.invoice.status, InvoiceStatus.partial);

        // Third payment (completes)
        result = engine.applyPayment(
          invoice: result.invoice,
          totalPaid: 3500,
          paymentAmount: 1500,
        );
        expect(result.invoice.status, InvoiceStatus.paid);
      });
    });

    group('calculateLateFee', () {
      test('no late fee before due date', () {
        final engine = FeeEngine(
          lateFeeConfig: const LateFeeConfig(
            enabled: true,
            graceDays: 0,
            lateFeeType: 'flat',
            flatAmount: 100,
          ),
        );

        final invoice = Invoice(
          id: 'inv-1',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee',
          amount: 5000,
          total: 5000,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final lateFee = engine.calculateLateFee(
          invoice: invoice,
          now: DateTime(2024, 1, 10),
        );

        expect(lateFee, 0);
      });

      test('flat late fee after due date', () {
        final engine = FeeEngine(
          lateFeeConfig: const LateFeeConfig(
            enabled: true,
            graceDays: 0,
            lateFeeType: 'flat',
            flatAmount: 100,
          ),
        );

        final invoice = Invoice(
          id: 'inv-2',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee',
          amount: 5000,
          total: 5000,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final lateFee = engine.calculateLateFee(
          invoice: invoice,
          now: DateTime(2024, 1, 20),
        );

        expect(lateFee, 100);
      });

      test('per-day late fee after grace period', () {
        final engine = FeeEngine(
          lateFeeConfig: const LateFeeConfig(
            enabled: true,
            graceDays: 3,
            lateFeeType: 'perDay',
            perDayAmount: 50,
          ),
        );

        final invoice = Invoice(
          id: 'inv-3',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee',
          amount: 5000,
          total: 5000,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // 7 days late, 3 grace days => 4 billable days
        final lateFee = engine.calculateLateFee(
          invoice: invoice,
          now: DateTime(2024, 1, 22),
        );

        expect(lateFee, 200); // 4 days * 50
      });

      test('no late fee within grace period', () {
        final engine = FeeEngine(
          lateFeeConfig: const LateFeeConfig(
            enabled: true,
            graceDays: 5,
            lateFeeType: 'perDay',
            perDayAmount: 50,
          ),
        );

        final invoice = Invoice(
          id: 'inv-4',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee',
          amount: 5000,
          total: 5000,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // 3 days late, within 5-day grace
        final lateFee = engine.calculateLateFee(
          invoice: invoice,
          now: DateTime(2024, 1, 18),
        );

        expect(lateFee, 0);
      });

      test('late fee disabled returns 0', () {
        final engine = FeeEngine(
          lateFeeConfig: const LateFeeConfig(
            enabled: false,
            graceDays: 0,
            lateFeeType: 'flat',
            flatAmount: 100,
          ),
        );

        final invoice = Invoice(
          id: 'inv-5',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee',
          amount: 5000,
          total: 5000,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final lateFee = engine.calculateLateFee(
          invoice: invoice,
          now: DateTime(2024, 2, 15),
        );

        expect(lateFee, 0);
      });
    });

    group('voidInvoice', () {
      final engine = FeeEngine();

      test('void unpaid invoice succeeds', () {
        final invoice = Invoice(
          id: 'inv-1',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee',
          amount: 5000,
          total: 5000,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final voided = engine.voidInvoice(
          invoice: invoice,
          reason: 'Student left',
          voidedBy: 'Teacher',
        );

        expect(voided.status, InvoiceStatus.voided);
        expect(voided.voidReason, 'Student left');
        expect(voided.voidedBy, 'Teacher');
        expect(voided.voidedAt, isNotNull);
      });

      test('void paid invoice throws', () {
        final invoice = Invoice(
          id: 'inv-2',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee',
          amount: 5000,
          total: 5000,
          status: InvoiceStatus.paid,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(
          () => engine.voidInvoice(
            invoice: invoice,
            reason: 'Test',
            voidedBy: 'Teacher',
          ),
          throwsA(isA<StateError>()),
        );
      });
    });

    group('waiveInvoice', () {
      final engine = FeeEngine();

      test('waive invoice succeeds', () {
        final invoice = Invoice(
          id: 'inv-1',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee',
          amount: 5000,
          total: 5000,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final waived = engine.waiveInvoice(
          invoice: invoice,
          reason: 'Scholarship',
          voidedBy: 'Teacher',
        );

        expect(waived.status, InvoiceStatus.waived);
        expect(waived.voidReason, 'Scholarship');
      });
    });

    group('reversePayment', () {
      final engine = FeeEngine();

      test('reverse payment succeeds', () {
        final payment = Payment(
          id: 'pay-1',
          invoiceId: 'inv-1',
          studentId: 'stu-1',
          amount: 2000,
          paidOn: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final reversed = engine.reversePayment(
          payment: payment,
          reason: 'Wrong amount',
          reversedBy: 'Teacher',
        );

        expect(reversed.status, PaymentStatus.reversed);
        expect(reversed.reversedReason, 'Wrong amount');
        expect(reversed.reversedAt, isNotNull);
      });

      test('reverse already reversed payment throws', () {
        final payment = Payment(
          id: 'pay-2',
          invoiceId: 'inv-1',
          studentId: 'stu-1',
          amount: 2000,
          status: PaymentStatus.reversed,
          paidOn: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(
          () => engine.reversePayment(
            payment: payment,
            reason: 'Test',
            reversedBy: 'Teacher',
          ),
          throwsA(isA<StateError>()),
        );
      });
    });

    group('FeePlan.effectiveDiscount', () {
      test('no discount', () {
        final plan = FeePlan(
          id: 'plan-1',
          studentId: 'stu-1',
          amount: 5000,
          billingDay: 1,
          startDate: DateTime(2024, 1, 1),
          discountType: DiscountType.none,
          discountValue: 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(plan.effectiveDiscount(5000), 0);
      });

      test('percent discount', () {
        final plan = FeePlan(
          id: 'plan-2',
          studentId: 'stu-1',
          amount: 5000,
          billingDay: 1,
          startDate: DateTime(2024, 1, 1),
          discountType: DiscountType.percent,
          discountValue: 10,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(plan.effectiveDiscount(5000), 500);
      });

      test('flat discount', () {
        final plan = FeePlan(
          id: 'plan-3',
          studentId: 'stu-1',
          amount: 5000,
          billingDay: 1,
          startDate: DateTime(2024, 1, 1),
          discountType: DiscountType.flat,
          discountValue: 300,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(plan.effectiveDiscount(5000), 300);
      });

      test('flat discount clamped to amount', () {
        final plan = FeePlan(
          id: 'plan-4',
          studentId: 'stu-1',
          amount: 5000,
          billingDay: 1,
          startDate: DateTime(2024, 1, 1),
          discountType: DiscountType.flat,
          discountValue: 6000,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(plan.effectiveDiscount(5000), 5000);
      });

      test('scholarship waives full amount', () {
        final plan = FeePlan(
          id: 'plan-5',
          studentId: 'stu-1',
          amount: 5000,
          billingDay: 1,
          startDate: DateTime(2024, 1, 1),
          isScholarship: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(plan.effectiveDiscount(5000), 5000);
      });
    });

    group('FeeEngine.formatPeriod', () {
      test('formats YYYY-MM correctly', () {
        expect(FeeEngine.formatPeriod('2024-01'), 'Jan 2024');
        expect(FeeEngine.formatPeriod('2024-12'), 'Dec 2024');
      });
    });

    group('FeeEngine.generatePeriods', () {
      test('generates periods between dates', () {
        final periods = FeeEngine.generatePeriods(
          start: DateTime(2024, 1, 1),
          end: DateTime(2024, 6, 30),
        );

        expect(periods, [
          '2024-01',
          '2024-02',
          '2024-03',
          '2024-04',
          '2024-05',
          '2024-06',
        ]);
      });

      test('single month period', () {
        final periods = FeeEngine.generatePeriods(
          start: DateTime(2024, 3, 1),
          end: DateTime(2024, 3, 31),
        );

        expect(periods, ['2024-03']);
      });
    });

    group('Invoice.balance', () {
      test('calculates balance correctly', () {
        final invoice = Invoice(
          id: 'inv-1',
          studentId: 'stu-1',
          periodMonth: '2024-01',
          title: 'Monthly Fee',
          amount: 5000,
          discount: 500,
          lateFee: 100,
          total: 4600,
          dueDate: DateTime(2024, 1, 15),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(invoice.balance(1000), 3600);
        expect(invoice.balance(4600), 0);
        expect(invoice.balance(5000), -400); // overpaid
      });
    });
  });
}
