# GabayTech App (Mobile + Smart Cane)

Mobile app and ESP32 smart cane system using Firebase Realtime Database.

This project lets a user:
- configure cane behavior from the app,
- manage cane WiFi list,
- select OLED display mode (Battery / Sensor / Links),
- view map and profile-related settings.

---

## System Overview

- **Mobile App (Flutter):** user interface and remote controller
- **ESP32 Cane (Hardware):** sensors, motor/audio, OLED, GPS, GSM
- **Firebase Realtime Database:** communication bridge between app and cane

---

## Step-by-Step Process Flow

## 1) User Opens the App
- User signs in through Firebase Authentication.
- App loads user profile and settings from Firebase.

## 2) App Loads Initial Data
- App reads:
  - profile data (`profiling/{uid}`),
  - cane settings (`users/{uid}/cane_control`),
  - WiFi configs (`users/{uid}/wifi_configs`),
  - GPS data (`gps`),
  - hardware control mirror (`hardware_control`).

## 3) User Configures the Cane in App
- User changes options in screens like Home / Settings / Your Cane.
- App saves user-specific configuration to:
  - `users/{uid}/cane_control`
  - `users/{uid}/wifi_configs`

## 4) App Mirrors Commands for ESP32
- After saving user settings, app mirrors needed fields to:
  - `hardware_control`
  - (and shared `wifi_configs` mirror when needed)
- ESP32 reads from mirrored control paths.

## 5) ESP32 Applies Configuration
- ESP32 fetches Firebase control values.
- Cane updates behavior:
  - motor on/off and vibration behavior,
  - ultrasonic/audio behavior,
  - category-specific behavior (elderly/high-risk),
  - OLED mode.

## 6) OLED Display Mode Control
- In Home screen, user taps:
  - `Battery`
  - `Sensor`
  - `Links`
- App writes `oledMode` into `hardware_control`.
- ESP32 updates OLED display according to selected mode.

## 7) WiFi Networks Management
- In Settings > WiFi Networks:
  - user adds/removes SSID + password priority list.
- App saves list to Firebase and requests restart.
- ESP32 reconnect logic tries networks by priority.

## 8) GPS and Map Flow
- ESP32 writes GPS coordinates to `gps`.
- Mobile app reads GPS and shows location in map screens.

## 9) Real-Time Status (Current vs Next)
- **Current:** app sends controls; OLED shows hardware-side status.
- **Possible next enhancement:** ESP32 also writes live status
  (battery percentage, sensor distance, link status) so app can show exact live values too.

---

## Firebase Paths Used (High Level)

- `profiling/{uid}`
- `users/{uid}/cane_control`
- `users/{uid}/wifi_configs`
- `users/{uid}/emergency_contacts`
- `users/{uid}/gps_email_sender/smtp_sender`
- `hardware_control`
- `wifi_configs`
- `gps`

---

## Run the Flutter App

1. Install dependencies:
   - `flutter pub get`
2. Connect device or start emulator.
3. Run:
   - `flutter run`

---

## Notes

- This repository also contains additional hardware/setup docs in root `.md` files.
- ESP32 behavior and wiring details are documented in:
  - `ESP32_FINAL_CODE.ino`
  - `ESP32_INTEGRATION_STEPS.md`
  - `ESP32_BEHAVIOR_EXPLANATION.md`
