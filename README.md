# PocketPantry — GIN528 Mobile Programming

**Final Exam – Part 1**  
**Student:** Madeleine Farah  
**Student ID:** 202300724  
**Course:** GIN528 – Mobile Programming (Fall 2026/2027)  
**Professor:** Charbel Fares

## Overview

PocketPantry is a Flutter mobile application that helps students keep track of the food they have at home, identify products that are approaching their expiration dates, and reduce food waste.

The application provides a pantry inventory with color-coded expiry statuses, food item management, optional barcode lookup using Open Food Facts, and persistent local storage.

## Personalized rules (Student ID: 202300724)

| Rule | Calculation | Result |
| --- | --- | --- |
| A. Soon threshold | Last digit = **4**; digits 4 or 9 correspond to 6 days | **6 days** |
| B. Sort order | Second-to-last digit = **2**, which is even | **Expiry date ascending**, with an alphabetical A–Z tie-break by product name |
| C. Extra field | 2 + 0 + 2 + 3 + 0 + 0 + 7 + 2 + 4 = **20**; 20 mod 3 = **2** | **Quantity and unit**: positive whole number and pcs, kg, or L |

The number of days remaining is calculated using calendar dates:

`daysLeft = expiry date − today`

| Status | Condition | Color |
| --- | --- | --- |
| Expired | `daysLeft < 0` | Red |
| Soon | `0 <= daysLeft <= 6` | Orange |
| OK | `daysLeft > 6` | Green |

The personalized rules are defined in `lib/utils/pantry_rules.dart` through `PantryRules.mine` and are reused throughout the application and its tests.

## Framework: Flutter (Dart)

I chose Flutter because:

- It supports Android and iOS from a single Dart codebase and can generate an installable Android APK.
- Material 3 widgets provide the components needed for a clear, user-friendly interface, including forms, validators, date pickers, dialogs and lists.
- The `flutter_test` package supports automated tests for application logic and widgets.
- The `http` package provides access to the Open Food Facts API, while `shared_preferences` provides simple persistent local storage.

## Features

- **Pantry list:** displays the title `PocketPantry (N)`, the number of items in each expiry status, and a list sorted by expiry date. Each item shows its name, quantity and unit, expiry status and remaining days. An empty-state message appears when no items are saved.
- **Add and edit items:** product name (required, maximum 40 characters), expiration date, quantity (positive whole number) and unit (pcs, kg or L). New items cannot have a past expiration date. Validation messages prevent invalid data from being saved.
- **Barcode lookup:** an optional barcode and Look up button request the product name from Open Food Facts. A loading indicator appears while the request is running, and the button is disabled during the request. The application handles product-not-found and connection errors. A sample barcode for testing is `3017624010701`.
- **Food details:** displays the item name, expiry date, status, remaining days, quantity, unit and optional barcode. The user can edit or delete an item.
- **Delete confirmation:** displays a confirmation dialog with Cancel and Delete actions before removing the item.
- **Local persistence:** inventory records are serialized as JSON and saved using `shared_preferences`, allowing them to be restored when the app is reopened.

### Open Food Facts API

The barcode service uses the following endpoint:

```text
https://world.openfoodfacts.org/api/v2/product/<barcode>.json?fields=product_name
```

Internet access is required for barcode lookup. The remaining pantry features work with local data.

## Project structure

| File | Responsibility |
| --- | --- |
| `lib/main.dart` | Application entry point and global theme |
| `lib/models/food_item.dart` | Food item model and JSON serialization |
| `lib/utils/pantry_rules.dart` | Personalized rules, expiry status and remaining days |
| `lib/utils/inventory_sort.dart` | Expiry date sorting and alphabetical tie-break |
| `lib/utils/presentation.dart` | Colors, labels and date formatting |
| `lib/widgets/status_badge.dart` | Color-coded expiry status badge |
| `lib/services/barcode_service.dart` | Open Food Facts HTTP requests |
| `lib/services/storage_service.dart` | Local inventory saving and loading |
| `lib/screens/home_screen.dart` | Pantry list and empty state |
| `lib/screens/food_form_screen.dart` | Add/Edit form, validation and barcode lookup |
| `lib/screens/food_detail_screen.dart` | Food details, editing and delete confirmation |
| `test/pantry_rules_test.dart` | Unit tests for personalized rules and inventory logic |
| `test/widget_test.dart` | Widget tests for the user interface |
| `screenshots/` | Screenshots from the physical Android device |
| `android/` | Android platform and build configuration |

## How to run the app from source

### Requirements

- Flutter SDK (3.x, compatible with the project dependencies)
- Android SDK and the required build tools
- Android emulator or physical Android phone with USB debugging enabled

Clone the repository, install dependencies and run:

```bash
git clone https://github.com/madeleinefarah/PocketPantry.git
cd PocketPantry
flutter pub get
flutter run
```

The Android platform files and Internet permission are already included in the repository. There is no need to run the Android setup script again for this version.

### Build the release APK

```bash
flutter build apk --release
```

Output file:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### Install on a physical Android phone

1. Open the APK download link in the Links section below on an Android device.
2. Download the APK and open the downloaded file.
3. Follow Android's installation prompts. If required, allow installation from that specific trusted source.
4. Open PocketPantry once installation is complete.

Flutter, Android Studio, an emulator and USB debugging are not required to install the prebuilt APK.

### Android build troubleshooting

The following Android components were required for my Windows release build:

- Android SDK Platform 35
- Android SDK Platform 36
- NDK 28.2.13676358
- CMake 3.22.1

If the automatic NDK installation fails, install the specified version manually in Android Studio under **SDK Manager → SDK Tools → Show Package Details → NDK (Side by side)**.

The first release build may take longer while Gradle downloads the required dependencies.

## How to run the tests

From the project root:

```bash
flutter test
flutter analyze
```

The unit tests cover the three personalized rules, expiry status boundaries at −1, 0, 6 and 7 days, expiry date sorting, alphabetical tie-breaks, remaining-days text and JSON serialization. Widget tests cover the pantry screen and navigation to the add-item form.

## Screenshots

The following images were captured from the application running on a physical Android phone, including frames extracted from its screen recording.

| Pantry list | Empty pantry | Form validation |
| :---: | :---: | :---: |
| ![Pantry list with color-coded statuses](screenshots/list.png) | ![Empty pantry screen](screenshots/empty.png) | ![Add food item validation errors](screenshots/add_errors.png) |

| Barcode lookup form | Food details | Delete confirmation |
| :---: | :---: | :---: |
| ![Barcode lookup interface](screenshots/lookup.png) | ![Food item details](screenshots/detail.png) | ![Delete confirmation dialog](screenshots/delete_dialog.png) |

## Future improvement

I would add local notifications to remind users when products enter the Soon category. A camera-based barcode scanner would also make adding products faster by removing the need to enter barcodes manually.

## Links

- [GitHub repository](https://github.com/madeleinefarah/PocketPantry)
- [Screen recording and screenshots — Google Drive](https://drive.google.com/drive/folders/1A_NnZCTRcQkbqk6mRMrDzIQSBjca7zxd?usp=sharing)
- [Download the Android APK — Google Drive](https://drive.google.com/file/d/1lI65OudWP-yFZ-BDOcixRmB7rkOncUr9/view?usp=sharing)
