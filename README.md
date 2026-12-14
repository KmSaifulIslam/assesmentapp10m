# 📌 Notice Board Application (Flutter)

A modern, scannable Notice Board Flutter application designed for students. The app allows users to view school notices, filter by status and category, expand cards in-place to read full text, optimistically mark items as read/unread with automatic state rollback on network errors, and retain read states across app restarts.

---

## 🌟 Key Features

1. **Single-Screen In-Place Detail Card Expansion**
   - Tapping a notice expands the card smoothly in place to reveal the full content.
   - Expanding an unread notice marks it as read **instantly** (optimistic update) and decrements the unread badge counter right away.

2. **Optimistic Updates & Fail-Safe Rollback**
   - State updates occur instantly in memory and UI.
   - If a server save fails (simulated via the built-in Debug Panel), the item's read status and badge count roll back kindly.
   - Displays a floating `SnackBar` with a **RETRY** action (`"Couldn't mark as read"`).

3. **Multi-Category & Status Filtering**
   - **Status Chips:** `All` and `Unread` (with live counter badge).
   - **Category Chips:** `All`, `Exams`, `Classes`, and `General`.
   - **Empty States:** Displays custom, friendly empty views when no notices match the filter (`"You're all caught up!"`).

4. **Offline Persistence & Restart Survival**
   - Uses `SharedPreferences` to cache read notice IDs locally so read/unread statuses survive app restarts.

5. **Bilingual Localization (Bangla & English)**
   - Complete support for English (`en`) and Bangla (`bn`) using `easy_localization`.
   - Dynamic language switch button in the top bar.

6. **Light & Dark Theme Support**
   - Designed using the specified calm palette:
     - Primary Cyan/Teal: `#0891B2`
     - Calm Light Tint: `#E6F6FA`
     - Dark Navy Surface: `#0F2530`
     - Error Accent: `#E5484D`

7. **Swipe Gestures & Attachment Link Chip**
   - Swipe to mark notice read or unread with an **UNDO** action.
   - Attachment button chip for notices containing external document links.

8. **Interactive Debug Panel**
   - Access the Debug Sheet via the bug icon in the AppBar to:
     - Toggle **Simulate Fetch Failure** (tests Error State with Retry button).
     - Toggle **Simulate Save Failure** (tests Optimistic Rollback & Retry Snackbar).
     - Toggle **5-Second Network Delay** (tests Skeleton/Shimmer loading state).
     - Clear local cache and reset state.

---

## 📁 Architecture & Folder Structure

Follows **Feature-First Clean Architecture**:
`lib/features/notices/{data, domain, presentation}`

```
lib/
├── core/
│   ├── router/
│   │   └── app_router.dart           # GoRouter navigation configuration
│   └── theme/
│       ├── app_colors.dart           # Custom color tokens (#0891B2, #0F2530, #E6F6FA, #E5484D)
│       └── app_theme.dart            # Material 3 light and dark theme definitions
├── features/
│   └── notices/
│       ├── data/
│       │   ├── notice_local_data_source.dart   # Local storage via SharedPreferences
│       │   ├── notice_mock_api_service.dart    # Fake Dio API client with delay & debug flags
│       │   └── notice_repository_impl.dart     # Repository implementation
│       ├── domain/
│       │   ├── notice.dart                     # Freezed data model
│       │   ├── notice_category.dart            # Category enum (Exams, Classes, General)
│       │   ├── notice_filter.dart              # Filter enum (All, Unread)
│       │   └── notice_repository.dart          # Repository contract interface
│       └── presentation/
│           ├── providers/
│           │   ├── debug_settings_provider.dart  # Controls simulated network errors & delay
│           │   ├── notices_provider.dart         # StateNotifier for optimistic updates & rollback
│           │   └── providers.dart                # Dependency Injection Riverpod providers
│           ├── screens/
│           │   └── notices_screen.dart           # Single-screen Notice Board screen
│           └── widgets/
│               ├── debug_bottom_sheet.dart       # Interactive Debug Control Panel
│               ├── filter_bar.dart               # Category & Status Filter Chips
│               ├── notice_card.dart              # In-place expandable card widget
│               ├── notice_empty_view.dart        # Friendly empty state widget
│               ├── notice_error_view.dart        # Error state with Retry button
│               └── skeleton_notice_list.dart     # Shimmer loading skeleton UI
├── assets/
│   ├── data/
│   │   └── mock_notices.json         # 12 notices in English and Bangla
│   └── translations/
│       ├── bn.json                   # Bangla localized strings
│       └── en.json                   # English localized strings
└── main.dart                         # Entry point with ProviderScope & EasyLocalization
```

*Strict Rule Enforced:* Presentation screens never import the data layer directly; all data access is decoupled through Domain contracts and Riverpod providers.

---

## 🚀 How to Run

1. **Install Dependencies:**
   ```bash
   flutter pub get
   ```

2. **Generate Freezed & Codegen Files (Optional, pre-generated):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

3. **Run Unit Tests:**
   ```bash
   flutter test
   ```

4. **Run Static Analyzer:**
   ```bash
   flutter analyze
   ```

5. **Launch the Application:**
   ```bash
   flutter run
   ```

---

## 🛠 Key Engineering & Architectural Decisions

1. **State Management (`flutter_riverpod`):**
   Used `StateNotifier` for `NoticesNotifier` to provide deterministic, predictable optimistic UI updates. State modifications immediately trigger UI rebuilds, while async network requests execute concurrently.

2. **Optimistic UI & Rollback Engine:**
   When a notice is marked as read/unread:
   - The state is immediately updated in memory (`isRead` flag flipped, unread badge counter re-calculated).
   - The repository asynchronously dispatches the mutation to `NoticeMockApiService`.
   - If an exception occurs (e.g. simulated network error), the notifier captures the previous state snapshot, restores it, and emits a boolean failure signal.
   - The UI layer reacts by showing a `SnackBar` with a **RETRY** action button.

3. **Double-Tap & Rapid Click Protection:**
   The `NoticesNotifier` maintains a `pendingActionIds` set. Any subsequent taps on a notice card while a request is in flight are ignored until the operation resolves.

---

## ⚖️ Trade-offs & What Would Be Done With More Time

1. **What Was Cut:**
   - Real network calls to a remote backend (replaced with Dio mock adapter and mock local JSON as per brief specification).

2. **Future Improvements with More Time:**
   - **Push Notifications:** Integrate Firebase Cloud Messaging (FCM) to deliver instant notice alerts.
   - **Search Bar:** Add real-time text search for filtering notices by title or content.
   - **Multi-File Attachment Downloads:** Implement PDF preview and download manager for attachments.

---

## 🤖 AI Usage Log

Below is the complete transcript of prompts used during the development of this project:

1. **Prompt 1 (Initial Requirements & Brief Analysis):**
   > *"Consider the user query with Assessment Brief.pdf - Complete this assessment."*
   - **Action:** Extracted text from `Assessment Brief.pdf` using Vision OCR and analyzed all requirements (optimistic update, rollback, local storage, skeleton loading state, localization, error state, Riverpod architecture).

2. **Prompt 2 (Implementation Execution):**
   > *"Proceed directly with building the Notice Board application."*
   - **Action:** Configured `pubspec.yaml`, established project folder structure (`features/notices/{data, domain, presentation}`), built domain models (`Notice`, `NoticeFilter`, `NoticeCategory`), implemented `NoticeMockApiService` and `NoticeLocalDataSource`, executed code generation with `build_runner`, built custom widgets (`NoticeCard`, `SkeletonNoticeList`, `NoticeEmptyView`, `NoticeErrorView`, `FilterBar`, `DebugBottomSheet`), integrated localization (`en.json`, `bn.json`), added unit tests (`notice_test.dart`, `notices_notifier_test.dart`), resolved analyzer warnings, and initialized Git commits.
