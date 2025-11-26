# App Icon

## 📱 Place Your Logo Here

Save your AllTracker logo as `app_icon.png` in this folder.

### Requirements:
- **Filename**: `app_icon.png` (exactly)
- **Size**: 1024x1024 pixels (recommended)
- **Format**: PNG with transparency
- **Design**: Your blue magnifying glass with golden checkmark logo

### After Adding the Logo:

Run these commands:

```bash
# Install dependencies
flutter pub get

# Generate all icon sizes
flutter pub run flutter_launcher_icons

# Rebuild the app
flutter clean
flutter build apk --release
```

See `ADD_LOGO_GUIDE.md` in the project root for detailed instructions.

