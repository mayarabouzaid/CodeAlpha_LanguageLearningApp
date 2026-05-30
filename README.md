# 🌍 Language Learning App

A complete Flutter Language Learning App with vocabulary flashcards, multiple choice quiz, and progress tracking.

---

## ✨ Features

| Feature | Details |
|---|---|
| 🃏 **Flashcards** | English word + Arabic translation + example sentence, 3D flip animation |
| 📚 **6 Categories** | Animals 🐾, Food 🍎, Travel ✈️, Colors 🎨, Numbers 🔢, Family 👨‍👩‍👧 |
| 🌱 **30 Default Words** | 5 pre-loaded words per category |
| ✅ **Mark Learned** | Tap badge on card to mark word as learned |
| 📊 **Progress Tracking** | Overall + per-category progress bars |
| 🧠 **Quiz Mode** | 10 questions, 4 multiple choice options per question |
| 🎯 **Instant Feedback** | Green = correct, Red = wrong, shown after each tap |
| 🏆 **Results Screen** | Score + emoji feedback + percentage |
| ✏️ **Full CRUD** | Add, Edit, Delete words via bottom sheet |
| 🌙 **Light/Dark Theme** | Toggle from AppBar |
| 💾 **Persistent Storage** | All words saved via Hive |

---

## 🏗️ Folder Structure

```
lib/
├── core/
│   ├── theme/
│   │   └── app_theme.dart
│   └── widgets/
│       ├── empty_state_widget.dart
│       └── progress_bar_widget.dart
├── features/
│   ├── vocabulary/
│   │   ├── cubit/
│   │   │   ├── vocabulary_cubit.dart
│   │   │   └── vocabulary_state.dart
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── word_model.dart
│   │   │   │   └── word_model.g.dart
│   │   │   └── repositories/
│   │   │       ├── word_repository.dart
│   │   │       └── default_words.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   └── vocabulary_screen.dart
│   │       └── widgets/
│   │           ├── vocab_card_widget.dart
│   │           ├── category_selector.dart
│   │           ├── card_nav_controls.dart
│   │           └── word_form_sheet.dart
│   └── quiz/
│       ├── cubit/
│       │   ├── quiz_cubit.dart
│       │   └── quiz_state.dart
│       └── presentation/
│           ├── screens/
│           │   ├── quiz_screen.dart
│           │   └── quiz_result_screen.dart
│           └── widgets/
│               └── quiz_option_tile.dart
└── main.dart
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `flutter_bloc` | Cubit state management |
| `hive` + `hive_flutter` | Local persistent storage |
| `equatable` | State comparison |
| `uuid` | Unique word IDs |

---

## 🚀 Getting Started

```bash
flutter pub get
flutter run
```

> The `word_model.g.dart` file is pre-generated.  
> If you modify the model, regenerate with:  
> `flutter pub run build_runner build --delete-conflicting-outputs`

---

## 🎮 How to Use

1. **Browse** words by category using the top selector
2. **Flip** cards to see Arabic translation + example sentence
3. **Mark words** as learned by tapping the badge on the card
4. **Track progress** with the progress bars at the top
5. **Add/Edit/Delete** words using the FAB or AppBar icons
6. **Start Quiz** by tapping the quiz icon in the AppBar
7. **Answer** by tapping one of the 4 Arabic options
8. **See results** with score and feedback at the end
