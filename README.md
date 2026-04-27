# Habit Tracker App 📱

A Flutter mobile application that helps users track daily habits, save progress locally, receive reminders, and stay motivated through quotes fetched from an API.

---

## Features

| Feature | Implementation |
|---|---|
| Add / Delete habits | AddHabitScreen + HomeScreen |
| Mark habits complete | Checkbox in HabitTile |
| Local persistence | SharedPreferences via StorageService |
| Motivational quotes | HTTP GET → quotable.io API |
| Daily reminders | flutter_local_notifications |
| 5 screens | Splash, Home, Add, Detail, Quote |

---

## Project Structure

```
lib/
├── main.dart                        # App entry point
├── models/
│   └── habit.dart                   # Habit data model
├── screens/
│   ├── splash_screen.dart           # Screen 1 – Splash/Login
│   ├── home_screen.dart             # Screen 2 – Habit list
│   ├── add_habit_screen.dart        # Screen 3 – Add habit form
│   ├── habit_detail_screen.dart     # Screen 4 – Habit details
│   └── quote_screen.dart            # Screen 5 – Motivational quote
├── services/
│   ├── storage_service.dart         # SharedPreferences persistence
│   ├── quote_service.dart           # HTTP API integration
│   └── notification_service.dart   # Local notifications
└── widgets/
    └── habit_tile.dart              # Reusable habit list item
```

---

## Setup & Run

### Prerequisites
- Flutter SDK ≥ 3.0.0 ([install guide](https://docs.flutter.dev/get-started/install))
- Android Studio / VS Code with Flutter plugin
- Android emulator or physical device

### Steps

```bash
# 1. Clone / open the project
cd habit-tracker-flutter-app

# 2. Install dependencies
flutter pub get

# 3. Run on connected device/emulator
flutter run
```

---

## Build APK

```bash
# Debug APK (for testing)
flutter build apk --debug

# Release APK (for submission)
flutter build apk --release

# Output location:
# build/app/outputs/flutter-apk/app-release.apk
```

---

## Teacher Requirements Checklist

| Requirement | Where |
|---|---|
| StatelessWidget | `HabitTile`, `_InfoRow`, `HabitTrackerApp` |
| StatefulWidget | All 5 screens |
| Row, Column, ListView, Container, Padding | HomeScreen, DetailScreen, QuoteScreen |
| Responsive UI | `double.infinity`, `Expanded`, `SizedBox` |
| Form / input field | AddHabitScreen TextField |
| Snackbar & Dialog | HomeScreen delete dialog, AddHabitScreen snackbar |
| Navigator.push() / pop() | HomeScreen → all child screens |
| Data passing between screens | HomeScreen passes `Habit` to DetailScreen |
| setState() | All StatefulWidget screens |
| SharedPreferences | StorageService |
| Save habit name + completion | `StorageService.saveHabits()` |
| Load on restart | `HomeScreen.initState()` → `_loadHabits()` |
| Fetch from public API | `QuoteService.fetchQuote()` → quotable.io |
| Parse JSON | `Quote.fromJson()` |
| Loading indicator | QuoteScreen CircularProgressIndicator |
| API error handling | try/catch in QuoteScreen |
| Local notifications | NotificationService |
| Notification permissions | `requestNotificationsPermission()` in init |

---

## Use Case Trace (Presentation)

### UC1 – Add a Habit with Reminder
1. App launches → **SplashScreen** shows for 2 seconds
2. Auto-navigates to **HomeScreen** (habits loaded from SharedPreferences)
3. User taps **FAB (+)** → `Navigator.push()` to **AddHabitScreen**
4. User types habit name → taps "Set Reminder" → picks 08:00
5. Taps "Save Habit" → `NotificationService.scheduleReminder()` called
6. `Navigator.pop(context, habit)` returns Habit object to HomeScreen
7. HomeScreen calls `setState()` + `StorageService.saveHabits()` → Snackbar shown

### UC2 – Mark Habit Complete
1. On HomeScreen, user taps checkbox on a habit tile
2. `_toggleHabit()` → `setState()` updates UI (strikethrough text)
3. `StorageService.saveHabits()` persists the new completion status
4. App restart → `_loadHabits()` restores the completed state

### UC3 – View Habit Details & Edit Name
1. User taps a habit tile → `Navigator.push()` to **HabitDetailScreen**
2. Habit object passed as constructor parameter (data passing between screens)
3. User taps edit icon → TextField appears (setState)
4. User saves → habit name mutated in place → Snackbar confirms
5. `Navigator.pop()` returns to HomeScreen → list refreshes

### UC4 – Get Motivational Quote
1. User taps quote icon in AppBar → `Navigator.push()` to **QuoteScreen**
2. `initState()` calls `_fetchQuote()` → loading spinner shown
3. HTTP GET to `https://api.quotable.io/random?tags=motivational`
4. JSON parsed → `Quote.fromJson()` → `setState()` displays quote
5. On network error → error message + Retry button shown

### UC5 – Delete a Habit
1. User taps delete icon on HabitTile
2. `AlertDialog` shown asking for confirmation
3. On confirm → `NotificationService.cancelReminder()` cancels scheduled alert
4. `setState()` removes habit from list → `StorageService.saveHabits()` persists

---

## API Used

**quotable.io** — Free public REST API for quotes  
Endpoint: `GET https://api.quotable.io/random?tags=motivational`  
No API key required.

---

## Dependencies

```yaml
shared_preferences: ^2.2.2   # Local key-value storage
http: ^1.2.0                  # HTTP client for API calls
flutter_local_notifications: ^17.0.0  # Local push notifications
timezone: ^0.9.2              # Required by flutter_local_notifications
```
