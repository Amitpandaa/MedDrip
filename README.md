# MedDrip — Flutter App

IoT-based IV Saline Monitoring System

## Features
- Animated login screen (floating orbs, drip animation, role selector)
- Real-time dashboard with 4 patient cards
- Live updating saline level, drip rate, temperature
- Patient detail screen with arc gauge & line chart
- Alerts screen with resolve functionality
- Settings with adjustable thresholds and toggles
- Smooth screen transitions and animations

---

## Setup & Run in VS Code

### Prerequisites
1. Install Flutter SDK: https://docs.flutter.dev/get-started/install
2. Install VS Code Flutter extension
3. Connect your Android/iOS device via USB (enable Developer Mode + USB Debugging on Android)

### Steps

```bash
# 1. Open this folder in VS Code
cd meddrip

# 2. Get dependencies
flutter pub get

# 3. Check connected devices
flutter devices

# 4. Run on your device
flutter run

# OR build APK for Android
flutter build apk --release
# APK will be at: build/app/outputs/flutter-apk/app-release.apk
```

### Install APK on Android phone
```bash
flutter install
# OR manually transfer the APK file to your phone and open it
```

### For iOS
```bash
flutter build ios
# Open ios/Runner.xcworkspace in Xcode and deploy
```

---

## Test Credentials
| Role   | Email                    | Password  |
|--------|--------------------------|-----------|
| Nurse  | riya.desai@hospital.in   | nurse123  |
| Doctor | dr.verma@hospital.in     | doc123    |
| Admin  | admin@hospital.in        | admin123  |

You can also tap **Biometric Login** to skip credentials.

---

## Project Structure
```
lib/
  main.dart                  # App entry point
  models/
    patient.dart             # Patient data model & sample data
  screens/
    login_screen.dart        # Animated login
    home_screen.dart         # Bottom nav shell + live data timer
    dashboard_screen.dart    # Patient cards
    patient_detail_screen.dart # Gauge, chart, valve control
    alerts_screen.dart       # Alert list with resolve
    settings_screen.dart     # Thresholds, toggles, logout
```
