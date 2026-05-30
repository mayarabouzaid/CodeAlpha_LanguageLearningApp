import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'features/vocabulary/cubit/vocabulary_cubit.dart';
import 'features/vocabulary/data/repositories/word_repository.dart';
import 'features/vocabulary/presentation/screens/vocabulary_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await WordRepository.init();

  // Seed default words on first launch
  final repo = WordRepository();
  await repo.seedIfEmpty();

  runApp(LanguageLearningApp(repo: repo));
}

class LanguageLearningApp extends StatelessWidget {
  final WordRepository repo;

  const LanguageLearningApp({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VocabularyCubit(repo),
      child: BlocBuilder<VocabularyCubit, VocabularyState>(
        buildWhen: (prev, curr) => prev.isDarkMode != curr.isDarkMode,
        builder: (context, state) {
          return MaterialApp(
            title: 'Language Learning',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode:
                state.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const VocabularyScreen(),
          );
        },
      ),
    );
  }
}
