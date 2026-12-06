# Tuition Mate

A mobile app for private tuition teachers to manage students and tuition fees.

## Tech Stack
- Flutter (latest stable), Dart, Material 3
- Riverpod (state management), go_router (navigation)
- Drift (SQLite, offline-first)
- pdf + printing, share_plus, flutter_local_notifications
- local_auth (biometric unlock), flutter_secure_storage (PIN storage)
- Clean architecture: feature-first folders

## Getting Started

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Running Tests

```bash
flutter test
```

## Project Structure

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/          # Colors, typography, theme data
│   ├── router/         # go_router config + bottom nav shell
│   ├── database/       # Drift tables + AppDatabase
│   ├── utils/          # FeeCalculator
│   ├── debug/          # Demo data generator
│   └── l10n/           # ARB localization (EN + BN)
├── features/
│   ├── home/           # Dashboard
│   ├── students/       # Student CRUD
│   │   ├── domain/     # Student, StudentFeeSummary, FeeStatus
│   │   ├── data/       # StudentRepository
│   │   └── presentation/  # StudentsListScreen, StudentFormScreen, StudentProfileScreen, providers
│   ├── batches/        # Batch CRUD
│   │   ├── domain/     # Batch, BatchSummary
│   │   ├── data/       # BatchRepository
│   │   └── presentation/  # BatchListScreen, BatchDetailScreen, BatchFormScreen, providers
│   ├── fees/           # Invoices, payments, receipts
│   ├── attendance/     # Attendance tracking
│   ├── more/           # Settings, profile, debug
│   ├── onboarding/     # First-run onboarding + setup form
│   │   ├── domain/     # OnboardingState, TeacherProfileDraft
│   │   ├── data/       # OnboardingRepository
│   │   └── presentation/  # OnboardingScreen, SetupFormScreen, PinSetupScreen, BiometricSetupScreen
│   └── security/       # PIN lock, biometric unlock, lock screen
│       ├── data/       # SecurityService
│       └── presentation/  # LockScreen, PinSetupScreen, BiometricSetupScreen
└── l10n/               # ARB files
```

## Onboarding Flow

1. **Intro screens** (3 swipeable pages): Add students, Track fees, Send reminders
   - Skip button (top right), progress dots, "Get started" on last screen
2. **Setup form**: Teacher name (required), institute name, phone, logo/photo (optional), currency, language, default billing day
   - Single-column form with sticky Continue button
   - Inline validation on required fields
3. **PIN setup** (optional): 4-digit PIN with confirmation
   - Skip option available
4. **Biometric setup** (optional): Fingerprint/face unlock if device supports it
   - Skip option available
5. All data saved to `teacher_profile` table

## Security / Lock

- **PIN**: Stored encrypted via `flutter_secure_storage`
- **Biometric**: `local_auth` with fingerprint/face authentication
- **Auto-lock**: App locks after configurable timeout (default 1 minute) when backgrounded
- **Forgot PIN**: Recovery path explained — uninstall/reinstall and re-setup (deletes all local data)
- **Lock screen**: PIN entry + biometric button + forgot PIN explanation

## Database Schema

| Table | Key Columns |
|-------|-------------|
| teacher_profile | id, name, phone, institute_name, logo_path, currency, language |
| batches | id, name, subject, class_level, schedule_days, start_time, end_time, default_monthly_fee, is_active |
| students | id, name, photo_path, guardian_name, guardian_phone, student_phone, address, school, class_level, joined_on, status, notes, monthly_fee_override, is_deleted |
| student_batches | student_id, batch_id (composite PK) |
| fee_plans | id, student_id, amount, billing_day, start_date, end_date, discount_type, discount_value |
| invoices | id, student_id, period_month, title, amount, discount, late_fee, due_date, status |
| payments | id, invoice_id (nullable), student_id, amount, method, reference_no, paid_on, note, receipt_no |
| attendance | id, student_id, batch_id, date, status, note |
| expenses | id, title, amount, date, category |
| reminders_log | id, student_id, invoice_id, channel, sent_at, message |

## Fee Calculation

```
balance = invoice amount - discount + late fee - sum(payments)
```

Status: unpaid (nothing paid), partial (some paid), paid (balance ≤ 0).

## Design Decisions

1. **Offline-first**: Drift with SQLite; no network dependency for core features.
2. **Soft delete**: Students and batches use `is_deleted` flag; all other tables use hard delete.
3. **Currency**: BDT (৳) default, stored in teacher_profile for configurability.
4. **Dates**: Stored as DateTime, displayed as `dd MMM yyyy`.
5. **Invoice period**: Stored as `YYYY-MM` string for easy grouping.
6. **Payment method enum**: cash, bKash, Nagad, bank, other.
7. **Attendance status**: present, absent, late, excused.
8. **Discount types**: none, percent, flat (clamped to invoice amount).
9. **FAB on Home and Fees** for "Record Payment" per spec.
10. **Navigation**: NavigationBar (Material 3) with 5 tabs.
11. **Onboarding redirect**: go_router redirect checks onboarding state on every route change.
12. **Auto-lock**: `WidgetsBindingObserver` tracks app lifecycle; timer starts when app backgrounds.
13. **PIN storage**: `flutter_secure_storage` for encrypted at-rest storage.
14. **Student status**: Active (new invoices), Paused (no new invoices), Left (keeps history)
15. **Duplicate detection**: Phone number checked before save to prevent duplicate students
16. **Swipe actions**: Dismissible widget — right = call guardian, left = record payment
17. **Multi-select**: Long-press enters selection mode with bulk actions in app bar
