# Closed Testing CRM

A **Flutter Android app** for managing mutual Google Play Closed Testing relationships. Built for developers who help other developers pass Google Play's 20-tester closed testing requirement.

## The Problem

Google Play requires 20 unique testers over 14 days for app approval. Developers often form mutual testing agreements:
- You test their app(s)
- They test your app(s)
- Daily screenshots must be exchanged as proof

**The chaos:**
- Multiple developers across Telegram, Reddit, etc.
- Each developer may test multiple of your apps
- Each has multiple apps you need to test
- Tracking who sent screenshots today becomes impossible
- Forgetting to send screenshots breaks the agreement
- Multiple Google Groups to manage

## The Solution

A centralized local CRM that tracks everything:

### Core Features

#### 1. Today's Screenshots Dashboard
- **Grouped by developer** — Ivan appears once even if testing 3 of your apps
- Shows which developers need screenshots sent TODAY
- One-tap "Mark Screenshot Sent" marks all their testing relationships
- Quick-open links to their apps and chat
- Daily auto-reset at midnight

#### 2. My Apps Management
- Track all your apps under review
- Assign apps to Google Groups (one group can serve multiple apps)
- App status tracking: Draft → Testing → Submitted → Published
- Testing start date tracking

#### 3. Google Groups
- Store group names and invitation links
- Copy links to clipboard for quick sharing
- See which apps use which groups

#### 4. Developers & Their Apps
- Store developer contacts (name, chat link)
- Track all apps each developer needs tested
- Quick-open chat and app links

#### 5. Mutual Testing Relationships
- **Multi-select**: Link 1 developer to multiple of your apps at once
- Filter by app to see "Who's testing MyApp1?"
- Visual status: green (screenshot sent) / orange (pending)
- Bulk delete: remove entire relationship with one developer

### Data Model

```
Google Groups ─┬── My Apps ──┬── Mutual Testing ─── Developers
               │             │                    │
               │             │                    └── Developer Apps
               │             │
               └─────────────┘ (1 group can have multiple apps)
```

### Technical Stack

| Component | Technology |
|-----------|------------|
| Framework | Flutter |
| Language | Dart |
| Database | SQLite (sqflite) |
| Storage | Local (no cloud) |
| UI | Material Design 3 |

### Screenshots Workflow

```
Morning: Open app → See "Today's Screenshots" tab
         ↓
Ivan testing 2 apps: MyApp1 + MyApp2
         ↓
Click "Mark Screenshot Sent" → Both marked complete
         ↓
Next day 00:00 → Auto-reset to pending
```

### Project Structure

```
lib/
├── database/
│   └── database_helper.dart    # SQLite operations
├── models/
│   ├── developer.dart          # Developer model
│   ├── developer_app.dart      # Developer's apps
│   ├── google_group.dart       # Google Groups
│   ├── mutual_testing.dart     # Testing relationships
│   └── my_app.dart             # Your apps
├── screens/
│   ├── developers_screen.dart  # Manage developers
│   ├── google_groups_screen.dart
│   ├── home_screen.dart        # Bottom navigation
│   ├── mutual_testing_screen.dart  # Relationships + filters
│   ├── my_apps_screen.dart     # Your apps
│   └── today_screenshots_screen.dart  # Daily dashboard
└── main.dart
```

## Getting Started

### Prerequisites
- Flutter SDK 3.11.5+
- Android SDK
- Android device or emulator

### Installation

```bash
# Clone or navigate to project
cd closed_testing_crm

# Get dependencies
flutter pub get

# Run on device
flutter run
```

### First Use

1. **Add Google Groups** (Groups tab)
   - Name: "My Testing Group"
   - Link: Group invitation URL

2. **Add Your Apps** (My Apps tab)
   - Name, Package ID
   - Assign to Google Group
   - Set status to "Testing" when live

3. **Add Developers** (Developers tab)
   - Name: "Ivan"
   - Chat link: Telegram/Discord URL
   - Add their apps with links

4. **Create Testing Relationships** (Mutual Testing tab)
   - Tap `+`
   - Select Developer (Ivan)
   - Check multiple of your apps
   - Save

5. **Daily Use** (Today's Screenshots tab)
   - See who needs screenshots
   - Send screenshots via chat
   - Tap "Mark Screenshot Sent"
   - Done!

## Database Schema

### Tables

| Table | Purpose |
|-------|---------|
| `google_groups` | Testing group links |
| `my_apps` | Your apps and metadata |
| `developers` | Tester contacts |
| `developer_apps` | Apps you need to test for others |
| `mutual_testing` | Who tests what |

### Key Design Decisions

1. **No cloud sync** — Local SQLite only (privacy)
2. **Developer-centric** — Link to developer, not specific app (you test ALL their apps)
3. **Grouped queries** — One developer = one card, even with multiple apps
4. **Daily reset** — Screenshot status expires at midnight

## Customization

### Branding Ideas

**App Names:**
- TestSync
- ClosedTest Manager
- PlayTest CRM
- Mutual Test Tracker
- TestLoop

**Logo Concepts:**
1. **Two arrows cycling** (mutual exchange)
2. **Phone + checkmark** (mobile testing complete)
3. **Google Play triangle + handshake**
4. **Screenshot frame + sync icon**

**Color Schemes:**
- Primary: Google Play green (`#34A853`)
- Accent: Orange (`#FF6D00`) for pending
- Background: Clean white/light gray

### Making It Look Better

1. **Add launcher icon**
   ```bash
   flutter pub add flutter_launcher_icons
   # Create icons in assets/
   # Run: flutter pub run flutter_launcher_icons
   ```

2. **Splash screen**
   ```bash
   flutter pub add flutter_native_splash
   ```

3. **Animations**
   - Slide transitions between tabs
   - Pulse animation on pending screenshots
   - Checkmark celebration when marking sent

4. **Theming**
   ```dart
   // In main.dart
   theme: ThemeData(
     colorScheme: ColorScheme.fromSeed(
       seedColor: Color(0xFF34A853),
       brightness: Brightness.light,
     ),
     useMaterial3: true,
   ),
   ```

5. **Empty states** — Already implemented with friendly icons

## Roadmap

- [x] Core database schema
- [x] All CRUD operations
- [x] Daily screenshot tracking
- [x] Multi-app selection
- [x] App filtering
- [ ] Notifications for pending screenshots
- [ ] Export/backup database
- [ ] Statistics dashboard (tests completed, etc.)
- [ ] Dark mode
- [ ] Desktop version (Windows/Mac)

## License

Private use only. Built for personal closed testing management.

---

**Built with Flutter & SQLite | Made for developers, by developers**
