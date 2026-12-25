# Grammora — Implementation Plan

## 1. Goal

- **App Name**: Grammora (`com.grammora.app`)
- **Statement**: An offline-first Flutter mobile application for English learners to strengthen grammar accuracy and everyday/professional communication in one place, make informed selections backed by clear rule explanations, and retain a persistent record of their learning decisions.
- **Outcome**: Opening Grammora presents a clean Material 3 dashboard with daily progress, recommended grammar tracks, informed-selection practice quizzes, real-world communication scenarios, and a searchable Learning & Decision Journal stored locally on-device.

---

## 2. Screens & Bottom Navigation

Bottom navigation uses Material 3 `NavigationBar` with 4 destinations:

| Tab | Screen | Purpose (1 line) |
|---|---|---|
| **Home** | `HomeScreen` | Displays daily streak, accuracy summary, quick-resume lesson card, and recent learning decisions. |
| **Grammar** | `GrammarHubScreen` | Lists curated grammar topics filterable by category and CEFR-style difficulty level. |
| — | `LessonDetailScreen` | Presents concise grammar rules, side-by-side correct/incorrect examples, and a button to start practice. |
| — | `GrammarQuizScreen` | Runs informed-selection questions with immediate rule rationales, common-trap notes, and decision logging. |
| **Speak** | `CommunicationScreen` | Lists real-world communication scenarios (workplace, requests, interviews, daily conversation). |
| — | `ScenarioPracticeScreen` | Lets learners choose the best response, compare formal/neutral/casual registers, and log the takeaway. |
| **Journal** | `LearningJournalScreen` | Shows the persistent record of quiz & scenario choices, filters (All / Mistakes / Bookmarked), reflection notes, and theme toggle. |

---

## 3. Data Model & Offline-First Persistence

All lessons, questions, and communication scenarios ship bundled inside the app so Grammora works completely offline with no account or login required.

### Core Models
- `GrammarTopic`: `id`, `title`, `category`, `level` (`Beginner` / `Intermediate` / `Advanced`), `summary`, `rules` (`List<GrammarRule>`), `estimatedMinutes`.
- `GrammarRule`: `heading`, `explanation`, `correctExample`, `incorrectExample`.
- `GrammarQuestion`: `id`, `topicId`, `prompt`, `sentenceWithBlank`, `options` (`List<String>`), `correctIndex`, `ruleExplanation`, `commonTrap`.
- `CommunicationScenario`: `id`, `title`, `context`, `registerTag`, `situation`, `speakerPrompt`, `choices` (`List<DialogueChoice>`), `bestChoiceIndex`.
- `DialogueChoice`: `text`, `registerLabel`, `feedback`, `whyItWorks`.
- `LearningDecision`: `id`, `itemId`, `itemType` (`grammar` | `communication`), `topicTitle`, `promptSummary`, `selectedChoice`, `correctChoice`, `isCorrect`, `explanation`, `userNote`, `bookmarked`, `timestampIso`.
- `AppPreferences`: `themeMode` (`system` | `light` | `dark`), `dailyGoal` (default `5` decisions/day).

### Local Persistence
- `LocalStorageService` wraps `shared_preferences` behind a small `StorageBackend` interface (with an `InMemoryStorageBackend` for unit and widget tests).
- Stores JSON-serialized `LearningDecision` entries, completed topic/scenario IDs, active practice dates (for streak calculation), and user preferences.

---

## 4. Theme & `Source-Code/lib/` Structure

- **Material 3 Theme (`light` + `dark`)**:
  - Primary seed: `#2D5BFF` (Cobalt Indigo)
  - Secondary accent: `#0F766E` (Deep Teal for mastery & communication highlights)
  - Semantic feedback: emerald for correct rationales, amber for register nuances, coral-red for common grammar traps
  - Clean card surfaces (`#F8FAFC` light / `#0F172A` dark) with high-contrast typography.

```text
Source-Code/lib/
├── main.dart
├── theme/
│   └── app_theme.dart
├── models/
│   ├── grammar_models.dart
│   ├── communication_models.dart
│   └── learning_record.dart
├── data/
│   ├── grammar_curriculum.dart
│   └── communication_scenarios.dart
├── services/
│   └── local_storage_service.dart
├── state/
│   └── grammora_controller.dart
├── widgets/
│   ├── topic_card.dart
│   ├── choice_option_tile.dart
│   └── stat_pill.dart
└── screens/
    ├── app_shell.dart
    ├── home_screen.dart
    ├── grammar_hub_screen.dart
    ├── lesson_detail_screen.dart
    ├── grammar_quiz_screen.dart
    ├── communication_screen.dart
    ├── scenario_practice_screen.dart
    └── learning_journal_screen.dart
```

---

## 5. Milestones (M1 – M6)

| Milestone | What It Delivers | Screenshot | Verification |
|---|---|---|---|
| **M1** | App shell, Material 3 light/dark `AppTheme`, 4-tab `NavigationBar`, and initial `HomeScreen` layout | `assets/screenshots/01-home-dashboard.png` | `flutter analyze` + `flutter test` |
| **M2** | Offline models, `LocalStorageService` + `GrammoraController`, bundled grammar data, and `GrammarHubScreen` with level/category filters | `assets/screenshots/02-grammar-hub.png` | `flutter analyze` + unit/widget tests |
| **M3** | `LessonDetailScreen` and `GrammarQuizScreen` with informed-selection rationales, trap warnings, and decision persistence | `assets/screenshots/03-grammar-quiz.png` | `flutter analyze` + quiz/persistence tests |
| **M4** | Bundled communication scenarios, `CommunicationScreen`, and `ScenarioPracticeScreen` with register & tone feedback | `assets/screenshots/04-communication-practice.png` | `flutter analyze` + scenario tests |
| **M5** | `LearningJournalScreen` with search, All/Mistakes/Bookmarked filters, personal reflection notes, and bookmark toggles | `assets/screenshots/05-learning-journal.png` | `flutter analyze` + journal filter tests |
| **M6** | Live Home dashboard metrics (streak, accuracy, recent decisions, quick-resume), theme switcher, and full regression test pass | `assets/screenshots/06-dark-mode-complete.png` | `flutter analyze` + full `flutter test` |

---

## 6. Verification Strategy

At every milestone M1–M6:
1. Run `flutter analyze` inside `Source-Code/` (must report 0 errors).
2. Run `flutter test` inside `Source-Code/` (all unit & widget tests must pass).
3. Run `flutter run -d chrome --web-port=8080` and capture the milestone screenshot into `assets/screenshots/`.
4. Follow the two-commit checkpoint workflow (primary commit + `docs(changelog): record progression for <hash>`).

---

## 7. Risks & Open Questions (from Step 1 Audit)

1. **Flutter & ADB missing from `PATH`**: `flutter --version` and `adb devices` are not recognized in the current shell environment. Flutter SDK (and Chrome / Android SDK for release APK/AAB builds) must be available on `PATH` or configured before Step 3 (`flutter create`) and Steps 4–5 can execute.
2. **Python stub on `PATH`**: `python --version` points to the Windows Store alias (`WindowsApps\python.exe`) and failed to run in the sandbox. Unless a real Python interpreter is available, `CHANGELOG.md` entries will be formatted directly following `SKILL.md` rather than via `update_changelog.py`.
3. **PowerShell script execution policy & keylogger binary name**: System ExecutionPolicy blocks `.ps1` scripts (`check.ps1`, `npm.ps1`, `opencode.ps1`). `setup/keylogger/Windows/klog_main.exe` exists, whereas `check.ps1` checks for `klog.exe`.
4. **Template cleanup**: `Common-Template/` remains at the repository root alongside the copied root folders (`Source-Code/`, `apk/`, `assets/`, `setup/`, `.gitignore`, `opencode.json`, `CHANGELOG.md`). Confirm whether to keep or delete `Common-Template/` prior to the baseline commit.
