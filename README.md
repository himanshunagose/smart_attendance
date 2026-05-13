# Smart Attendance App (Flutter)

A modern and scalable **Flutter-based Smart Attendance Management System** with **location-based attendance tracking**, **role-based authentication**, and **Google Maps integration**.

This application is designed for organizations to manage employee attendance securely using GPS location verification and office radius validation.

---

# 🚀 Features

## 🔐 Authentication System
- Employee Login
- Admin Login
- Secure role-based access control
- Separate dashboards for Admin and Employees

---

## 👨‍💼 Admin Panel
- Manage employee attendance
- View punch in records
- Office management system
- Monitor employee activity

---

## 🏢 Super Admin Features
- Add and manage multiple office locations
- Configure office attendance radius
- Centralized office management

---

## 🗺️ Google Maps Integration
- Interactive Google Maps support
- Drag and select office location
- Latitude & Longitude selection
- Real-time location tracking

---

## 📍 Smart Location-Based Attendance
- GPS-based attendance validation
- Employees can punch in only within office radius
- Automatic distance calculation
- Prevents fake attendance from outside allowed range

---

## 🚫 Attendance Restrictions
- Punch in blocked outside office range
- Real-time validation before attendance submission
- Accurate office boundary verification

---

# 📱 App Modules

## Employee Module
- Login
- View attendance status
- Punch In / Punch Out
- Location verification
- Attendance history

## Admin Module
- Dashboard
- Employee management
- Attendance records
- Office monitoring

## Super Admin Module
- Add office locations
- Manage multiple offices
- Set attendance radius

---

# 🛠️ Tech Stack

- Flutter
- Dart
- Google Maps Flutter
- Geolocator
- Provider / State Management
- REST API Integration
- Location Services

---

# 📍 Attendance Workflow

1. Employee logs into the app
2. App fetches current GPS location
3. System compares employee location with office location
4. Distance is calculated automatically
5. If employee is inside allowed radius:
   - ✅ Punch In allowed
6. If employee is outside allowed radius:
   - ❌ Punch In blocked

---

# 🔥 Key Highlights

- Real-time GPS validation
- Secure attendance tracking
- Multi-office support
- Clean and scalable architecture
- User-friendly UI
- Role-based dashboards
- Smart location verification

---

# 📦 Installation

```bash
git clone <your-repository-link>
cd smart-attendance-app
flutter pub get
```

---

# ▶️ Run Project

```bash
flutter run
```

---

# 🔑 Google Maps Setup

Add your Google Maps API Key in:

### Android
`android/app/src/main/AndroidManifest.xml`

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY"/>
```

### iOS
`ios/Runner/AppDelegate.swift`

---

# 📂 Project Structure

```bash
lib/
│
├── core/
├── models/
├── services/
├── screens/
├── widgets/
├── providers/
├── utils/
└── main.dart
```

---

# 🎯 Future Improvements

- Face recognition attendance
- QR code attendance
- Attendance reports export
- Leave management system
- Push notifications
- Biometric authentication

---

# 👨‍💻 Developed With Flutter

Built using Flutter for cross-platform Android and iOS support with scalable and maintainable architecture.

---

# 📄 License

This project is licensed under the MIT License.

---

# ⭐ Support

If you like this project, give it a ⭐ on GitHub.
