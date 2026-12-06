# Tuition Mate - UX Audit Report

## Design System Compliance Checklist

### Colors & Contrast
- [x] Primary: #4F46E5 (Indigo) - AA contrast on white
- [x] Primary Dark: #3730A3 - AA contrast on white
- [x] Accent: #14B8A6 (Teal) - AA contrast on white
- [x] Success: #16A34A - AA contrast on white
- [x] Warning: #F59E0B - AA contrast on white (needs verification)
- [x] Danger: #DC2626 - AA contrast on white
- [x] Background: #F8FAFC (Light) / #0B1120 (Dark)
- [x] Surface: #FFFFFF (Light) / #111827 (Dark)
- [x] Text: #0F172A (Light) / #F1F5F9 (Dark)
- [x] Muted Text: #64748B (Light) / #94A3B8 (Dark)
- [x] Border: #E2E8F0 (Light) / #1E293B (Dark)

### Typography
- [x] Display: 28px / 700
- [x] Title: 20px / 600
- [x] Body: 16px / 400
- [x] Caption: 13px / 400
- [x] Font: Inter (English) / Noto Sans Bengali

### Spacing (8pt grid)
- [x] xs: 4, sm: 8, md: 16, lg: 24, xl: 32

### Shape Radii
- [x] Card: 16dp
- [x] Button: 12dp
- [x] Input: 12dp

### Tap Targets (min 48x48dp)
- [ ] All buttons: min-height 48 ✓
- [ ] List items: min-height 56+ ✓
- [ ] FAB: 56x56 ✓
- [ ] Chips: min-height 32 (needs verification)
- [ ] Tab bars: 56 ✓

---

## Screen-by-Screen Audit

### 1. Home Screen (`home_screen.dart`)
**Status: NEEDS FIXES**

**Issues Found:**
1. ❌ `_GreetingHeader` - hardcoded "Teacher" name (should load from profile)
2. ❌ `_QuickActionTile` - font size 12px for label (below 13px minimum)
3. ❌ `_HeroCard` - percentage text 24px (should be 20px per design system)
4. ❌ `_SectionHeader` - subtitle uses `bodySmall` (12px) instead of `caption` (13px)
5. ❌ `_OverdueTile` - reminder button padding 12/8 (below 48dp touch target)
6. ❌ `_TodayClassTile` - "View"/"Take" button no min-width
7. ❌ `_PaymentTile` - receipt number truncation on small screens
8. ❌ `_IncomeChart` - axis labels 11px (below 13px minimum)
9. ❌ Empty states use `titleMedium` (should be `titleLarge` per design)

**Dark Mode Issues:**
- ❌ Gradient cards may not adapt properly
- ❌ Chart colors may not be visible in dark mode

### 2. Fees Screen (`fees_screen.dart`)
**Status: NEEDS FIXES**

**Issues Found:**
1. ❌ `_MonthSelector` - period display uses custom container instead of `InputDecorator`
2. ❌ `_SummaryCard` - progress ring 80px (design says progress rings can vary)
3. ❌ `_SegmentedTabs` - tab height 10+2=12px padding (touch target too small)
4. ❌ `_InvoiceRow` - overdue badge font 10px (below minimum)
4. ❌ `_StatusChip` - padding 8/3 (too small for touch)
5. ❌ Empty state icons 64px but text uses `titleMedium`
6. ❌ No search bar on fees screen (spec requires search on every list)

### 3. Students Screen (`students_list_screen.dart`)
**Status: NEEDS FIXES**

**Issues Found:**
1. ❌ Search bar placeholder text not localized
2. ❌ Filter chips height 40px (design: 36-40px OK)
3. ❌ `_StudentListItem` - avatar 24 radius (48dp ✓)
4. ❌ Swipe actions - no haptic feedback
5. ❌ Multi-select mode - no select all checkbox
6. ❌ Filter sheet - radio tiles use default Material sizing
7. ❌ Empty state - "No students found" should have coach mark on first visit

### 4. Record Payment Sheet (`record_payment_sheet.dart`)
**Status: NEEDS FIXES**

**Issues Found:**
1. ❌ Student picker - placeholder only, no actual picker
2. ❌ Amount field - quick chips "Full"/"Half" don't work (TODO comments)
3. ❌ Reference field - hint text not localized
4. ❌ Date picker - no "today" quick button
5. ❌ Save button - no loading state on duplicate tap
6. ❌ No validation for negative amounts
7. ❌ Success screen navigation - pushes new route instead of replacing

### 5. Students Form (`student_form_screen.dart`)
**Status: NOT REVIEWED YET**

### 6. Attendance Screens
**Status: NOT REVIEWED YET**

### 7. Reports Screen
**Status: NOT REVIEWED YET**

### 8. Settings Screens
**Status: NOT REVIEWED YET**

---

## Common Issues Across All Screens

### Accessibility
- [ ] Semantic labels on all icon-only buttons
- [ ] Screen reader labels on custom chips
- [ ] Focus order logical on forms
- [ ] Error messages announced to screen readers
- [ ] Color not sole indicator (status chips have icons ✓)

### Dark Mode
- [ ] All surfaces use `Theme.of(context).cardTheme.color`
- [ ] Chart colors adapt to theme
- [ ] Gradient cards work in dark mode
- [ ] Skeleton loaders use theme-aware colors

### Responsive (360dp width)
- [ ] No horizontal overflow on 360dp
- [ ] Text wraps properly
- [ ] Chips wrap in filter rows
- [ ] Tables/grids scroll horizontally

### Large Fonts (Accessibility)
- [ ] Text scales with `MediaQuery.textScaler`
- [ ] No fixed-height containers that clip text
- [ ] Minimum tap targets maintained at large font sizes

---

## Priority Fixes

### P0 - Critical (Blocks Release)
1. Fix all tap targets to 48x48dp minimum
2. Fix text sizes to meet 13px minimum
3. Add missing empty/loading/error states
4. Fix dark mode issues
5. Implement student picker in payment sheet

### P1 - High
1. Add coach marks for Fees & Students
2. Add empty state illustrations + coach marks
3. Implement student picker with search
4. Add "Full"/"Half" quick amount buttons
4. Add haptic feedback on swipe actions
5. Add coach marks for first-time users

### P2 - Medium
1. Add semantic labels everywhere
2. Verify dark mode on all screens
3. Test at 360dp width
4. Test with large fonts
5. Add semantic labels to all icon buttons

---

## Next Steps
1. Start with P0 fixes across all screens
2. Create reusable components for common patterns
3. Add design system validation in CI
4. Create screenshot tests for regression
