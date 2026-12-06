# Tuition Mate - App Icon & Splash Screen Specifications

## Brand Identity

### Primary Color
- **Hex**: #4F46E5 (Indigo 600)
- **RGB**: 79, 70, 229
- **Usage**: Primary actions, headers, progress indicators

### Secondary Color
- **Hex**: #14B8A6 (Teal 500)
- **RGB**: 20, 184, 166
- **Usage**: Accent elements, success states

### Logo Concept
A stylized "TM" monogram combined with a graduation cap/book icon, representing "Tuition Mate" - your teaching companion.

---

## App Icon Specifications

### Android Adaptive Icon (API 26+)

#### Foreground Layer (108x108dp)
- **Safe Zone**: 66x66dp centered
- **Content**: White "TM" monogram with graduation cap accent
- **Background**: Transparent
- **Format**: PNG with transparency

#### Background Layer (108x108dp)
- **Color**: #4F46E5 (Primary Indigo)
- **Format**: Solid color PNG

#### Legacy Icon (API < 26)
- **Sizes**: 48, 72, 96, 144, 192dp
- **Content**: Full icon on #4F46E5 background
- **Corner Radius**: 20% (Android rounds automatically)

### iOS App Icon

| Device | Size | Filename |
|--------|------|----------|
| iPhone 2x | 120x120 | Icon-60@2x.png |
| iPhone 3x | 180x180 | Icon-60@3x.png |
| iPad 2x | 152x152 | Icon-76@2x.png |
| iPad Pro 2x | 167x167 | Icon-83.5@2x.png |
| App Store | 1024x1024 | Icon-1024.png |

**Design**: Full icon on #4F46E5 background with 20% corner radius (iOS applies mask)

### Web/Flutter Launcher Icon
- **Size**: 512x512 (Flutter default)
- **Format**: PNG with transparency
- **Content**: Same as Android foreground on #4F46E5 background

---

## Splash Screen

### Android (Flutter Native Splash)

```yaml
# flutter_native_splash.yaml
flutter_native_splash:
  color: "#4F46E5"
  image: assets/images/splash_logo.png
  android: true
  ios: true
  web: true
  fullscreen: true
```

### Splash Logo
- **Size**: 256x256px (centered in 1080x1920 canvas)
- **Content**: Logo mark only (no text)
- **Color**: White (#FFFFFF)
- **Background**: Transparent (will be composited on #4F46E5)

### Animation Sequence
1. **0-300ms**: Fade in background (#4F46E5)
2. **300-600ms**: Logo scale up (0.8x → 1.0x) with ease-out
3. **600-700ms**: Logo pulse (1.0x → 1.05x → 1.0x)
4. **700-800ms**: Fade to transparent
5. **800ms+**: App content visible

### Dark Mode Splash
- **Background**: #0B1120 (Dark Background)
- **Logo**: White (#FFFFFF) - same as light mode

---

## Asset Generation Instructions

### Using Flutter Launcher Icons

```yaml
# flutter_launcher_icons.yaml
flutter_icons:
  android: true
  ios: true
  image_path: "assets/images/logo_1024.png"
  adaptive_icon_background: "#4F46E5"
  adaptive_icon_foreground: "assets/images/logo_foreground.png"
```

### Using Flutter Native Splash

```bash
# Generate splash screens
flutter pub run flutter_native_splash:create
```

### Manual Generation (ImageMagick)

```bash
# Generate Android icons from 1024x1024 source
convert logo_1024.png -resize 48x48 ic_launcher_mdpi.png
convert logo_1024.png -resize 72x72 ic_launcher_hdpi.png
convert logo_1024.png -resize 96x96 ic_launcher_xhdpi.png
convert logo_1024.png -resize 144x144 ic_launcher_xxhdpi.png
convert logo_1024.png -resize 192x192 ic_launcher_xxxhdpi.png

# Generate iOS icons
convert logo_1024.png -resize 120x120 Icon-60@2x.png
convert logo_1024.png -resize 180x180 Icon-60@3x.png
convert logo_1024.png -resize 152x152 Icon-76@2x.png
convert logo_1024.png -resize 167x167 Icon-83.5@2x.png
cp logo_1024.png Icon-1024.png

# Generate splash logo
convert logo_1024.png -resize 256x256 -background transparent -gravity center -extent 1080x1920 splash_logo.png
```

---

## Color Palette for Assets

```css
/* Primary Indigo */
--primary: #4F46E5;
--primary-dark: #3730A3;
--primary-light: #818CF8;

/* Secondary Teal */
--accent: #14B8A6;
--accent-dark: #0D9488;
--accent-light: #5EEAD4;

/* Semantic Colors */
--success: #16A34A;
--warning: #F59E0B;
--danger: #DC2626;

/* Neutral */
--background: #F8FAFC;
--surface: #FFFFFF;
--text: #0F172A;
--muted: #64748B;
--border: #E2E8F0;

/* Dark Mode */
--dark-bg: #0B1120;
--dark-surface: #111827;
--dark-text: #F1F5F9;
--dark-muted: #94A3B8;
--dark-border: #1E293B;
```

---

## Logo Design Guidelines

### Logo Mark (Symbol Only)
- **Usage**: App icon, splash screen, favicon
- **Min Size**: 24x24dp
- **Clear Space**: 0.5x logo height on all sides

### Logo Lockup (Symbol + Wordmark)
- **Usage**: Splash screen, login screen, marketing
- **Spacing**: 0.25x symbol width between symbol and text
- **Typography**: Inter Bold, tracking 0.5px

### Wordmark Only
- **Usage**: Where symbol is redundant
- **Typography**: Inter Bold, 28px (mobile), 36px (desktop)

### Color Variants

| Variant | Usage | Colors |
|---------|-------|--------|
| Primary | Light backgrounds | Symbol: #4F46E5, Text: #0F172A |
| On Primary | Dark/colored backgrounds | Symbol: #FFFFFF, Text: #FFFFFF |
| Mono Light | Light backgrounds (monochrome) | Symbol: #0F172A, Text: #0F172A |
| Mono Dark | Dark backgrounds (monochrome) | Symbol: #FFFFFF, Text: #FFFFFF |

---

## Asset Checklist

### Required for Release
- [ ] Android adaptive icon (foreground + background)
- [ ] Android legacy icons (5 densities)
- [ ] iOS icons (5 sizes + 1024 App Store)
- [ ] Flutter launcher icon (512x512)
- [ ] Splash logo (256x256 transparent)
- [ ] Flutter native splash config
- [ ] Play Store feature graphic (1024x500)
- [ ] Play Store screenshots (phone + tablet)
- [ ] App Store screenshots (iPhone + iPad)

### File Naming Convention
```
assets/
├── images/
│   ├── logo_1024.png          # Master logo (1024x1024)
│   ├── logo_foreground.png    # Android adaptive foreground (108x108)
│   ├── logo_512.png           # Flutter launcher (512x512)
│   ├── splash_logo.png        # Splash logo (256x256 transparent)
│   ├── splash_background.png  # Optional custom splash bg
│   ├── icons/
│   │   ├── android/
│   │   │   ├── mipmap-mdpi/ic_launcher.png (48x48)
│   │   │   ├── mipmap-hdpi/ic_launcher.png (72x72)
│   │   │   ├── mipmap-xhdpi/ic_launcher.png (96x96)
│   │   │   ├── mipmap-xxhdpi/ic_launcher.png (144x144)
│   │   │   ├── mipmap-xxxhdpi/ic_launcher.png (192x192)
│   │   │   ├── mipmap-mdpi/ic_launcher_round.png
│   │   │   ├── ... (same for round)
│   │   │   ├── mipmap-anydpi-v26/ic_launcher.xml
│   │   │   └── mipmap-anydpi-v26/ic_launcher_round.xml
│   │   └── ios/
│   │       ├── Icon-60@2x.png (120x120)
│   │       ├── Icon-60@3x.png (180x180)
│   │       ├── Icon-76@2x.png (152x152)
│   │       ├── Icon-83.5@2x.png (167x167)
│   │       └── Icon-1024.png (1024x1024)
│   └── splash/
│       ├── splash_light.png   # Light mode splash (1080x1920)
│       └── splash_dark.png    # Dark mode splash (1080x1920)
```

---

## Design Tokens for Developers

```dart
// lib/core/theme/app_icons.dart
class AppIcons {
  static const String logo = 'assets/images/logo_512.png';
  static const String logoForeground = 'assets/images/logo_foreground.png';
  static const String splashLogo = 'assets/images/splash_logo.png';
  
  // Icon data for programmatic use
  static const IconData graduationCap = Icons.school;
  static const IconData book = Icons.menu_book;
  static const IconData student = Icons.person;
  static const IconData payment = Icons.payment;
  static const IconData attendance = Icons.check_circle;
  static const IconData reminder = Icons.notifications;
  static const IconData analytics = Icons.analytics;
  static const IconData settings = Icons.settings;
  static const IconData backup = Icons.backup;
  static const IconData cloud = Icons.cloud_sync;
  static const IconData security = Icons.security;
}
```

---

## Accessibility Notes

- All icons have semantic labels
- Color contrast meets WCAG AA (4.5:1)
- Icons scale with system font size
- No color-only meaning (always paired with shape/text)
- Splash screen respects `prefers-reduced-motion`

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2024-01 | Initial brand identity |
