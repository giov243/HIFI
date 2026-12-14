# HIFI!

iOS SwiftUI application designed to help international students settle in Naples — guiding them through essential administrative procedures, local campuses and offices, personal document organization, deadlines, and student community discussions.

## Features

- **Personalized Onboarding**: Tailors the recommended journey based on passport origin (EU/EEA/Switzerland vs. non-EU), university in Naples, and study program.
- **Home & Deadlines**: Dynamic progress tracking, upcoming administrative deadlines, local notifications (`UserNotifications`), and iOS Calendar export (`EventKit`).
- **Guides & Interactive Checklists**: Step-by-step checklists for procedures (Codice Fiscale, Residence Permit, University Enrollment, Transport Pass, etc.) plus resources and opportunities.
- **Naples Map (Offline-First)**: Curated points of interest across Naples with category filters, favorites, Apple Maps directions, and an offline list view.
- **Personal Wallet**: Local document archive with PDF/image import, camera scanning (`VisionKit`), encrypted local storage (`FileProtectionType.complete`), optional Face ID/Passcode lock, and renewal reminders.
- **Student Community**: Shared discussions synced via Supabase PostgreSQL with offline SwiftData caching, replies, helpful votes, and moderation reporting.
- **Widgets (`WidgetKit`)**: Home Screen and Lock Screen widgets displaying journey progress and upcoming deadlines.

## Project Structure

```text
├── XcodeProject/
│   ├── HIFI.xcodeproj          # Main Xcode project (iOS 18+, SwiftUI, SwiftData)
│   ├── HIFI/                   # Main iOS app target
│   ├── HIFIWidget/             # WidgetKit extension target
│   ├── HIFITests/              # Unit test suites (XCTest)
│   └── Shared/                 # Shared models between app and widget
└── Backend/
    ├── supabase_schema.sql     # PostgreSQL schema, triggers, RPC, and RLS policies
    ├── supabase_seed.sql       # Initial catalog & community seed data
    └── SUPABASE_SETUP.md       # Supabase setup guide
```

## 
