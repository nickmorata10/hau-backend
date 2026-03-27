# HAUPokémon Monster Hunter App 🎮

Flutter mobile app for the 6CloudCom Final Project at Holy Angel University.

## Design
Faithfully reproduces the Figma dark-navy design:
- Background: `#0D1117`
- Cards: `#161B2E` / `#1E2440`
- Accent: `#5B6EF5` (blue/purple)
- Fonts: **Press Start 2P** (headings) + **Exo 2** (body)

## Screens Implemented
| # | Screen | Figma |
|---|--------|-------|
| 1 | Splash / Landing | Screen 2 |
| 2 | Sign In | Screen 3 |
| 3 | Create Account | Screen 9 |
| 4 | Side Drawer Nav | Screen 4 |
| 5 | Monster Control Center (Dashboard) | Screen 5 |
| 6 | Add Monster (with map) | Screen 6 |
| 7 | Edit Monster | Screen 10 |
| 8 | Delete Monster (with confirm dialog) | Screen 11 |
| 9 | Catch Monsters (GPS + map) | Screen 12 |
| 10 | Top Monster Hunters Leaderboard | Screen 13 |
| 11 | Players CRUD | Screen 14 |
| 12 | EC2 Management + VPN Status | Screen 15 |

## Setup

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Configure API URL
In `lib/services/api_service.dart`, replace:
```dart
static const String baseUrl = 'http://YOUR_TAILSCALE_IP:3000/api';
```
with your EC2 Web Server's **Tailscale IP**.

### 3. Google Maps API Key
- **Android**: Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data android:name="com.google.android.maps.v2.API_KEY"
           android:value="YOUR_GOOGLE_MAPS_KEY"/>
```
- **iOS**: Add to `ios/Runner/AppDelegate.swift`

### 4. Android Permissions
In `android/app/src/main/AndroidManifest.xml`, add:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.FLASHLIGHT"/>
```

### 5. Build APK
```bash
flutter build apk --release
```
APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

## AWS Architecture
```
Mobile (Tailscale VPN)
        │
        ▼
EC2 Web Server [Paris / eu-west-3] ──── VPC Peering ────► EC2 DB Server [N. Virginia / us-east-1]
   Node.js API                                                  MySQL (haumonstersDB)
   t2.micro                                                     t2.micro
```

## Database Tables
- `playerstbl` — player accounts
- `monsterstbl` — monster registry with GPS spawn points
- `locationstbl` — location names
- `monster_catchestbl` — catch log (player × monster)

## Key Features
- ✅ Full CRUD for Players & Monsters
- ✅ GPS-based monster detection with radius check
- ✅ Top 10 Leaderboard
- ✅ EC2 instance start/stop toggle from mobile
- ✅ Tailscale VPN status display
- ✅ Google Maps integration for spawn points
- ✅ Camera / Gallery image capture for monsters
