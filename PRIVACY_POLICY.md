# Tuition Mate - Privacy Policy

**Effective Date**: January 2024  
**Last Updated**: January 2024  
**Version**: 1.0

---

## 1. Overview

Tuition Mate ("we", "our", "the App") is an offline-first tuition management application designed for private tutors and coaching centers. This Privacy Policy explains how your information is collected, used, and protected.

**Key Principle**: Tuition Mate is **offline-first**. All your data is stored locally on your device. We do not operate servers that collect your personal data.

---

## 2. Information We Collect

### Data You Provide
The App only stores data you explicitly enter:

| Category | Examples |
|----------|----------|
| **Teacher Profile** | Name, phone, institute name, logo, currency, language |
| **Students** | Name, photo, guardian name/phone, student phone, address, school, class, join date, status, notes, fee overrides |
| **Batches** | Name, subject, class level, schedule, default fee |
| **Financial** | Fee plans, invoices, payments, discounts, late fees, receipts |
| **Attendance** | Daily status (Present/Absent/Late/Excused), notes |
| **Reminders** | Log of sent reminders (channel, message, timestamp) |
| **Settings** | Theme, language, currency, billing defaults, late fee rules, notification times |

### Data We Do NOT Collect
- ❌ Location/GPS data
- ❌ Contacts (unless you manually enter phone numbers)
- ❌ Microphone/Camera (except for profile/photo capture you initiate)
- ❌ Device identifiers (IMEI, Android ID, advertising ID)
- ❌ Usage analytics or telemetry
- ❌ Network traffic (unless you enable cloud backup)
- ❌ Keystrokes or clipboard content

---

## 3. How Your Data Is Used

Your data is used **solely** for the functioning of the App:

| Purpose | Data Used |
|---------|-----------|
| Student & batch management | Student profiles, batch assignments |
| Fee tracking & invoicing | Fee plans, invoices, payments, discounts |
| Attendance recording | Daily attendance status per student/batch |
| Reminder sending | Guardian contacts, overdue amounts |
| Report generation | Aggregated financial/attendance data |
| Receipt generation | Payment details, student info, institute branding |
| Backup/restore | Encrypted export/import of all above |

**We do not** use your data for advertising, profiling, machine learning, or any purpose outside the App's core functionality.

---

## 4. Data Storage & Security

### Local Storage
- All data stored in **encrypted SQLite database** (SQLCipher) on your device
- Encryption key derived from your PIN/biometric
- Database never leaves your device unless you explicitly export/backup

### Encryption
- **Database**: AES-256 encryption (SQLCipher)
- **Backups**: AES-256 with PBKDF2 key derivation (100,000 iterations)
- **PIN Storage**: Platform secure storage (Android Keystore / iOS Keychain)
- **Biometrics**: Handled by OS - biometric data never leaves device secure enclave

### Network
- **No background network requests**
- **Only** when you explicitly:
  - Share a receipt (opens system share sheet)
  - Export CSV/PDF (you choose destination)
  - Enable cloud backup (opt-in, encrypted upload)
  - Check for app updates (standard HTTPS to Play Store/App Store)

---

## 5. Cloud Backup (Optional)

### Opt-In Only
Cloud backup is **disabled by default**. You must explicitly:
1. Go to Settings → Cloud Sync
2. Sign in with email/phone OTP (Supabase Auth)
3. Enable "Auto Backup" or tap "Backup Now"
3. Set encryption password

### What Gets Synced
- Encrypted backup file (AES-256) containing your database
- Stored in your Supabase project (you control the project)
- We never have access to your Supabase project or encryption keys

### Your Control
- Disable cloud backup anytime → deletes cloud data
- Change encryption password anytime
- Download backup file for offline storage
- Delete cloud data from Supabase dashboard

---

## 6. Data Sharing

### You Initiate Sharing
The App provides sharing features **you explicitly invoke**:
- **Receipts**: Share PDF via WhatsApp/Email/Drive (system share sheet)
- **Reports**: Export CSV/PDF (you choose app/location)
- **Backups**: Share .tmbak file (you choose destination)
- **Reminders**: Opens WhatsApp/SMS with prefilled text (you tap send)

### No Automatic Sharing
- No data sent to our servers
- No third-party analytics (no Firebase Analytics, no Google Analytics)
- No crash reporting to third parties (local logs only)
- No social media integration

---

## 6. Your Rights

You have full control over your data:

| Right | How to Exercise |
|-------|-----------------|
| **Access** | View all data within the App |
| **Export** | Settings → Backup → Export (encrypted backup or CSV) |
| **Delete** | Uninstall App (deletes all local data) or Settings → Reset Data |
| **Portability** | Export CSV/PDF/Backup → import to another device |
| **Rectification** | Edit any record directly in the App |
| **Restrict Processing** | Disable cloud backup, don't use share features |
| **Object** | Uninstall App = complete data deletion |

### Deleting Your Data
1. **Local only**: Uninstall App → all data deleted
2. **With cloud backup**: Disable cloud sync in Settings → data deleted from cloud
3. **Selective**: Delete individual students/batches/invoices within App

---

## 7. Children's Privacy

Tuition Mate is **not directed at children under 13**. The App is designed for teachers/tutors (adults). Student data is entered by the teacher/guardian. We do not knowingly collect data from children.

---

## 8. International Transfers

### No Automatic Transfers
Your data never leaves your device unless **you** explicitly:
- Upload encrypted backup to your cloud storage
- Share files via system share sheet

If you enable cloud backup, data is uploaded to **your** Supabase project (region chosen by you).

---

## 9. Data Retention

| Data Type | Retention |
|-----------|-----------|
| Local database | Until you uninstall App or delete records |
| Cloud backups | Until you delete them from your cloud provider |
| Reminder logs | Until you delete them (default: keep all) |
| App logs | Local only, overwritten on app restart |

You control all retention by managing your records.

---

## 8. Security Measures

| Measure | Implementation |
|---------|----------------|
| Database encryption | SQLCipher (AES-256) |
| Backup encryption | AES-256 + PBKDF2 (100k iterations) |
| PIN storage | Android Keystore / iOS Keychain |
| Biometric auth | OS-provided (FaceID/TouchID/Fingerprint) |
| Auto-lock | Configurable (1-60 min) |
| Failed attempts | Exponential backoff (no wipe) |
| Backup integrity | SHA-256 checksum verification |

---

## 9. Changes to This Policy

We may update this policy. Continued use constitutes acceptance. Material changes will be notified in-app.

---

## 10. Contact

**Questions or concerns?**

📧 **Email**: support@tuitionmate.app  
🌐 **Website**: https://tuitionmate.app  
📍 **Address**: Tuition Mate, [Your Address]

---

## 9. Compliance

- **GDPR**: Compliant (offline-first, user control, no profiling)
- **CCPA**: Compliant (no sale of data, right to delete)
- **COPPA**: Not directed at children under 13
- **PDPA (India)**: Compliant (data localization - data stays on device)

---

*This policy is part of the Tuition Mate application. By using the App, you agree to this Privacy Policy.*
