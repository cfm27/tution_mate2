import 'package:flutter_test/flutter_test.dart';
import 'package:tuition_mate/core/utils/fee_calculator.dart';

void main() {
  group('FeeCalculator.balance', () {
    test('returns correct balance for unpaid invoice', () {
      final b = FeeCalculator.balance(
        invoiceAmount: 5000,
        discount: 500,
        lateFee: 100,
        totalPaid: 0,
      );
      expect(b, 4600);
    });

    test('returns zero when fully paid', () {
      final b = FeeCalculator.balance(
        invoiceAmount: 5000,
        discount: 0,
        lateFee: 0,
        totalPaid: 5000,
      );
      expect(b, 0);
    });

    test('returns negative when overpaid', () {
      final b = FeeCalculator.balance(
        invoiceAmount: 5000,
        discount: 0,
        lateFee: 0,
        totalPaid: 5500,
      );
      expect(b, -500);
    });

    test('partial payment', () {
      final b = FeeCalculator.balance(
        invoiceAmount: 5000,
        discount: 0,
        lateFee: 0,
        totalPaid: 2000,
      );
      expect(b, 3000);
    });
  });

  group('FeeCalculator.applyDiscount', () {
    test('percent discount', () {
      expect(
        FeeCalculator.applyDiscount(
          amount: 10000,
          discountType: 'percent',
          discountValue: 10,
        ),
        1000,
      );
    });

    test('flat discount', () {
      expect(
        FeeCalculator.applyDiscount(
          amount: 10000,
          discountType: 'flat',
          discountValue: 500,
        ),
        500,
      );
    });

    test('flat discount clamped to amount', () {
      expect(
        FeeCalculator.applyDiscount(
          amount: 10000,
          discountType: 'flat',
          discountValue: 15000,
        ),
        10000,
      );
    });

    test('no discount', () {
      expect(
        FeeCalculator.applyDiscount(
          amount: 10000,
          discountType: 'none',
          discountValue: 10,
        ),
        0,
      );
    });
  });

  group('FeeCalculator.statusForBalance', () {
    test('unpaid when nothing paid', () {
      expect(FeeCalculator.statusForBalance(5000, 0), 'unpaid');
    });

    test('paid when balance <= 0', () {
      expect(FeeCalculator.statusForBalance(0, 5000), 'paid');
    });

    test('partial when some paid', () {
      expect(FeeCalculator.statusForBalance(2000, 3000), 'partial');
    });
  });
}
