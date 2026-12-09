import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../models/flashcard_item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/deck_provider.dart';
import '../../widgets/apple_card.dart';
import '../../widgets/primary_button.dart';

class CardFormScreen extends StatefulWidget {
  const CardFormScreen({super.key, required this.deckId, this.existingCard});

  final String deckId;
  final FlashcardItem? existingCard;

  @override
  State<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _questionController;
  late final TextEditingController _answerController;
  late final List<TextEditingController> _wrongControllers;
  late final TextEditingController _hintController;
  bool _isSaving = false;

  bool get _isEditing => widget.existingCard != null;

  @override
  void initState() {
    super.initState();
    final card = widget.existingCard;
    final existingWrong = card?.wrongAnswers ?? const <String>[];
    _questionController = TextEditingController(text: card?.question ?? '');
    _answerController = TextEditingController(text: card?.answer ?? '');
    _wrongControllers = List<TextEditingController>.generate(
      3,
      (index) => TextEditingController(
        text: index < existingWrong.length ? existingWrong[index] : '',
      ),
    );
    _hintController = TextEditingController(text: card?.hint ?? '');
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    for (final controller in _wrongControllers) {
      controller.dispose();
    }
    _hintController.dispose();
    super.dispose();
  }

  String? _validateWrongChoice(String? value, int index) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final correct = _answerController.text.trim().toLowerCase();
    if (correct.isNotEmpty && trimmed.toLowerCase() == correct) {
      return 'Pilihan salah tidak boleh sama dengan jawaban benar';
    }

    for (var i = 0; i < _wrongControllers.length; i++) {
      if (i == index) continue;
      final other = _wrongControllers[i].text.trim().toLowerCase();
      if (other.isNotEmpty && other == trimmed.toLowerCase()) {
        return 'Pilihan pengecoh tidak boleh duplikat';
      }
    }
    return null;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;

    final wrongAnswers = _wrongControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    setState(() => _isSaving = true);
    try {
      final deckProvider = context.read<DeckProvider>();
      final FlashcardItem saved;
      if (_isEditing) {
        saved = await deckProvider.updateCard(
          userId: uid,
          existing: widget.existingCard!,
          question: _questionController.text,
          answer: _answerController.text,
          wrongAnswers: wrongAnswers,
          hint: _hintController.text,
        );
      } else {
        saved = await deckProvider.createCard(
          userId: uid,
          deckId: widget.deckId,
          question: _questionController.text,
          answer: _answerController.text,
          wrongAnswers: wrongAnswers,
          hint: _hintController.text,
        );
      }
      if (!mounted) return;
      Navigator.pop(context, saved);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final successColor = AppColors.success(brightness);
    final errorColor = AppColors.error(brightness);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Ubah Kartu' : 'Tambah Kartu')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.pagePadding(screenWidth)),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppleCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _questionController,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 3,
                        validator: (val) => Validators.validateRequired(
                          val,
                          fieldName: 'Pertanyaan / Sisi Depan',
                          minLength: 2,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Pertanyaan (Sisi Depan)',
                          hintText: 'Tulis istilah atau pertanyaan...',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _answerController,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 3,
                        validator: (val) => Validators.validateRequired(
                          val,
                          fieldName: 'Jawaban Benar',
                          minLength: 1,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Jawaban Benar (Sisi Belakang)',
                          hintText: 'Tulis jawaban yang benar...',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(
                            Icons.check_circle_outline_rounded,
                            color: successColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _hintController,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Petunjuk (Opsional)',
                          hintText: 'Kata kunci kecil untuk membantu mengingat',
                          prefixIcon: Icon(Icons.lightbulb_outline_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppleCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.quiz_outlined,
                            size: 19,
                            color: AppColors.primary(brightness),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Pilihan Pengecoh Kuis (A–D)',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Isi hingga 3 pilihan salah agar kuis memiliki opsi A, B, C, dan D. Jika dikosongkan, pengecoh diambil otomatis dari kartu lain.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      ...List.generate(3, (index) {
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == 2 ? 0 : AppSpacing.md,
                          ),
                          child: TextFormField(
                            controller: _wrongControllers[index],
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: index == 2
                                ? TextInputAction.done
                                : TextInputAction.next,
                            validator: (val) =>
                                _validateWrongChoice(val, index),
                            decoration: InputDecoration(
                              labelText: 'Pilihan Salah ${index + 1}',
                              hintText:
                                  'Tulis jawaban pengecoh ${index + 1}...',
                              prefixIcon: Icon(
                                Icons.cancel_outlined,
                                size: 20,
                                color: errorColor.withValues(alpha: 0.75),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: _isEditing ? 'Simpan Perubahan' : 'Simpan Kartu',
                  isLoading: _isSaving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
