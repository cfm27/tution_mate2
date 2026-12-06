# Tuition Mate - Release Preparation

## App Configuration

### App Identity
- **App Name**: Tuition Mate
- **Package Name**: com.tuitionmate
- **Version**: 1.0.0+1
- **Min SDK**: 21 (Android 5.0)
- **Target SDK**: 34 (Android 14)

### Versioning Strategy
- **Major**: Breaking changes / major redesign
- **Minor**: New features / significant improvements
- **Patch**: Bug fixes / minor improvements
- **Format**: MAJOR.MINOR.PATCH+BUILD_NUMBER
- **Current**: 1.0.0+1

---

## App Icons & Splash Screen

### Required Icon Sizes (Android)
| Density | Size | Filename |
|---------|------|----------|
| mdpi | 48x48 | ic_launcher.png |
| hdpi | 72x72 | ic_launcher.png |
| xhdpi | 96x96 | ic_launcher.png |
| xxhdpi | 144x144 | ic_launcher.png |
| xxxhdpi | 192x192 | ic_launcher.png |

### Required Icon Sizes (iOS)
| Device | Size | Filename |
|--------|------|----------|
| iPhone 2x | 120x120 | Icon-60@2x.png |
| iPhone 3x | 180x180 | Icon-60@3x.png |
| iPad 2x | 152x152 | Icon-76@2x.png |
| iPad Pro 2x | 167x167 | Icon-83.5@2x.png |
| App Store | 1024x1024 | Icon-1024.png |

### Adaptive Icon (Android 8+)
- **Foreground**: 108x108dp (logo on transparent background)
- **Background**: 108x108dp (solid #4F46E5)
- **Safe Zone**: 66x66dp center

### Splash Screen
- **Background**: #4F46E5 (Primary Indigo)
- **Logo**: Centered, 120x120dp
- **Animation**: Fade in (300ms) → Scale up (200ms) → Fade to app (100ms)

---

## Build Configuration

### Flutter Build Commands

#### Debug Build
```bash
flutter build apk --debug
```

#### Release Build (APK)
```bash
flutter build apk --release \
  --build-name=1.0.0 \
  --build-number=1
```

#### Release Build (AAB - Play Store)
```bash
flutter build appbundle --release \
  --build-name=1.0.0 \
  --build-number=1
```

#### iOS Release Build
```bash
flutter build ios --release \
  --build-name=1.0.0 \
  --build-number=1
```

### Signing Configuration

#### Android (key.properties)
```properties
storePassword=STORE_PASSWORD
keyPassword=KEY_PASSWORD
keyAlias=tuitionmate
storeFile=../keystore/tuitionmate.jks
```

#### iOS
- Automatic signing with Apple Developer account
- Bundle Identifier: com.tuitionmate
- Team ID: [Your Team ID]

---

## Play Store Listing

### App Title
**Tuition Mate** (30 chars max)

### Short Description (80 chars max)
> Manage students, track fees, and send reminders - all offline.

### Full Description (4000 chars max)
```
Tuition Mate is the complete offline-first tuition management app for private tutors and coaching centers.

🎯 KEY FEATURES

📚 STUDENT MANAGEMENT
• Add students with photos, guardian contacts, school details
• Organize students into batches with schedules
• Track student status: Active, Paused, Left
• Import/export students via CSV

💰 FEE MANAGEMENT
• Auto-generate monthly invoices on billing day
• Flexible fee plans: monthly, quarterly, one-time
• Discounts (percent/flat) and scholarships
• Late fees with grace period configuration
• Multiple payment methods: Cash, bKash, Nagad, Bank
• PDF receipts with custom logo & signature

📅 ATTENDANCE TRACKING
• One-tap attendance: Present/Absent/Late/Excused
• Monthly calendar view with colored dots
• Attendance percentage per student
• Batch-wise attendance sheets

🔔 SMART REMINDERS
• "Who should I remind today?" - ranked by urgency
• One-tap WhatsApp/SMS with prefilled templates
• Customizable templates (English/Bengali)
• Gentle/Neutral/Firm tone options
• Anti-spam: "Last reminded 3 days ago"

📊 REPORTS & ANALYTICS
• Monthly collection dashboard (progress ring)
• Outstanding dues aging (0-30/31-60/60+ days)
• Batch-wise income comparison
• Payment method breakdown
• Student ledger with running balance
• Annual P&L with monthly breakdown
• Export all reports as PDF/CSV

🔒 SECURITY & PRIVACY
• 100% offline-first - no data leaves your device
• Encrypted SQLite database (SQLCipher)
• 4-digit PIN + Biometric unlock
• Auto-lock after configurable timeout
• Encrypted backups with password
• Optional cloud sync (Supabase) - opt-in only

🌐 LOCALIZATION
• English & Bengali (বাংলা) support
• Currency: BDT (৳), USD ($), INR (₹), PKR (₨)
• Date format: dd MMM yyyy

🎨 DESIGN
• Material 3 design system
• Light/Dark theme with system sync
• High contrast, accessible colors
• 48dp minimum tap targets
• Scalable text for accessibility

💾 BACKUP & RESTORE
• Encrypted backup (AES-256)
• Weekly auto-backup scheduling
• Manual backup/share via any app
• Restore with password verification

🆘 SUPPORT
• In-app quick start guide
• Searchable FAQ (15+ questions)
• Email support: support@tuitionmate.app
• Privacy policy included

Perfect for private tutors, coaching centers, and home tutors who need a reliable, offline-first solution to manage their tuition business.
```

---

## Screenshots Checklist

### Required Screenshots (Phone)
- [ ] Home dashboard with hero card
- [ ] Students list with search/filter
- [ ] Student form (add/edit)
- [ ] Student profile with tabs
- [ ] Fees dashboard with progress ring
- [ ] Record payment bottom sheet
- [ ] Invoice detail with actions
- [ ] Attendance calendar view
- [ ] Reports center with tabs
- [ ] Settings screen
- [ ] Onboarding flow (3 screens)
- [ ] Record payment bottom sheet
- [ ] Payment success screen

### Required Screenshots (Tablet - 7" and 10")
- [ ] Home dashboard (landscape)
- [ ] Students list (split view)
- [ ] Reports center (full width)

### Screenshot Specifications
- **Format**: PNG or JPEG
- **Dimensions**: 1080x1920 (portrait) / 1920x1080 (landscape)
- **No status bar** (use Android Studio screenshot tool)
- **No navigation bar**
- **Realistic data** (not placeholder text)

---

## Privacy Policy

### Hosted at
`https://tuitionmate.app/privacy`

### Key Points Covered
1. **Data Controller**: Tuition Mate (offline-first)
2. **Data Collected**: Only what you enter (students, fees, attendance)
3. **Storage**: Local encrypted SQLite on your device
4. **Cloud Sync**: Optional, opt-in, encrypted (Supabase)
4. **Third Parties**: None (no analytics, ads, tracking)
5. **Your Rights**: Export, delete, disable cloud anytime
6. **Children's Privacy**: Not directed at children under 13
7. **Contact**: support@tuitionmate.app

---

## Pre-Launch Checklist

### Technical
- [ ] All tests pass (`flutter test`)
- [ ] Integration tests pass
- [ ] No debug prints in release build
- [ ] ProGuard/R8 enabled for release
- [ ] App bundle size < 15MB
- [ ] Cold start < 2 seconds
- [ ] Memory usage < 150MB

### Compliance
- [ ] Target SDK 34
- [ ] 64-bit architectures (arm64, x86_64)
- [ ] Network Security Config (if network used)
- [ ] Permissions minimal (camera, storage only when needed)
- [ ] GDPR compliant privacy policy
- [ ] COPPA compliant (no under-13 data)

### Store Assets
- [ ] App icon (all sizes)
- [ ] Feature graphic (1024x500)
- [ ] Phone screenshots (4+)
- [ ] Tablet screenshots (2+)
- [ ] Short description
- [ ] Full description
- [ ] Privacy policy URL
- [ ] Support email
- [ ] Category: Education
- [ ] Content rating: Everyone

### Testing
- [ ] Tested on Android 5.0+
- [ ] Tested on various screen sizes
- [ ] Tested dark/light theme
- [ ] Tested Bengali locale
- [ ] Tested offline mode
- [ ] Tested backup/restore
- [ ] Tested biometric auth
- [ ] Tested large dataset (500 students)

---

## Post-Launch

### Monitoring
- [ ] Crashlytics/Firebase Crashlytics
- [ ] Play Console crash reports
- [ ] User reviews monitoring

### Updates
- [ ] Automated dependabot for dependencies
- [ ] Monthly security patch updates
- [ ] Quarterly feature releases

---

## Support Contacts

- **Email**: support@tuitionmate.app
- **Website**: https://tuitionmate.app
- **Privacy Policy**: https://tuitionmate.app/privacy
- **GitHub**: https://github.com/tuitionmate/app (if open source)
