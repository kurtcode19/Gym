# Jay's Fitness — Gym Management System

<p align="left">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.9+-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Database-SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white" alt="SQLite" />
  <img src="https://img.shields.io/badge/State-Provider-8C6D46?style=flat-square" alt="Provider" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Desktop-16181A?style=flat-square" alt="Platforms" />
</p>

An **offline-first mobile front-desk and operations platform** built with Flutter and SQLite for managing day-to-day gym operations — from member check-ins, recurring memberships, and class schedules to personal training packages, trainer payroll, retail point-of-sale, and financial reporting.

<p align="center">
  <img src="docs/showcase/hero-showcase.jpg" alt="Jay's Fitness UI Showcase — PIN Terminal, Front-Desk Dashboard, and Memberships" width="100%" />
</p>

---

## Interface Showcase

### Onboarding & Front-Desk PIN Terminal
First-run security setup paired with a full-screen matte Graphite numeric access terminal.

<p align="center">
  <img src="docs/showcase/onboarding-security.jpg" alt="Onboarding Setup and Matte Graphite PIN Access Terminal" width="100%" />
</p>

### Floor Attendance & Financial Analytics
Live on-floor check-in/check-out tracking alongside period-filtered Net Profit, revenue trends, and income source breakdowns.

<p align="center">
  <img src="docs/showcase/operations-finance.jpg" alt="Floor Attendance and Financial Report Screens" width="100%" />
</p>

---

## Design System — Graphite, Stone & Brushed Bronze

Designed around the tactile materiality of a modern private athletic club rather than generic dashboard templates:

| Token | Hex | Role |
| :--- | :--- | :--- |
| **Graphite** | `#16181A` | Architectural header band, floating navigation dock, PIN access terminal, primary CTAs |
| **Stone Plaster** | `#EEECE7` | Glare-free canvas background optimized for bright gym lighting |
| **Cardstock** | `#FFFFFF` | Hairline-bordered operational cards and grouped form sheets |
| **Brushed Bronze** | `#8C6D46` / `#D4B483` | Signature accent for active navigation, progress meters, and focus rings |
| **Club Evergreen** | `#1F6A48` | Active memberships, paid statuses, and positive net profit |
| **Burnished Amber** | `#A85517` | Expiring-soon reminders, pending dues, and walk-in indicators |

- **Typography**: **Syne** for architectural wordmarks and headings paired with **DM Sans** (with tabular numerals) for financial figures, durations, and dense operational lists.
- **Bespoke Vector Icons**: Custom 24×24 geometric stroke icon library (`lib/widgets/gym_icons.dart`, uniform `1.75px` stroke) replacing mismatched stock icons across all 40+ screens.
- **Persistent Floating Navigation Dock**: `IndexedStack`-backed 5-tab shell (**Desk**, **Members**, **Floor**, **Reports**, **More**) preserving scroll state with haptic feedback.
- **Hardware-Style PIN Access Terminal**: Full-screen matte Graphite numeric keypad with animated bronze PIN dots, error shake animation, and recovery question flow.

---

## Key Features

### Front Desk & Floor Operations
- **Command-Center Dashboard**: Real-time daily revenue ledger (Sales, Membership Dues, Walk-ins), overlapping live metric dock, 1-tap visitor check-in, live on-floor check-out strip, and automatic expiring-soon alerts.
- **Attendance & Walk-In Tracking**: Separate **On floor** and **History** views, automatic membership status detection on check-in, walk-in fee collection, and live session duration timers.

### Memberships & Clients
- **Customer Directory**: Searchable member profiles with initials avatars, contact info, and join history.
- **Memberships & Plans**: Custom pricing tiers and durations, visual remaining-days progress meters, status filters (*Active*, *Pending*, *Expired*, *Expiring Soon*), 1-tap renewal, and email expiry reminders.

### Classes, Trainers & Personal Training
- **Group Classes & Bookings**: Recurring class scheduling, interactive `TableCalendar` booking roster with capacity indicators, and monthly attendance breakdowns.
- **Personal Training (PT)**: Session packages with credit consumption progress bars, unlimited package support, and 1-on-1 session logs.
- **Trainer Payroll**: Automated payout calculator over custom date ranges that records salary expenses and marks eligible PT sessions as paid.

### Retail POS, Finance & System
- **Inventory & Sales**: Product categories, stock tracking, multi-item POS cart with live search, payment method filters, and Top Products summary.
- **Financial Reports**: Interactive date-range filtering, Net Profit ledger, collapsible daily revenue trend (`fl_chart` LineChart), and revenue-source breakdown (`fl_chart` PieChart).
- **Local Backup & Restore**: One-tap `.db` SQLite database export/share and restore with automatic backup reminders.

---

## Architecture

```mermaid
flowchart LR
    UI["Presentation Layer<br/>MainShell + 40 Screens<br/>AppTheme & GymIcon"] --> Providers["State Layer<br/>16 ChangeNotifier Providers"]
    Providers --> DB["Local Persistence<br/>SQLite (sqflite)<br/>DatabaseHelper"]
    UI --> Auth["Security Layer<br/>AuthProvider & PIN Service<br/>(SharedPreferences)"]
    UI --> Services["Background & Utility Services<br/>BackupService • MembershipStatusService"]
```

### Project Structure

```text
lib/
├── auth/                  # PIN authentication & recovery provider/service
├── models/                # 16 domain models (Customer, Membership, Sale, PTSession, etc.)
├── providers/             # 16 ChangeNotifier providers + SQLite DatabaseHelper
├── screens/
│   ├── auth/              # Matte Graphite PIN Login & Onboarding setup
│   ├── main_shell.dart    # Persistent 5-tab floating Graphite dock
│   ├── dashboard_screen.dart
│   ├── directory_screen.dart
│   └── ...                # Operational list screens & grouped GymFormSection forms
├── services/              # SQLite backup/restore & membership status automation
├── theme/                 # AppColors, AppRadius, AppShadows, AppTheme
├── utils/                 # Global state refresher & expiry email launcher
└── widgets/               # Bespoke GymIcon library, GymCard, GymProgressBar, PinInputField
```

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.x`, Dart SDK `^3.9.2`)
- Android Studio / Xcode or VS Code with Flutter extensions

### Run Locally
```bash
git clone https://github.com/kurtcode19/Gym.git
cd Gym
flutter pub get
flutter run
```

### Build Release APK
```bash
flutter build apk --release
```
The compiled Android APK is generated at:
```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Tech Stack
- **Framework**: Flutter & Dart
- **State Management**: `provider`
- **Local Database**: `sqflite` + `path_provider` + `shared_preferences`
- **Data Visualization & Calendar**: `fl_chart`, `table_calendar`
- **Forms & Formatting**: `flutter_form_builder`, `intl`, `uuid`, `google_fonts`
- **Device & Backup Utilities**: `share_plus`, `file_picker`, `permission_handler`, `restart_app`, `url_launcher`, `package_info_plus`

---

## Author

**Kurt Lynand Mier** — Software Developer  
GitHub: [@kurtcode19](https://github.com/kurtcode19)
