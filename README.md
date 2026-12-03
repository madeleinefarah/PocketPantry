# PocketPantry — GIN528 Mobile Programming, Final Exam Part 1

**Student:** Madeleine Farah
**Student ID:** 202300724
**Course:** GIN528 – Mobile Programming (Fall 2026/2027) · Professor Charbel Fares

PocketPantry lets a student record the food they have at home and shows what expires soon, so they use it in time.

## My rules (from student ID 202300724)

| Rule | Calculation | Result |
|---|---|---|
| A. Soon threshold | Last digit is **4** → table: 4 or 9 → 6 days | **6 days** |
| B. Sort order | Second-to-last digit is **2**, which is even | **By expiry date** (fewest days left first; same days left → A–Z by name) |
| C. Extra field | 2+0+2+3+0+0+7+2+4 = **20**; 20 ÷ 3 = 6 remainder **2** | **Quantity and unit** (whole number > 0 and pcs / kg / L, shown as e.g. `2 kg`) |

Status: `daysLeft = expiry date − today` (calendar days). `daysLeft < 0` → **Expired** (red), `0 … 6` → **Soon** (orange), `> 6` → **OK** (green).

The rules are computed in `lib/utils/pantry_rules.dart` (`PantryRules.mine`) and used everywhere in the app and the tests.

## Framework: Flutter (Dart)

I chose Flutter because:
- one codebase gives a real native Android app (and iOS), and it builds an APK directly;
- the Material 3 widgets already have everything needed: `Form` with validators, `showDatePicker`, `AlertDialog`, `ListView`;
- `flutter_test` lets me unit-test the status and sort rules without a device;
- packages for the two other requirements are simple and official: `http` for the Open Food Facts web service and `shared_preferences` for local storage.

## Features

- **List screen**: title `PocketPantry (N)`, each row shows the name, the status label, the days text (`in 3 days`, `today`, `2 days ago`) and the quantity, sorted by expiry date. Empty list shows *Your pantry is empty.*
- **Add / Edit form**: name required (max 40 characters), expiry date chosen with a date picker (not in the past when adding), quantity (whole number > 0) and unit (pcs, kg, L). Each invalid field shows its message; nothing is saved until the form is valid.
- **Barcode lookup**: optional barcode + *Look up* button calling `https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name`. A progress indicator is shown and the button is disabled while waiting. Messages: *Product not found* / *No connection, try again*. Test barcode: `3017624010701`.
- **Detail screen**: all fields, *Edit* and *Delete*; Delete opens *Delete &lt;name&gt;?* with *Cancel* and *Delete*.
- **Persistence**: items are stored as JSON in `shared_preferences` and are still there after restarting the app.

## Project structure

| File | Responsibility |
|---|---|
| `lib/main.dart` | Entry point, theme, starts the app with my rules |
| `lib/models/food_item.dart` | Food item model and JSON conversion |
| `lib/utils/pantry_rules.dart` | My rules, days left, status, days text |
| `lib/utils/inventory_sort.dart` | Sort by expiry date with name tie-break |
| `lib/utils/presentation.dart` | Colors, labels, date format |
| `lib/widgets/status_badge.dart` | Colored status label |
| `lib/services/barcode_service.dart` | HTTP request to Open Food Facts |
| `lib/services/storage_service.dart` | Save / load the list with shared_preferences |
| `lib/screens/home_screen.dart` | List screen |
| `lib/screens/food_form_screen.dart` | Add / Edit form with validation and barcode lookup |
| `lib/screens/food_detail_screen.dart` | Detail screen, edit and delete dialog |
| `test/pantry_rules_test.dart` | Tests for my rules, status rule and sort rule |

## How to run the app

Requirements: Flutter SDK (3.x) and an Android emulator or phone with USB debugging.

```bash
# first time only: creates the android/ folder and adds the INTERNET permission
powershell -ExecutionPolicy Bypass -File .\setup_android.ps1   # Windows
flutter pub get
flutter run
```

Build the APK:

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

## How to run the tests

```bash
flutter test
```

The tests check my three rules, the status rule at −1, 0, 6 (threshold) and 7 (threshold + 1), the sort by expiry date and its A–Z tie-break, the days text and JSON saving.

## Screenshots

| List | Empty list | Add (validation errors) |
|---|---|---|
| ![List](screenshots/list.png) | ![Empty](screenshots/empty.png) | ![Add](screenshots/add_errors.png) |

| Barcode lookup | Detail | Delete dialog |
|---|---|---|
| ![Lookup](screenshots/lookup.png) | ![Detail](screenshots/detail.png) | ![Delete](screenshots/delete_dialog.png) |

## One thing I would improve

Add local notifications that remind the user when an item becomes *Soon*, and a camera barcode scanner so the barcode doesn't have to be typed.

## Links

- Screen recording: *(link)*
- APK: *(link)*

### Install on a physical Android phone

Download the APK using the link at the bottom of this README.
Open the downloaded APK on the Android device and install it.
Flutter, Android Studio, an emulator, and USB debugging are not
required when installing the prebuilt APK.

## Android build troubleshooting

The following Android components were required for my
Windows release build:

- Android SDK Platform 35
- Android SDK Platform 36
- NDK 28.2.13676358
- CMake 3.22.1

If automatic NDK installation fails, install the required
version manually through Android Studio's SDK Manager,
under SDK Tools > Show Package Details.

The first release build may take longer because Gradle
downloads the required dependencies.

## Links

- [Screen recording and screenshots](https://drive.google.com/drive/folders/1A_NnZCTRcQkbqk6mRMrDzIQSBjca7zxd?usp=sharing)
- [Download Android APK](https://drive.google.com/file/d/1lI65OudWP-yFZ-BDOcixRmB7rkOncUr9/view?usp=sharing)