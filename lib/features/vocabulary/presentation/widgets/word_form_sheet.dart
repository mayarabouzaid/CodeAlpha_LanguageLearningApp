import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/vocabulary_cubit.dart';
import '../../data/models/word_model.dart';
import '../../data/repositories/default_words.dart';

class WordFormSheet extends StatefulWidget {
  final WordModel? word;

  const WordFormSheet({super.key, this.word});

  @override
  State<WordFormSheet> createState() => _WordFormSheetState();
}

class _WordFormSheetState extends State<WordFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _wordCtrl;
  late final TextEditingController _transCtrl;
  late final TextEditingController _exCtrl;
  late String _selectedCategory;
  bool _loading = false;

  bool get isEditing => widget.word != null;

  @override
  void initState() {
    super.initState();
    _wordCtrl = TextEditingController(text: widget.word?.word ?? '');
    _transCtrl = TextEditingController(text: widget.word?.translation ?? '');
    _exCtrl = TextEditingController(text: widget.word?.example ?? '');
    _selectedCategory =
        widget.word?.category ?? DefaultWords.categories.first;
  }

  @override
  void dispose() {
    _wordCtrl.dispose();
    _transCtrl.dispose();
    _exCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final cubit = context.read<VocabularyCubit>();
    if (isEditing) {
      await cubit.updateWord(
        id: widget.word!.id,
        word: _wordCtrl.text,
        translation: _transCtrl.text,
        example: _exCtrl.text,
        category: _selectedCategory,
      );
    } else {
      await cubit.addWord(
        word: _wordCtrl.text,
        translation: _transCtrl.text,
        example: _exCtrl.text,
        category: _selectedCategory,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: scheme.onSurface.withAlpha(50),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  isEditing ? 'Edit Word' : 'New Word',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                ),
                const SizedBox(height: 20),

                // Word
                TextFormField(
                  controller: _wordCtrl,
                  decoration: const InputDecoration(
                    labelText: 'English Word',
                    prefixIcon: Icon(Icons.translate_rounded),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 14),

                // Translation
                TextFormField(
                  controller: _transCtrl,
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(
                    labelText: 'Arabic Translation',
                    prefixIcon: Icon(Icons.language_rounded),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 14),

                // Example
                TextFormField(
                  controller: _exCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Example Sentence',
                    prefixIcon: Icon(Icons.format_quote_rounded),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 16),

                // Category picker
                Text('Category',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: DefaultWords.categories.map((cat) {
                    final isSelected = cat == _selectedCategory;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedCategory = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? scheme.primary
                              : scheme.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${DefaultWords.categoryEmojis[cat]} $cat',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : scheme.primary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: scheme.primary),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: _loading ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: scheme.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white))
                            : Text(
                                isEditing ? 'Save Changes' : 'Add Word',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void showWordFormSheet(BuildContext context, {WordModel? word}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: context.read<VocabularyCubit>(),
      child: WordFormSheet(word: word),
    ),
  );
}
