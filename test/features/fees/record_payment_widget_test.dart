import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:tuition_mate/features/fees/presentation/record_payment_sheet.dart';
import 'package:tuition_mate/features/fees/presentation/fee_providers.dart';
import 'package:tuition_mate/features/fees/data/fee_repository.dart';
import 'package:tuition_mate/features/fees/domain/fee_entities.dart';
import 'package:tuition_mate/core/database/app_database.dart';
import 'package:tuition_mate/core/database/tables.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

void main() {
  group('RecordPaymentSheet widget tests', () {
    late AppDatabase db;
    late FeeRepository repo;

    setUpAll(() async {
      // Initialize drift database for testing
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'test_tuition_mate.db'));
      if (await file.exists()) {
        await file.delete();
      }
      db = AppDatabase.forTesting(file);
      repo = FeeRepository(db, FeeEngine());
    });

    tearDownAll(() async {
      await db.close();
    });

    setUp(() async {
      // Clear database before each test
      await db.delete(db.invoices).go();
      await db.delete(db.payments).go();
      await db.delete(db.students).go();
      await db.delete(db.feePlans).go();
    });

    testWidgets('RecordPaymentSheet opens and shows form', (WidgetTester tester) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Text('Home')),
          ),
          GoRoute(
            path: '/fees/record',
            builder: (_, __) => const RecordPaymentSheet(),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(AppDatabase.forTesting(
              File(p.join((await getApplicationDocumentsDirectory()).path, 'test.db')),
            )),
          ],
          child: MaterialApp.router(
            routerConfig: router,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Open the record payment sheet
      await tester.tap(find.byIcon(Icons.payment));
      await tester.pumpAndSettle();

      expect(find.text('Record Payment'), findsOneWidget);
      expect(find.text('Student *'), findsOneWidget);
      expect(find.text('Amount (৳)'), findsOneWidget);
    });

    testWidgets('RecordPaymentSheet validates required fields', (WidgetTester tester) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Text('Home')),
          ),
          GoRoute(
            path: '/fees/record',
            builder: (_, __) => const RecordPaymentSheet(),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(AppDatabase.forTesting(
              File(p.join((await getApplicationDocumentsDirectory()).path, 'test.db')),
            )),
          ],
          child: MaterialApp.router(
            routerConfig: router,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Open the record payment sheet
      await tester.tap(find.byIcon(Icons.payment));
      await tester.pumpAndSettle();

      // Try to save without filling required fields
      await tester.tap(find.text('Save Payment'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Enter a valid amount'), findsOneWidget);
    });

    testWidgets('RecordPaymentSheet prefill amount from invoice', (WidgetTester tester) async {
      // Setup test data
      await repo.createStudent(Student(
        id: 'test-student-1',
        name: 'Test Student',
        guardianName: 'Test Guardian',
        guardianPhone: '01712345678',
        status: 'active',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      final feePlan = FeePlan(
        id: 'plan-1',
        studentId: 'test-student-1',
        amount: 5000,
        billingDay: 1,
        startDate: DateTime(2024, 1, 1),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await db.into(db.feePlans).insert(FeePlansCompanion.insert(
        id: Value(feePlan.id),
        studentId: Value(feePlan.studentId),
        frequency: Value('monthly'),
        amount: Value(feePlan.amount),
        billingDay: Value(feePlan.billingDay),
        startDate: Value(feePlan.startDate),
        endDate: const Value(null),
        discountType: Value('none'),
        discountValue: Value(0),
        isSiblingDiscount: Value(false),
        isScholarship: Value(false),
        createdAt: Value(feePlan.createdAt),
        updatedAt: Value(feePlan.updatedAt),
      ));

      final invoice = await repo.createInvoice(
        studentId: 'test-student-1',
        periodMonth: '2024-01',
        title: 'Monthly Fee - Jan 2024',
        amount: 5000,
        discount: 0,
        lateFee: 0,
        total: 5000,
        dueDate: DateTime(2024, 1, 15),
      );

      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Text('Home')),
          ),
          GoRoute(
            path: '/fees/record',
            builder: (_, state) => RecordPaymentSheet(
              invoiceId: state.queryParams['invoiceId'],
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(AppDatabase.forTesting(
              File(p.join((await getApplicationDocumentsDirectory()).path, 'test.db')),
            )),
          ],
          child: MaterialApp.router(
            routerConfig: router,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to record payment with invoice ID
      await tester.tap(find.byIcon(Icons.payment));
      await tester.pumpAndSettle();

      // Navigate to record payment with invoice ID via route
      await tester.runAsync(() async {
        await router.go('/fees/record?invoiceId=${invoice.id}');
      });
      await tester.pumpAndSettle();

      // Amount should be prefilled with invoice balance
      expect(find.text('5000'), findsOneWidget);
    });
  });

  group('RecordPaymentSheet integration tests', () {
    late AppDatabase db;
    late FeeRepository repo;

    setUpAll(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'test_tuition_mate.db'));
      if (await file.exists()) {
        await file.delete();
      }
      db = AppDatabase.forTesting(file);
      repo = FeeRepository(db, FeeEngine());
    });

    tearDownAll(() async {
      await db.close();
    });

    test('Full payment journey: create student, invoice, partial payment, full payment', () async {
      // 1. Create student
      final studentId = await repo.createStudent(Student(
        id: '',
        name: 'Ayesha Rahman',
        guardianName: 'Mr. Rahman',
        guardianPhone: '01712345678',
        studentPhone: '',
        address: '',
        school: 'Dhanmondi Govt School',
        classLevel: 'Grade 8',
        joinedOn: DateTime(2024, 1, 1),
        status: 'active',
        notes: '',
        monthlyFeeOverride: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      expect(studentId, isNotEmpty);

      // 2. Create fee plan
      await repo.createFeePlan(FeePlan(
        id: '',
        studentId: studentId,
        frequency: BillingFrequency.monthly,
        amount: 5000,
        billingDay: 1,
        startDate: DateTime(2024, 1, 1),
        endDate: null,
        discountType: DiscountType.none,
        discountValue: 0,
        isSiblingDiscount: false,
        isScholarship: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      // 3. Generate invoice for January 2024
      final invoiceId = await repo.generateInvoiceForStudent(
        studentId: studentId,
        periodMonth: '2024-01',
        dueDate: DateTime(2024, 1, 15),
      );

      expect(invoiceId, isNotEmpty);

      // 4. Verify invoice created
      final invoice = await repo.getInvoice(invoiceId!);
      expect(invoice, isNotNull);
      expect(invoice!.total, 5000);
      expect(invoice.status, InvoiceStatus.unpaid);

      // 5. Make partial payment (2000)
      final paymentId1 = await repo.recordPayment(
        studentId: studentId,
        invoiceId: invoiceId,
        amount: 2000,
        method: PaymentMethod.cash,
        paidOn: DateTime.now(),
        note: 'Partial payment',
      );

      expect(paymentId1, isNotEmpty);

      // 6. Verify invoice status is partial
      final invoiceAfterPartial = await repo.getInvoice(invoiceId!);
      expect(invoiceAfterPartial!.status, InvoiceStatus.partial);

      // 7. Make full payment (remaining 3000)
      final paymentId2 = await repo.recordPayment(
        studentId: studentId,
        invoiceId: invoiceId,
        amount: 3000,
        method: PaymentMethod.bKash,
        referenceNo: 'BK-123456789',
        paidOn: DateTime.now(),
        note: 'Full payment',
      );

      expect(paymentId2, isNotEmpty);

      // 8. Verify invoice status is paid
      final invoiceAfterFull = await repo.getInvoice(invoiceId!);
      expect(invoiceAfterFull!.status, InvoiceStatus.paid);
      expect(invoiceAfterFull.paidDate, isNotNull);

      // 9. Verify receipt generated
      final payments = await repo.getStudentPayments(studentId);
      final lastPayment = payments.firstWhere((p) => p.invoiceId == invoiceId);
      expect(lastPayment.receiptNo, isNotNull);
      expect(lastPayment.receiptNo!.startsWith('TM-'), isTrue);
    });
  });
}
